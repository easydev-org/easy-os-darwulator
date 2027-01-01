//! Declarative manifest record for darwinserver-selftest (embedded
//! `.easy_svc_meta`), mirrors unixulator's freebsd-lator/src/service.rs.
use easy_svc::service::{CapDecl, InterfaceDecl, ServiceDecl};
pub const PROVIDES: &[InterfaceDecl] = &[];
pub const REQUIRES: &[CapDecl] = &[CapDecl::OwnEndpoint, CapDecl::OwnReply];
pub const SERVICE: ServiceDecl = ServiceDecl::new(b"darwinserver-selftest", PROVIDES, REQUIRES);
easy_svc::embed_service!(SERVICE);
