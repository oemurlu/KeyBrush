#!/bin/bash
# Builds a Developer ID signed, notarized and stapled KeyBrush DMG.
#
# Needs, once per Mac:
#   - a "Developer ID Application" certificate in the login keychain
#     (Xcode › Settings › Accounts › Manage Certificates › + Developer ID Application)
#   - notarization credentials stored in the keychain under the profile name below:
#       xcrun notarytool store-credentials KeyBrush-notary --apple-id <Apple ID> --team-id <Team ID>
#   - create-dmg (brew install create-dmg)
#   - the Sparkle EdDSA private key in the login keychain, made once with Sparkle's generate_keys.
#     Its public key goes into SPARKLE_PUBLIC_ED_KEY in the project's build settings.
#
# Usage: scripts/release.sh            → build/KeyBrush-<version>.dmg
#                                        updates/appcast.xml + updates/KeyBrush-<version>.dmg
#        NOTARY_PROFILE=other scripts/release.sh
#
# updates/ keeps every released DMG (git ignores it), so the appcast lists all versions and
# Sparkle can make small delta updates from the old ones. Release notes for a version go in
# updates/KeyBrush-<version>.html (or .md) before running this script.
# After a run, upload the new DMG, any new .delta files and appcast.xml to UPDATES_URL.
set -euo pipefail

cd "$(dirname "$0")/.."
NOTARY_PROFILE="${NOTARY_PROFILE:-KeyBrush-notary}"
UPDATES_URL="https://oemurlu.dev/keybrush/"
UPDATES_DIR="updates"
BUILD_DIR="build"
ARCHIVE="$BUILD_DIR/KeyBrush.xcarchive"
EXPORT_DIR="$BUILD_DIR/export"
APP="$EXPORT_DIR/KeyBrush.app"
STAGE="$BUILD_DIR/dmg"

step() { printf '\n==> %s\n' "$1"; }

command -v create-dmg >/dev/null || { echo "create-dmg is missing: brew install create-dmg"; exit 1; }
xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1 \
    || { echo "No notarization profile \"$NOTARY_PROFILE\" in the keychain (see the top of this script)."; exit 1; }

# Sparkle's tools come with the Swift package, in the project's DerivedData.
xcodebuild -resolvePackageDependencies -project KeyBrush.xcodeproj -quiet
PRODUCTS_DIR=$(xcodebuild -project KeyBrush.xcodeproj -scheme KeyBrush -showBuildSettings 2>/dev/null \
    | awk -F' = ' '/^ *BUILD_DIR = /{print $2; exit}')
SPARKLE_BIN="$PRODUCTS_DIR/../../SourcePackages/artifacts/sparkle/Sparkle/bin"
[ -x "$SPARKLE_BIN/generate_appcast" ] || { echo "Sparkle's tools were not found in $SPARKLE_BIN"; exit 1; }
KEYCHAIN_KEY=$("$SPARKLE_BIN/generate_keys" -p 2>/dev/null) \
    || { echo "No Sparkle EdDSA key in the keychain (see the top of this script)."; exit 1; }

rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

step "Archive"
xcodebuild archive -project KeyBrush.xcodeproj -scheme KeyBrush -configuration Release \
    -destination 'generic/platform=macOS' -archivePath "$ARCHIVE" -quiet

step "Export with Developer ID"
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportPath "$EXPORT_DIR" \
    -exportOptionsPlist scripts/ExportOptions.plist -quiet

VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP/Contents/Info.plist")
BUILD=$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$APP/Contents/Info.plist")
DMG="$BUILD_DIR/KeyBrush-$VERSION.dmg"
echo "KeyBrush $VERSION ($BUILD)"

APP_KEY=$(/usr/libexec/PlistBuddy -c "Print :SUPublicEDKey" "$APP/Contents/Info.plist")
[ "$APP_KEY" = "$KEYCHAIN_KEY" ] \
    || { echo "SUPublicEDKey in the app does not match the keychain key: updates would be rejected."; exit 1; }

step "Check the app signature"
codesign --verify --deep --strict "$APP"
codesign --display --verbose=2 "$APP" 2>&1 | grep -E "^Authority=Developer ID Application|^Runtime Version" \
    || { echo "The app is not signed with Developer ID and the hardened runtime."; exit 1; }

step "Notarize the app"
ditto -c -k --keepParent "$APP" "$BUILD_DIR/KeyBrush.zip"
xcrun notarytool submit "$BUILD_DIR/KeyBrush.zip" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$APP"

step "Make the DMG"
mkdir -p "$STAGE"
ditto "$APP" "$STAGE/KeyBrush.app"
create-dmg \
    --volname "KeyBrush" \
    --background "scripts/dmg/background.tiff" \
    --window-pos 200 120 \
    --window-size 660 400 \
    --icon-size 128 \
    --icon "KeyBrush.app" 180 190 \
    --app-drop-link 480 190 \
    --hide-extension "KeyBrush.app" \
    --no-internet-enable \
    "$DMG" "$STAGE/"

step "Sign, notarize and staple the DMG"
IDENTITY=$(codesign --display --verbose=2 "$APP" 2>&1 | sed -n 's/^Authority=\(Developer ID Application:.*\)$/\1/p' | head -n 1)
codesign --sign "$IDENTITY" --timestamp "$DMG"
xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$DMG"

step "Gatekeeper check"
spctl --assess --type open --context context:primary-signature --verbose "$DMG"
spctl --assess --type execute --verbose "$APP"

step "Sign the update and write the appcast"
mkdir -p "$UPDATES_DIR"
cp "$DMG" "$UPDATES_DIR/"
"$SPARKLE_BIN/generate_appcast" --download-url-prefix "$UPDATES_URL" --embed-release-notes "$UPDATES_DIR"

echo
echo "Done: $DMG"
echo "Upload to $UPDATES_URL: $UPDATES_DIR/appcast.xml, $UPDATES_DIR/$(basename "$DMG") and any new .delta files"
