#!/usr/bin/env bash
# P3.4 fs gate: NSFileManager on the host FsSession — mkdir, write/read
# (NSString/NSData), list directory, size/isDirectory/fileExists, copy/move/
# remove, attributes, cleanup.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
TRASH_DIR="$ROOT/tmp/dw-modern-fs-trash"
rm -rf "$TRASH_DIR"
out="$(TZ=UTC DW_TRASH_DIR="$TRASH_DIR" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
write=mkdir=1 w=1 back=hello modern fs len=15
list=count=1 names=note.txt size=15 dir=1 exists=1
ops=copy=1 move=1 movedSize=15 remove=1 gone=true
attrs=has=true count=4
xattr=set=true get=hello-xattr listed=true names=1 remove=true gone=true
trash=moved=true gone=true inTrash=true
cleanup=dirGone=true
FS_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_FS_PASS"; else echo "MODERN_FS_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
# P3.4: FSEvents inotify backend (create/modify/rename/remove + ItemIsFile).
FSE_DIR="$ROOT/tmp/dw-modern-fs-fse"
rm -rf "$FSE_DIR"; mkdir -p "$FSE_DIR"
out2="$(TZ=UTC DW_FSE_DIR="$FSE_DIR" DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/fsevents.macho" 2>/dev/null)"
printf '%s\n' "$out2"
want2="$(cat <<'EXP'
create=1 start=1
events=1 created=1 modified=1 renamed=1 removed=1 isfile=1 last=ok
FSEVENTS_PROBE_DONE
EXP
)"
if [ "$out2" = "$want2" ]; then echo "MODERN_FSEVENTS_PASS"; else echo "MODERN_FSEVENTS_FAIL"; diff <(printf '%s\n' "$want2") <(printf '%s\n' "$out2") || true; exit 1; fi

# P3.4: NSFileCoordinator / NSFilePresenter / NSFileAccessIntent.
out3="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/coord.macho" 2>/dev/null)"
printf '%s\n' "$out3"
want3="$(cat <<'EXP'
coord=registered=true same=true n=1
coord=read=/tmp/dw-coord/doc.txt err=true relinqRead=1
coord=write=/tmp/dw-coord/doc.txt err=true relinqWrite=1
coord=busy=2572 innerRan=false outerErr=true
coord=free=true
coord=move=moved=1 path=/tmp/dw-coord/new.txt
coord=dir=ran=true relinq=1
coord=intents=/tmp/dw-coord/doc.txt /tmp/dw-coord/doc.txt batch=true n=2
coord=opts=1,16
coord=removed=true
COORD_PROBE_DONE
EXP
)"
if [ "$out3" = "$want3" ]; then echo "MODERN_FILECOORD_PASS"; else echo "MODERN_FILECOORD_FAIL"; diff <(printf '%s\n' "$want3") <(printf '%s\n' "$out3") || true; exit 1; fi
