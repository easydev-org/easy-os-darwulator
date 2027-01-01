#!/usr/bin/env bash
# P3.1 networking gate: CFNetwork CFHTTPMessage — request/response framing
# (method/url, header set+get, body set/copy/append, status code).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
req=valid=1 complete=1 ua=modern-net body={"k":1}
resp=status=200 body=hello ct=text/plain
err=status=404
NET_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_NET_PASS"; else echo "MODERN_NET_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi

# ---- P3.1 HTTPS/TLS end-to-end: real TLS server (python ssl) + host libcurl
# with certificate + hostname verification against the test CA (DW_TLS_CAINFO).
PORT="${DW_TLS_PORT:-18643}"
python3 "$HERE/tls-server.py" "$PORT" >/dev/null 2>&1 &
SRV=$!
trap 'kill $SRV 2>/dev/null || true' EXIT
sleep 1.2
out_tls="$(TZ=UTC DW_TLS_CAINFO="$HERE/tls-ca.pem" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/tlsprobe.macho" "$PORT" localhost 2>/dev/null)"
printf '%s\n' "$out_tls"
kill $SRV 2>/dev/null || true
want_tls="$(cat <<'EXP'
https=rc=0 status=200 body=tls-ok:/secure hdr=1
badhost=rejected=1
TLS_PROBE_DONE
EXP
)"
if [ "$out_tls" = "$want_tls" ]; then echo "MODERN_TLS_PASS"; else echo "MODERN_TLS_FAIL"; diff <(printf '%s\n' "$want_tls") <(printf '%s\n' "$out_tls") || true; exit 1; fi
