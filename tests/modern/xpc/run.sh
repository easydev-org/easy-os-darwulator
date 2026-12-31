#!/usr/bin/env bash
# P3.1 XPC gate: NSXPCListener/NSXPCConnection/NSXPCInterface behaviour —
# named service + delegate accept + exported object + remote proxy calls,
# invalidate handler, rejected connection error handler, anonymous endpoint.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./target/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
listener=accepted=1 connected=true name=com.example.dw.xpc pid=1
proxy=echo=echo:hi ping=pong setvalue=77
invalidate=called=1 stillActive=true
reject=accepted=0 errored=1
anon=accepted=1 namePrefix=true
iface=set=true proto=EchoProtocol
XPC_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_XPC_PASS"; else echo "MODERN_XPC_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
