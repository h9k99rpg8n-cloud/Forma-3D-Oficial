#!/bin/bash
# Diagnóstico CI: corre chequeos y empuja el resultado a la rama ci-diag
# (el log de Actions no es legible sin auth; la rama sí).
set +e
OUT="$SRCROOT/diag-output.txt"
{
echo "SRCROOT=$SRCROOT PLATFORM=$PLATFORM_NAME FORMA_PYTHON_IOS_LIB=${FORMA_PYTHON_IOS_LIB:-<vacia>}"
echo "Vendor: $(ls "$SRCROOT/Vendor" 2>&1 | tr '\n' ' ')"
echo "xcframework: $(ls "$SRCROOT/Vendor/Python.xcframework" 2>&1 | tr '\n' ' ')"
echo "bpy: $(ls -d "$FORMA_PYTHON_IOS_LIB/app_packages/site-packages/bpy" 2>&1)"
echo "ffmpeg: $(ls "$FORMA_PYTHON_IOS_LIB/Frameworks/ffmpeg" 2>&1 | tr '\n' ' ')"
echo "scripts perms: $(ls -l "$SRCROOT/scripts" | awk '{print $1, $9}' | tr '\n' ';')"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
echo "--- clang FormaPython.c ---"
xcrun clang -fsyntax-only -target arm64-apple-ios17.0 -isysroot "$SDK" \
  -F "$SRCROOT/Vendor" \
  "$SRCROOT/Sources/Forma3DOficial/Bridge/FormaPython.c" 2>&1 | head -20
echo "clang rc=$?"
echo "--- swiftc typecheck ---"
xcrun swiftc -typecheck -sdk "$SDK" -target arm64-apple-ios17.0 \
  -F "$SRCROOT/Vendor" \
  -import-objc-header "$SRCROOT/Sources/Forma3DOficial/Bridge/Forma-Bridging-Header.h" \
  "$SRCROOT"/Sources/Forma3DOficial/*.swift 2>&1 | head -30
echo "swiftc rc=$?"
echo "--- fin diagnostico ---"
} > "$OUT" 2>&1
cd "$SRCROOT" || exit 0
git config user.email "ci@forma.local"
git config user.name "CI Diag"
git add diag-output.txt
git commit -q -m "ci-diag run $GITHUB_RUN_NUMBER" && git push -q -f origin HEAD:ci-diag
exit 0
