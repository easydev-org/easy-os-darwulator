# Minimal easyos QEMU system for the ring-3 darwinserver (seL4 ABI):
# init (root task) + darwinserver started from the EASYSVM2 manifest.
# The server declares only own endpoint/reply here; the full capability set
# (IF_FS_OPEN / displayd / input / netd / memd / untypeds) lives in
# crates/darwinserver-easyos/service.ncl for the real zone manifest.
{
  generation = 1,
  services = [
    {
      name = "darwinserver",
      kind = "server",
      provides = [],
      requires = [
        { kind = "own_ep" },
        { kind = "own_reply" },
      ],
    },
  ],
}
