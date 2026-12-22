#!/usr/bin/env bash
# Phase 15: bidirectional ABI foundation.
#
# 1. Objective-C ABI (Apple SDK built): @try/@catch/@finally, @throw/rethrow,
#    NSString literals, +load, varargs +[NSException raise:format:], real
#    pthreads.  Compiled with clang against the Apple SDK (Apple headers,
#    Apple Foundation.framework tbd) and run on our objc/libFoundation ABI.
# 2. Swift L1 source-portability probe: one Swift source compiled and run
#    against our SDK/modules and type-checked against the Apple SDK (macOS 26).
# 3. Module ABI surface gate: swift-symbolgraph-extract dumps every module's
#    public API; check_abi.py fails on removed/changed declarations.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
SDK="${MACOSX_SDK:-/root/work/sdk/MacOSX.sdk}"
RES="${SWIFT_RESOURCE_DIR:-/root/work/swift-osx/usr/lib/swift}"
SWIFTC="${SWIFTC:-/root/work/swift-toolchain/usr/bin/swiftc}"
CLANG="${CLANG:-/usr/bin/clang}"
LD="${LD64_LLD:-/usr/bin/ld64.lld}"

# Rebuild only when sources are newer than the Mach-Os.
if [ ! -f "$HERE/objc_exc.macho" ] || [ "$HERE/objc_exc.m" -nt "$HERE/objc_exc.macho" ]; then
  "$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" \
    -F"$SDK/System/Library/Frameworks" -fobjc-arc -fobjc-exceptions \
    -c "$HERE/objc_exc.m" -o "$HERE/objc_exc.o" 2>/dev/null
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
    -o "$HERE/objc_exc.macho" "$HERE/objc_exc.o" -L "$SDK/usr/lib" -L "$RES/macosx" \
    -F"$SDK/System/Library/Frameworks" -framework Foundation -lSystem 2>/dev/null
fi
if [ ! -f "$HERE/pthread.macho" ] || [ "$HERE/pthread.m" -nt "$HERE/pthread.macho" ]; then
  "$CLANG" -target x86_64-apple-macosx26.0 -isysroot "$SDK" \
    -F"$SDK/System/Library/Frameworks" -fobjc-arc -fobjc-exceptions \
    -c "$HERE/pthread.m" -o "$HERE/pthread.o" 2>/dev/null
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
    -o "$HERE/pthread.macho" "$HERE/pthread.o" -L "$SDK/usr/lib" -L "$RES/macosx" \
    -F"$SDK/System/Library/Frameworks" -framework Foundation -lSystem 2>/dev/null
fi
if [ ! -f "$HERE/abi_probe.macho" ] || [ "$HERE/abi_probe.swift" -nt "$HERE/abi_probe.macho" ]; then
  "$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
    -I swift/ObjectiveC -I swift/Foundation -I swift/Foundation/include \
    -emit-object -o "$HERE/abi_probe.o" "$HERE/abi_probe.swift" 2>/dev/null
  "$LD" -arch x86_64 -platform_version macos 26.0 26.0 -undefined dynamic_lookup \
    -o "$HERE/abi_probe.macho" "$HERE/abi_probe.o" \
    -L "$SDK/usr/lib" -L "$RES/macosx" -L swift/Foundation -L swift/ObjectiveC \
    -lFoundation -lObjectiveC -lSystem -lswiftCore 2>/dev/null
fi

run() {
  TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation}" \
    timeout 20 ./target/release/darwulator-rt "$1" 2>/dev/null
}
out="$(run "$HERE/objc_exc.macho")
$(run "$HERE/pthread.macho")"
printf '%s\n' "$out"
want="$(cat <<'EXP'
len=10
load=42
caught X bad 7
finally
caught=1
inner=re throw
outer=R
sibling=S
rc=0 counter=7 ret=70
EXP
)"
[ "$out" = "$want" ] || { echo "PHASE15_ABI_OBJC_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; }

out2="$(run "$HERE/abi_probe.macho")"
printf '%s\n' "$out2"
want2="$(cat <<'EXP'
date=1000 1002.5
url=/tmp/some/dir/file.txt file.txt txt
data=5 false
str=9 HELLO ABI true
arr=[2, 4, 6] 12
EXP
)"
[ "$out2" = "$want2" ] || { echo "PHASE15_ABI_SWIFT_FAIL"; diff <(printf '%s\n' "$want2") <(printf '%s\n' "$out2") || true; exit 1; }

# The same Swift source must type-check against the Apple SDK (L1 portability).
"$SWIFTC" -target x86_64-apple-macosx26.0 -sdk "$SDK" -resource-dir "$RES" \
  -typecheck "$HERE/abi_probe.swift" 2>/dev/null

# Module ABI surface gate (regenerate baseline with DW_ABI_REGEN=1).
if [ "${DW_ABI_REGEN:-0}" = "1" ]; then
  bash "$HERE/gen_symbolgraphs.sh" >/dev/null
fi
python3 "$HERE/check_abi.py" "$HERE/baseline.json"
echo "PHASE15_ABI_PASS"
