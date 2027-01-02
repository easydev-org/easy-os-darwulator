# easyos QEMU system for the ring-3 darwinserver (seL4 ABI):
#   stored -> imagefsd (IF_FS_OPEN) -> darwinserver
# The disk rootfs holds /dw/guest.macho; darwinserver reads it over the real
# FsSession protocol, parses the Mach-O, and maps it through EasyrtVmm
# (seL4 Frames + Page_Map).
let platformd = import "/home/easy-os-kernel/easy-os-coreland/platformd/service.ncl" in
let memd = import "/home/easy-os-kernel/easy-os-coreland/memd/service.ncl" in
let stored = import "/home/easy-os-kernel/easy-os-coreland/stored/service.ncl" in
let imagefsd = import "/home/easy-os-kernel/easy-os-coreland/imagefsd/service.ncl" in
{
  generation = 1,
  services = [
    platformd.apply {},
    memd.apply { options = { pool_bits = 29 } },
    stored.apply {},
    imagefsd.apply { deps = ["stored"] },
    {
      name = "darwinserver",
      kind = "server",
      provides = [],
      env = [ "DW_P22_OFFLINE=1", "DW_TRASH_DIR=/tmp/dw_trash", "DW_GUEST_EXE=/tmp/dw_modern_sys/ModernSys.app/Contents/MacOS/ModernSys" ],
      # Same capability layout as unixulator/linuxserver (service.ncl):
      #   0 own_ep, 1 own_reply, 2 IF_FS_OPEN, 3 RAM untyped (28 = 256 MiB),
      #   4 RAM untyped #2 (28 = 256 MiB), 5 RAM untyped #3 (27 = 128 MiB,
      #   page-table untyped adopted by easy-alloc), 6 IF_MEMMGR (heap growth).
      requires = [
        { kind = "own_ep" },
        { kind = "own_reply" },
        { kind = "interface", kind_id = 2 },  # IF_FS_OPEN (imagefsd)
        { kind = "untyped", bits = 28 },      # RAM untyped (frames + page tables; 256 MiB)
        { kind = "untyped", bits = 28 },      # second RAM untyped (256 MiB)
        { kind = "untyped", bits = 27 },      # third RAM untyped (128 MiB; page-table untyped for easy-alloc)
        { kind = "interface", kind_id = 21 }, # IF_MEMMGR (memd): heap growth via child untypeds
      ],
    },
  ],
}
