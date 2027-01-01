#!/usr/bin/env bash
# P27.3z+24: real behaviour for scrollTransition, alignmentGuide, tag/id,
# draggable/dropDestination, fullScreenCover, transformEnvironment, labelsHidden,
# monospaced, imageScale, unredacted, accent/tint, containerShape, onChange, onDisappear.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE/../foundation:$HERE/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/p273d.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
scroll=trans=["1", "auto"] count=2
guide=["h:leading=3.741943359375", "v:top=8.0"]
tagid=tags=["1", "2"] ids=["second"] drag=["String"] drop=["String"]
cover=covers=1 texts=["base", "covered"]
env=transforms=["env"]
labels=hidden=1 texts=["V"]
misc=mono=1 img=["large"] acc=["ff3b30"] cs=1 onchg=1 dis=1
misc=unred=true texts=2
P273D_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE27_SWIFTUI_MODIFIERS_PASS"; else echo "PHASE27_SWIFTUI_MODIFIERS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
