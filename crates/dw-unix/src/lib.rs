//! dw-unix — Unix/POSIX semantics shared by Darwin-family lators.
//!
//! Same role as unixulator's `ux-unix`: composable modules over the
//! ABI-neutral `easy_abirt` primitives.  Everything Unix-ish (fds, POSIX
//! signals, `/` paths) lives here; Darwin-only policy (Mach ports, BSD syscall
//! numbers, Darwin struct layouts) stays in darwinserver.
#![no_std]
#![allow(unsafe_code)]

extern crate alloc;

pub mod fd;
pub mod path;
pub mod signal;
