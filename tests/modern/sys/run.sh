#!/usr/bin/env bash
# P3.5 packaging gate: .app bundle + Info.plist (CFBundleIdentifier/name/
# version/pathForResource via NSBundle.mainBundle from DW_GUEST_EXE),
# NSProcessInfo OS version 26.x, posix_spawn child process, and the Security
# code-signing API surface (SecStaticCodeCreateWithPath=0, unsigned check
# returns errSecCSUnsigned -67062).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
export DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}"
APP="${TMPDIR:-/tmp}/dw_modern_sys/ModernSys.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$HERE/probe.macho" "$APP/Contents/MacOS/ModernSys"
printf 'hello' > "$APP/Contents/Resources/hello.txt"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>com.example.modernsys</string>
<key>CFBundleName</key><string>ModernSys</string>
<key>CFBundleShortVersionString</key><string>2.1</string>
<key>CFBundleExecutable</key><string>ModernSys</string>
</dict></plist>
PLIST
out="$(TZ=UTC timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$APP/Contents/MacOS/ModernSys" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
bundle=bid=com.example.modernsys name=ModernSys ver=2.1 res=1
os=str=Version 26.0 (darwulator)
spawn=rc=0 pid=1 out=spawned-ok
codesign=create=0 code=1 check=-67062
dirs=count=1 sup=1 caches=1 trash=1 exists=1
container=dir=1 file=1 defaults=1
strings=hello=Hello, Modern fallback=fallback
SYS_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_SYS_PASS"; else echo "MODERN_SYS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi

# P3.5: SMAppService (agent/daemon/loginItem/mainApp status + register/unregister).
SM_DIR="$HOME/Library/Application Support/darwulator-servicemanagement"
rm -rf "$SM_DIR"
out_sm="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/sm.macho" 2>/dev/null)"
printf '%s\n' "$out_sm"
rm -rf "$SM_DIR"
want_sm="$(cat <<'EXP'
sm=initial=main:0 agent:0 daemon:0 login:0
sm=register=true err=true status=1
sm=again=true status=1
sm=unregister=true status=0
sm=unregMissing=false errCode=1 status=0
sm=login=true status=1
sm=loginUnreg=true status=0
sm=callback=true status=0
sm=daemon=true status=1
sm=legacy=3
SM_PROBE_DONE
EXP
)"
if [ "$out_sm" = "$want_sm" ]; then echo "MODERN_SM_PASS"; else echo "MODERN_SM_FAIL"; diff <(printf '%s\n' "$want_sm") <(printf '%s\n' "$out_sm") || true; exit 1; fi
rm -rf "${TMPDIR:-/tmp}/dw_modern_sys"
