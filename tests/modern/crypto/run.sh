#!/usr/bin/env bash
# P3.3 crypto gate: Security framework — Keychain SecItem add/find/update/
# delete, X.509 certificate parse + SecTrust evaluation, opaque SecKey carrier.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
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

# ---- P3.3 CryptoKit shim (SHA/HMAC/AES-GCM/P256/PEM) ----
out_ck="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/cryptokit.macho" 2>/dev/null)"
printf '%s\n' "$out_ck"
want_ck="$(cat <<'EXP'
ck=hash=ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad sha512=ddaf35a193617aba md5=900150983cd24fb0d6963f7d28e17f72
ck=hmac=db68b47b63c2397eac785025b1c9c2103ae06c28998234a783b3eb6453d1ad70 valid=true
ck=aes=ct=14 tag=16 open=secret message tamper=true
ck=p256=raw=32 pub=65 sig=64 ok=true bad=false pem=true der=true
CRYPTOKIT_PROBE_DONE
EXP
)"
if [ "$out_ck" = "$want_ck" ]; then echo "MODERN_CRYPTOKIT_PASS"; else echo "MODERN_CRYPTOKIT_FAIL"; diff <(printf '%s\n' "$want_ck") <(printf '%s\n' "$out_ck") || true; exit 1; fi

# ---- P3.3 Keychain persistence in the user dir (cross-process) ----
KC_DIR="$HOME/Library/Application Support"
out_kc="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/keychain2.macho" 2>/dev/null)"
printf '%s\n' "$out_kc"
out_kc2="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/keychain2.macho" --read 2>/dev/null)"
printf '%s\n' "$out_kc2"
if [ -f "$KC_DIR/darwulator-keychain" ] && [ "$out_kc" = "$(printf 'kc2=add=0\nkc2=all=0 count=1 secret=persisted')" ] && [ "$out_kc2" = "kc2read=0 secret=persisted" ]; then echo "MODERN_KEYCHAIN_PASS"; else echo "MODERN_KEYCHAIN_FAIL"; exit 1; fi
