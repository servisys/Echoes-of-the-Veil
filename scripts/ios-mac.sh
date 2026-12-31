#!/usr/bin/env bash
# On the Mac, inside the folder made by ios.sh: compiles, signs and sends.
# usage: ios-mac.sh simulator          no account needed: the app for the simulator
#          (with the templates of Godot 4.7.2 it does not link for the simulators
#          of iOS 27, which want arm64: try on a device)
#        ios-mac.sh archive            compiles and signs, sends nothing
#        ios-mac.sh upload             sends the archive to App Store Connect
# VEIL_TEAM is the Team ID, ten characters. The account is the one Xcode is
# signed in with or, better, a key of App Store Connect: VEIL_ASC_KEY (its .p8
# file), VEIL_ASC_KEY_ID and VEIL_ASC_ISSUER. The file never leaves the Mac.
# VEIL_INTERNAL=1 marks the build for the testers of the team only.
set -euo pipefail
cd "$(dirname "$0")"
project=(-project Echoes.xcodeproj -scheme Echoes)
if [[ "${1:-}" == simulator ]]; then
    xcodebuild "${project[@]}" -configuration Release -destination 'generic/platform=iOS Simulator' -derivedDataPath out/simulator CODE_SIGNING_ALLOWED=NO build
    find "$PWD/out/simulator/Build/Products" -maxdepth 2 -name '*.app'
    exit
fi
[[ "${VEIL_TEAM:-}" =~ ^[A-Z0-9]{10}$ ]] || { echo 'VEIL_TEAM: the Team ID of the Apple account' >&2; exit 2; }
key=(-allowProvisioningUpdates)
if [[ -n "${VEIL_ASC_KEY:-}" ]]; then
    key+=(-authenticationKeyPath "$VEIL_ASC_KEY" -authenticationKeyID "${VEIL_ASC_KEY_ID:?}" -authenticationKeyIssuerID "${VEIL_ASC_ISSUER:?}")
fi
case "${1:-}" in
    archive)
        xcodebuild "${project[@]}" -configuration Release -destination 'generic/platform=iOS' -archivePath out/Echoes.xcarchive "${key[@]}" DEVELOPMENT_TEAM="$VEIL_TEAM" archive ;;
    upload)
        internal=false; [[ "${VEIL_INTERNAL:-}" != 1 ]] || internal=true
        cat > out/options.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>upload</string>
<key>teamID</key><string>$VEIL_TEAM</string>
<key>signingStyle</key><string>automatic</string>
<key>testFlightInternalTestingOnly</key><$internal/>
</dict></plist>
PLIST
        xcodebuild -exportArchive -archivePath out/Echoes.xcarchive -exportOptionsPlist out/options.plist -exportPath out/sent "${key[@]}" ;;
    *) echo 'simulator, archive or upload' >&2; exit 2 ;;
esac
