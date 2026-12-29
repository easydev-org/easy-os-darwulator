#!/usr/bin/env bash
# Real-corpus gate: runs downloaded upstream macOS x86_64 binaries under
# darwulator-rt and checks their core behaviour.  These are real third-party
# programs (jq 1.8.2, fd 10.5.2, ripgrep 16.0.0), not synthetic clients.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
RT=./target/release/darwulator-rt
export DARWULATOR_LIBDIRS="$ROOT/tests/tier2:$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/cxx"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail=0
check() { # name actual expected
  if [ "$2" = "$3" ]; then echo "$1: ok"; else echo "$1: FAIL got=[$2] want=[$3]"; fail=1; fi
}

# ---- jq: JSON filter core ----
printf '{"users":[{"name":"Alice","age":30},{"name":"Bob","age":25}]}\n' > "$TMP/in.json"
check jq-version "$(timeout 10 $RT "$HERE/bin/jq" --version 2>/dev/null)" "jq-1.8.2"
check jq-field "$(timeout 10 $RT "$HERE/bin/jq" -c '.users[0].name' < "$TMP/in.json" 2>/dev/null)" '"Alice"'
check jq-map "$(timeout 10 $RT "$HERE/bin/jq" -c '.users | map(.age) | add' < "$TMP/in.json" 2>/dev/null)" "55"
check jq-sort "$(timeout 10 $RT "$HERE/bin/jq" -c '.users | sort_by(.age) | .[0].name' < "$TMP/in.json" 2>/dev/null)" '"Bob"'
check jq-select "$(timeout 10 $RT "$HERE/bin/jq" -c '.users[] | select(.age > 26) | .name' < "$TMP/in.json" 2>/dev/null)" '"Alice"'
check jq-arith "$(timeout 10 $RT "$HERE/bin/jq" -n -c '1+1, 2*3, 10, 3.5' 2>/dev/null | tr '\n' ',')" "2,6,10,3.5,"
check jq-object "$(timeout 10 $RT "$HERE/bin/jq" -n -c '{"x":1} + {"y":2}' 2>/dev/null)" '{"x":1,"y":2}'
check jq-range "$(timeout 10 $RT "$HERE/bin/jq" -n -c '[range(5)]' 2>/dev/null)" '[0,1,2,3,4]'

# ---- fd: file discovery ----
mkdir -p "$TMP/srch/sub"
printf 'hello world\nsecond line\n' > "$TMP/srch/a.txt"
printf 'no match here\n' > "$TMP/srch/b.txt"
printf 'hello again\n' > "$TMP/srch/sub/c.md"
check fd-version "$(timeout 10 $RT "$HERE/bin/fd" --version 2>/dev/null | head -1)" "fd 10.5.2"
fd_out="$(timeout 10 $RT "$HERE/bin/fd" -t f txt "$TMP/srch" 2>/dev/null | sed "s|$TMP/srch/||" | sort | tr '\n' ',')"
check fd-search "$fd_out" "a.txt,b.txt,"
fd_ext="$(timeout 10 $RT "$HERE/bin/fd" -t f -e md . "$TMP/srch" 2>/dev/null | sed "s|$TMP/srch/||" | sort | tr '\n' ',')"
check fd-ext "$fd_ext" "sub/c.md,"

# ---- ripgrep: content search ----
check rg-version "$(timeout 10 $RT "$HERE/bin/rg" --version 2>/dev/null | head -1 | awk '{print $1}')" "ripgrep"
rg_out="$(timeout 10 $RT "$HERE/bin/rg" -n -e hello "$TMP/srch" 2>/dev/null | sed "s|$TMP/srch/||" | sort | tr '\n' ';')"
check rg-search "$rg_out" "a.txt:1:hello world;sub/c.md:1:hello again;"
check rg-count "$(timeout 10 $RT "$HERE/bin/rg" -c -e hello "$TMP/srch" 2>/dev/null | sed "s|$TMP/srch/||" | sort | tr '\n' ';')" "a.txt:1;sub/c.md:1;"
check rg-nomatch "$(timeout 10 $RT "$HERE/bin/rg" -e zzzznomatch "$TMP/srch" >/dev/null 2>&1; echo $?)" "1"

if [ "$fail" = 0 ]; then echo "CORPUS_REAL_PASS"; else echo "CORPUS_REAL_FAIL"; exit 1; fi
