#!/bin/bash
# Utilería propia tipo BeeWare: el xcframework de python-ios-lib no trae
# build/utils.sh (run #20 falló al sourcearlo). Envuelve cada .so como
# Frameworks/<nombre.con.puntos>.framework y deja .fwork en su lugar,
# con .origin de regreso, como pide AppleFrameworkLoader de CPython.

# process_dylibs <xcframework-rel> <ruta-relativa-en-app>
process_dylibs() {
    local rel_root="$2"
    local app="${CODESIGNING_FOLDER_PATH:-$TARGET_BUILD_DIR/$WRAPPER_NAME}"
    local root="$app/$rel_root"
    [ -d "$root" ] || return 0
    find "$root" -name '*.so' -print0 | while IFS= read -r -d '' so; do
        local rel="${so#$app/}"                      # python/lib/.../x.so
        local dotted="${rel%.so}"; dotted="${dotted//\//.}"
        local fw="$app/Frameworks/$dotted.framework"
        local bundle_id="org.python.${dotted//_/-}"
        mkdir -p "$fw"
        cp -f "$so" "$fw/$dotted"
        cat > "$fw/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>$dotted</string>
    <key>CFBundleIdentifier</key><string>$bundle_id</string>
    <key>CFBundleName</key><string>$dotted</string>
    <key>CFBundlePackageType</key><string>FMWK</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>MinimumOSVersion</key><string>${IPHONEOS_DEPLOYMENT_TARGET:-17.0}</string>
    <key>CFBundleSupportedPlatforms</key><array><string>iPhoneOS</string></array>
</dict>
</plist>
PLIST
        local fwork="${so%.so}.fwork"
        printf 'Frameworks/%s.framework/%s' "$dotted" "$dotted" > "$fwork"
        printf '%s' "${fwork#$app/}" > "$fw/$dotted.origin"
        rm -f "$so"
    done
}

# install_python <xcframework-rel>
install_python() {
    local xcf="${PROJECT_DIR:-$SRCROOT}/$1"
    local app="${CODESIGNING_FOLDER_PATH:-$TARGET_BUILD_DIR/$WRAPPER_NAME}"
    local pyver
    pyver=$(ls "$xcf/lib" | grep -E '^python3\.[0-9]+$' | head -1)
    mkdir -p "$app/python/lib"
    rsync -a --delete --exclude '__pycache__' \
        "$xcf/lib/$pyver/" "$app/python/lib/$pyver/"
    # Extension modules del slice device.
    local dyn="$xcf/ios-arm64/lib-arm64/$pyver/lib-dynload"
    if [ -d "$dyn" ]; then
        mkdir -p "$app/python/lib/$pyver/lib-dynload"
        rsync -a "$dyn/" "$app/python/lib/$pyver/lib-dynload/"
    fi
    process_dylibs "$1" "python/lib/$pyver/lib-dynload"
    echo "  install_python: $pyver + lib-dynload envuelto"
}
