#!/usr/bin/env bash
# P3.6 CoreML/Vision gate: MLModel loads a JSON-described linear model and
# predicts (single, missing feature default, async completion, batch, bad
# path); MLFeatureValue types; Vision VNRecognizeTextRequest +
# VNImageRequestHandler performRequests (empty OCR result, completion,
# observation objects).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DW_ML_MODEL="$HERE/model.json" DW_ML_DIR="$HERE" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
fv=int=42 double=2.5 string=hi types=1,2,3 undef=0
fvundef=1 type=3
model=loaded=1 err=1 desc=1
pred=value=2.5 type=2
pred2=value=10.5
async=2.5
batch=count=2 v=2.5,10.5
fail=model=1 err=1
vnreq=level=0 corr=1 langs=1 rev=2
vn=ok=1 completed=1 results=0
vnobs=candidates=0
face_req=rev=3 res=0 done=1 ok=1
barcode_req=res=0 done=1 supported=18 set=1
face_obs=roll=0.1 yaw=-0.2 pitch=0.05 lm=1
barcode_obs=payload=1 desc=1 data=1
mlp=loaded=1 err=1 score=11.00 descIn=2 descOut=1
classifier=loaded=1 label=dog probCount=2 predName=classLabel
vision2=ok=1 fp=32 type=1 dist=1,0.0 cls=4,dark rect=1 hor=1 sal=1
multiarray=count=3 shape=1 v0=0.0 v1=7.5 vec=1 n=2 out=8.5,2.5
vision3=ok=1 contours=1 texts=1 humans=1 animals=1 lm=1 pts=5 labels=1
ocr=ok=1 count=1 text=H conf=0.50 box=1
face=ok=1 count=1 box=0.30,0.25,0.40,0.50
ML_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_ML_PASS"; else echo "MODERN_ML_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
