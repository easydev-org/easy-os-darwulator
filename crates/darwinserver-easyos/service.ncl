# darwinserver/service.ncl — declarative manifest for the ring-3 Darwin ABI
# server (aligned with unixulator/service.ncl).  Startup capability slots
# (order = requires list, see src/service.rs):
#   0 own request endpoint
#   1 own Reply object
#   2 IF_FS_OPEN      (imagefsd/vfsd session endpoint)
#   3 RAM untyped 29  (512 MiB — guest frames + page tables)
#   4 IF_DISPLAY_MGR  (displayd: framebuffer arena Frame + present)
#   5 IF_INPUT        (virtio-inputd: evdev events)
#   6 IF_NET_REQ      (netd: TCP sockets)
#   7 RAM untyped 28  (256 MiB)
#   8 IF_MEMMGR       (memd: heap growth child untypeds)
let lib = import "/home/easy-os-kernel/easy-os-coreland/easy-nickel/service-lib.ncl" in
lib.mkService {
  name = "darwinserver",
  version = "0.1.0",
  kind = "server",
  provides = [],
  requires_of = fun _opts => [
    { kind = "own_ep" },
    { kind = "own_reply" },
    { kind = "interface", kind_id = 2 },
    { kind = "untyped", bits = 29 },
    { kind = "interface", kind_id = 14 },
    { kind = "interface", kind_id = 9 },
    { kind = "interface", kind_id = 4 },
    { kind = "untyped", bits = 28 },
    { kind = "interface", kind_id = 21 },
  ],
}
