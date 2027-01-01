#!/usr/bin/env bash
# Phase 22b: Combine (Publisher/Subscriber/Subject/PassthroughSubject/
# CurrentValueSubject/Just/Fail/Future/Deferred/operators/sink/cancel/@Published/
# ObservableObject), OSLog (Logger/OSLogMessage privacy/OSLogStore), 
# UniformTypeIdentifiers (UTType catalog/conformance/extensions/MIME),
# UserNotifications (authorization/content/trigger/request/category/actions/
# center add/pending/deliver/respond/delegate), and SwiftUI onReceive with a
# Combine publisher.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
( cd crates/rt && cargo build --release -q 2>/dev/null )
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$HERE/../../swiftlibs:$HERE/..:$HERE/../../ui/libs}" timeout 30 ./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt "$HERE/app.swift.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
subject=mapped=[6, 8] completed=true subs=0
currentvalue=values=["init", "next", "last"] value=last
seq=raw=[1, 2, 3, 4, 5] finished=true compact=[20, 40] prefix=[1, 2] dedup=[1, 2, 3] scan=[1, 3, 6] count=[3]
concrete=just=42 fail=7 merge=[1, 2, 3, 4] zip=["1a", "2b"] comb=["1x", "2x", "2y"] future=99 deferred=55
cancel=got=[1] stored=1
published=observed=[0, 1, 2, 3] final=3 willChange=1
oslog=count=3 info=connected to host port 8080 private=secret <private> error=failed boom type=16
oslog2=cat= total=4
uti=png=public.png img=true text=false swift=public.swift-source src=true jpg=public.jpeg ext=jpg mime=image/png unknown=true custom=false dflt=true
uti2=mime=public.json json=true app=com.apple.application-bundle bundle=true zip=true pdf=true
notif=auth=true status=2 pending=1 delivered=1 presented=["build-1"] responded=["com.apple.UNNotificationDefaultActionIdentifier:build-1"] cats=1 actions=1 title=Build
notif2=suppressed=true presented=2
swiftui=onReceive=hi texts=Base
P22B_TEST_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "PHASE22B_COMBINE_SYSTEM_PASS"; else echo "PHASE22B_COMBINE_SYSTEM_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
