# Minimal easyos QEMU system for the ring-3 darwinserver + the second lator
# (darwinserver-selftest, mirrors unixulator's freebsd-lator): init (root
# task) + both servers started from the EASYSVM2 manifest.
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
    {
      name = "darwinserver-selftest",
      kind = "server",
      provides = [],
      requires = [
        { kind = "own_ep" },
        { kind = "own_reply" },
      ],
    },
  ],
}
