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
    memd.apply { options = { pool_bits = 28 } },
    stored.apply {},
    imagefsd.apply { deps = ["stored"] },
    {
      name = "darwinserver",
      kind = "server",
      provides = [],
      env = [ "DW_P22_OFFLINE=1" ],
      requires = [
        { kind = "own_ep" },
        { kind = "own_reply" },
        { kind = "interface", kind_id = 2 },  # IF_FS_OPEN (imagefsd)
        { kind = "untyped", bits = 27 },      # RAM untyped (frames + page tables; 128 MiB)
        { kind = "untyped", bits = 26 },      # second RAM untyped (64 MiB) for the large dylib set
        { kind = "untyped", bits = 28 },      # third RAM untyped (256 MiB) for the UI dylib set
        { kind = "untyped", bits = 24 },      # page-table untyped for easy-alloc heap growth
        { kind = "interface", kind_id = 21 }, # IF_MEMMGR (memd): heap growth via child untypeds
      ],
    },
  ],
}
