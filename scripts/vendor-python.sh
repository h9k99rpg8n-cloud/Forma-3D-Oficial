#!/bin/bash
# Copia Python.xcframework de un checkout de python-ios-lib a Vendor/
# (gitignored, ~124 MB). Adaptado de blender-local (MIT, yu314-coder).
set -euo pipefail
# Sin argumento busca ./python-ios-lib junto al repo (layout del CI).
SRC_ROOT="${1:-$(cd "$(dirname "$0")/.." && pwd)/python-ios-lib}"
SRC="$SRC_ROOT/Frameworks/Python.xcframework"
DEST="$(cd "$(dirname "$0")/.." && pwd)/Vendor"
[ -d "$SRC" ] || { echo "error: no Python.xcframework en $SRC" >&2; exit 1; }
mkdir -p "$DEST"
rm -rf "$DEST/Python.xcframework"
cp -R "$SRC" "$DEST/Python.xcframework"
# El xcframework de python-ios-lib no trae Info.plist (ni el del xcframework
# ni el de cada Python.framework) y Xcode lo exige: run #18 falló con
# "There is no Info.plist found at .../Vendor/Python.xcframework/Info.plist".
# Se generan aquí, solo si faltan.
XC="$DEST/Python.xcframework"
if [ ! -f "$XC/Info.plist" ]; then
  cat > "$XC/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>AvailableLibraries</key>
	<array>
		<dict>
			<key>LibraryIdentifier</key>
			<string>ios-arm64</string>
			<key>LibraryPath</key>
			<string>Python.framework</string>
			<key>SupportedArchitectures</key>
			<array>
				<string>arm64</string>
			</array>
			<key>SupportedPlatform</key>
			<string>ios</string>
		</dict>
		<dict>
			<key>LibraryIdentifier</key>
			<string>ios-arm64_x86_64-simulator</string>
			<key>LibraryPath</key>
			<string>Python.framework</string>
			<key>SupportedArchitectures</key>
			<array>
				<string>arm64</string>
				<string>x86_64</string>
			</array>
			<key>SupportedPlatform</key>
			<string>ios</string>
			<key>SupportedPlatformVariant</key>
			<string>simulator</string>
		</dict>
	</array>
	<key>CFBundlePackageType</key>
	<string>XFWK</string>
	<key>XCFrameworkFormatVersion</key>
	<string>1.0</string>
</dict>
</plist>
PLIST
  echo "Info.plist del xcframework generado"
fi
for slice in ios-arm64 ios-arm64_x86_64-simulator; do
  FW="$XC/$slice/Python.framework"
  if [ -d "$FW" ] && [ ! -f "$FW/Info.plist" ]; then
    cat > "$FW/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>en</string>
	<key>CFBundleExecutable</key>
	<string>Python</string>
	<key>CFBundleIdentifier</key>
	<string>org.python.python</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>Python</string>
	<key>CFBundlePackageType</key>
	<string>FMWK</string>
	<key>CFBundleShortVersionString</key>
	<string>3.14</string>
	<key>CFBundleVersion</key>
	<string>3.14</string>
	<key>MinimumOSVersion</key>
	<string>17.0</string>
</dict>
</plist>
PLIST
    echo "Info.plist generado en $slice/Python.framework"
  fi
done
echo "Python vendorizado: $(du -sh "$DEST/Python.xcframework" | cut -f1)"
