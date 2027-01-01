#!/usr/bin/env bash
# Phase 1: extended Foundation APIs — NSString encoding/trimming/casing/prefix,
# base64 (NSData/Data), NSMutableData setLength/appendData, NSMutableArray
# editing/sorting, NSDictionary allValues/objectsForKeys, NSUserDefaults
# registerDefaults/bool/double/dictionaryRepresentation, NSBundle info/path,
# NSFileManager URL helpers, URLComponents.queryItems, NSFileHandle writing,
# NSLock/NSRecursiveLock/NSCondition, NSScanner, NSProcessInfo/NSDate/paths/String.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -f /tmp/dw_fh_write.txt
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 15 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
str1=Hello World|
str2=Hello World Foo
str3=prefix_common_
str4=true true
str5=a:b:c sub=cdef abc
str6=2 hi bool=true false 12.5
b64=SGVsbG8=
b64d=5 72 111 eq=1
b64b=+/8A ign=true bad=true
b64s=3 101
d64=QUJD dsub=[66, 67]
mdata=6 1 4 0
arr1=x-y-z
arr2=2 y,z
arr3=xyzwxyz
marr=c,a,x,y sorted=acxy
arr4=[0, 1, 2] true false
dict=2 true 1 2
dict2=1 0 true
ud=v 1 1 2.5 9 0
ud2=true 4
bundle=org.darwulator.bundle darwulator NSString res=true
fmurl=/tmp 1 /tmp
fmurl2=true mismatch=true
qi=3 q=swift empty=nil
qi2=a=1&b https://example.com/search?a=1&b
fh=3 97 88 89
fh2=89 3
lock=true mylock true true
scan=1 42 1 3.5 1 0 12
scan2=1 3 true true
pi=1 localhost true true
date=3.0 100.0 103.0 1 102.0 true
path=@HOME@ /tmp/ root
swiftstr=Hello,World 3 heLLo true ab 5
EXP
)"
want="${want//@HOME@/${HOME:-/root}}"
if [ "$out" = "$want" ]; then echo "PHASE1_EXTAPI_PASS"; else echo "PHASE1_EXTAPI_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
