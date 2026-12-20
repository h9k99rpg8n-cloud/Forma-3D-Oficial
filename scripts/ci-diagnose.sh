#!/bin/bash
# Diagnóstico CI: emite hallazgos como anotaciones (::warning::/::error::)
# visibles en la API de check-runs sin descargar el log completo.
set +e
emit() { echo "::warning::DIAG $1"; }
emit "SRCROOT=$SRCROOT PLATFORM=$PLATFORM_NAME FORMA_PYTHON_IOS_LIB=${FORMA_PYTHON_IOS_LIB:-<vacia>}"
emit "Vendor: $(ls "$SRCROOT/Vendor" 2>&1 | tr '\n' ' ')"
emit "xcframework slices: $(ls "$SRCROOT/Vendor/Python.xcframework" 2>&1 | tr '\n' ' ')"
emit "bpy src: $(ls -d "$FORMA_PYTHON_IOS_LIB/app_packages/site-packages/bpy" 2>&1) ffmpeg: $(ls "$FORMA_PYTHON_IOS_LIB/Frameworks/ffmpeg" 2>&1 | head -3 | tr '\n' ' ')"
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
# ¿Compila el puente C contra el framework Python?
ERR=$(xcrun clang -fsyntax-only -target arm64-apple-ios17.0 -isysroot "$SDK" \
  -F "$SRCROOT/Vendor" \
  "$SRCROOT/Sources/Forma3DOficial/Bridge/FormaPython.c" 2>&1 | head -5)
[ -n "$ERR" ] && echo "::error::DIAG clang FormaPython.c: $(echo "$ERR" | tr '\n' ' ' | cut -c1-400)"
# ¿Typecheck Swift completo?
ERR=$(xcrun swiftc -typecheck -sdk "$SDK" -target arm64-apple-ios17.0 \
  -F "$SRCROOT/Vendor" \
  -import-objc-header "$SRCROOT/Sources/Forma3DOficial/Bridge/Forma-Bridging-Header.h" \
  "$SRCROOT"/Sources/Forma3DOficial/*.swift 2>&1 | head -8)
[ -n "$ERR" ] && echo "::error::DIAG swiftc: $(echo "$ERR" | tr '\n' ' ' | cut -c1-600)"
emit "diagnostico terminado"
exit 0
