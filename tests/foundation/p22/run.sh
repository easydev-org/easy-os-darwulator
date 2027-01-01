#!/usr/bin/env bash
# Phase 22: Foundation / system framework completeness — NSTimeZone,
# NSISO8601DateFormatter, NSFormatter, NSMeasurement/NSUnit*, NSProgress,
# NSPipe/Process(NSTask) host exec, NSXMLParser (elements/attrs/entities/CDATA/
# malformed), NSHost, NSItemProvider, NSUserActivity, NSPort/NSMachPort,
# NSFileWrapper (serialize/deserialize + disk round-trip), real HTTP through
# NSURLSession (host socket shim + loopback test server: 200/404/JSON/header),
# NSURLCache, NSURLSessionConfiguration, NSURLCredential/ProtectionSpace/
# Challenge, NSKeyedArchiver delegate.
# With DW_P22_OFFLINE=1 (easyos QEMU has no AF_INET and a read-only imagefs)
# the process/HTTP/disk-filewrapper sections report their degraded results and
# the host runs the same flag for comparison.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
if [ "${DW_P22_OFFLINE:-0}" = "1" ]; then
want="$(cat <<'EXP'
tz=UTC 0 ny=-18000 sh=28800 abbr=America/New_York ab=America/New_York bad=true known=9
iso=2024-05-01T00:00:00Z back=1714521600.0 frac=1714521600.25
iso2=2024-05-01 bad=true objc=2024-05-01T00:00:00Z
formatter=true true
measure=m=5000.0 mi=3 f=212.0 kg=91 secs=5400.0 sum=1.5 ha=20000.0 gal=379 eq=true
progress=frac=0.25 fin=true total=30 cancelled=1 handler=true completed=true desc=
pipe=true
process=offline avail=false
xml=ok=true els=<root,<item,</item>,<empty,</empty>,<item,</item>,</root>,done attrs=id=7 texts=hello & world
xmlbad=false err=true els=<a,<b
host=localhost 1 127.0.0.1 10.1.2.3 bad=true
itemprovider=types=1 has=1 not=0 loaded=item data len=3 p3=1
activity=type=com.example.view title=Viewing active=true info=3 persist=activity-com.example.view
ports=mach=mach-4660 m=4660 valid=true msg=0 name=test-port def=NSDefaultLocalPort
filewrapper=dir=true files=2 name=file0 ser=true restored=2 len=5 disk=skip b=skip match=skip
http=offline code=-1
cache=count=1 data=cached status=200 shared=true
config=req=15.0 res=300.0 hdr=1 eph=true
auth=user=alice pw=1 host=example.com port=443 method=NSURLAuthenticationMethodDefault fails=2
archdelegate=set=true data=true count=1
P22_TEST_DONE
EXP
)"
else
want="$(cat <<'EXP'
tz=UTC 0 ny=-18000 sh=28800 abbr=America/New_York ab=America/New_York bad=true known=9
iso=2024-05-01T00:00:00Z back=1714521600.0 frac=1714521600.25
iso2=2024-05-01 bad=true objc=2024-05-01T00:00:00Z
formatter=true true
measure=m=5000.0 mi=3 f=212.0 kg=91 secs=5400.0 sum=1.5 ha=20000.0 gal=379 eq=true
progress=frac=0.25 fin=true total=30 cancelled=1 handler=true completed=true desc=
pipe=true
process=path=/bin/echo args=2 status=0 out=hello process avail=true
xml=ok=true els=<root,<item,</item>,<empty,</empty>,<item,</item>,</root>,done attrs=id=7 texts=hello & world
xmlbad=false err=true els=<a,<b
host=localhost 1 127.0.0.1 10.1.2.3 bad=true
itemprovider=types=1 has=1 not=0 loaded=item data len=3 p3=1
activity=type=com.example.view title=Viewing active=true info=3 persist=activity-com.example.view
ports=mach=mach-4660 m=4660 valid=true msg=0 name=test-port def=NSDefaultLocalPort
filewrapper=dir=true files=2 name=file0 ser=true restored=2 len=5 disk=2 b=beta match=1
http1=data=hello over http status=200 header=p22
http2=status=404 json=ok:true:n:7
https=status=200 hasbody=true
cache=count=1 data=cached status=200 shared=true
config=req=15.0 res=300.0 hdr=1 eph=true
auth=user=alice pw=1 host=example.com port=443 method=NSURLAuthenticationMethodDefault fails=2
archdelegate=set=true data=true count=1
P22_TEST_DONE
EXP
)"
fi
if [ "$out" = "$want" ]; then echo "PHASE22_FOUNDATION_COMPLETE_PASS"; else echo "PHASE22_FOUNDATION_COMPLETE_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
