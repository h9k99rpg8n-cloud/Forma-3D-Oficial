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
echo "Python vendorizado: $(du -sh "$DEST/Python.xcframework" | cut -f1)"
