#!/usr/bin/env zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

VERSION="${VERSION:-1.7.4}"
BUILD_NUMBER="${BUILD_NUMBER:-79}"
TEMPLATE_APP="${TEMPLATE_APP:-/Applications/Compositor.app}"
SDK="${SDK:-/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk}"
BUILD_DIR="${BUILD_DIR:-/tmp/compositor_zh_build}"
DIST_DIR="$ROOT_DIR/dist"
DMG_NAME="Compositor-${VERSION}-zh-Hans-arm64.dmg"

if [[ ! -d "$SDK" ]]; then
  echo "ERROR: macOS 26.5 SDK not found at $SDK" >&2
  exit 1
fi
if [[ ! -d "$TEMPLATE_APP" ]]; then
  echo "ERROR: Template app not found at $TEMPLATE_APP (install official Compositor.app first or set TEMPLATE_APP)" >&2
  exit 1
fi

rm -rf "$BUILD_DIR" && mkdir -p "$BUILD_DIR/obj" "$DIST_DIR"

echo "==> 1. Compiling C pixel kernels..."
C_OBJS=()
for cfile in Compositor/Rendering/*.c; do
  base="$(basename "$cfile" .c)"
  obj="$BUILD_DIR/obj/${base}.o"
  clang -c -O2 -arch arm64 -mmacosx-version-min=26.0 -isysroot "$SDK" -ICompositor/Rendering "$cfile" -o "$obj"
  C_OBJS+=("$obj")
done

echo "==> 2. Compiling Swift sources..."
SWIFT_FILES=($(find Compositor -name "*.swift" | sort))
swiftc -O -num-threads 8 -parse-as-library \
  -module-name Compositor \
  -target arm64-apple-macosx26.0 \
  -sdk "$SDK" \
  -swift-version 5 \
  -default-isolation MainActor \
  -import-objc-header Compositor/Compositor-Bridging-Header.h \
  -ICompositor/Rendering \
  "${SWIFT_FILES[@]}" \
  "${C_OBJS[@]}" \
  -o "$BUILD_DIR/Compositor"

echo "==> 3. Assembling Compositor.app..."
APP_STAGE="$BUILD_DIR/Compositor.app"
cp -R "$TEMPLATE_APP" "$APP_STAGE"
rm -rf "$APP_STAGE/Contents/_CodeSignature" "$APP_STAGE/Contents/CodeResources" "$APP_STAGE/Contents/Frameworks/Sparkle.framework"
cp "$BUILD_DIR/Compositor" "$APP_STAGE/Contents/MacOS/Compositor"
chmod +x "$APP_STAGE/Contents/MacOS/Compositor"
cp -R zh-Hans.lproj "$APP_STAGE/Contents/Resources/"
cp -R en.lproj "$APP_STAGE/Contents/Resources/"

python3 - "$APP_STAGE/Contents/Info.plist" "$VERSION" "$BUILD_NUMBER" << 'PY'
import sys, plistlib
p, version, build_number = sys.argv[1], sys.argv[2], sys.argv[3]
with open(p, "rb") as f:
    info = plistlib.load(f)
info["CFBundleShortVersionString"] = version
info["CFBundleVersion"] = build_number
info["CFBundleLocalizations"] = ["zh-Hans", "en"]
info["CFBundleDevelopmentRegion"] = "zh-Hans"
for k in ["SUFeedURL", "SUPublicEDKey", "SUEnableAutomaticChecks"]:
    info.pop(k, None)
with open(p, "wb") as f:
    plistlib.dump(info, f)
PY

codesign --force --deep --sign - "$APP_STAGE"
codesign --verify --deep --strict "$APP_STAGE"

echo "==> 4. Creating DMG..."
DMG_STAGE="$BUILD_DIR/dmg_stage"
mkdir -p "$DMG_STAGE"
cp -R "$APP_STAGE" "$DMG_STAGE/Compositor.app"
ln -s /Applications "$DMG_STAGE/Applications"
rm -f "$DIST_DIR/$DMG_NAME"
hdiutil create -volname "Compositor 中文版 $VERSION" -srcfolder "$DMG_STAGE" -ov -format UDZO "$DIST_DIR/$DMG_NAME"
(cd "$DIST_DIR" && shasum -a 256 "$DMG_NAME" > SHA256SUMS.txt)
echo "==> Done: $DIST_DIR/$DMG_NAME"
cat "$DIST_DIR/SHA256SUMS.txt"
