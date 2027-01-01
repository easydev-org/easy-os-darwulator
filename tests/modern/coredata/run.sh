#!/usr/bin/env bash
# P3.6 CoreData gate: typed model schema (NSAttributeDescription.attributeType),
# real SQLite store (typed columns, _dw_entities metadata, persistent _dw_id),
# sort descriptors + fetchOffset/fetchLimit, compound/string predicates,
# reopen with typed values, incremental schema (ALTER TABLE ADD COLUMN) and
# context conveniences (performBlock / obtainPermanentIDsForObjects).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
STORE="${TMPDIR:-/tmp}/dw_modern_coredata_$$.sqlite"
rm -f "$STORE"
out="$(TZ=UTC DW_CD_STORE="$STORE" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
rm -f "$STORE"
want="$(cat <<'EXP'
schema=attrs=3 types=700,300,500
saved=1 err=- count=4
sort=Dave,Bob,Alice,Carol
paged=2:Bob,Alice
pred=and=1:Alice
pred=contains=2
pred=or=3
reopen=count=4 name=Alice age=30 typed=1
ids=persisted=1
incremental=cols=4 nick=1
ctx=block=2 perm=1
rel=count=1 attrs=0 toMany=1 dest=Employee inv=department rule=2 max=100 ordered=0
COREDATA_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_COREDATA_PASS"; else echo "MODERN_COREDATA_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
