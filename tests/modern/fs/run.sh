#!/usr/bin/env bash
# P3.4 fs gate: NSFileManager on the host FsSession — mkdir, write/read
# (NSString/NSData), list directory, size/isDirectory/fileExists, copy/move/
# remove, attributes, cleanup.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./target/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
write=mkdir=1 w=1 back=hello modern fs len=15
list=count=1 names=note.txt size=15 dir=1 exists=1
ops=copy=1 move=1 movedSize=15 remove=1 gone=true
attrs=has=true count=4
cleanup=dirGone=true
FS_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_FS_PASS"; else echo "MODERN_FS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
