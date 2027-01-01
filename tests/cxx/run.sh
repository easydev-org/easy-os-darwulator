#!/usr/bin/env bash
# P28: C++ runtime (libc++ / libc++abi) ABI client tests: std::string/vector/map,
# exceptions (Itanium ABI + __gxx_personality_v0), threads/std::async, TLS.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
out="$(DARWULATOR_LIBDIRS="$HERE:$ROOT/tests/swiftlibs" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/basic.macho" 2>/dev/null | tail -1)"
[ "$out" = "basic v=1,2,3 s=hello world n=11 m=2 st=4 p=shared" ] || { echo "basic: $out"; exit 1; }
out="$(DARWULATOR_LIBDIRS="$HERE:$ROOT/tests/swiftlibs" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/exc.macho" 2>/dev/null | tr "\n" "|")"
case "$out" in *"caught=neg"*"oor=basic_string"*"exc ok=42 caught=1"*) ;; *) echo "exc: $out"; exit 1;; esac
out="$(DARWULATOR_LIBDIRS="$HERE:$ROOT/tests/swiftlibs" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/thread.macho" 2>/dev/null | tail -1)"
[ "$out" = "thread total=6 fut=7" ] || { echo "thread: $out"; exit 1; }
out="$(DARWULATOR_LIBDIRS="$HERE:$ROOT/tests/swiftlibs" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/tls.macho" 2>/dev/null | tr "\n" "|")"
case "$out" in *"tls=5 ts=main"*"tls2=9 ts2=changed"*) ;; *) echo "tls: $out"; exit 1;; esac
echo PHASE28_CXX_PASS
