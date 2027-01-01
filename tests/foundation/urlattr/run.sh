#!/usr/bin/env bash
# Phase 1: NSURL/URL relative+standardized URL resolution (CFURL standardized,
# scheme, path, query, fragment, path components, deleting/appending path
# extensions, resolving symlinks) + NSAttributedString attribute APIs (runs,
# add/set/remove attributes, effective ranges, insert/delete/replace with
# attribute shifting) + NSFileManager richer API (attributes NSError out with
# NSFilePath userInfo, subpaths/enumerator, cwd/chdir, createFile, replaceItem
# backup).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -rf /tmp/dw_fm_test2
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
u1=file:///a/c/d.txt /a/c/d.txt
urlstd=/a/c/d.txt /a/c/d.txt
https=https://example.com:8080/x/y?q=1#frag scheme=https path=/x/y q=q=1 frag=frag
parts=3 b del=/a/b/a/b/file ext=/a/b/file.txt.md
struct=/tmp/y/z /tmp/x/../y/. tmp|x|..|y|.|z file
hex=/b
as1=hello world 11 red bold true
as2=2 0,5
as3=red blue font=true
as4=true red 3
as5=helloXX world bold bold
as6=hello world 11
as7=aZZZc v v
fm1=3 NSFileTypeRegular true 420 true
fm2=true 260 NSCocoaErrorDomain
fm3=260 /tmp/dw_fm_test2/nope
fm4=3 a.txt,sub,sub/b.txt
fm5=3 1 /tmp/dw_fm_test2 1
fm6=true 1 1
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE1_URLATTR_PASS"; else echo "PHASE1_URLATTR_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
