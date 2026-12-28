#!/usr/bin/env bash
# P28.2/P28.3: Tier-2 system framework clients.
#   - Security Keychain (SecItemAdd/CopyMatching/Delete + kSec* CFString keys)
#   - ImageIO PNG decode/encode (CGImageSource / CGImageDestination)
#   - CFNetwork CFHTTPMessage
#   - AVFoundation AVURLAsset/AVPlayerItem/AVPlayer state machine
#   - WebKit WKWebView HTML loading + title/progress
#   - CoreData managed object graph (insert/save/fetch/delete)
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
export PATH="/root/work/swift-toolchain/usr/bin:/disks/work/rust/bin:$PATH"
export CARGO_NET_OFFLINE=true
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
CLANG="${CLANG:-/usr/bin/clang}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"

build_c() {
  src="$1"; out="$2"; shift 2
  "$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -F"$SDK/System/Library/Frameworks" -c "$src" -o "$out.o" 2>/dev/null
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -o "$out" "$out.o" \
    -L "$SDK/usr/lib" -F"$SDK/System/Library/Frameworks" "$@" -lSystem 2>/dev/null
}
build_m() {
  src="$1"; out="$2"; shift 2
  "$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -F"$SDK/System/Library/Frameworks" \
    -fobjc-arc -fobjc-exceptions -c "$src" -o "$out.o" 2>/dev/null
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -o "$out" "$out.o" \
    -L "$SDK/usr/lib" -F"$SDK/System/Library/Frameworks" "$@" -lSystem 2>/dev/null
}
build_c "$HERE/clients/keychain.c" "$HERE/keychain.macho" -framework Security -framework Foundation
build_c "$HERE/clients/imageio.c" "$HERE/imageio.macho" -framework ImageIO -framework CoreGraphics -framework Foundation
build_c "$HERE/clients/cfnetwork.c" "$HERE/cfnetwork.macho" -framework CFNetwork -framework Foundation
build_m "$HERE/clients/avfoundation.m" "$HERE/avfoundation.macho" -framework Foundation -framework AVFoundation
build_m "$HERE/clients/webkit.m" "$HERE/webkit.macho" -framework Foundation -framework WebKit
build_m "$HERE/clients/coredata.m" "$HERE/coredata.macho" -framework Foundation -framework CoreData

run() {
  DARWULATOR_LIBDIRS="$HERE:$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs" \
    timeout 30 ./target/release/darwulator-rt "$1" 2>/dev/null
}
expect() {  # name output pattern
  printf '%s\n' "$2" | grep -q "$3" || { echo "$1: $2"; exit 1; }
}

out="$(run "$HERE/keychain.macho")"
expect keychain "$out" "add=0"
expect keychain "$out" "find=0"
expect keychain "$out" "secret=s3cr3t"
expect keychain "$out" "del=0"

out="$(run "$HERE/imageio.macho")"
expect imageio "$out" "decode=1 1x1"
expect imageio "$out" "encode=1"

out="$(run "$HERE/cfnetwork.macho")"
expect cfnetwork "$out" "req=1 complete=1"
expect cfnetwork "$out" "status=200"

out="$(run "$HERE/avfoundation.macho")"
expect avfoundation "$out" "asset=1 item=1 player=1 playable=1"
expect avfoundation "$out" "rate=0 tcs=1"
expect avfoundation "$out" "rate2=0 tcs2=0"

out="$(run "$HERE/webkit.macho")"
expect webkit "$out" "webview=1 title=Hello WebKit loading=0 progress=0 persistent=0"

out="$(run "$HERE/coredata.macho")"
expect coredata "$out" "inserted=2 changes=1"
expect coredata "$out" "fetched=1 name=Alice age=30"
expect coredata "$out" "afterdel=1"

echo PHASE28_TIER2_PASS
