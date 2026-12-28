#!/bin/zsh
# Builds dist/Partly.dmg (Partly.app + an Applications link, drag to install). Never installs into /Applications.
set -euo pipefail
cd "${0:A:h}/.."

VERSION="${VERSION:-$(cat VERSION)}"
APP="dist/Partly.app"
rm -rf dist
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

# -Onone: whole-module -O has dropped SwiftUI controls from the binary.
swift build -c release -Xswiftc -Onone --product Partly
BIN="$(swift build -c release -Xswiftc -Onone --show-bin-path)"
cp "$BIN/Partly" "$APP/Contents/MacOS/Partly"
# Bundle.module finds PartlyCore's resources (the app icon) in Contents/Resources.
cp -R "$BIN/Partly_PartlyCore.bundle" "$APP/Contents/Resources/"

ICONSET=dist/AppIcon.iconset
mkdir -p "$ICONSET"
for size in 16 32 128 256 512; do
  sips -z $size $size Sources/PartlyCore/AppIcon.png --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) Sources/PartlyCore/AppIcon.png --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Partly</string>
  <key>CFBundleDisplayName</key><string>Partly</string>
  <key>CFBundleIdentifier</key><string>local.partly.seeker</string>
  <key>CFBundleExecutable</key><string>Partly</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST

# Ad-hoc signature so Apple Silicon will launch the bundle; not notarized.
codesign --force --deep --sign - "$APP"

STAGE=dist/stage
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
# shortcut: installs up to 1.1.17 update only from a .pkg inside the DMG; this hidden one keeps them updating.
# Remove once nobody runs 1.1.17 or older.
pkgbuild --quiet --component "$APP" --install-location /Applications "$STAGE/.update.pkg"
hdiutil create -volname "Partly" -srcfolder "$STAGE" -ov -format UDZO dist/Partly.dmg >/dev/null
rm -rf "$STAGE" "$ICONSET"
echo "dist/Partly.dmg"
