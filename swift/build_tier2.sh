#!/usr/bin/env bash
# P28.2: build the Tier-2 framework dylibs (C + Swift shims + .tbd-derived stubs).
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
CLANG="${CLANG:-/usr/bin/clang}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
OUT="$ROOT/swift/build_ui"
mkdir -p "$OUT"

install_name_for() {
  case "$1" in
    Security) echo "/System/Library/Frameworks/Security.framework/Versions/A/Security" ;;
    CFNetwork) echo "/System/Library/Frameworks/CFNetwork.framework/Versions/A/CFNetwork" ;;
    ImageIO) echo "/System/Library/Frameworks/ImageIO.framework/Versions/A/ImageIO" ;;
    CoreVideo) echo "/System/Library/Frameworks/CoreVideo.framework/Versions/A/CoreVideo" ;;
    IOSurface) echo "/System/Library/Frameworks/IOSurface.framework/Versions/A/IOSurface" ;;
    SystemConfiguration) echo "/System/Library/Frameworks/SystemConfiguration.framework/Versions/A/SystemConfiguration" ;;
    IOKit) echo "/System/Library/Frameworks/IOKit.framework/Versions/A/IOKit" ;;
    CoreServices) echo "/System/Library/Frameworks/CoreServices.framework/Versions/A/CoreServices" ;;
    Network) echo "/System/Library/Frameworks/Network.framework/Versions/A/Network" ;;
    *) echo "/System/Library/Frameworks/$1.framework/Versions/A/$1" ;;
  esac
}

FW_MODULES="Security CFNetwork ImageIO CoreVideo IOSurface SystemConfiguration IOKit CoreServices Network AVFoundation AVFAudio CoreImage CoreData WebKit PDFKit Charts MapKit CoreLocation CoreAudio AudioToolbox MediaPlayer SpriteKit SceneKit MetalKit GameKit StoreKit HealthKit MusicKit Contacts EventKit PassKit CoreBluetooth CoreML Vision CoreMotion AuthenticationServices"

INC="-I $ROOT/third_party/duktape -I $ROOT/swift/Foundation -I $ROOT/swift/Foundation/include -I $ROOT/swift/ObjectiveC -I $ROOT/swift/CoreGraphics -I $ROOT/swift/QuartzCore -I $ROOT/swift/AppKit -I $ROOT/swift/SwiftUI -I $ROOT/swift/Metal -I $ROOT/swift/CoreText -I $ROOT/swift/Observation -I $ROOT/swift/Combine -I $ROOT/swift/OSLog -I $ROOT/swift/UniformTypeIdentifiers -I $ROOT/swift/UserNotifications -I $ROOT/swift/Dispatch -I $ROOT/swift/CoreTransferable -I $ROOT/swift/DeveloperToolsSupport"
LIBS="-L $SDK/usr/lib -L $RES/macosx -L $ROOT/swift/Foundation -L $ROOT/swift/ObjectiveC -L $ROOT/swift/CoreGraphics -L $ROOT/swift/QuartzCore -L $ROOT/swift/AppKit -L $ROOT/swift/SwiftUI -L $ROOT/swift/CoreText -L $ROOT/swift/UniformTypeIdentifiers -L $ROOT/swift/Combine -L $ROOT/swift/Observation -L $ROOT/swift/UserNotifications -L $ROOT/swift/Dispatch -L $ROOT/swift/AppKit -L $ROOT/swift/QuartzCore -lSystem -lswiftCore -lObjectiveC -lFoundation -lCoreGraphics -lAppKit -lQuartzCore"

fail=0
for m in $FW_MODULES; do
  d="$ROOT/swift/$m"
  [ -d "$d" ] || continue
  objs=""
  ok=1
  for c in "$d"/*.c "$d"/*.m; do
    [ -f "$c" ] || continue
    o="$OUT/${m}_$(basename "$c").o"
    EXTRA=""
    case "$c" in *.m) EXTRA="-fobjc-arc -fobjc-exceptions -F$SDK/System/Library/Frameworks";; esac
    "$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -fPIC -O1 -w -I "$ROOT/third_party/duktape" $EXTRA -c "$c" -o "$o" 2>"$o.err" || { echo "FAIL $m $(basename "$c")"; head -3 "$o.err"; ok=0; continue; }
    objs="$objs $o"
  done
  if [ "$m" = "WebKit" ]; then
    # JS engine for WKWebView.evaluateJavaScript: vendored Duktape 2.7.0 (MIT).
    o="$OUT/WebKit_duktape.o"
    "$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -fPIC -O2 -w -DDUK_USE_FASTINT -I "$ROOT/third_party/duktape" -c "$ROOT/third_party/duktape/duktape.c" -o "$o" 2>"$o.err" || { echo "FAIL WebKit duktape"; head -5 "$o.err"; ok=0; }
    [ -f "$o" ] && objs="$objs $o"
  fi
  if ls "$d"/*.swift >/dev/null 2>&1; then
    o="$OUT/${m}_swift.o"
    "$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" -parse-as-library -O \
      $INC -emit-object -emit-module -emit-module-path "$d/$m.swiftmodule" -module-name "$m" -o "$o" "$d"/*.swift 2>"$o.err" || { echo "FAIL $m swift"; head -5 "$o.err"; ok=0; }
    [ -f "$o" ] && objs="$objs $o"
  fi
  [ "$ok" = 1 ] || { fail=1; continue; }
  [ -n "$objs" ] || continue
  IN="$(install_name_for "$m")"
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup -dylib -install_name "$IN" \
    -o "$d/lib$m.dylib" $objs $LIBS 2>"$OUT/${m}_link.err" || { echo "LINKFAIL $m"; head -5 "$OUT/${m}_link.err"; fail=1; continue; }
  echo "built $m: $(/usr/bin/llvm-nm -gU "$d/lib$m.dylib" | wc -l) exports"
done
exit $fail
