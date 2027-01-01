#!/usr/bin/env bash
# P27.5: Combine Apple-ABI surface behaviour test — concrete Publishers.*
# types, Just/Publishers.Sequence/Optional.publisher/Result.publisher
# specializations, multi-arity Merge/Zip/CombineLatest, flatMap/switchToLatest/
# catch/mapError/retry, collect/buffer/handleEvents/assertNoFailure/replaceNil/
# print/try*, Record/Future/Deferred/Empty/Fail, makeConnectable/multicast/
# autoconnect/share, scheduler operators, assign(to:) + @Published.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..:$HERE/../../ui/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
just=mapped=42 collect=[21] chain=[1, 21, 99] filtered=[]
sequence=map=[3, 6, 6, 9, 12] filter=[2, 2, 4] dedup=[1, 2, 3, 4] first=1 last=4 at=2 in=[2, 2] count=5 prependappend=[0, 1, 2, 2, 3, 4, 9]
optional=mapfilter=[10] none=[7] result=ok=4 fail=42
multi=merge3=[1, 2, 3] zip3=["1xtrue"] comb3=["1atrue", "2atrue"] merge8=[1, 2, 3, 4, 5, 6, 7, 8]
ops=flatMap=[10, 20, 30] switch=[1, 2, 3] catch=[77] mapError=105 retry=[55] attempts=3
dbg: receive subscription
dbg: receive value: (1)
dbg: receive value: (2)
dbg: receive value: (3)
dbg: receive completion: (finished)
misc=collect=["[1, 2]", "[3, 4]", "[5]"] buffer=[3, 4] events=["sub", "out:1", "out:2", "done"] assert=[1, 2, 3] replaceNil=[1, 0, 3] tryMap=[10, 30] printCount=3 out=[20, 30]
concrete=record=[1, 2] record2=[7] future=88 deferred=66 empty=[3] fail=[9]
connectable=makeConnectable=[2] multicast=[10, 20] autoconnect=[30]
sched=receive=["rx1", "rx2"] delay=["d4"]
published=assign=12
tryops=["4", "10"] bools=["false", "true", "1"] reduce=16 scan=[1, 3, 6]
P27G_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_COMBINE_SURFACE_PASS"; else echo "PHASE27_COMBINE_SURFACE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
