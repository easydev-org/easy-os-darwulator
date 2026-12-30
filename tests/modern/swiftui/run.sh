#!/usr/bin/env bash
# P2.2 SwiftUI depth gate: _SwiftUIRenderer view tree (VStack/HStack/Text/
# Image/Button + padding/background/foregroundColor), Binding round trip,
# ObservableObject + @Published.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
out="$(TZ=UTC DARWULATOR_LIBDIRS="${DARWULATOR_LIBDIRS:-$ROOT/tests/swiftlibs:$ROOT/tests/foundation:$ROOT/tests/ui/libs:$ROOT/tests/tier2:$ROOT/tests/cxx}" timeout 20 ./target/release/darwulator-rt "$HERE/probe.macho" 2>/dev/null)"
printf '%s\n' "$out"
want="$(cat <<'EXP'
render=root=true frames=1 kind=Modified
frame=w=100 h=117
binding=value=5 count=5
observed=name=updated
SWIFTUI_PROBE_DONE
EXP
)"
if [ "$out" = "$want" ]; then echo "MODERN_SWIFTUI_PASS"; else echo "MODERN_SWIFTUI_FAIL"; diff <(printf '%s\n' "$want") <(printf '%s\n' "$out") || true; exit 1; fi
