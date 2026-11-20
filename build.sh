#!/bin/zsh
# Builds MicSwitcher.app, installs it to ~/Applications, and launches it.
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP=build/MicSwitcher.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/MicSwitcher "$APP/Contents/MacOS/MicSwitcher"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>local.micswitcher</string>
    <key>CFBundleName</key><string>MicSwitcher</string>
    <key>CFBundleDisplayName</key><string>Mic Switcher</string>
    <key>CFBundleExecutable</key><string>MicSwitcher</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST

codesign --force --sign - "$APP"

pkill -x MicSwitcher || true
mkdir -p ~/Applications
rm -rf ~/Applications/MicSwitcher.app
cp -R "$APP" ~/Applications/
open ~/Applications/MicSwitcher.app
echo "Installed ~/Applications/MicSwitcher.app"
