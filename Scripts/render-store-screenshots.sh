#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
# Build a separate, unsigned render harness with production localizations and symbols.
preview_root=$(mktemp -d /private/tmp/FuseBarStorePreview.XXXXXX)
trap 'rm -rf "$preview_root"' EXIT
preview_app="$preview_root/FuseBarStorePreview.app"
mkdir -p "$preview_app/Contents/MacOS" "$preview_app/Contents/Resources"
cp -R Sources/FuseBar/Resources/*.lproj "$preview_app/Contents/Resources/"
xcrun actool Sources/FuseBar/Assets.xcassets --compile "$preview_app/Contents/Resources" --platform macosx \
  --minimum-deployment-target 14.0 --output-partial-info-plist "$preview_root/assets.plist" > /dev/null
version=$(sed -nE "s/^ *MARKETING_VERSION: '(.*)'/\\1/p" project.yml)
# Deliberately no LSUIElement in Info.plist: LaunchServices would pre-mark the process
# and AppKit would draw sliders/switches/buttons gray. .accessory is set in code after launch.
cat > "$preview_app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>FuseBarStorePreview</string>
<key>CFBundleIdentifier</key><string>com.fusebar.store-preview</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleShortVersionString</key><string>$version</string>
</dict></plist>
PLIST
sources=(Sources/FuseBar/*.swift)
sources=(${sources:#Sources/FuseBar/FuseBarApp.swift})
xcrun swiftc -module-cache-path "$preview_root/modules" -o "$preview_app/Contents/MacOS/FuseBarStorePreview" "${sources[@]}" Scripts/render-store-screenshots.swift
output="${1:-$PWD/docs/store-screenshots}"
mkdir -p "$output"
output=$(cd "$output" && pwd -P)
if ! open -n -W --stdout "$preview_root/run.log" --stderr "$preview_root/run.err" \
  "$preview_app" --args "$output" -AppleLanguages "(en)"; then
  cat "$preview_root/run.err" >&2
  exit 1
fi
cat "$preview_root/run.log"
