#!/usr/bin/env bash
# P3.3 crypto gate: Security framework — Keychain SecItem add/find/update/
# delete, X.509 certificate parse + SecTrust evaluation, opaque SecKey carrier.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./target/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
keychain=add=0
keychain=find=0 secret=s3cr3t
keychain=update=0 reread=0 secret=n3w-s3cr3t
keychain=delete=0 gone=1
cert=parsed=1 cn=Darwulator Test
trust=create=0 eval=0 result=4 count=1
cert=rejectBad=1
key=created=1 blockSize=32 roundtrip=1
chain=good=1 badAnchor=1 badHost=1 caSelf=1 certs=1,1,1
ec=keygen=1 pub=1 sign=1 verify=1 tamper=0 sigok=1
rsa=keygen=1 pub=1 sign=1 verify=1 tamper=0 siglen=256 blocksize=256 enc=1 dec=1 match=1
CRYPTO_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_CRYPTO_PASS"; else echo "MODERN_CRYPTO_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
