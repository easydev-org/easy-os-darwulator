//! dw-abi-layout — Darwin (macOS x86_64 / Darwin 25) ABI constants and struct
//! layouts for darwinserver.  Pure data: no host access, no_std friendly.
//!
//! Verified by the ABI gates in `tests/abi/` (host_gate.py / layout gate).
#![no_std]

/// Darwin x86_64 BSD syscall class (`0x2000000 | nr`).
pub const SYS_CLASS_BSD: u32 = 0x2000000;
/// Darwin x86_64 Mach trap class (`0x1000000 | trap`).
pub const SYS_CLASS_MACH: u32 = 0x1000000;

// ---- frequently used BSD syscall numbers (Darwin 25 / macOS 26 x86_64) ----
pub const SYS_EXIT: u32 = 1;
pub const SYS_FORK: u32 = 2;
pub const SYS_READ: u32 = 3;
pub const SYS_WRITE: u32 = 4;
pub const SYS_OPEN: u32 = 5;
pub const SYS_CLOSE: u32 = 6;
pub const SYS_WAIT4: u32 = 7;
pub const SYS_LSEEK: u32 = 199;
pub const SYS_GETPID: u32 = 20;
pub const SYS_GETUID: u32 = 24;
pub const SYS_GETEUID: u32 = 25;
pub const SYS_GETGID: u32 = 47;
pub const SYS_GETEGID: u32 = 48;
pub const SYS_GETPPID: u32 = 39;
pub const SYS_MMAP: u32 = 197;
pub const SYS_MPROTECT: u32 = 74;
pub const SYS_MUNMAP: u32 = 73;
pub const SYS_GETTIMEOFDAY: u32 = 116;
pub const SYS_STAT64: u32 = 338;
pub const SYS_FSTAT64: u32 = 339;
pub const SYS_LSTAT64: u32 = 340;
pub const SYS_GETDIRENTRIES64: u32 = 344;
pub const SYS_GETENTROPY: u32 = 500;
pub const SYS_PROC_INFO: u32 = 336;
pub const SYS_IOCTL: u32 = 54;
pub const SYS_FCNTL: u32 = 92;
pub const SYS_POLL: u32 = 230;
pub const SYS_SELECT: u32 = 93;
pub const SYS_KEVENT: u32 = 363;
pub const SYS_BSDTHREAD_CREATE: u32 = 360;
pub const SYS_BSDTHREAD_TERMINATE: u32 = 361;
pub const SYS_BSDTHREAD_SELF: u32 = 372;
pub const SYS_THREAD_SELFID: u32 = 373;
pub const SYS_MACH_MSG_TRAP: u32 = 0x1000000; // Mach class trap 0
pub const SYS_MACH_ABSOLUTE_TIME: u32 = 0x1000000 | 2;
pub const SYS_MACH_TASK_SELF: u32 = 0x1000000 | 27;
pub const SYS_MACH_THREAD_SELF: u32 = 0x1000000 | 28;
pub const SYS_MACH_REPLY_PORT: u32 = 0x1000000 | 26;

// ---- errno values (Darwin) ----
pub const EPERM: i32 = 1;
pub const ENOENT: i32 = 2;
pub const ESRCH: i32 = 3;
pub const EINTR: i32 = 4;
pub const EIO: i32 = 5;
pub const EBADF: i32 = 9;
pub const EAGAIN: i32 = 35;
pub const ENOMEM: i32 = 12;
pub const EACCES: i32 = 13;
pub const EFAULT: i32 = 14;
pub const EEXIST: i32 = 17;
pub const ENOTDIR: i32 = 20;
pub const EISDIR: i32 = 21;
pub const EINVAL: i32 = 22;
pub const ENOSYS: i32 = 78;
pub const ENOTSUP: i32 = 45;
pub const EPIPE: i32 = 32;
pub const ECONNRESET: i32 = 54;
pub const ETIMEDOUT: i32 = 60;

// ---- open(2) flags (Darwin) ----
pub const O_RDONLY: i32 = 0;
pub const O_WRONLY: i32 = 1;
pub const O_RDWR: i32 = 2;
pub const O_CREAT: i32 = 0x200;
pub const O_TRUNC: i32 = 0x400;
pub const O_APPEND: i32 = 0x8;
pub const O_EXCL: i32 = 0x800;
pub const O_NONBLOCK: i32 = 0x4;
pub const O_CLOEXEC: i32 = 0x1000000;

// ---- mmap(2) flags / prot (Darwin) ----
pub const PROT_NONE: i32 = 0;
pub const PROT_READ: i32 = 1;
pub const PROT_WRITE: i32 = 2;
pub const PROT_EXEC: i32 = 4;
pub const MAP_SHARED: i32 = 1;
pub const MAP_PRIVATE: i32 = 2;
pub const MAP_FIXED: i32 = 0x10;
pub const MAP_ANON: i32 = 0x1000;
pub const MAP_FAILED: usize = usize::MAX;

/// Darwin `struct stat64` (x86_64) — 144 bytes.
pub const STAT64_SIZE: usize = 144;
/// Darwin `struct stat64` field offsets (x86_64).
pub const STAT64_DEV_OFF: usize = 0;
pub const STAT64_MODE_OFF: usize = 4;
pub const STAT64_NLINK_OFF: usize = 6;
pub const STAT64_INO_OFF: usize = 8;
pub const STAT64_UID_OFF: usize = 16;
pub const STAT64_GID_OFF: usize = 20;
pub const STAT64_RDEV_OFF: usize = 24;
pub const STAT64_SIZE_OFF: usize = 96;
pub const STAT64_MTIME_OFF: usize = 48;
