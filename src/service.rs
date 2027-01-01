//! Declarative manifest for darwinserver (seL4 ABI), same shape as
//! unixulator's linuxserver `src/service.rs` / `service.ncl`.
use easy_svc::proto::{IF_DISPLAY_MGR, IF_FS_OPEN, IF_INPUT, IF_MEMMGR, IF_NET_REQ};
use easy_svc::service::{CapDecl, InterfaceDecl, ServiceDecl};

pub const PROVIDES: &[InterfaceDecl] = &[];
pub const REQUIRES: &[CapDecl] = &[
    CapDecl::OwnEndpoint,
    CapDecl::OwnReply,
    CapDecl::Interface(IF_FS_OPEN),
    CapDecl::Untyped(29),
    CapDecl::Interface(IF_DISPLAY_MGR),
    CapDecl::Interface(IF_INPUT),
    CapDecl::Interface(IF_NET_REQ),
    CapDecl::Untyped(28),
    CapDecl::Interface(IF_MEMMGR),
];
pub const SERVICE: ServiceDecl = ServiceDecl::new(b"darwinserver", PROVIDES, REQUIRES);

easy_svc::embed_service!(SERVICE);
