#!/usr/bin/env bash
# P3.1 XPC gate: NSXPCListener/NSXPCConnection/NSXPCInterface behaviour —
# named service + delegate accept + exported object + remote proxy calls,
# invalidate handler, rejected connection error handler, anonymous endpoint.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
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

# ---- P3.1: real cross-process XPC transport over an AF_UNIX socket ----
export DW_XPC_NAME="modern.xpc.$$.sock"
rm -f "${TMPDIR:-/tmp}/dw-xpc-$DW_XPC_NAME.sock"
srv_log="${TMPDIR:-/tmp}/dw-xpc-srv-$$.log"
( TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 10 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/sock_server.macho" > "$srv_log" 2>/dev/null ) &
srv_pid=$!
# wait until the server has created its socket file (up to 3s)
i=0; while [ ! -S "${TMPDIR:-/tmp}/dw-xpc-$DW_XPC_NAME.sock" ] && [ "$i" -lt 30 ]; do sleep 0.1; i=$((i+1)); done
out_sock="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 10 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/sock_client.macho" 2>/dev/null)"
wait "$srv_pid" 2>/dev/null || true
out_sock="$(printf '%s\n%s' "$out_sock" "$(cat "$srv_log")")"
printf '%s\n' "$out_sock"
rm -f "$srv_log" "${TMPDIR:-/tmp}/dw-xpc-$DW_XPC_NAME.sock"
want_sock="$(cat <<'EXP'
client=call=14 reply=pong:hello-xpc
SOCK_CLIENT_DONE
server=listen=1
server=accept=1
server=recv=9 msg=hello-xpc
server=sent=14
EXP
)"
if [ "$out_sock" = "$want_sock" ]; then echo "MODERN_XPCSOCK_PASS"; else echo "MODERN_XPCSOCK_FAIL"; diff <(printf '%s\n' "$want_sock") <(printf '%s\n' "$out_sock") || true; exit 1; fi
