#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="Caffeinate.app"
CONTENTS="${APP_NAME}/Contents"
BINARY_NAME="Caffeinate"

echo "→ Building..."
swift build -c release

echo "→ Packaging ${APP_NAME}..."
rm -rf "${APP_NAME}"
mkdir -p "${CONTENTS}/MacOS"
mkdir -p "${CONTENTS}/Resources"

cp ".build/release/${BINARY_NAME}" "${CONTENTS}/MacOS/${BINARY_NAME}"

cat > "${CONTENTS}/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>Caffeinate</string>
    <key>CFBundleIdentifier</key>
    <string>com.nachimoreno.caffeinate</string>
    <key>CFBundleName</key>
    <string>Caffeinate</string>
    <key>CFBundleDisplayName</key>
    <string>Caffeinate</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticTermination</key>
    <false/>
</dict>
</plist>
EOF

echo "→ Installing to Desktop..."
DESKTOP="${HOME}/Desktop/${APP_NAME}"
rm -rf "${DESKTOP}"
cp -R "${APP_NAME}" "${DESKTOP}"

echo ""
echo "✓ Done! Caffeinate.app is on your Desktop."
echo "  • Open it: open ~/Desktop/${APP_NAME}"
echo "  • It will appear as a ☕ icon in the menu bar."
echo "  • To install system-wide: sudo cp -R ${APP_NAME} /Applications/"
