#!/usr/bin/env bash
# Offline: run the Apple-SDK probe on the connected macOS VM (easyvm-agent at
# 127.0.0.1:47591) and store its RGBA output as the golden snapshot.
# Not run by the host gate (golden PNG/RGBA is committed).
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
export PATH="/root/work/swift-toolchain/usr/bin:/disks/work/rust/bin:$PATH"
bash "$HERE/build.sh"
API="${VM_AGENT_API:-http://127.0.0.1:47591}"
mkdir -p "$HERE/golden"
python3 "$ROOT/tests/macos_vm/agent.py" put "$HERE/build/apple/probe" /tmp/svprobe 755
curl -s -m 60 -X POST "$API/exec" -d '{"shell":"rm -rf /tmp/svprobe_out; DW_PROBE_OUT=/tmp/svprobe_out /tmp/svprobe"}' > "$HERE/golden/apple_stdout.json"
python3 - "$HERE" "$API" <<'PY'
import base64, json, os, subprocess, sys, urllib.request
here, api = sys.argv[1], sys.argv[2]
out = os.path.join(here, "golden")
os.makedirs(out, exist_ok=True)
names = ["oracle","text","stack","color","gradient","hstack","overlay","title","body","padded","roundrect","list","scroll","nav","tab","sheet","canvas","vstack_align","zstack","gradient_radial","opacity","text_styles","geometry","clip","spacer"]
for n in names:
    req = urllib.request.Request(api + "/get?path=" + "/tmp/svprobe_out/" + n + ".rgba")
    d = json.load(urllib.request.urlopen(req, timeout=20))
    if not d.get("ok"):
        print("get failed", n, d); sys.exit(1)
    open(os.path.join(out, n + ".rgba"), "wb").write(base64.b64decode(d["data_b64"]))
    print("golden", n, os.path.getsize(os.path.join(out, n + ".rgba")))
PY
