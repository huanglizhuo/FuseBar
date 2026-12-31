#!/bin/zsh
set -euo pipefail
cd "${0:A:h:h}"
# The app has no sandbox, so test settings land in the real preferences folder. macOS may write
# some of them after the run ends; the next run removes those.
trap 'find ~/Library/Preferences -maxdepth 1 -name "FuseBarTests.*.plist" -delete' EXIT
xcodebuild -project FuseBar.xcodeproj -scheme FuseBar -configuration Debug -derivedDataPath build -destination 'platform=macOS' test
