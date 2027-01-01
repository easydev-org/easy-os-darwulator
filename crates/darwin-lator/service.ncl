# darwinserver-selftest/service.ncl — declarative manifest for the second
# lator (mirrors unixulator's freebsd-lator service.ncl).
{
  name = "darwinserver-selftest",
  version = "0.1.0",
  kind = "server",
  provides = [],
  requires = [ { kind = "own_ep" }, { kind = "own_reply" } ],
}
