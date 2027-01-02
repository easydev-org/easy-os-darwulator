#!/usr/bin/env bash
# Run every darwulator E2E test in the repo. Requires tests/swiftlibs/ to hold
# the x86_64 slices of libswiftCore.dylib, libswiftSwiftOnoneSupport.dylib
# (and libswift_StringProcessing.dylib + libswift_RegexParser.dylib for the
# plist test). Set DARWULATOR_LIBDIRS to override the directory.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
pass=0; fail=0
for t in \
  cxx/run.sh tier2/run.sh hello/run.sh hello/run_objc.sh hello/run_objc2.sh hello/run_objc3.sh \
  hello/run_print.sh hello/run_rich.sh \
  hello/run_cf.sh hello/run_cf2.sh hello/run_cf3.sh hello/run_cf4.sh \
  hello/run_fmt.sh hello/run_plist.sh hello/run_objcmap.sh hello/run_objcdispatch.sh \
  abi/run.sh text/run.sh kit/run.sh foundation/run.sh foundation/codable/run.sh foundation/values/run.sh foundation/objcbridge/run.sh foundation/notify/run.sh foundation/notifyblock/run.sh foundation/fssession/run.sh foundation/datecal/run.sh foundation/extra/run.sh foundation/imagefs/run.sh foundation/headers/run.sh foundation/locale/run.sh foundation/nscalendar/run.sh foundation/ops/run.sh foundation/predicate/run.sh foundation/style/run.sh foundation/objects/run.sh foundation/regex/run.sh foundation/archives/run.sh foundation/collections/run.sh foundation/urlattr/run.sh foundation/opsdep/run.sh foundation/relfmt/run.sh foundation/attach/run.sh foundation/enhance/run.sh foundation/extapi/run.sh foundation/extapi2/run.sh foundation/extapi3/run.sh foundation/extapi4/run.sh foundation/swiftcast/run.sh foundation/plcodable/run.sh foundation/p22/run.sh foundation/p22b/run.sh foundation/p22c/run.sh foundation/p22d/run.sh foundation/p27g/run.sh foundation/p27h/run.sh foundation/p27i/run.sh ui/run.sh ui/run2.sh ui/run_fb.sh ui/run_input.sh ui/run_p9.sh ui/run_vector_text.sh ui/run_p12.sh ui/run_p12_conc.sh ui/run_p12_conc2.sh ui/run_p12_kvo.sh ui/run_p12_blocks.sh ui/run_p17.sh ui/run_p18.sh ui/run_p19.sh ui/run_p273.sh ui/run_p273b.sh ui/run_p273c.sh ui/run_p273d.sh ui/run_p273e.sh ui/run_p273f.sh ui/run_p21.sh metal/run.sh metal/run_p13.sh metal/run_vk_backend.sh metal/run_p20.sh swiftui_vm/run.sh swiftui_vm/vm_run.sh oracle/run.sh perf/run.sh corpus/run.sh corpus_real/run.sh hostgate/run.sh modern/window/run.sh modern/shell/run.sh modern/dpi/run.sh modern/input/run.sh modern/imaging/run.sh modern/async/run.sh modern/fs/run.sh modern/crypto/run.sh modern/net/run.sh modern/sys/run.sh modern/swiftui/run.sh modern/metal/run.sh modern/corevideo/run.sh modern/quartzcore/run.sh modern/pdf/run.sh modern/xpc/run.sh modern/coretext/run.sh modern/coredata/run.sh modern/media/run.sh modern/ml/run.sh modern/coreimage/run.sh modern/webkit/run.sh
do
  out="$("$HERE/$t" 2>/dev/null | tail -1)"
  printf '%-32s %s\n' "$t" "$out"
  case "$out" in *_PASS) pass=$((pass+1));; *) fail=$((fail+1));; esac
done
if [ "${EASYOS_TESTS:-0}" = "1" ] && [ -f "$HERE/easyos_qemu/matrix.sh" ]; then
  out="$("$HERE/easyos_qemu/matrix.sh" 2>/dev/null | tail -1)"
  printf '%-32s %s\n' "easyos_qemu/matrix.sh" "$out"
  case "$out" in *" 0 failed") pass=$((pass+1));; *) fail=$((fail+1));; esac
  if [ -f "$HERE/easyos_qemu/run_ring3.sh" ]; then
    out="$("$HERE/easyos_qemu/run_ring3.sh" 2>/dev/null | tail -1)"
    printf '%-32s %s\n' "easyos_qemu/run_ring3.sh" "$out"
    case "$out" in *_PASS) pass=$((pass+1));; *) fail=$((fail+1));; esac
  fi
  if [ -f "$HERE/easyos_qemu/run_desktop_fb.sh" ]; then
    out="$("$HERE/easyos_qemu/run_desktop_fb.sh" 2>/dev/null | tail -1)"
    printf '%-32s %s\n' "easyos_qemu/run_desktop_fb.sh" "$out"
    case "$out" in *_PASS) pass=$((pass+1));; *) fail=$((fail+1));; esac
  fi
  if [ -f "$HERE/easyos_qemu/run_sel4_abi.sh" ]; then
    out="$("$HERE/easyos_qemu/run_sel4_abi.sh" 2>/dev/null | tail -1)"
    printf "%-32s %s\n" "easyos_qemu/run_sel4_abi.sh" "$out"
    case "$out" in *_PASS) pass=$((pass+1));; *) fail=$((fail+1));; esac
  fi
fi
# easyos QEMU gate: ring-3 darwinserver (no_std) + darwin-lator in easyos
if [ -x "$HERE/easyos_qemu/run_qemu_darwin.sh" ] || [ -f "$HERE/easyos_qemu/run_qemu_darwin.sh" ]; then
  out="$(bash "$HERE/easyos_qemu/run_qemu_darwin.sh" 2>/dev/null | tail -1)"
  printf '%-32s %s\n' "easyos_qemu/run_qemu_darwin" "$out"
  case "$out" in *PASS*) pass=$((pass+1));; *) fail=$((fail+1));; esac
  # full Foundation app probe (fs/json/runloop/timer/set/uuid/bundle/...)
  out="$(DW_EASYOS_SWIFT=1 DW_EASYOS_FOUNDATION=1 DW_EASYOS_FOUNDATION_APP=1 QEMU_TIMEOUT=90 QEMU_OUT="${TMPDIR:-/tmp}/dw_qemu_fapp" bash "$HERE/easyos_qemu/run_qemu_darwin.sh" 2>/dev/null | tail -1)"
  printf '%-32s %s\n' "easyos_qemu/run_qemu_darwin_foundation_app" "$out"
  case "$out" in *PASS*) pass=$((pass+1));; *) fail=$((fail+1));; esac
fi
# easyos QEMU Swift gate: real libswiftCore + print.swift.macho in-process
if [ -f "$HERE/easyos_qemu/run_qemu_darwin.sh" ]; then
  out="$(DW_EASYOS_SWIFT=1 QEMU_OUT="${TMPDIR:-/tmp}/dw_qemu_swift" bash "$HERE/easyos_qemu/run_qemu_darwin.sh" 2>/dev/null | tail -1)"
  printf '%-32s %s\n' "easyos_qemu/run_qemu_darwin_swift" "$out"
  case "$out" in *PASS*) pass=$((pass+1));; *) fail=$((fail+1));; esac
  # Foundation headers probe (libFoundation + Combine/Concurrency/... in QEMU)
  out="$(DW_EASYOS_SWIFT=1 DW_EASYOS_FOUNDATION=1 QEMU_OUT="${TMPDIR:-/tmp}/dw_qemu_fnd" bash "$HERE/easyos_qemu/run_qemu_darwin.sh" 2>/dev/null | tail -1)"
  printf '%-32s %s\n' "easyos_qemu/run_qemu_darwin_foundation" "$out"
  case "$out" in *PASS*) pass=$((pass+1));; *) fail=$((fail+1));; esac
  # Batch of Foundation probes (nscalendar/locale/datecal/extapi4/urlattr/notify/
  # swiftcast/values/codable) run in QEMU and compared with the host expectations.
  if [ -f "$HERE/easyos_qemu/run_foundation_probes.sh" ]; then
    NONUI="nscalendar locale datecal extapi2 extapi3 extapi4 urlattr notify swiftcast values codable notifyblock predicate collections relfmt extra enhance attach opsdep objects ops"
    out="$(PROBE_TIMEOUT=90 bash "$HERE/easyos_qemu/run_foundation_probes.sh" $NONUI 2>/dev/null | tail -1)"
    printf '%-32s %s\n' "easyos_qemu/run_qemu_foundation_probes" "$out"
    case "$out" in *PASS*) pass=$((pass+1));; *) fail=$((fail+1));; esac
    out="$(PROBE_TIMEOUT=180 bash "$HERE/easyos_qemu/run_foundation_probes.sh" p22 p22b p22c p22d p27g p27h plcodable archives 2>/dev/null | tail -1)"
    printf '%-32s %s\n' "easyos_qemu/run_qemu_foundation_probes_ui" "$out"
    case "$out" in *PASS*) pass=$((pass+1));; *) fail=$((fail+1));; esac
  fi
  if [ -f "$HERE/easyos_qemu/run_modern_probe.sh" ]; then
    MODERN_UI_LIBS="libImageIO.dylib libCoreServices.dylib libSecurity.dylib libCFNetwork.dylib libCoreData.dylib"
    out="$(QEMU_TIMEOUT=150 bash "$HERE/easyos_qemu/run_modern_probe.sh" corevideo libCoreVideo.dylib 2>/dev/null | tail -1)"
    printf '%-32s %s\n' "easyos_qemu/run_qemu_modern_corevideo" "$out"
    case "$out" in *PASS*) pass=$((pass+1));; *) fail=$((fail+1));; esac
    for m in window quartzcore dpi async fs sys; do
      out="$(QEMU_TIMEOUT=180 bash "$HERE/easyos_qemu/run_modern_probe.sh" "$m" $MODERN_UI_LIBS 2>/dev/null | tail -1)"
      printf '%-32s %s\n' "easyos_qemu/run_qemu_modern_$m" "$out"
      case "$out" in *PASS*) pass=$((pass+1));; *) fail=$((fail+1));; esac
    done
  fi
fi
echo "summary: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
