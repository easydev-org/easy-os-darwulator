# Minimal easyos QEMU system for the ring-3 darwinserver (seL4 ABI):
# init (root task) + darwinserver started from the EASYSVM2 manifest.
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
