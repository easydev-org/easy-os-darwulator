#!/usr/bin/env bash
# P28.2/P28.3: Tier-2 system framework clients.
#   - Security Keychain (SecItemAdd/CopyMatching/Delete + kSec* CFString keys)
#   - ImageIO PNG decode/encode (CGImageSource / CGImageDestination)
#   - CFNetwork CFHTTPMessage
#   - AVFoundation AVURLAsset/AVPlayerItem/AVPlayer state machine
#   - WebKit WKWebView HTML loading + title/progress
#   - CoreData managed object graph (insert/save/fetch/delete)
#   - Mixed ObjC/C++ AppKit app: NSApplication + libc++ + HTTP fetch + ImageIO
#     decode/encode + NSImage/NSBitmapImageRep + Keychain round trip
#   - Network (real TCP nw_connection) + CoreVideo CVPixelBuffer + IOSurface
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
export PATH="${SWIFTC_DIR:-/root/work/swift-toolchain/usr/bin}:/disks/work/rust/bin:$PATH"
export CARGO_NET_OFFLINE=true
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
CLANG="${CLANG:-/usr/bin/clang}"
CLANGXX="${CLANGXX:-/usr/bin/clang++}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"

build_c() {
  src="$1"; out="$2"; shift 2
  "$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -F"$SDK/System/Library/Frameworks" -fblocks -c "$src" -o "$out.o" 2>/dev/null
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -o "$out" "$out.o" \
    -L "$SDK/usr/lib" -F"$SDK/System/Library/Frameworks" "$@" -lSystem 2>/dev/null
}
build_m() {
  src="$1"; out="$2"; shift 2
  "$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -F"$SDK/System/Library/Frameworks" \
    -fobjc-arc -fobjc-exceptions -fblocks -c "$src" -o "$out.o" 2>/dev/null
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -o "$out" "$out.o" \
    -L "$SDK/usr/lib" -F"$SDK/System/Library/Frameworks" "$@" -lSystem 2>/dev/null
}
build_mm() {
  src="$1"; out="$2"; shift 2
  "$CLANGXX" -target x86_64-apple-macosx26.0 -isysroot "$SDK" -F"$SDK/System/Library/Frameworks" \
    -fobjc-arc -fobjc-exceptions -fblocks -stdlib=libc++ -c "$src" -o "$out.o" 2>/dev/null
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -o "$out" "$out.o" \
    -L "$SDK/usr/lib" -F"$SDK/System/Library/Frameworks" "$@" -lc++ -lc++abi -lSystem 2>/dev/null
}

build_c "$HERE/clients/keychain.c" "$HERE/keychain.macho" -framework Security -framework Foundation
build_c "$HERE/clients/dispatch_c.c" "$HERE/dispatch_c.macho"
build_m "$HERE/clients/defaults.m" "$HERE/defaults.macho" -framework Foundation
build_m "$HERE/clients/trust.m" "$HERE/trust.macho" -framework Security -framework Foundation
build_m "$HERE/clients/fsevents.m" "$HERE/fsevents.macho" -framework CoreServices -framework Foundation
build_c "$HERE/clients/sigaction.c" "$HERE/sigaction.macho"
build_c "$HERE/clients/kqueue.c" "$HERE/kqueue.macho"
build_c "$HERE/clients/xpc.c" "$HERE/xpc.macho"
build_c "$HERE/clients/mach_ports.c" "$HERE/mach_ports.macho"
build_m "$HERE/clients/launch.m" "$HERE/launch.macho" -framework CoreServices -framework Foundation
build_c "$HERE/clients/launchee.c" "$HERE/launchee.macho"
build_c "$HERE/clients/imageio.c" "$HERE/imageio.macho" -framework ImageIO -framework CoreGraphics -framework Foundation
build_c "$HERE/clients/cfnetwork.c" "$HERE/cfnetwork.macho" -framework CFNetwork -framework Foundation
build_m "$HERE/clients/avfoundation.m" "$HERE/avfoundation.macho" -framework Foundation -framework AVFoundation
build_m "$HERE/clients/webkit.m" "$HERE/webkit.macho" -framework Foundation -framework WebKit
build_m "$HERE/clients/webkit_net.m" "$HERE/webkit_net.macho" -framework Foundation -framework WebKit
build_m "$HERE/clients/coredata.m" "$HERE/coredata.macho" -framework Foundation -framework CoreData
build_mm "$HERE/clients/mixed.mm" "$HERE/mixed.macho" -framework Foundation -framework AppKit -framework Security -framework ImageIO -framework CoreGraphics
build_c "$HERE/clients/network_media.c" "$HERE/network_media.macho" -framework Network -framework CoreVideo -framework IOSurface -framework Foundation

LIBDIRS="$HERE:$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/cxx"
run() {
  DARWULATOR_LIBDIRS="$LIBDIRS" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$1" 2>/dev/null
}
expect() {  # name output pattern
  printf '%s\n' "$2" | grep -q "$3" || { echo "$1: $2"; exit 1; }
}

out="$(run "$HERE/dispatch_c.macho")"
expect dispatch_c "$out" "serial_fifo=1 offmain=1 conc_early=1 conc_finished=1 timer=1"

# NSUserDefaults: write in one process, read back in a fresh process.
UD_PLIST="${TMPDIR:-/tmp}/dw_tier2_defaults.plist"
rm -f "$UD_PLIST"
out="$(DW_DEFAULTS_PATH="$UD_PLIST" DW_UD_MODE=write run "$HERE/defaults.macho")"
expect defaults "$out" "saved=value1 42 1 sync=1"
out="$(DW_DEFAULTS_PATH="$UD_PLIST" DW_UD_MODE=read run "$HERE/defaults.macho")"
expect defaults "$out" "loaded=value1 42 1"

out="$(run "$HERE/keychain.macho")"
expect keychain "$out" "add=0"
expect keychain "$out" "find=0"
expect keychain "$out" "secret=s3cr3t"
expect keychain "$out" "del=0"

# LaunchServices open: build a .app bundle whose executable writes a marker,
# then LSOpenCFURLRef should spawn it and report -43 for a missing app.
LAUNCH_APP="${TMPDIR:-/tmp}/dw_launch_Demo.app"
LAUNCH_MARKER="${TMPDIR:-/tmp}/dw_launch_marker.txt"
rm -rf "$LAUNCH_APP" "$LAUNCH_MARKER"
mkdir -p "$LAUNCH_APP/Contents/MacOS"
cp "$HERE/launchee.macho" "$LAUNCH_APP/Contents/MacOS/Demo"
cat > "$LAUNCH_APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.example.launchdemo</string>
<key>CFBundleName</key><string>LaunchDemo</string>
<key>CFBundleExecutable</key><string>Demo</string>
</dict></plist>
PLIST
out="$(DW_LAUNCH_APP="$LAUNCH_APP" DW_LAUNCH_MARKER="$LAUNCH_MARKER" run "$HERE/launch.macho")"
expect launch "$out" "launch=0"
expect launch "$out" "marker=launched"
expect launch "$out" "ran=1"
expect launch "$out" "missing=-43"

rm -rf "${TMPDIR:-/tmp}/dw_fse_dir"
out="$(DW_FSE_DIR="${TMPDIR:-/tmp}/dw_fse_dir" run "$HERE/fsevents.macho")"
expect fsevents "$out" "create=1"
expect fsevents "$out" "start=1"
expect fsevents "$out" "events=1 created=1 modified=1 removed=1"

out="$(run "$HERE/mach_ports.macho")"
expect mach_ports "$out" "alloc=1"
expect mach_ports "$out" "recv=0 id=4660 body0=42 body1=feedface"
expect mach_ports "$out" "timeout=0x10004003"
expect mach_ports "$out" "toolarge=0x10004004 need=40"
expect mach_ports "$out" "lookup=0 found=1"
expect mach_ports "$out" "missing=1102"
expect mach_ports "$out" "bootstrap_send=0 recv=0 body0=123"
expect mach_ports "$out" "reply_in=0 reply_port=1"
expect mach_ports "$out" "reply=0 recv=0 body0=777"

out="$(run "$HERE/xpc.macho")"
expect xpc "$out" "str=hello uint=42 count=2"
expect xpc "$out" "array=2"

out="$(run "$HERE/kqueue.macho")"
expect kqueue "$out" "read=1 ident=4 filter=-1"
expect kqueue "$out" "write=1 filter=-2"
expect kqueue "$out" "timer=1 ident=42 filter=-7"

out="$(run "$HERE/sigaction.macho")"
expect sigaction "$out" "sigaction=0 handled=1"
expect sigaction "$out" "altstack=0,0 sp_ok=1 size_ok=1"
expect sigaction "$out" "mask=0,0,0"

out="$(run "$HERE/trust.macho")"
expect trust "$out" "cert=1"
expect trust "$out" "cn=Darwulator Test"
expect trust "$out" "roundtrip=1"
expect trust "$out" "create=0 trust=1"
# The synthetic cert has no real signature: real chain verification (OpenSSL)
# rejects it (TrustResultType 4 = recoverable failure).
expect trust "$out" "eval=0 result=4 count=1"
expect trust "$out" "evalWithError=0 err=1"
expect trust "$out" "first=Darwulator Test"
expect trust "$out" "bad=1"

out="$(run "$HERE/imageio.macho")"
expect imageio "$out" "decode=1 1x1"
expect imageio "$out" "encode=1"
expect imageio "$out" "jpeg=1 2x2"
expect imageio "$out" "webp=1 2x2"
expect imageio "$out" "gif=1 2x2"

out="$(run "$HERE/cfnetwork.macho")"
expect cfnetwork "$out" "req=1 complete=1"
expect cfnetwork "$out" "status=200"

python3 - "${TMPDIR:-/tmp}/dw_av_1s.wav" "${TMPDIR:-/tmp}/dw_av_25.wav" <<'PY'
import struct, sys
for path, n in ((sys.argv[1], 8000), (sys.argv[2], 20000)):
    data = b"\x80" * n
    hdr = b"RIFF" + struct.pack("<I", 36 + len(data)) + b"WAVE" + b"fmt " + struct.pack("<IHHIIHH", 16, 1, 1, 8000, 8000, 1, 8) + b"data" + struct.pack("<I", len(data))
    open(path, "wb").write(hdr + data)
PY
out="$(DW_AV_WAV1="${TMPDIR:-/tmp}/dw_av_1s.wav" DW_AV_WAV2="${TMPDIR:-/tmp}/dw_av_25.wav" run "$HERE/avfoundation.macho")"
expect avfoundation "$out" "asset=1 item=1 player=1 playable=1"
expect avfoundation "$out" "rate=1 tcs=2"
expect avfoundation "$out" "rate2=0 tcs2=0"
expect avfoundation "$out" "duration=1.00=2.50"

out="$(run "$HERE/webkit.macho")"
expect webkit "$out" "webview=1 title=Hello WebKit loading=0 progress=1 persistent=0"
expect webkit "$out" "js=Hello WebKit:42"
expect webkit "$out" "js2=1,4,9:"

CD_STORE="${TMPDIR:-/tmp}/dw_tier2_coredata_store.sqlite"
rm -f "$CD_STORE"
out="$(DW_CD_STORE="$CD_STORE" run "$HERE/coredata.macho")"
expect coredata "$out" "inserted=2 changes=1"
expect coredata "$out" "fetched=1 name=Alice age=30"
expect coredata "$out" "afterdel=1"
expect coredata "$out" "saved=1"
expect coredata "$out" "reloaded=1"
expect coredata "$out" "persisted name=Carol age=41"

# Local HTTP server serving a 1x1 PNG for the networking clients.
SRV="${TMPDIR:-/tmp}/dw_tier2_srv"
mkdir -p "$SRV"
python3 - "$SRV/pixel.png" <<'PY'
import sys, zlib, struct
def chunk(t, d):
    c = struct.pack(">I", len(d)) + t + d
    return c + struct.pack(">I", zlib.crc32(t + d) & 0xffffffff)
raw = bytes([0, 255, 0, 0, 255])
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 1, 1, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
open(sys.argv[1], "wb").write(png)
open(sys.argv[1].rsplit("/", 1)[0] + "/page.html", "w").write("<html><head><title>Net Page</title></head><body>hello web</body></html>")
PY
python3 -m http.server 18080 --bind 127.0.0.1 --directory "$SRV" >/dev/null 2>&1 &
SRVPID=$!
trap 'kill $SRVPID 2>/dev/null || true' EXIT
sleep 0.6

out="$(DW_TEST_WEB_URL=http://127.0.0.1:18080/page.html run "$HERE/webkit_net.macho")"
expect webkit_net "$out" "net title=Net Page loading=0"
expect webkit_net "$out" "net js=Net Page:71"

out="$(DW_TEST_URL=http://127.0.0.1:18080/pixel.png run "$HERE/mixed.macho")"
expect mixed "$out" "app=1 policy=0"
expect mixed "$out" "cxx=appkit+cxx+mixed:2"
expect mixed "$out" "http done=1 status=200 bytes=70"
expect mixed "$out" "decode=1 1x1"
expect mixed "$out" "nsimage=1 size=1x1"
expect mixed "$out" "encode=1 bytes=73"
expect mixed "$out" "bitmaprep=1 1x1 png=73"
expect mixed "$out" "keychain add=0 get=0 match=1 len=70"
expect mixed "$out" "keychain del=0"
expect mixed "$out" "MIXED_DONE"

out="$(run "$HERE/network_media.macho")"
expect network "$out" "nw endpoint=1 conn=1 state=1"
expect network "$out" "nw send=0"
expect network "$out" "nw recv done=1 bytes=70 png=1"
expect network "$out" "cv create=0 w=4 h=3 bpr=16 lock=0 unlock=0 px=20"
expect network "$out" "io surf=1 8x6 bpr=32 id=4096 lock=0 unlock=0 data=abcd"

kill $SRVPID 2>/dev/null || true
trap - EXIT
echo PHASE28_TIER2_PASS
