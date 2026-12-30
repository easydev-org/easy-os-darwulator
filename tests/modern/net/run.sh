#!/usr/bin/env bash
# P3.1 networking gate: CFNetwork CFHTTPMessage — request/response framing
# (method/url, header set+get, body set/copy/append, status code).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./target/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
req=valid=1 complete=1 ua=modern-net body={"k":1}
resp=status=200 body=hello ct=text/plain
err=status=404
NET_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_NET_PASS"; else echo "MODERN_NET_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
