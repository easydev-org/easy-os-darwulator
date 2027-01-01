#!/usr/bin/env bash
# Phase 1: Foundation module (libFoundation.dylib):
#   NSString / NSNumber / NSArray / NSDictionary / NSData / NSURL /
#   NSFileManager / NSDate / NSProcessInfo as Swift `@objc` NSObject subclasses
#   backed by Rust CoreFoundation + host fs/process/time shims.
#   Imported with plain `import Foundation`, called via Swift API + ObjC runtime.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
rm -rf /tmp/dw_foundation_test /tmp/dw_foundation_fh.txt /tmp/dw_foundation_defaults.plist /tmp/dw_stream_file.txt
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../swiftlibs:$HERE}" timeout 20 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
expected="$(cat <<'EXP'
app=42
s=via Foundation module len=21
num=-42 dbl=2.5 isf=0
arr=2 s0=via Foundation module n1=-42
dict=2 answer=42 name=via Foundation module missing=true
data=4 ok=true
url=/usr/local/bin/tool.swift last=tool.swift ext=swift app=file:///usr/local/bin/tool.swift/data.bin
fs=1 1 file io works 13 1 second hello.txt dir=1 exists=1
time=true cmp=1 t42=42.0
proc=true args=true name=true
removed=1 gone=true
json=darw 7 3 2.5 nested=1
jsonOut=true true
badJson=true
null=true
err=7 com.example
fmt=1970-01-01 00:00:00
fh=abcd-efghij off=10
ud=1 1 alice 42
note=1
loop=true timer=1 tick=true
marr=1 5
mdict=0
mdata=5 1 5
set=2 has=1
enum=true
uuid=36 true
ip=3 3 9
bundle=/ true
date=1002.5 2.5 true true
uuidv=16 true
datav=5 [1, 2, 3, 4, 5] true
urlv=/tmp/some/dir/file.txt file.txt txt file:///tmp/some/dir/file.txt/x isFile=true
thread=1
except=NSException
charset=1 0
nf=1234 77
class=NSJSONSerialization
EXP
)"
if [ "$out" = "$expected" ]; then echo "PHASE1_FOUNDATION_PASS"; else echo "PHASE1_FOUNDATION_FAIL"; exit 1; fi
