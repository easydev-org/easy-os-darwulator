#!/usr/bin/env bash
# tests/macos_vm/start.sh — boot a real x86 macOS 14 guest under QEMU/KVM (local
# macos-14 image + OpenCore firmware), with a QMP socket for screendump/input
# and slirp user-net so the guest can reach the host at 10.0.2.2.
#
# Prerequisites (pod): /dev/kvm, qemu-system-x86_64, sshpass (optional),
# python3 + PIL for screenshots.
# Inputs (env):
#   MAC_VM_DIR   work dir (default /disks/work/mac14run)
#   MAC_DISK     raw disk image (default: existing $MAC_VM_DIR/disk.raw, else
#                copied sparse from /host-disks-ro/work/bake/m14/work/disk.raw)
#   MAC_FW_DIR   firmware dir (default /host-disks-ro/work/bake/m14/assets)
#   MAC_MEM      guest RAM MiB (default 8192)
#   MAC_QMP_PORT unused; QMP is a unix socket $MAC_VM_DIR/qmp.sock
set -eu
D="${MAC_VM_DIR:-/disks/work/mac14run}"
FW="${MAC_FW_DIR:-/host-disks-ro/work/bake/m14/assets}"
MEM="${MAC_MEM:-8192}"
mkdir -p "$D/share"
if [ ! -f "$D/macos.rom" ]; then
  cp "$FW/macos.rom" "$D/macos.rom"
  cp "$FW/boot.img" "$D/boot.img"
fi
[ -f "$D/vars.fd" ] || cp /host-disks-ro/work/bake/m14/work/macos.vars "$D/vars.fd"
if [ ! -f "$D/disk.raw" ]; then
  src="${MAC_DISK_SRC:-/host-disks-ro/work/bake/m14/work/disk.raw}"
  cp --sparse=always "$src" "$D/disk.raw"
fi
pkill -9 -f "q35,accel=kvm,vmport=off.*$D" 2>/dev/null || true
rm -f "$D/qmp.sock" "$D/serial.log" "$D/qemu.out"
OSK='ourhardworkbythesewordsguardedpleasedontsteal(c)AppleComputerInc'
nohup qemu-system-x86_64 \
  -machine q35,accel=kvm,vmport=off -m "$MEM" \
  -cpu Skylake-Client-v4,vendor=GenuineIntel,vmx=off,-pdpe1gb,+invtsc,+ssse3,+sse4.2,+popcnt,+avx,+avx2,+aes,+fma,+bmi1,+bmi2,+smep,+xsave,+xsaveopt,+xgetbv1,+movbe,+rdrand \
  -smp 4,sockets=1,dies=1,cores=4,threads=1 \
  -drive if=pflash,format=raw,readonly=on,file="$D/macos.rom" \
  -drive if=pflash,format=raw,file="$D/vars.fd" \
  -drive file="$D/boot.img",format=raw,if=none,id=oc -device virtio-blk-pci,drive=oc,bootindex=0 \
  -drive file="$D/disk.raw",format=raw,if=none,id=tgt -device virtio-blk-pci,drive=tgt,bootindex=1 \
  -global ICH9-LPC.disable_s3=1 -global ICH9-LPC.disable_s4=1 -rtc base=utc -smbios type=2 \
  -device qemu-xhci,id=xhci -device usb-tablet,bus=xhci.0 -device usb-kbd,bus=xhci.0 \
  -device virtio-vga \
  -device isa-applesmc,osk="$OSK" \
  -chardev file,id=dbg,path="$D/serial.log" -device isa-serial,chardev=dbg \
  -netdev user,id=net0,hostfwd=tcp:127.0.0.1:2222-:22 -device virtio-net-pci,netdev=net0,mac=52:54:00:56:4d:01 \
  -qmp unix:"$D/qmp.sock",server=on,wait=off -display none \
  >"$D/qemu.out" 2>&1 </dev/null &
echo "macos_vm: launched qemu pid=$! dir=$D"
