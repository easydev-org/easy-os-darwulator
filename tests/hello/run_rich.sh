#!/usr/bin/env bash
# Phase 0: richer Swift stdlib program on the real libswiftCore.dylib:
# structs/enums/generics/closures/optionals/String interpolation/Array/
# Dictionary/sort/map/split. Verify exact output (same as on macOS).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
cargo build --release -q 2>/dev/null
out="$(DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs}" timeout 20 ./target/release/darwulator-rt "$HERE/rich.swift.macho" 2>/dev/null)"
cat <<'EXPECTED' > /tmp/dw_rich_expected.$$
hello swift 42 true 3.25
sum=7 color=green arr=4 opt=42
fib=55 arr=[1.5, 2.5, 3.5] dict=["a", "b", "c"]
Point(x: 3, y: 4) green Optional(41) [1, 2, 3]
ABABAB 6 true
hello, world ["Hello", " World"]
EXPECTED
if [ "$out" = "$(cat /tmp/dw_rich_expected.$$)" ]; then
  echo "$out"
  echo "PHASE0_RICH_PASS"
else
  echo "$out"
  echo "--- expected ---"
  cat /tmp/dw_rich_expected.$$
  echo "PHASE0_RICH_FAIL"
fi
rm -f /tmp/dw_rich_expected.$$
