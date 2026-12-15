#!/bin/sh
# Builds the Mac app from the SwiftPM executable: Info.plist, icon, resources, sandbox entitlements and an ad-hoc
# signature (no Developer ID is used or needed for local and CI builds; nothing is notarised or uploaded).
#
# DEV (default):  scripts/build-app.sh [debug|release]
#                 Output: build/Todelora Dev.app and build/Todelora-Dev-macOS.zip (com.alondra1.mac.dev, Dev cloud).
# PROD (D-041):   TODELORA_ENVIRONMENT=prod PROD_BUNDLE_ID=<the owner's bundle identifier> scripts/build-app.sh [release]
#                 Output: build/Todelora.app and build/Todelora-macOS.zip: HeyGendaEnvironment=prod, compiled with
#                 -DTODELORA_PROD (only the prod discovery signer prod-2026-1 and config/config2.todelora.com).
#                 The production bundle identifier is the owner's decision (AL1-SPEC-0028 R06): there is no default
#                 and the build refuses to run without it. Publishing, Developer ID signing and notarisation are the
#                 owner's (D-024) and are not done here.
# Then: scripts/check-environment.sh "<app>" [dev|prod]
set -eu
cd "$(dirname "$0")/.."
CONFIG="${1:-release}"
ENVIRONMENT="${TODELORA_ENVIRONMENT:-dev}"
case "$ENVIRONMENT" in
  dev)
    SWIFT_ARGS=""
    APP="build/Todelora Dev.app"; ZIP="Todelora-Dev-macOS.zip" ;;
  prod)
    if [ -z "${PROD_BUNDLE_ID:-}" ]; then
      echo "PROD_BUNDLE_ID is required for a prod build: the owner chooses the production bundle identifier" >&2
      echo "(AL1-SPEC-0028 R06; docs/DEV-SETUP.md 'Production build (D-041)'). There is no default." >&2
      exit 2
    fi
    if ! printf '%s' "$PROD_BUNDLE_ID" | grep -Eq '^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$' || [ "$PROD_BUNDLE_ID" = com.alondra1.mac.dev ]; then
      echo "PROD_BUNDLE_ID '$PROD_BUNDLE_ID' is not a reverse-DNS identifier distinct from the DEV app's" >&2; exit 2
    fi
    if [ "${SCREENSHOTS:-0}" = 1 ]; then echo "SCREENSHOTS=1 is a DEV-only build" >&2; exit 2; fi
    # A separate build directory: the DEV build's products are never mixed with the prod-compiled ones.
    SWIFT_ARGS="--scratch-path .build-prod -Xswiftc -DTODELORA_PROD"
    APP="build/Todelora.app"; ZIP="Todelora-macOS.zip" ;;
  *) echo "TODELORA_ENVIRONMENT must be dev or prod, not '$ENVIRONMENT'" >&2; exit 2 ;;
esac
# shellcheck disable=SC2086 # SWIFT_ARGS holds separate arguments without spaces
swift build -c "$CONFIG" $SWIFT_ARGS --product HeyGendaMac
# shellcheck disable=SC2086
BIN="$(swift build -c "$CONFIG" $SWIFT_ARGS --show-bin-path)"
# SCREENSHOTS=1: an unsandboxed copy used only by scripts/screenshots.sh to write PNGs into the repository.
ENTITLEMENTS="App/HeyGenda.entitlements"
if [ "${SCREENSHOTS:-0}" = 1 ]; then APP="build/Todelora Dev Screenshots.app"; ENTITLEMENTS=""; fi
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN/HeyGendaMac" "$APP/Contents/MacOS/"
# SwiftPM resource bundles (notes editor, brand images, GRDB privacy manifest)
for b in "$BIN"/*.bundle; do [ -e "$b" ] && cp -R "$b" "$APP/Contents/Resources/"; done
COMMIT="$(git rev-parse --short HEAD 2>/dev/null || echo unknown)"
BUILD="$(git rev-list --count HEAD 2>/dev/null || echo 1)"
PLIST="$APP/Contents/Info.plist"
sed -e "s/BUILD_NUMBER/$BUILD/" -e "s/GIT_COMMIT/$COMMIT/" App/Info.plist > "$PLIST"
if [ "$ENVIRONMENT" = prod ]; then
  # Product name "Todelora" (no Dev badge: the app shows it only in the dev environment), the owner's identifier,
  # the prod environment, and the link schemes without the Dev web page's `alondra1-dev`.
  pb() { /usr/libexec/PlistBuddy -c "$1" "$PLIST"; }
  pb "Set :CFBundleName Todelora"
  pb "Set :CFBundleDisplayName Todelora"
  pb "Set :CFBundleIdentifier $PROD_BUNDLE_ID"
  pb "Set :HeyGendaEnvironment prod"
  pb "Delete :CFBundleURLTypes:0:CFBundleURLSchemes"
  pb "Add :CFBundleURLTypes:0:CFBundleURLSchemes array"
  for s in todelora "alondra1" heygenda; do pb "Add :CFBundleURLTypes:0:CFBundleURLSchemes: string $s"; done
fi
[ "$(/usr/libexec/PlistBuddy -c "Print :HeyGendaEnvironment" "$PLIST")" = "$ENVIRONMENT" ] || { echo "Info.plist environment mismatch" >&2; exit 1; }
if [ -f App/AppIcon.icns ]; then cp App/AppIcon.icns "$APP/Contents/Resources/"; fi
if [ -n "$ENTITLEMENTS" ]; then
  codesign --force --deep --sign - --entitlements "$ENTITLEMENTS" --options runtime "$APP"
else
  codesign --force --deep --sign - "$APP"
fi
codesign --verify --deep --strict "$APP"
if [ "${SCREENSHOTS:-0}" != 1 ]; then
  (cd build && rm -f "$ZIP" && ditto -c -k --keepParent "$(basename "$APP")" "$ZIP")
fi
echo "Built $APP ($ENVIRONMENT, $COMMIT)"
