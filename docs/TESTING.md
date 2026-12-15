# Testing

## Unit tests (HeyGendaKit)

```sh
cd HeyGendaKit && swift test
```

Swift Testing (works with the Command Line Tools; XCTest is not needed). Suites: contract (golden todo-v1 fixture,
device-local fields, attachment merge cases, 32 discovery cases), tags (shared link-id vectors), recurrence and
completion, smart views, calendar (all-day across zones, DST), notes (titles, document text, merge, meeting notes,
picture checks), Cloud Sync client rules against an in-memory fake cloud (enable and merge, coalesced patch with
removed fields as null, create+delete sends nothing, conflict keeps both, pull never overwrites unsent edits, remote
changes and deletes, expired cursor, lost access, completion history, duplicate tags), account isolation, API client
(failover rules, token storage and refresh).

Last local run (2026-11-29, macOS 15.6, Swift 6.1.2): **35 passed, 0 failed**, 1 skipped (the integration suite below,
skipped when its environment is not set).

## End-to-end against the real backend

`DevServerIntegrationTests` signs in two devices of one disposable account (`…@example.test`; the backend refuses
`.invalid` addresses for sign-in, and the devserver writes codes to `codes.json` instead of sending mail) on the backend's
own devserver and checks convergence, conflicts, completion history, deletes and logout. `sharedListsBetweenTwoAccounts`
uses two disposable accounts for shared lists: invite (token from `codes.json`), preview, join, ticks, comments, an edit
conflict, rename (owner only; a participant gets 403; a rename started from an old name is refused without overwriting),
activity (owner reads it in plain language; a participant gets 403), a queued offline tick, mute, email preferences,
roles, leave and delete. `DevServerMigrationTests`
(HeyGendaAppModelTests) runs the guest-to-account scenarios MIG-01/03/04/09/12 on the real app model with two
accounts. `DevServerSpacesTests` (CLOUD-SPACE-01) creates a Family space for a disposable account
(`POST /v1/tenants`, paid plan from `-grant-paid`), merges guest data into the Personal space only (MIG-10), switches
spaces, checks each space's cloud copy holds only its own tasks, and that a restart reopens the last space.

```sh
# in heygenda-backend (read-only use; build output outside the repository)
go build -o /tmp/devserver ./cmd/devserver
/tmp/devserver -addr 127.0.0.1:18080 -dir /tmp/a1dev -grant-paid -db-port 55433
# in HeyGendaKit
HEYGENDA_DEVSERVER_URL=http://127.0.0.1:18080 HEYGENDA_DEVSERVER_DIR=/tmp/a1dev swift test --filter DevServer
```

The devserver currently needs its planning ceilings set in code (see DELIVERY-NOTES, backend requests). Last run 2026-12-10: both **passed** (67.8 s and 135.6 s). 2026-12-14 (rename and activity added): `sharedListsBetweenTwoAccounts` **passed** (0.2 s) against the
backend at 6142988. 2026-12-14 (spaces): `DevServerSpacesTests` **passed** (2.8 s) against the backend at 6142988. Earlier run
2026-11-28: **passed** in 70.5 s (it waits 61 s between the two sign-ins because of the per-address rate limit).

## App checks

```sh
scripts/build-app.sh release          # build, sandbox entitlements, ad-hoc sign, verify, zip
scripts/check-environment.sh "build/Todelora Dev.app"   # DEV: no production endpoints or key
# PROD (D-041, owner's bundle id): TODELORA_ENVIRONMENT=prod PROD_BUNDLE_ID=… scripts/build-app.sh release
#   && scripts/check-environment.sh build/Todelora.app prod      # no Dev endpoints or key; prod sources and key present
# Kit environment tests compiled for prod:
#   (cd HeyGendaKit && swift test --scratch-path .build-prod -Xswiftc -DTODELORA_PROD --filter 'EnvironmentSelection|BuildEnvironment')
scripts/screenshots.sh                # runs the app on fixtures for every screen and theme
```

The screenshot run doubles as a smoke test of every Mac screen on fixtures (each capture fails the script when the
image is missing). Manual checks done on the Mac build: module tabs and shortcuts, task create/complete/undo, detail
editing (steps, dates, repeat, reminders, list, tags, files), drag a task to a list, notes editor typing and saving,
calendar month/agenda, Settings pages.

## Upgrade over an existing install (AL1-SPEC-0028 Tests)

```sh
scripts/upgrade-check.sh [old-commit]   # default c77e93b, the last build named "Hey Genda Dev.app"; about 7 minutes
```

Exports the old commit with `git archive` into a temporary folder and builds its app. The script then writes local
data with that commit's own code (`Fixtures.seed` and changed settings, through a small probe built against that
commit's HeyGendaKit) and starts the old app on the data. After that it starts the current app on the same data and
reads it back with the current code. It passes only if every group, list, task, note, tag, tag link and event (the full
stored JSON), the device settings (theme, first weekday, 24-hour clock, background, onboarding, chosen features) and
the database row counts are unchanged and `PRAGMA integrity_check` is `ok`. It also checks that the release identity
did not change: bundle id `com.alondra1.mac.dev` (the sandbox container), the entitlements, the data folder
`Alondra1 Dev` and the Keychain service. Both apps run as the unsandboxed debug binary with the existing UI-test hook
`HEYGENDA_PROFILE` (data in `$TMPDIR/heygenda-uitest-upgrade-check`, in-memory secrets) and `HEYGENDA_SCREENSHOT` (the
app captures its window and quits). Nothing touches the user's data or Keychain. The dumps and the two window captures
stay in the printed evidence folder.

What it proves: the current code opens a database, its files and settings written by the pre-rename build, and keeps
them, including the schema migrations on the way. An installed app finds them in the same place because the bundle id,
container, folder and Keychain service are unchanged. What it does not prove: a real sandboxed `.app` replaced in
`/Applications` (local checks never run the sandboxed app on the user's container), Keychain items of a signed-in
account (secrets are in memory here), and sync state against a server.

Last run 2026-12-14 (macOS 15.6, Swift 6.1.2), old `c77e93b` to new `cc53c52`: **PASS**. 14 tasks, 5 lists, 1 group,
4 notes, 5 tags, 8 tag links and 6 events, plus settings Light, Monday, 24-hour clock, no background, notes on and mail
off. All were identical after the update (records 45, completions 1, blobs 2). The old window shows "Hey Genda", the
new one "Todelora", with the same My Day.

## UI quality gate (AL1-SPEC-0014)

HeyGendaKit pins design system 1.0.0 in `design/` (tokens copied from heygenda-strategy `design-system/tokens`,
version in `design/DESIGN_SYSTEM_VERSION`). `design/token-map.json` says which token each `Palette` field is, in the
desktop and the phone palettes, or names an exception with its reason (calendar event, task and progress markers,
as on Windows and Android). The tag palette is the one Windows, Web and Android use.

```sh
python3 -I tools/design_lint.py                              # palettes, tags, contrast, no literals or gradients
python3 -m unittest discover -s tools -p "test_*.py"        # negative fixtures (needs Pillow for the visual test)
python3 tools/visual_compare.py BASELINE CANDIDATE DIFF      # screenshots against the reviewed baselines
```

CI runs the lint and its self-tests (`ui-gate`) and compares the screenshots generated on the runner with the
committed set in `docs/screenshots/macos` (`ui-visual`): a missing image, a size change or more than 0.002 % of
pixels changed by more than 8 in any channel fails (`--channel 8`, tightened from 24 on 2026-12-10), and the job
uploads the new set (`macos-screenshots-ci`) and the diffs (`macos-visual-diff`).

Visual baselines: the committed screenshots are the reviewed baselines. To change them, push the change to a
`candidates/<name>` branch: on those branches `ui-visual` does not compare but commits the screenshots it generated
back to the branch (`Visual candidates from CI run …`), so they can be fetched without an Actions token. Look at every
changed image at real size in both themes, then bring the change and the reviewed set to `main` together and say in
the commit message which images changed and why. (Downloading `macos-screenshots-ci` from a `main` run works too.)
Never commit a set that was not looked at.

Local gate (pre-commit and pre-push): `git config core.hooksPath .githooks` once; then stage the change and run
`python3 -I tools/quality_gate.py`. It runs the gate's tool tests, the design lint, the brand pins, the Mac build and the
HeyGendaKit tests on exactly the staged tree and writes `.ui-quality/report.*`; the hooks refuse a UI-affecting commit
or push without a passing report for that tree. The XCUITests and the visual comparison are CI-only (`ui-gate.json`). todelora/ios mirrors HeyGendaKit, `design/` and `tools/` and runs the same gate on its
iPhone set.

## CI

`.github/workflows/ci.yml` on `macos-15`: kit tests, release app build with environment check (artifact
`macos-dev-build`), UI gate (design lint and self-tests), screenshots on the runner compared with the baselines (artifacts), Markdown links, gitleaks. The iPhone repository
additionally runs the kit tests on the iOS Simulator, XCUITests and the iPhone screenshot set.

## Not covered yet

Cross-client sync with the Android and Windows apps and with the DEV deployment (DEV sign-in of disposable accounts,
BL-024; see DELIVERY-NOTES), Mac XCUITests and iPhone builds on a machine without Xcode (they run in CI), dragging in
the navigation driven by a UI test, ten mail accounts and mail rules (mail is not available on Apple yet).
