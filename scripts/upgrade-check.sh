#!/bin/sh
# Upgrade over an existing install (AL1-SPEC-0028 Tests): data written by an older build must still be there after the
# current build has opened it. Builds the app at an older commit (default c77e93b, before the "Todelora Dev.app"
# rename) from `git archive` into a temporary folder, creates local data with that commit's own code, starts that app
# on it, then starts the current tree's app on the same data and compares what the current code reads with what the
# old code wrote: every list, group, task, note, tag, tag link and event (full stored JSON), the device settings
# (theme, first weekday, 24-hour clock, background, onboarding, chosen features) and the database row counts.
#
# Both apps run as the unsandboxed debug binary with HEYGENDA_PROFILE (the existing UI-test hook: data in
# $TMPDIR/heygenda-uitest-<profile>, settings in the defaults suite heygenda.uitest.<profile>, in-memory secrets) and
# HEYGENDA_SCREENSHOT (the app captures its window, then quits), so nothing touches the user's data or Keychain.
# A small probe (generated below, built against each tree's HeyGendaKit with the same AppModel the app uses) seeds
# the data (Fixtures.seed, the screenshot fixtures) and dumps it. The release-path identity (bundle id, sandbox
# entitlements, data folder name, Keychain service), which decides where an installed app finds its data, is compared
# between the two trees as text.
#
# Usage: scripts/upgrade-check.sh [old-commit]    Requires a logged-in macOS session (each app shows a window briefly).
# Evidence (dumps, screenshots, logs) stays in $UPGRADE_WORK (default: a new folder under $TMPDIR) and is printed.
set -eu
cd "$(dirname "$0")/.."
REPO="$PWD"
OLD="${1:-c77e93b}"
OLD_SHA="$(git rev-parse --verify "$OLD^{commit}")"
NEW_SHA="$(git rev-parse HEAD)"
DIRTY=""; git diff --quiet HEAD -- || DIRTY=" (+ uncommitted changes)"
TMP="${TMPDIR:-/tmp}"; TMP="${TMP%/}"
WORK="${UPGRADE_WORK:-$(mktemp -d "$TMP/todelora-upgrade-check.XXXXXX")}"
PROFILE="upgrade-check"
DATA="$TMP/heygenda-uitest-$PROFILE"
SUITE="heygenda.uitest.$PROFILE"
mkdir -p "$WORK"
echo "old: $OLD_SHA"; echo "new: $NEW_SHA$DIRTY"; echo "work: $WORK"; echo "data: $DATA"

fail() { echo "FAIL: $*" >&2; exit 1; }
# Runs a command with a time limit (macOS has no timeout(1)).
limit() { perl -e 'alarm shift; exec @ARGV or die "exec: $!"' "$@"; }
reset_profile() { rm -rf "$DATA"; defaults delete "$SUITE" >/dev/null 2>&1 || true; }

# 1. The old tree, exported (not a worktree: nothing else in the repository changes).
rm -rf "$WORK/old"; mkdir -p "$WORK/old"
git archive "$OLD_SHA" | tar -x -C "$WORK/old"
grep -q 'Hey Genda Dev.app' "$WORK/old/scripts/build-app.sh" || echo "note: $OLD is not a pre-rename commit"

# 2. The probe: one source, built once per tree against that tree's HeyGendaKit (same GRDB pin).
probe_package() { # dir kit
  mkdir -p "$1/Sources/UpgradeProbe"
  cat > "$1/Package.swift" <<EOF
// swift-tools-version:6.0
import PackageDescription
let package = Package(
    name: "UpgradeProbe", platforms: [.macOS(.v14)],
    dependencies: [.package(path: "$2")],
    targets: [.executableTarget(name: "UpgradeProbe",
        dependencies: [.product(name: "HeyGendaKit", package: "HeyGendaKit"), .product(name: "HeyGendaUI", package: "HeyGendaKit")],
        swiftSettings: [.swiftLanguageMode(.v5)])])
EOF
  cat > "$1/Sources/UpgradeProbe/main.swift" <<'EOF'
import Foundation
import HeyGendaKit
import HeyGendaUI

// Same storage as the app's HEYGENDA_PROFILE launch (Sources/HeyGendaMac/App.swift).
let profile = ProcessInfo.processInfo.environment["HEYGENDA_PROFILE"]!
let root = FileManager.default.temporaryDirectory.appendingPathComponent("heygenda-uitest-\(profile)")
let prefs = UserDefaults(suiteName: "heygenda.uitest.\(profile)")!
MainActor.assumeIsolated {
    let env = BuildEnvironment(name: "dev", fixedAPI: nil, feedbackURL: nil, platform: "macos", demo: true)
    let model = AppModel(root: root, environment: env, secrets: MemorySecrets(), prefs: prefs)
    if CommandLine.arguments.dropFirst().first == "seed" {
        guard model.tasks.isEmpty else { fatalError("seed: profile is not empty") }
        Fixtures.seed(model.workspace)
        model.chooseFeatures(mail: false, notes: true)
        model.theme = .light; model.firstWeekday = 2; model.use24h = true; model.showBackground = false; model.onboarded = true
        model.reload()
        prefs.synchronize()
        print("seeded \(model.tasks.count) tasks")
        return
    }
    func dump<T: ContractObject>(_ name: String, _ items: [T]) {
        print("\(name) \(items.count)")
        for o in items.sorted(by: { $0.id < $1.id }) { print("  \(JSONValue.object(o.json).text)") }
    }
    print("settings theme=\(model.theme.rawValue) firstWeekday=\(model.firstWeekday) use24h=\(model.use24h) showBackground=\(model.showBackground) onboarded=\(model.onboarded)")
    print("features mail=\(model.features.mail) notes=\(model.features.notes) origin=\(model.features.origin)")
    dump("groups", model.groups); dump("lists", model.lists); dump("tasks", model.tasks); dump("notes", model.notes)
    dump("tags", model.tags); dump("tagLinks", model.tagLinks); dump("events", model.events)
}
EOF
}
build_probe() { # name kit -> path of the binary
  probe_package "$WORK/probe-$1" "$2"
  cp "$2/Package.resolved" "$WORK/probe-$1/" 2>/dev/null || true
  swift build -c debug --package-path "$WORK/probe-$1" --product UpgradeProbe >"$WORK/build-probe-$1.log" 2>&1 \
    || { tail -30 "$WORK/build-probe-$1.log" >&2; fail "probe ($1) does not build"; }
  echo "$(swift build -c debug --package-path "$WORK/probe-$1" --show-bin-path)/UpgradeProbe"
}
probe() { limit 120 env HEYGENDA_PROFILE="$PROFILE" "$@"; }
# The app on the profile: it starts, shows its window, captures it to $2 and quits.
run_app() { # bin png
  limit 120 env HEYGENDA_PROFILE="$PROFILE" HEYGENDA_SCREENSHOT="$2" HEYGENDA_SIZE=1440x640 HEYGENDA_MODULE=todo \
      HEYGENDA_SELECT="Send the workshop agenda" "$1" >"$2.log" 2>&1 || fail "app $1 did not quit cleanly (see $2.log)"
  [ -s "$2" ] || fail "no window captured: $2"
}
db_counts() { # what is in the database, independent of the app code
  DB="$(find "$DATA" -name alondra1.sqlite | head -1)"; [ -n "$DB" ] || fail "no alondra1.sqlite under $DATA"
  sqlite3 "$DB" "PRAGMA integrity_check; SELECT 'records', count(*) FROM records; SELECT 'completions', count(*) FROM completions; SELECT 'blobs', count(*) FROM blobs;" | tr '|' ' '
}

echo "building old app and probe ($OLD)..."
swift build -c debug --package-path "$WORK/old" --product HeyGendaMac >"$WORK/build-old.log" 2>&1 || { tail -30 "$WORK/build-old.log" >&2; fail "old app does not build"; }
OLD_APP="$(swift build -c debug --package-path "$WORK/old" --show-bin-path)/HeyGendaMac"
OLD_PROBE="$(build_probe old "$WORK/old/HeyGendaKit")"
echo "building current app and probe..."
swift build -c debug --product HeyGendaMac >"$WORK/build-new.log" 2>&1 || { tail -30 "$WORK/build-new.log" >&2; fail "current app does not build"; }
NEW_APP="$(swift build -c debug --show-bin-path)/HeyGendaMac"
NEW_PROBE="$(build_probe new "$REPO/HeyGendaKit")"

# 3. An existing install: data and settings written by the old code, then used by the old app.
reset_profile
probe "$OLD_PROBE" seed
probe "$OLD_PROBE" > "$WORK/1-old-written.txt"
db_counts > "$WORK/1-old-written.db.txt"
run_app "$OLD_APP" "$WORK/2-old-app.png"
probe "$OLD_PROBE" > "$WORK/2-old-app.txt"
cmp -s "$WORK/1-old-written.txt" "$WORK/2-old-app.txt" || fail "the old app itself changed the data (diff $WORK/1-old-written.txt $WORK/2-old-app.txt)"

# 4. The update: the current app opens the same data, then the current code reads it.
run_app "$NEW_APP" "$WORK/3-new-app.png"
probe "$NEW_PROBE" > "$WORK/3-new-read.txt"
db_counts > "$WORK/3-new-read.db.txt"
diff -u "$WORK/2-old-app.txt" "$WORK/3-new-read.txt" >"$WORK/diff.txt" || { cat "$WORK/diff.txt" >&2; fail "data or settings differ after the update"; }
cmp -s "$WORK/1-old-written.db.txt" "$WORK/3-new-read.db.txt" || fail "database rows differ (diff $WORK/1-old-written.db.txt $WORK/3-new-read.db.txt)"
head -1 "$WORK/3-new-read.db.txt" | grep -qx ok || fail "database integrity check: $(head -1 "$WORK/3-new-read.db.txt")"
grep -q '^tasks [1-9]' "$WORK/3-new-read.txt" || fail "no tasks were written"

# 5. Where an installed (sandboxed) app finds its data: bundle id (container), entitlements, data folder, Keychain.
identity() { # tree
  sed -n 's/.*<key>CFBundleIdentifier<\/key><string>\(.*\)<\/string>.*/bundle-id \1/p' "$1/App/Info.plist"
  echo "entitlements $(shasum -a 256 < "$1/App/HeyGenda.entitlements" | cut -c1-16)"
  grep -o 'appendingPathComponent("Alondra1 Dev")\|KeychainSecrets(service: "[^"]*")' "$1/Sources/HeyGendaMac/App.swift"
}
identity "$WORK/old" > "$WORK/identity-old.txt"; identity "$REPO" > "$WORK/identity-new.txt"
[ "$(wc -l < "$WORK/identity-new.txt")" -eq 4 ] || fail "release identity not found in the current tree"
diff -u "$WORK/identity-old.txt" "$WORK/identity-new.txt" || fail "release identity changed: an installed app would not find its data"

reset_profile
echo "PASS: $(head -1 "$WORK/3-new-read.txt"); $(grep -E '^(groups|lists|tasks|notes|tags|tagLinks|events) ' "$WORK/3-new-read.txt" | tr '\n' ' ')"
echo "      db: $(tail -3 "$WORK/3-new-read.db.txt" | tr '\n' ' ')"
echo "      release identity unchanged: $(tr '\n' ' ' < "$WORK/identity-new.txt")"
echo "evidence: $WORK (1-old-written.txt, 2-old-app.png, 3-new-app.png, 3-new-read.txt)"
