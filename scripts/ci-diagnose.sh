#!/bin/bash
# Diagnóstico CI v2: chequeos + anotaciones ::error file= y empuje a ci-diag.
set +e
OUT="$SRCROOT/diag-output.txt"
{
echo "SRCROOT=$SRCROOT PLATFORM=$PLATFORM_NAME FORMA_PYTHON_IOS_LIB=${FORMA_PYTHON_IOS_LIB:-<vacia>}"
echo "Vendor: $(ls "$SRCROOT/Vendor" 2>&1 | tr '\n' ' ')"
echo "xcframework: $(ls "$SRCROOT/Vendor/Python.xcframework" 2>&1 | tr '\n' ' ')"
echo "bpy: $(ls -d "$FORMA_PYTHON_IOS_LIB/app_packages/site-packages/bpy" 2>&1)"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
echo "SDK=$SDK"
echo "--- clang FormaPython.c ---"
xcrun clang -fsyntax-only -target arm64-apple-ios17.0 -isysroot "$SDK" \
  -F "$SRCROOT/Vendor/Python.xcframework/ios-arm64" \
  "$SRCROOT/Sources/Forma3DOficial/Bridge/FormaPython.c" 2>&1 | head -20
echo "--- swiftc typecheck ---"
xcrun swiftc -typecheck -sdk "$SDK" -target arm64-apple-ios17.0 \
  -F "$SRCROOT/Vendor/Python.xcframework/ios-arm64" \
  -import-objc-header "$SRCROOT/Sources/Forma3DOficial/Bridge/Forma-Bridging-Header.h" \
  "$SRCROOT"/Sources/Forma3DOficial/*.swift 2>&1 | head -30
echo "--- fin diagnostico ---"
} > "$OUT" 2>&1
# Anotaciones visibles vía API de check-runs
while IFS= read -r line; do
  esc=$(printf '%s' "$line" | sed 's/%/%25/g')
  echo "::error file=scripts/ci-diagnose.sh::DIAG $esc"
done < "$OUT"
cd "$SRCROOT" || exit 0
git config user.email "ci@forma.local"
git config user.name "CI Diag"
# El checkout es shallow (depth 1): GitHub rechaza empujar ese historial.
# Rama huerfana con un solo archivo: siempre se puede empujar.
cp "$OUT" /tmp/diag-build.txt
git symbolic-ref HEAD refs/heads/ci-diag
git rm -rf --cached . >/dev/null 2>&1
cp /tmp/diag-build.txt diag-build.txt
git add -f diag-build.txt
git commit -q -m "ci-diag run $GITHUB_RUN_NUMBER"
PUSHOUT=$(git push -f origin ci-diag 2>&1)
echo "::error file=scripts/ci-diagnose.sh::PUSH $(printf '%s' "$PUSHOUT" | tr '\n' ' ' | sed 's/%/%25/g')"
exit 0
