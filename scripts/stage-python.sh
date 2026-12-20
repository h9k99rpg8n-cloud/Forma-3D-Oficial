#!/bin/bash
# Stagea CPython embebido en el bundle con el instalador del xcframework
# (envuelve cada .so como .framework; Apple rechaza .so sueltos).
# Adaptado de blender-local (MIT, yu314-coder), sin Monaco ni templates.
set +e
XCF_REL="Vendor/Python.xcframework"
XCF="$SRCROOT/$XCF_REL"
[ -d "$XCF" ] || { echo "error: falta $XCF_REL (vendor-python.sh primero)" >&2; exit 1; }
export PROJECT_DIR="${PROJECT_DIR:-$SRCROOT}"
export CODESIGNING_FOLDER_PATH="${CODESIGNING_FOLDER_PATH:-$TARGET_BUILD_DIR/$WRAPPER_NAME}"
source "$SRCROOT/scripts/python-utils.sh"
install_python "$XCF_REL"
PYVER=$(ls -1 "$CODESIGNING_FOLDER_PATH/python/lib" | head -1)
STDLIB="$CODESIGNING_FOLDER_PATH/python/lib/$PYVER"
for junk in ensurepip test; do rm -rf "$STDLIB/$junk"; done
echo "  Python $PYVER stageado"
