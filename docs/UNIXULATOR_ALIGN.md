# darwulator 对齐 unixulator / coreland / kernel 架构（2026-01-01）

> 依据：`easydev-org/easy-os-kernel`（branch `main`，seL4 ABI + `easyrt`）、
> `easydev-org/easy-os-coreland`（branch `main`：`easy-svc` / `easy-abirt` /
> `easy-alloc` / `init` / `displayd` / `vfsd` / `timerd` / `consoled` / `netd` /
> `zoned` / `memd`）、`easydev-org/unixulator`（`linuxserver`，ring-3 Linux ABI
> server）、`easydev-org/easy-os-userland`（Wayland compositor / manifest 约定）。
>
> 目标：darwulator 从“Linux 宿主上的用户态兼容层 + 一个遗留的 easyrt 试验后端”
> 改造为 **easyos ring-5 用户态 ABI server（`darwinserver`）**，结构、编译目标、
> 服务接入方式与 unixulator 完全一致；测试一律在 QEMU 启动的 easyos 内跑。

---

## 1. 三层定位（与 coreland / unixulator 一致）

```
ring 0  easy-os-kernel (seL4 机制)        caps / VSpace / TCB / IPC / Untyped / Page_Map
ring 4  easy-os-coreland                  init + drivers + stored/vfsd/imagefsd/minixfsd/sqfsd
                                          + netd + displayd + timerd/consoled/named/memd/zoned
ring 5  ABI servers (userland)            linuxserver (unixulator) / darwinserver (本仓库)
                                          + compositors / zone managers
app     guest Mach-O (macOS x86_64)       Rectangle / KeyCastr / Swift 测试程序
```

- **darwulator 在 easyos 上只有一个 ring-5 进程：`darwinserver`**。它拥有全部
  Darwin 用户态状态（Mach-O 加载、地址空间、线程、fd/port 表、syscall 语义、
  WindowServer 状态），只通过 seL4 机制原语（`easyrt`）+ coreland 服务端点
  （`easy-svc`）与外界交互。
- **不再有内核改动**：像 unixulator 一样，Darwin 语义全部在 ring 3 实现；
  seL4 只提供 cap/VSpace/TCB/Endpoint/Notification。
- **不再以 Linux 宿主作为验收路径**：`darwulator-rt`（base-linux runner）降级
  为纯开发辅助（仅用于快速迭代 Swift/ObjC dylib 的语义调试），**所有门禁/回归
  一律在 `qemu-system-x86_64` 启动的 easyos（kernel.elf + coreland init +
  manifest）内运行**。

## 2. 编译边界：哪些代码用 nostd / no_std，哪些保留原 ABI

关键区分不是“Rust 还是 Swift”，而是 **代码运行在哪里**：

### A. 运行在 easyos ring-3 进程内 → `no_std`，编到 `x86_64-unknown-none`

这些 crate/文件是 **内核兼容层（ABI server）**，必须：
`#![no_std]` + `#![no_main]`（bin）+ `easyrt::easy_entry!(main)` +
`easy-svc`（session/startup/caps/ipc）+ `easy-abirt`（GuestBackend/Personality/
mem/ctx/fault）+ `easy-alloc`（`#[global_allocator]`，`alloc` crate 可用，**没有
std**：没有 `std::fs` / `std::process` / `std::env` / `std::io` / `std::sync::Mutex`
（用 `easy_abirt::sync` 或 `easy-svc` 自带的锁）），链接参数与 unixulator 相同：

```toml
# .cargo/config.toml
[build]
target = "x86_64-unknown-none"
[target.x86_64-unknown-none]
rustflags = [
  "-C","panic=abort", "-C","relocation-model=pic", "-C","opt-level=2",
  "-C","debuginfo=0", "-C","link-arg=-nostdlib", "-C","link-arg=-static",
  "-C","link-arg=-no-pie", "-C","link-arg=--image-base=0x8000000000",
  "-C","link-arg=--build-id=none",
]
```

| crate（目标） | 现状 | 目标形态 | 说明 |
|---|---|---|---|
| `crates/loader` | 已无 `std::`（仅 `hostsys`） | 保持 no_std | Mach-O 解析/段映射/chained fixups；纯数据逻辑，加 `#![no_std]` + `extern crate alloc` |
| `crates/dyld` | 已无 `std::`（`VmmHost`/`Host` trait） | 保持 no_std | dylib 图/fixups/初始化器；`LinuxHost` 移出（或 `#[cfg(feature="host")]`），easyos 用 `VmmHost + EasyrtVmm` |
| `crates/hostsys` | 目前是 `std` 宿主抽象 | **拆两个后端** | `easyos` 后端（默认，`easyrt`/`easy-svc` 实现：fs→FsSession、time→timerd、console→consoled/`debug_put_char`、net→netd、proc→init/zoned）；`linux` 后端仅 dev-only（`--features host-dev`） |
| `crates/libsystem` | 154 处 `std::`（`Vec`/`String`/`HashMap`/`std::fs`/`std::sync`） | **no_std 化** | 把 `std::` 换成 `alloc::`/`core::`；`std::fs` 改走 `hostsys`（FsSession）；`std::sync::Mutex` 改 `easy_abirt::sync::Mutex` 或 spinlock；`libc_extra` 里 `std::os::unix` 等宿主依赖移入 `host-dev` 模块 |
| `crates/objc` | 9 处 `std::` | no_std 化 | class registry / msgSend / ARC；`HashMap` → `alloc::collections::BTreeMap` 或自建表 |
| `crates/corefoundation` | 159 处 `std::` | no_std 化 | CFString/Array/Dictionary/...；`std::sync` → spinlock，`std::collections` → `alloc::collections` |
| `crates/darwinserver` | 现在是 `std` bin + 旧 `easyrt`（`sel4-align` 分支）+ 旧 `easy-os-servers` | **重写为 no_std ring-3 server** | 入口 `#![no_std] #![no_main]` + `easyrt::easy_entry!(main)` + `easy-svc` + `easy-abirt`；`src/service.rs` + `service.ncl`；通过 `easy_svc::startup` 读 cap；`console_write` 打串口日志 |
| `crates/rt`（`darwulator-rt`） | `std` base-linux runner | **dev-only**（不进门禁） | 保留作本机快速调试；CI/验收不再使用 |
| `crates/objc`/`libsystem` 中仅宿主用的 shim（`dlopen` 宿主库、`std::process::Command`） | 存在 | 移到 `host-dev` feature | easyos 上用 `easy-svc` 的 net/fs/display 替代 |

### B. 运行在 guest（Mach-O 用户态）里 / 被 guest 动态链接 → 保留原 ABI

这些是 **Apple ABI 的框架实现**，必须继续用 `x86_64-apple-macosx26.0` +
`swiftc`/`clang` + `ld64.lld` 编译为 **Mach-O dylib / .swiftmodule**，由
`darwinserver` 里的 `loader`/`dyld` 加载进 guest 地址空间（它们不跑在
easyos ring-3 上，而是跑在 guest 的 ring-3 里，通过 syscall 陷入 darwinserver）：

- `swift/Foundation`、`swift/AppKit`、`swift/SwiftUI`、`swift/Combine`、
  `swift/Observation`、`swift/CoreGraphics`、`swift/CoreText`、`swift/QuartzCore`、
  `swift/Metal`、`swift/CoreImage`、`swift/AVFoundation`、`swift/AVFAudio`、
  `swift/CoreData`、`swift/WebKit`、`swift/CoreML`、`swift/Vision`、
  `swift/Security`、`swift/CryptoKit`、`swift/ServiceManagement`、`swift/ImageIO`、
  `swift/PDFKit`、`swift/Network`/`CFNetwork`、`swift/OSLog`、
  `swift/UniformTypeIdentifiers`、`swift/UserNotifications`、`swift/Dispatch`、
  `swift/ObjectiveC`、`swift/CoreVideo`、`swift/IOSurface`、`swift/CoreAudio` 等
  （**全部保持原样：Swift/ObjC 源码，`swift/build_ui.sh` / `build_tier2.sh` 构建**）。
- 它们依赖的宿主符号（`dw_fs_*`、`dw_objc_msg*`、`objc_msgSend` 等）由
  `darwinserver` 的 `host_symbols()` 表解析到 **no_std 的 `libsystem`/`objc`/
  `corefoundation` 实现**——即 A 部分的 crate 同时是 guest 的“宿主 libc/运行时”。
- `third_party/`（duktape、Swift 工具链、SDK 头文件等）与 `swift/*.sh` 构建脚本、
  `tools/sdkgen` 等 **宿主工具** 继续用宿主 ABI（Linux x86_64 / shell / python）。

### C. 测试夹具（guest 程序）→ 保留 Apple ABI（Mach-O）

`tests/**` 里用 `swiftc -target x86_64-apple-macosx26.0` 或
`clang -target x86_64-apple-macosx26.0` 编出的 `.macho` 仍是 **guest 二进制**，
必须保持 Apple ABI（它们是被 darwinserver 加载的“被兼容对象”，不是服务器代码）。
测试的 **运行器** 从 Linux 宿主改为 QEMU easyos 内的 `darwinserver`。

## 3. darwinserver 的 unixulator 化结构

对照 unixulator：

| unixulator | darwulator（目标） |
|---|---|
| `src/main.rs`（`#![no_std] #![no_main]`，`e::easy_entry!(main)`，7683 行） | `crates/darwinserver/src/main.rs`（no_std，`easy_entry!`）：fault endpoint 循环 + `easy_abirt` 事件循环，分派 Darwin syscall / page fault / Mach trap |
| `src/service.rs`（`ServiceDecl` + `embed_service!`） | `crates/darwinserver/src/service.rs`：`PROVIDES = []`，`REQUIRES = [OwnEndpoint, OwnReply, Interface(IF_FS_OPEN), Untyped(29), Interface(IF_DISPLAY_MGR), Interface(IF_INPUT), Interface(IF_NET_REQ), Interface(IF_MEMMGR), ...]` |
| `service.ncl`（Nickel manifest） | `crates/darwinserver/service.ncl`（同名结构，`lib.mkService { name = "darwinserver", ... }`） |
| `src/abi.rs`（Linux syscall 表/常量） | `crates/darwinserver/src/abi.rs`（Darwin BSD syscall 表/常量 + Mach trap 表 + `struct stat`/dirent 等 Apple 布局） |
| `src/vfs_mod.rs`（imagefs lower + overlay） | `crates/darwinserver/src/vfs.rs`：`easy-svc` FsSession 客户端 + VFS 合成（rootfs 来自 imagefsd/vfsd） |
| `src/drm_virt.rs`（DRM/fb0 虚拟化） | `crates/darwinserver/src/display.rs`：`displayd` arena Frame + damage/present；guest 的 WindowServer 用 winsrv 合成后 present |
| `crates/hostsys`（`EasyOsHostSys`） | 同名 crate：easyos 后端（`easyrt`/`easy-svc`），保留 `LinuxHostSys` 仅 `host-dev` |
| `crates/abi-layout` / `crates/ux-unix` | `crates/abi-layout`（Darwin 结构体布局）+ 可复用 `easy-abirt`/`easy-svc`（Darwin 不需要另建 unix 层，直接 `easy_abirt`） |
| `.cargo/config.toml`（`x86_64-unknown-none`，image base `0x8000000000`） | 同（新增，放 `crates/darwinserver/.cargo/config.toml` 或 workspace 根） |
| `easy-abirt::Personality` | `impl easy_abirt::Personality for Darwin`：`State = Vec<DwProc>`（guest 进程/线程表），`syscall` → Darwin BSD/Mach 分派，`fault` → `vma_fault_action` |
| `easy-abirt::mem`（VMA/Page/Frame/FCACHE/ELF64） | 复用；Mach-O 加载仍用 `loader`/`dyld`，`GuestBackend` 接 `EasyrtVmm` |
| `easy-svc::fs::FsClient` | guest 的 `NSFileManager`/`open`/`stat` 等落到 FsSession |
| `easy-svc::display` / `displayd` | guest 的 framebuffer/窗口系统 present 到 displayd |
| `easy-svc::net` / `netd` | guest 的 socket 落到 netd |
| `easy-svc::timer` / `timerd` | `mach_absolute_time`/`nanosleep`/`Task.sleep` 的时钟与等待 |
| `easy-svc::startup` | `startup_argv`/`startup_env`（如 `ZONE_FS_ROOT`、`DW_LIBDIRS`） |
| `easy_svc::session::serve` | darwinserver 的控制端点（IF_DARWIN 或 init 的 `IF_INIT_CTL`）用于探针/zone manager 查询状态 |

## 4. 迁移步骤（建议顺序）

1. **P0 — no_std 编译面**：给 `loader`/`dyld`/`libsystem`/`objc`/`corefoundation`/
   `hostsys` 加 `#![no_std]` + `alloc`；把 `std::fs`/`std::process`/`std::sync`/
   `std::collections` 替换为 `hostsys`/`easy_abirt`/`alloc` 版本；`hostsys` 拆
   `easyos`（默认）与 `host-dev` 两个后端。验收：`cargo build --target
   x86_64-unknown-none -p darwulator-{loader,dyld,libsystem,objc,corefoundation,hostsys}`。
2. **P1 — darwinserver 重写为 ring-3 server**：`#![no_std] #![no_main]` +
   `easyrt::easy_entry!(main)` + `easy-svc::session` + `easy_abirt`；fault
   endpoint 循环（`create_endpoint` / `TCB_SetFaultEndpoint` / `TCB_ReadRegs` /
   `TCB_WriteRegs` / `SYS_REPLY`）；替换 `easyrt` 依赖到
   `easy-os-kernel@main`，`easy-svc` 依赖到 `easy-os-coreland@main`；
   `service.rs` + `service.ncl`；去掉所有 `std::`/`std::process::exit`。
3. **P2 — QEMU 测试基座**：把 `tests/easyos_qemu/*` 迁到
   `easy-os-kernel@main`（seL4 ABI）+ `easy-os-coreland`（`init` + `easy-manifests`
   + `EASYSVM2` manifest + `virtio-blkd`/`virtio-gpud`/`virtio-netd` +
   `stored`/`imagefsd`/`vfsd`/`displayd`/`timerd`/`consoled`/`named`/`memd`）；
   参考 `coreland/tests/run_qemu.sh` 的启动方式（`-machine microvm -initrd
   elfs/init -kernel kernel.elf`，manifest 由 `easy-manifests` 从 `service.ncl`
   生成）。**删除/停用 host 上的 `tests/run_all.sh` 作为验收路径**，改为
   `tests/easyos_qemu/run_all_qemu.sh`：QEMU 里跑每个 modern 探针（guest Mach-O
   经 darwinserver），以串口日志标记判定 PASS/FAIL。
4. **P3 — 能力接入**：`FsSession`（imagefsd/vfsd）→ guest 文件系统；`displayd`
   arena → winsrv 合成 present；`virtio-inputd` → evdev 输入；`netd` → socket；
   `timerd` → 时钟/睡眠；`memd` → guest 内存增长；`zoned`/`init` → 服务生命周期。
5. **P4 — 移除遗留**：`crates/rt` 标为 dev-only；`tests/easyos_qemu/ring3_*.rs`
   与旧 `easyrt`/`imagefs_rs`/`easy-os-servers` 引用删除；`docs/COMPATIBILITY.md`
   的 easyos 状态从“PARTIAL”更新为 QEMU 实测结果。

## 5. 测试策略（一律 QEMU easyos）

- **唯一验收入口**：`bash tests/easyos_qemu/run_all_qemu.sh`（或 `matrix.sh`）：
  1. 构建 kernel（`easy-os-kernel/build.sh`，`EASYOS_UP=1` 可选）；
  2. 构建 coreland 服务 + `init` + `easy-manifests`（`easy-os-coreland`）；
  3. 构建 `darwinserver`（`x86_64-unknown-none`）与 guest Mach-O 探针（Apple
     ABI，仍用 `swiftc`/`clang` + `ld64.lld`）；
  4. 用 `easy-manifests` 从 `service.ncl` 生成 `EASYSVM2` manifest + 磁盘
     （`stored`/`imagefsd`/`vfsd` 的 rootfs 里放 guest Mach-O、Swift 运行时
     dylib 与探针依赖）；
  5. `qemu-system-x86_64 -machine microvm,pcie=on,accel=kvm -cpu host -m 1G
     -nographic -no-reboot -initrd elfs/init -kernel kernel.elf -drive ...
     -device virtio-blk-device -device virtio-gpu-device -device virtio-net-device`；
  6. 在串口日志里找每个探针的 PASS 标记（`MODERN_*_PASS`、`PHASE*_PASS`），
     汇总 `summary: N passed, M failed` + `EASYOS_QEMU_MATRIX_PASS`。
- **host 上只保留**：编译（`swiftc`/`clang`/`cargo build --target
  x86_64-unknown-none`）、静态检查（`host_gate.py` 等）、生成测试输入文件。
  **任何“运行测试”的脚本都不再直接跑 `./target/release/darwulator-rt`**。
- 现有 `tests/run_all.sh` 里 111 个 host 用例：按“探针逻辑不变、运行器改为
  QEMU”迁移；可先在 QEMU 内跑一个 `darwinserver` 内建的 `selftest` 子命令，
  再逐个跑 Mach-O 探针（复用现有 `tests/modern/*/probe.macho`，通过 rootfs
  放进 guest）。

---

## 6. 已落地的 unixulator 布局（2026-01-01，commit 见 git log）

根目录现在与 `unixulator` 同形：

```
Cargo.toml            package darwinserver（[[bin]] darwinserver）+ [workspace]
                      members = crates/{abi-layout,hostsys}；
                      ux-unix 直接 git 依赖 unixulator（不复制）
.cargo/config.toml    x86_64-unknown-none，-nostdlib -static -no-pie
                      --image-base=0x8000000000（与 unixulator 完全一致）
src/main.rs           #![no_std] #![no_main] easyrt::easy_entry!(main)，
                      easy_svc::startup::cap_slot + session::serve（IF_DARWIN
                      控制端点 OP_PING/OP_INFO/OP_STOP），easy_alloc
src/service.rs        ServiceDecl + embed_service!（name "darwinserver"）
service.ncl           Nickel manifest（own_ep/own_reply/IF_FS_OPEN/untyped
                      29/28/IF_DISPLAY_MGR/IF_INPUT/IF_NET_REQ/IF_MEMMGR）
crates/abi-layout     dw-abi-layout：Darwin x86_64 syscall 号/errno/open/mmap
                      flags/struct stat64 偏移（纯数据，no_std）
crates/hostsys        dw-hostsys：easyos 后端（easyrt console/clock；FsSession/
                      timerd/netd/displayd 接入点），no_std，host_gate 唯一豁免
（复用）ux-unix        FdTable（easy_abirt::HandleTable 上的 Unix fd 规则）、
                      SignalState（pending/handler）、path::norm_path/parent/join
                      —— 直接依赖 unixulator 的共享 crate（git 依赖），
                      不再在本仓库复制 dw-unix
src/main.rs           DarwinPersonality（impl easy_abirt::Personality over
                      Vec<DwProc>）+ selftest（在 darwinserver 启动时运行，
                      打印 DARWIN_LATOR_OK）；darwin-lator 作为独立 crate 已
                      删除：darwulator 只有 Darwin 一个目标，没有第二个
                      lator 需要验证（unixulator 的 freebsd-lator 是为了
                      验证多 lator 共享层，对 darwulator 无对应物）
crates/rt             宿主 dev 运行时（base-linux，独立 [workspace]，
                      .cargo/config.toml = x86_64-unknown-linux-gnu）
crates/hostsys-host   原 darwulator-hostsys（LinuxHostSys，dev 用）
crates/{loader,dyld,libsystem,objc,corefoundation,darwinserver}
                      原 host 侧 crate，各自独立 [workspace]（逐步 no_std 化）
```

**构建**

```sh
# ring-3 server（easyos no_std）—— 与 unixulator 相同：在仓库根 cargo build
export PATH=/home/easy-os-kernel/.rustup/toolchains/stable-x86_64-unknown-linux-gnu/bin:$PATH
cargo build --release                 # -> target/x86_64-unknown-none/release/darwinserver
                                      #    + darwinserver-selftest
# 宿主 dev 运行时（仅开发/调试；不是验收路径）
( cd crates/rt && cargo build --release )
#   -> crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt
```

**QEMU 门禁**：`tests/easyos_qemu/run_qemu_darwin.sh`（已接入
`tests/run_all.sh` 末尾，输出 `PHASE_QEMU_DARWINSERVER_PASS`）：
`cargo build --release` → `easy-manifests` 生成 `EASYSVM2` 磁盘（服务 = `darwinserver`，其启动时自检并打印 `DARWIN_LATOR_OK`）→ QEMU/KVM microvm 启动
`easy-os-kernel/build/kernel.elf` + coreland `init` → 串口日志断言
`DARWINSERVER_EASYOS_OK` 与 `DARWIN_LATOR_OK`。

**实测串口**：
```
[init] spawned darwinserver
[init] spawned darwinserver-selftest
[darwinserver] easyos ring-3 Darwin ABI server up
[darwinserver] caps=2 ep=16 reply=17
DARWINSERVER_EASYOS_OK
```

**host gate**：`tools/host_gate.py` 只扫描 ring-3 server 的 `src/` 与 `crates/abi-layout`
（`crates/hostsys` 豁免），当前
计数全 0（`HOST_GATE_PASS extern_c=0 std_fs=0 ...`）；`tests/abi/host_gate.py`
是同一门禁的 unixulator 版（同一基线文件）。

**测试脚本改动**：所有 `tests/**` 的 host dev 运行器路径从
`./target/release/darwulator-rt` 改为
`./crates/rt/target/x86_64-unknown-linux-gnu/release/darwulator-rt`，构建
改为 `( cd crates/rt && cargo build --release -q )`（root workspace 现在只
编 no_std 服务器）。

**下一步（未完成）**：把 `crates/{loader,dyld,libsystem,objc,corefoundation}`
去 `std` 并接入 `src/main.rs` 的 Darwin personality（Mach-O 加载 →
`easy_abirt::mem`/`GuestBackend`）；`crates/darwinserver`（旧 host 版）删除；
所有 `tests/modern/*` 的 host 运行改为 QEMU 内运行。

## 7. 第二批：loader / dyld no_std 化并接入根 darwinserver（2026-01-01）

- `crates/loader`：`#![no_std]` + `extern crate alloc`；`HashMap`→`BTreeMap`
  别名、`RefCell`→`core::cell`、`thread_local!`→`SpinLock` 保护的静态表；
  宿主 `mmap/mprotect/memcpy` 收进 `host-mem` feature（默认开，供 host-dev），
  no_std 构建用 `--no-default-features`，此时 `map_image` 返回失败（guest
  映射由 `dyld::VmmHost + EasyrtVmm` 负责）。
- `crates/dyld`：`#![cfg_attr(not(feature="host-dev"), no_std)]`；`Path/PathBuf`
  换成字符串工具（`base_name`/`path_parent`/`path_join`）；`std::env` 收进
  `host-env`；`LinuxHost`/`LinuxVmm` 收进 `host-dev`；`catch_unwind` 去掉；
  `VmmHost` 增加 `with_dirs` 与全局 `set_fs_reader(fn(&str)->Option<Vec<u8>>)`
  hook（服务器从 FsSession/rootfs 读 dylib）。
- 根 `Cargo.toml` 直接依赖 `darwulator-loader`（`default-features=false`）与
  `darwulator-dyld`（`default-features=false`）；`src/main.rs` 的启动自检
  现在也解析一个最小 Mach-O 头（`loader::parse`、坏 magic 被拒）并验证
  `dyld::framework_alias`（Foundation / CryptoKit）。
- 旧 host 版 `crates/darwinserver` 删除（`vmm.rs`/`fsproto.rs` 的 easyrt
  Vmm 将在后续并入根 `src/`）。
- host dev 兼容：`crates/rt`、`crates/darwinserver` 的 `host_symbols` 改用
  `BTreeMap`（与 dyld 的 `HashMap` 别名一致）。

## 8. 第三批：hashbrown + FsSession 读取真实 Mach-O（2026-01-01）

- `hashbrown`（no_std HashMap，std 的同一实现；`foldhash` 确定性 hasher）加入
  `crates/loader`、`crates/dyld`：`pub type HashMap<K,V> = hashbrown::HashMap<K,V>;`
  `HashSet` 同理。`crates/rt` 的 `host_symbols()` 仍在边界 `collect()` 成
  `darwulator_dyld::HashMap`。
- `src/abi.rs`：`compat_init` 额外发现 `IF_MEMMGR`（startup slot 5）与页表
  untyped（slot 4），调用 `easy_alloc::init_memmgr(mem, pt)` 并预增长 8 MiB
  heap（与 unixulator 同理：memmgr 租约上限 128）。没有这一步，`alloc::vec!`
  会在第一次分配时 panic。
- `src/main.rs` 自检新增 FsSession 路径：`easy_svc::fs::FsClient::open(fs_slot)`
  → `size` + `read_at` 循环（4 KiB frame 每次约 3.8 KiB）读
  `/dw/guest.macho` → `loader::parse` → `EasyrtVmm` 逐段 `map/copy`。
- `tests/easyos_qemu/qemu_darwin.ncl`：服务 = `platformd` + `memd`（pool_bits 25）
  + `stored` + `imagefsd` + `darwinserver`（requires: own_ep, own_reply,
  IF_FS_OPEN(2), untyped 27, untyped 24, IF_MEMMGR(21)）。
- `run_qemu_darwin.sh`：把 `tests/modern/window/probe.macho`（31 KiB）打进
  CUBEIMG1 rootfs 的 `/dw/guest.macho`（`--rootfs ... --rootfs-service imagefsd`），
  启动 QEMU 后断言：
  `macho=fsession_ok=1 size=31184`、`macho=parsed=1 segs=5 type=2`、
  `macho=mapped=1`、`sel4=frames=11 maps=11 protects=3`。
- 实测串口：
  ```
  [darwin-lator] macho=fsession_ok=1 size=31184
  [darwin-lator] macho=parsed=1 segs=5 type=2
  [darwin-lator] macho=mapped=1
  [darwin-lator] sel4=frames=11 maps=11 protects=3
  DARWIN_LATOR_OK
  DARWINSERVER_EASYOS_OK
  PHASE_QEMU_DARWINSERVER_PASS
  ```

## 9. 第四批：QEMU 内完整加载并执行 C 探针（2026-01-01）

- `src/hostsyms.rs`（新）：darwinserver 的 host 符号表（guest 导入解析目标）。
  `printf` 用真实的 SysV varargs trampoline（`global_asm!` 把 rdi..r9 溢写到
  `[u64; 5]` 再调 `dw_host_printf_impl` 格式化到 `easyrt::console_write`）；
  另有 `memset`/`memcpy`/`strlen`/`getenv`（读 startup page env）、
  `__stack_chk_fail`/`__stack_chk_guard`、`dyld_stub_binder`、`dw_xpc_call`
  （QEMU 内暂返回 -1，AF_UNIX 尚未接 netd）。符号表类型为
  `darwulator_dyld::HashMap<String, u64>`（hashbrown）。
- `src/vmm.rs`：`EasyrtVmm::new_self()` 把 guest 段映射进 `SELF_VSPACE`
  （in-process 加载，dyld 的 fixup 写直接落到 guest VA；与 unixulator 的
  Vmm 一致），`new()` 保留为独立 guest VSpace 的路径。
- `src/main.rs`：`set_fs_reader(fs_reader)` 把 FsSession 客户端挂给 dyld；
  `VmmHost::with_dirs(vm, hostsyms::build(), ["/usr/lib", "/usr/lib/swift"])`
  → `load_dylibs` → `load_exec` → 直接调用 guest entry
  `main(1, null, null)`；`dw_xpc_call` 返回 -1 使探针跑到 `exit(0)`。
- `run_qemu_darwin.sh`：guest Mach-O 改为 `tests/modern/xpc/sock_client.macho`
  （12.8 KiB，仅依赖 libSystem 符号）；新增断言 `SOCK_CLIENT_DONE`、
  `guest_rc=0`。
- 实测串口：
  ```
  [darwin-lator] macho=fsession_ok=1 size=12880
  [darwin-lator] macho=parsed=1 segs=4 type=2
  [darwin-lator] macho=dylibs=ok libs=0
  [darwin-lator] macho=mapped=1 libs=0 entry=4294968464
  client=call=4294967295 reply=
  SOCK_CLIENT_DONE
  [darwin-lator] guest_rc=0
  [darwin-lator] sel4=frames=7 maps=7 protects=7
  DARWIN_LATOR_OK
  DARWINSERVER_EASYOS_OK
  PHASE_QEMU_DARWINSERVER_PASS
  ```

## 10. 第五批：guest 独立 TCB + fault-endpoint 派发（2026-01-01）

- `src/abi.rs` 扩展为完整的机制层（对齐 unixulator `src/abi.rs`）：
  `create_endpoint`/`cap_objid`、`create_task_in_vspace`（`OT_TCB` + `OT_SCHED_CONTEXT`
  + `OT_CAP_TABLE` + IPC buffer Frame + `tcb_configure`/`tcb_set_sched_params`/
  `tcb_write_registers`，逻辑上下文 `[RIP=entry, SP=stack, FLAGS=0x202, RDI=arg]`）、
  `set_fault_endpoint`（mint 带 tid badge 的故障端点 cap，`Tcb::set_fault_endpoint`）、
  `set_delegate`（`tcb_set_syscall_delegate`）、`start_task`/`task_kill`、
  `decode_msg`/`recvv`/`reply`/`reply_regs`（18 字 `SYSCALL_MSG_CTX` 回复）、
  `read_regs`/`write_regs`（`easy_abirt::ctx` 转换）、`take_fault_regs`。
- `src/vmm.rs`：`EasyrtVmm::new_dual()` —— 每页同时映射进子 VSpace 与
  darwinserver 自己的 VSpace（同一 VA），这样 loader 的 fixup 写和 syscall 层
  读 guest 内存都是直接地址访问（unixulator 的 Vmm 是单 VSpace，这里是双映射）。
- `src/hostsyms.rs`：host 函数改为 **guest 侧 trampoline 页**（`HOST_STUB_VA`，
  每 16 字节 `mov eax, 0x44570000+idx; syscall; ret`），guest 陷入后由
  `dispatch_host_call` 处理（printf/memset/memcpy/strlen/getenv/dw_xpc_call）；
  `__stack_chk_guard` 放在 `HOST_DATA_VA`；另写入入口 trampoline
  （`mov rax, main; call rax; mov rdi, rax; mov eax, 0x2000001; syscall; hlt`），
  `main` 返回后以 Darwin `exit(rc)` 退出。
- `src/guest.rs`：fault-endpoint 循环 + `DarwinGuest` Personality（BSD 号掩掉
  0x2000000 class 位后分派：exit/write/read/open/close/getpid/getentropy/
  gettimeofday/mach traps/bsdthread_self），guest 栈 `GUEST_STACK_VA`
  16 页映射进 guest VSpace。
- 实测 QEMU 串口：
  ```
  [darwin-lator] macho=mapped=1 libs=0 entry=4294968464
  client=call=4294967295 reply=
  SOCK_CLIENT_DONE
  [darwin-lator] guest_rc=0 syscalls=7
  [darwin-lator] sel4=frames=25 maps=49 protects=7
  DARWIN_LATOR_OK
  DARWINSERVER_EASYOS_OK
  PHASE_QEMU_DARWINSERVER_PASS
  ```
  （`syscalls=7` = printf×2、memset、strlen、getenv、dw_xpc_call、exit 的
  host-call 陷阱；guest 的 `main` 由独立 TCB 执行。）
- 已知限制：guest 的 BSD syscall（如 `open`/`read` 等真正走 `syscall` 指令的）
  还需在内核 `handle_unknown_syscall` 路径上确认是否按 `FAULT_UNKNOWN_SYSCALL`
  投递（本次探针只触发了 host-call 陷阱）；下一步用带真实 BSD syscall 的探针验证。

## 11. 第六批：真实 BSD syscall 经 delegate 路径 + FsSession 文件（2026-01-01）

- 新探针 `tests/easyos_qemu/bsd_syscall_probe.c`（无 libc，`-nostdlib -static`）：
  用 `syscall` 指令直接发 Darwin BSD 系统调用 `getpid`(0x2000014)、
  `open`(0x2000005)、`read`(0x2000003)、`write`(0x2000004)、
  `close`(0x2000006)、`exit`(0x2000001)，编译为 12.6 KiB Mach-O。
- `src/guest.rs`：`GuestProc` 增加 `files: Vec<Option<GuestFile>>`；
  `open` 用 `crate::fs_reader`（FsClient `size`+`read_at`）读整个文件并分配
  fd≥3；`read` 按偏移拷贝到 guest 缓冲区；`close` 释放 fd；`write` 写串口。
  修复：`files` 表需先 `while len<=idx { push(None) }` 再赋值（否则 panic）。
- 验证：内核 `handle_unknown_syscall` → `FAULT_UNKNOWN_SYSCALL`（18 字上下文）
  → fault endpoint → `DarwinGuest::syscall` → 18 字 `reply_regs` 恢复 guest。
  QEMU 串口：
  ```
  bsd=pid=1
  bsd=open=3
  bsd=read=28 data=hello from easyos FsSession
  BSD_SYSCALL_PROBE_DONE
  bsd=write=23
  [darwin-lator] guest_rc=7 syscalls=19
  [darwin-lator] sel4=frames=25 maps=49 protects=7
  PHASE_QEMU_DARWINSERVER_PASS
  ```
  `guest_rc=7` = 探针的 `return 7` 经入口 trampoline 的 `exit(7)` 传回。
- `run_qemu_darwin.sh`：默认 guest 改为 `bsd_syscall_probe.macho`，rootfs 增加
  `/etc/motd`（`hello from easyos FsSession`），断言 `bsd=pid=1`、`bsd=open=3`、
  `bsd=read=28 data=…`、`BSD_SYSCALL_PROBE_DONE`、`guest_rc=7 syscalls=`。

## 12. 第七批：easyos 内运行真实 Swift 程序（print.swift.macho，2027-01-01）

目标：在 QEMU easyos 的 ring-3 `darwinserver` 里加载真实 `libswiftCore.dylib`
等 Swift 运行时 dylib 并运行 `tests/hello/print.swift.macho`，输出
`hello swift stdlib`（不再依赖 Linux host 的 `crates/rt`）。

- **宿主 libc（no_std）`src/hostlibc.rs`**：easyos 侧的 Darwin libc 子集。
  - `malloc/calloc/realloc/free` 基于 `easy_alloc`（16 字节头保存大小）；
    `mmap/mprotect/munmap`；`mem*`/`str*`；`write/fwrite/fputs/fputc/putchar`
    写 `easyrt::console_write`；`getenv` 读 startup page；
    `__cxa_atexit/__cxa_guard_*`；x86_64 SysV `vsnprintf/vfprintf/snprintf`
    （手工 va_list 解析）；`dladdr` + `dw_host_register_image`；
    `_NSGetArgc/Argv`；`environ` 指向 NULL 结尾数组（libswiftCore 的 runtime
    environment 初始化会遍历它）；`pthread_key_init_np/getspecific/setspecific`
    （单线程 TLS）；数学函数（无 `std`/`libm`，多项式实现）；`__Block_*`、
    C++ ABI、pthread、os_unfair_lock 等。
  - **关键坑**：`memcpy/memmove/memset/bzero` 必须是 raw `global_asm!`
    （`rep movsb`/`rep stosb`），`memcmp/strlen/strcmp/...` 用 `read_volatile`
    循环——否则 LLVM 把 Rust 循环/`ptr::copy` 识别成库调用，造成自递归挂死。
  - `GENERIC_STUB_SYMS` 给 `libswiftCore`/`libc++` 引用但 `print` 路径不调用的
    Darwin 符号提供 `xor eax,eax; ret` 桩（file I/O、locale、dlopen、locale、
    `$INODE64` 变体等；解析时 `$` 后缀由 `VmmHost::resolve_host` 回退到基名）。
    `___bzero` 真实实现（jmp bzero）。
- **`crates/objc` 的 `no-std` feature**：`#![cfg_attr(feature="no-std", no_std)]`
  + `extern crate alloc`；`alloc_table` 改为固定表 + 自旋锁（`alloc_tbl`）；
  调试输出/`std::env` 在 `no-std` 下关闭；`no_std_host.rs` 通过 `extern "C"`
  绑定到 `hostlibc` 的 `calloc/free/write/abort/mmap`。根 `Cargo.toml` 依赖
  `darwulator-objc = { path = "crates/objc", default-features = false, features = ["no-std"] }`。
  默认 feature `hostsys` 保持 host dev 侧构建不变。
- **`src/hostsyms.rs::build_host()`**：in-process 宿主符号表 =
  `hostlibc::symbol_table()` + `darwulator_objc::symbol_table()` + `___bzero`
  + `$INODE64` 基名（`_stat/_lstat/_fstat`→`stat_stub`）+ 通用桩 +
  `_printf`/`_dw_xpc_call`。
- **`src/main.rs::run_swift_guest()`**：`EasyrtVmm::new_self()` 把
  `/swift/print.swift.macho` 与 dylib 映射进 `SELF_VSPACE`（与 hostlibc/objc
  同地址空间），`VmmHost::with_dirs("/swift")` → `load_dylibs` →
  `load_exec` → 设置 `dw_objc_set_swift_initializer` → 注册 `dladdr` 镜像
  → `register_objc_classes` → `run_init_offsets`（dylib initializers）→
  调用 guest main。
  rootfs 存在 `/swift/print.swift.macho` 时 selftest 走该模式（`mode=swift`）。
- **入口栈对齐修复（关键）**：`easyrt::easy_entry!` 在非 linux 目标把 `_start`
  导出成普通 Rust 函数，而 `init` 以 `rsp % 16 == 0` 跳入 → LLVM 按 SysV
  “入口 rsp%16==8”生成帧，整个 server 的栈偏移 8 字节；Rust 自身代码用
  `movups` 所以正常，但 guest Swift 代码的 `movaps` 立即 #GP。
  改为在 `src/main.rs` 自己写 `_start`（`xor rbp,rbp; and rsp,-16; call dw_start`）
  + `call_guest_main` thunk（`and rsp,-16; call rax`），两套门禁均通过。
- **QEMU 门禁 `tests/easyos_qemu/run_qemu_darwin.sh`（`DW_EASYOS_SWIFT=1`）**：
  rootfs 额外放 `/swift/{libswiftCore,libswiftSwiftOnoneSupport,libswift_Builtin_float,
  libc++.1,libc++abi,libswiftDarwin}.dylib` + `/swift/print.swift.macho`；
  `memd.pool_bits=28`、`QEMU_MEM=2G`、disk 131072 块；断言 `hello swift stdlib`、
  `swift selftest ok`。`tests/run_all.sh` 新增
  `easyos_qemu/run_qemu_darwin_swift` 一项。
- 实测串口：
  ```
  [darwin-lator] mode=swift size=13384
  [darwin-lator] swift=dylibs=ok libs=4
  [darwin-lator] swift=mapped=1 entry=4294968896
  [darwin-lator] swift=init libc++.1.dylib n=1
  [darwin-lator] swift=init libswiftCore.dylib n=5
  hello swift stdlib
  [darwin-lator] swift=rc=0
  [darwin-lator] swift selftest ok
  DARWIN_LATOR_OK
  DARWINSERVER_EASYOS_OK
  PHASE_QEMU_DARWINSERVER_SWIFT_PASS
  ```
  （C 探针门禁 `bsd_syscall_probe.macho` 仍走独立 TCB + fault endpoint 路径，
  输出 `PHASE_QEMU_DARWINSERVER_PASS`。）

## 13. 第八批：corefoundation no_std + Foundation 依赖链在 QEMU 加载（2027-01-01）

- **`crates/corefoundation` 加 `no-std` feature**（默认 `hostsys` 保持 host dev）：
  - `no_std_host.rs`（extern 绑定到 `hostlibc` 的 malloc/free/vsnprintf/write/getenv）、
    `extern crate core as std` 别名、`alloc` 宏/类型导入。
  - `runloop.rs`：自制自旋 `Mutex` + `easyrt::clock::now_ns()`/`yield`；host 侧保留
    `std::sync::Mutex`/`thread::sleep`。
  - `format.rs`/`json.rs`/`plist.rs`/`lib.rs`：`std::fs/path/env/println` 在
    `no-std` 下 cfg 门控（文件/plist 解析在建；CFTimeZone 用 `getenv("TZ")`）。
  - 编译目标 `x86_64-unknown-none` 通过（`crates/corefoundation/.cargo/config.toml`）。
- **根 `Cargo.toml`** 依赖 `darwulator-corefoundation = { path = "crates/corefoundation",
  default-features = false, features = ["no-std"] }`；`hostsyms::build_host()` 加入
  `darwulator_corefoundation::init()` + `symbol_table()`。
- **`src/hostlibc.rs`** 补齐 libdispatch/Foundation 运行所需符号：`dispatch_*`
  （queue/async/source/semaphore/group/once）、`__NSConcreteStackBlock`/
  `__dispatch_main_q`/`__dispatch_source_type_*` 数据、`dw_dispatch_pump/next_ms`、
  `dw_*`（fs/net/time/argv）、`memset_s`、`os_release`、`os_unfair_recursive_lock_*`、
  `poll`、`pthread_main_np`、`qos_class_self`、`voucher_*`、`lseek`、`dw_xattr_*`、
  `__snprintf_chk`（注意 Darwin 名字是 `__snprintf_chk` 即 Mach-O `___snprintf_chk`）。
- **heap 预增长**：`abi::compat_init` 预增长 96 MiB（约 24k 个 4 KiB heap frame），
  避免 CNode（65536 槽）被 256 MiB 预增长占满导致后续 `create_any` 失败
  （`err=4 RangeError`）；`qemu_darwin.ncl` 增加第二个 untyped（bits=26）并从
  startup 槽位 5/6 取页表 untyped / IF_MEMMGR。
- **`tests/easyos_qemu/run_qemu_darwin.sh`**：`DW_EASYOS_FOUNDATION=1` 时把
  `libFoundation/libCombine/libDispatch/libswift_Concurrency/libswift_StringProcessing/
  libswift_RegexParser/libCoreFoundation/libObjectiveC` 一起放进 rootfs `/swift`；
  probe 默认 `tests/foundation/headers/app.swift.macho`；QEMU_MEM=3G、disk 131072。
- **当前状态**：Foundation 依赖链 11 个 dylib 全部加载 + fixups 成功 +
  `libswiftCore/libswift_Concurrency/libFoundation` initializers 与 Foundation
  `...CMa` 类元数据访问器执行通过；随后进入 `main` 时在
  `libswiftCore 0x4c380 _$sSDyq_Sgxcis`（字典下标赋值）VM fault（rdx=0，addr=24）——
  待查（疑似 Foundation 某个宿主桩返回 NULL 或 Swift 全局元数据访问路径）。
  C 探针门禁与 Swift `print.swift.macho` 门禁保持 PASS。

### 第八批补记（Foundation 探针调试，2027-01-01）

- 新增 `getsectiondata` / `getsectdata`（在宿主 Mach-O 段表中查找
  `__DATA,__swift63_hooks` 等段；libswiftCore 的 override-section 路径会调用）
  与 `__NSGetMachExecuteHeader`（返回 `&MACH_HEADER_PTR`，在 load_exec 后
  指向主镜像 Mach-O 头）。
- `run_swift_guest` 顺序与 host runner 对齐：dylib initializers → ObjC 类
  注册 / `+load` → Foundation `...CMa` 类元数据访问器 → main。
- 调试结果：Foundation headers 探针 `main` 的 `[msg]` 序列
  `self → initWithUTF8String: → init → self → initWithInt64: → init → init → init → addString:`
  正常，随后在 `NSArray.addString:` → `registerCFWrapper` →
  `CFWrapTable.map[key] = obj`（Swift 字典下标 `_$sSDyq_Sgxcis`）处 VM fault：
  该字典的元数据由 `___swift_instantiateConcreteTypeFromMangledName`（经
  `swift_getTypeByMangledNameInContext2`）取得，返回 NULL（rdx=0，addr=24）。
  下一步排查 `swift_getTypeByMangledNameInContext2` 在该环境返回 NULL 的原因
  （Swift 类型元数据查找/并发 `swift_once` 或 `__swift_instantiateConcreteTypeFromMangledName`
  的缓存初始化路径）。
- C 探针与 print.swift.macho 门禁仍 PASS；`tests/run_all.sh` 112/112。

### 第八批补记 2：Foundation 泛型元数据查找的调试结论（2027-01-02）

用 host 符号覆盖 `_swift_getTypeByMangledNameInContext2` 观察（临时调试，已回退）：
```
[tl] SS_So8NSObjectCt  -> 17185563248   （已缓存，非 0）
[tl] Su_So8NSObjectCt  -> 17185563416   （已缓存，非 0）
[tl] SDySuSo8NSObjectCG -> 0            （未缓存，真实构造失败）
```
`SS_/Su_` 是 `...CMa` 阶段写入 `MD` 缓存的，所以命中缓存；`[UInt: NSObject]`
字典没有预缓存，走真实 demangle/TypeConverter 构造后返回 NULL。即：easyos 下
**新泛型类型的元数据构造**（`swift_getTypeByMangledNameImpl` → demangler →
TypeLookup）失败，`NSArray.addString:` → `registerCFWrapper` →
`CFWrapTable.map[key] = obj` 因此拿到 rdx=0 而 VM fault。下一步应从
demangler 的符号解析闭包（`ResolveToDemanglingForContext` /
`ResolveAsSymbolicReference`）或 `swift_getGenericMetadata` 缓存路径入手，
对比 host 版 `crates/libsystem` 提供了哪些 easyos 侧仍是桩的符号。

### 第八批补记 3：__cxa_guard_release 修复（2027-01-02）

- `hostlibc::__cxa_guard_release` 之前是空实现，`__cxa_guard_acquire` 只看低字节是否
  已置 1，导致静态初始化器（`__cxa_guard_acquire/release` 保护）在每次调用时重复执行。
  修复为 `*g |= 1`。C 探针 / print.swift.macho / host 回归均保持 PASS。
- Foundation headers 探针仍停在 `swift_getTypeByMangledNameInContext2` 对全新泛型
  类型 `SDySuSo8NSObjectCG` 返回 0（demangle/TypeDecoder 路径），下一步继续排查。

## 14. 第九批：Foundation headers 探针在 easyos QEMU 通过（2027-01-02）

`tests/foundation/headers/app.swift.macho`（ObjC 程序，导入 `<Foundation/Foundation.h>`，
链接 `@rpath/libFoundation.dylib`、`libObjectiveC.dylib`、`libswiftCore.dylib`）在
QEMU easyos 的 ring-3 `darwinserver` 内运行成功：

```
[serial] [darwin-lator] swift=dylibs=ok libs=11 grow=100663296 free=64429184
[serial] [darwin-lator] swift=init libc++.1.dylib n=1
[serial] [darwin-lator] swift=init libswiftCore.dylib n=5
[serial] [darwin-lator] swift=init libswift_Concurrency.dylib n=2
[serial] [darwin-lator] swift=init libFoundation.dylib n=4
[serial] [darwin-lator] swift=cma_done
[serial] hdrC=hdr-decl len=8 n=42 arr=2
[serial] hdrD=2024-05-01
[serial] hdrE=hdr-decl
[serial] hdrF=https example.com /p 8443
[serial] hdrG=1 1
[serial] [darwin-lator] swift=rc=0
[serial] DARWIN_LATOR_OK
[serial] DARWINSERVER_EASYOS_OK
PHASE_QEMU_FOUNDATION_PASS
```

### 关键修复

1. **`objc_addLoadImageFunc` 必须调用注册回调**：libswiftCore 用它在每个已加载
   image 上注册 Swift 协议一致性表（DSO / conformance）。easyos 的 hostlibc 之前是
   no-op，导致 `swift_getTypeByMangledNameInContext2("SDySuSo8NSObjectCG")` 失败：
   `failed type lookup ...: subject type x does not conform to protocol Hashable`。
   修复：`objc_addLoadImageFunc(f)` 对已注册 image 调 `f(base)`，且
   `dw_host_register_image()` 注册新 image 时也回调所有已登记函数
   （与 host-dev `crates/libsystem` 的 `_objc_addLoadImageFunc` 行为一致）。
2. **`vsnprintf` 支持 `buf == NULL / n == 0` 的长度查询**（C99/Darwin 语义）：
   libswiftCore 的 `warning(fmt, ...)` 用 `vsnprintf(NULL, 0, ...)` 计算长度再
   `malloc`，之前直接返回 0 导致 warning 无输出（也导致 `swift::warning` 路径异常）。
   同时补上 flags（`-+ #0`）/宽度/`.*` 精度解析。
3. **`environ` 从 easyos startup page 读取**：`dw_hostlibc_init_environ()` 用
   `easy_svc::startup::env(i)` 填 `environ`（`qemu_darwin.ncl` 的 `env = [...]`
   也传入 darwinserver）。配合 `SWIFT_DEBUG_FAILED_TYPE_LOOKUP=1` 拿到上面的失败文本。
4. **soft-float ↔ SSE ABI 差异（核心坑）**：`x86_64-unknown-none` Rust 目标是
   **soft-float SysV ABI**：`extern "C" fn f(x: f64, p: *mut i32)` 的 `x` 在 `rdi`、
   `p` 在 `rsi`，`f64` 返回值在 `rax`；而 guest Mach-O（Swift/ObjC/C）是正常 SSE
   hard-float ABI（`f64` 在 `xmm0`，指针在 `rdi`，返回值在 `xmm0`）。
   - `dw_time_components`：`asm` 垫片 `mov rsi, rdi; movq rdi, xmm0; jmp impl`。
   - `dw_epoch_from_civil` / `dw_time_interval_since_1970`：返回值 `call impl; movq xmm0, rax`。
   - `hostlibc` 里 51 个数学函数（`fabs/floor/ceil/trunc/round/sqrt/sin/cos/tan/exp/log/pow/...`
     及 `f/l/f` 变体）：Rust 实现改名 `soft_*`，导出名用 `core::arch::global_asm!` 生成的
     薄垫片（`xmmN → rdi/rsi/rdx` 调 `soft_*`，`rax → xmm0` 返回）。
   - `fprintf` 由 `fprintf_tramp` asm 垫片构造 SysV `va_list` 后转 `vfprintf`。
5. **`dw_epoch_from_civil` / `dw_time_components` 真实日期换算**：Howard Hinnant
   civil-from-days / days-from-civil（替代空桩，`hdrD=2024-05-01` 由此正确）。
6. **内核自动选择**：共享 `easy-os-kernel` checkout 的 `build/kernel.elf` 会被在研的
   high-half 内核（issues #46，入口 `0xffffffff80xxxxxx`）覆盖，与当前 coreland
   init 不兼容（QEMU 停在 `Booting from ROM..`）。`run_qemu_darwin.sh` 检测入口为
   high-half 时自动回退到 `$HOME/work/easy-os-kernel-clean/build/kernel.elf`
   （由 HEAD 干净导出 + `build.sh` 编译，1425624 bytes）或 `tests/easyos_qemu/kernel.elf`。
7. **门禁**：`tests/run_all.sh` 新增 `easyos_qemu/run_qemu_darwin_foundation`
   （`DW_EASYOS_SWIFT=1 DW_EASYOS_FOUNDATION=1`），全量 **114 passed, 0 failed**。

## 15. 第十批：Foundation 完整 app 探针（tests/foundation/app.swift.macho）在 QEMU 通过（2027-01-02）

`tests/foundation/app.swift.macho`（完整 Foundation 程序，38 行输出）在 QEMU easyos
darwinserver 内逐行匹配 host 版输出（`PHASE_QEMU_FOUNDATION_APP_PASS`）：

```
app=42 / s=via Foundation module len=21 / num=-42 dbl=2.5 isf=0 / arr=2 ... /
dict=2 answer=42 ... / data=4 ok=true / url=... /
fs=1 1 file io works 13 1 second hello.txt dir=1 exists=1 /
time=true cmp=1 t42=42.0 / proc=true args=true name=true / removed=1 gone=true /
json=darw 7 3 2.5 nested=1 / jsonOut=true true / null=true / err=7 com.example /
fmt=1970-01-01 00:00:00 / fh=abcd-efghij off=10 / ud=1 1 alice 42 / note=1 /
loop=true timer=1 tick=true / marr=1 5 / set=2 has=1 / uuid=36 true / ip=3 3 9 /
bundle=/ true / date=1002.5 ... / urlv=... / thread=1 / except=NSException /
charset=1 0 / nf=1234 77 / class=NSJSONSerialization
```

### 新增/修复

1. **内存文件系统 `dw_fs_*`**（`hostlibc.rs`）：easyos 无 host FS，按路径在
   `MEMFS` 里维护目录表 + 文件表（`mkdir`/`write_file`/`read_file`/`listdir`/
   `remove`（递归）/`exists`/`is_dir`/`size`/`mtime`/`mode`/`copy`/`move`/
   `realpath`/`chdir`/`chmod`/`symlink` 等），`dw_fs_free` 走 `free`。
2. **CoreFoundation f64 ABI 垫片**：`CFAbsoluteTimeGetCurrent`、`CFDateCreate`、
   `CFDateGetAbsoluteTime`、`CFDateGetTimeIntervalSinceDate`、
   `CFRunLoopTimerSetNextFireDate`、`CFRunLoopRunInMode`、`dw_cf_add_timer`、
   `CFRunLoopTimerSetTolerance/GetInterval/GetNextFireDate`、`CFStringGetDoubleValue`
   在 corefoundation crate 里改为 `*_impl`（soft-float ABI）+ hostlibc 的
   `cf_shim_*` asm 垫片（SSE xmm0 ↔ 整数寄存器/rax），经 `cf_abi_shims()` 覆盖进
   `build_host()`。修复了 NSTimer/runloop 路径 `movaps` 栈对齐 `#GP`（0x369313）。
3. **asm 垫片栈对齐**：调用 Rust `*_impl` 之前 `sub rsp, 8`、返回前 `add rsp, 8`，
   保证 SysV 调用点 rsp 16 字节对齐（否则 callee 用 `movaps` 写栈会 #GP）。
4. **墙上时钟**：easyos 无 RTC，`CFAbsoluteTimeGetCurrent` /
   `dw_time_interval_since_1970` 用固定基准 `2026-01-01T00:00:00Z` + monotonic
   easyrt clock（`cmp=1`、`time=true` 依此成立）。
5. `dw_argv(i)` 签名修正为取第 i 个参数指针；`ARGV[0] = "darwulator-rt"` 使
   `NSProcessInfo.processName` 检查（`name=true`）通过。
6. 门禁：`run_qemu_darwin.sh` 增加 `DW_EASYOS_FOUNDATION_APP=1`（probe 默认
   `tests/foundation/app.swift.macho`，断言 38 行关键输出，输出
   `PHASE_QEMU_FOUNDATION_APP_PASS`）；`run_all` 新增
   `easyos_qemu/run_qemu_darwin_foundation_app` → **115 passed, 0 failed**。

## 16. 第十一批：Foundation 探针批量在 QEMU 通过（2027-01-02）

新增通用 QEMU 探针运行器 `tests/easyos_qemu/run_foundation_probe.sh`（按
`tests/foundation/<name>/app.swift.macho` 放入 rootfs 运行，自动解析 host `run.sh`
的 heredoc / printf / grep 期望并比对 QEMU 输出）和批量门禁
`run_foundation_probes.sh`。以下 9 个 Foundation 探针在 QEMU 内输出与 host
`run.sh` 期望完全一致（`PHASE_QEMU_FOUNDATION_PROBES_PASS`）：

```
nscalendar locale datecal extapi4 urlattr notify swiftcast values codable
```

此前（8c7fd08 之后）还修复了：

- `dw_getcwd` 返回真实 cwd（内存 FS 的 `cwd`），`dw_fs_mtime` 加 soft-float→SSE
  ABI 垫片（`dw_fs_mtime_impl` + asm shim），`NSFileModificationDate` 恢复 >0。
- 内存 FS 初始化 `/tmp /var /etc /usr/local/bin /private/tmp` 等目录，写文件时
  自动补建父目录（对应 host 上已存在的 /tmp 等）。
- runner 过滤 stderr-only 行（Swift `NSLog` 走 fd 2，host runner 只捕获 stdout）。
- `run_qemu_darwin.sh` 增加 `QEMU_DONE_RE` 提前结束：串口出现
  `swift selftest ok` / `BSD_SYSCALL_PROBE_DONE` 后 1s 关闭 QEMU，避免每个
  探针都耗满超时。

`tests/run_all.sh` 新增 `easyos_qemu/run_qemu_foundation_probes` →
**116 passed, 0 failed**（C / Swift / Foundation headers / Foundation app /
Foundation probes 五套 QEMU 门禁全 PASS）。

仍待排查：`notifyblock`、`ops`、`predicate`、`collections` 等探针使用 Swift
闭包/block 捕获（`movq 0x10(%rdi),%rax` 空 block invoke）；`archives` 依赖
`libarchive` 相关宿主符号。

## 17. 第十二批：Foundation 探针 9 → 13 个（block runtime + mkdir 语义，2027-01-02）

新增通过的 QEMU Foundation 探针（共 13 个，批量门禁 `run_foundation_probes.sh`）：

```
nscalendar locale datecal extapi4 urlattr notify swiftcast values codable
notifyblock predicate collections ops
```

修复：

1. **ObjC block runtime 真实实现**（`hostlibc.rs`）：`__Block_copy` 把栈 block 拷贝到堆
   （分配 size+16：前 8 字节引用计数，后接 block 头），设置
   `__NSConcreteMallocBlock` isa 与 `BLOCK_NEEDS_FREE`，调用 descriptor 的
   copy helper；`__Block_release` 递减引用计数并在归零时调用 dispose helper 后
   释放。**关键符号名陷阱**：Darwin C 名 `__Block_copy` 在 Mach-O 里就是
   `__Block_copy`（两个下划线），而 `f!(__Block_copy)` 宏会给 Rust 函数名再加一个
   下划线变成 `___Block_copy`，FIXME→ 之前一直被 `GENERIC_STUB_SYMS` 的旧项匹配到
   空桩，导致 Swift 闭包 block 未被拷贝、invoke 时 rdi 读空 → notifyblock /
   predicate / collections 的 block invoke `#GP`。现在显式注册
   `("__Block_copy", ...)`/`("__Block_release", ...)`。
2. **内存 FS `mkdir` 非递归语义**：目录已存在时返回 -1（EEXIST），对应
   `NSFileManager.createDirectoryAtPath:withIntermediateDirectories:NO` 报
   NSCocoaErrorDomain 516（`ops` 探针 `fmmk=1 again=0 NSFileManager...`）。
3. **内核选择**：共享 `easy-os-kernel` checkout 的 `build/kernel.elf` 频繁被高半区
   WIP 覆盖（入口 0x101000 / `#PF` 挂内核）。`run_qemu_darwin.sh` 在未指定
   `EASY_KERNEL` 时优先用 `$HOME/work/easy-os-kernel-clean/build/kernel.elf`
   （HEAD 干净构建，1425624 bytes），C/Swift/Foundation 门禁恢复稳定 PASS。

## 18. 第十三批：Foundation 探针 13 → 20 个（2027-01-02）

新增通过（QEMU，与 host run.sh 期望一致）：`extapi2 extapi3 relfmt extra
enhance attach opsdep`，批量门禁默认列表 20 个：

```
nscalendar locale datecal extapi2 extapi3 extapi4 urlattr notify swiftcast
values codable notifyblock predicate collections relfmt extra enhance attach
opsdep ops
```

- 修复 `dw_time_components` 对负数时间的取整：`secs as i64` 截断向零，
  -19800.0 这类精确负整点会被减成 -19801（`enhance` 的
  `df2=1969-12-31 18:29`）；改为 floor 语义（`trunc as f64 > secs` 时减 1）。
- 待办：`p22/p22b/p22c/p22d/p27g/p27h/plcodable/archives/objects` 需要
  CoreGraphics 等 UI dylib 或仍有差异；`notifyblock`/`predicate`/`collections`
  已在上一批通过（block runtime）。

## 19. 下一步方向（UI 依赖的 Foundation 探针，2027-01-02）

- `run_qemu_darwin.sh` 增加 `DW_EASYOS_FOUNDATION_UI=1`（实验性）：把
  `tests/ui/libs/` 的 AppKit / CoreGraphics / QuartzCore / Metal / CoreText /
  SwiftUI / Observation / OSLog / UniformTypeIdentifiers / UserNotifications /
  ApplicationServices / Carbon / CloudKit / DeveloperToolsSupport / OpenGL 放进
  rootfs `/swift`。`p22` 等探针需要这组 dylib；但整套 dylib 解压/映射约 40 MiB
  + 60 MiB vmem，当前 `EasyrtVmm` 的 64 MiB 第二 untyped + 96 MiB 预增长堆在加载
  `libSwiftUI` 时仍会 OOM（`alloc.rs:699` panic）。需要先给 darwinserver 更大的
  物理 untyped（memd pool_bits 29 / 额外 untyped）与按需堆增长，再把
  p22/p22b/p22c/p22d/p27g/p27h/plcodable/archives 纳入门禁。
- 已知剩余小差异：`objects` 的 `moset=… zero one one` vs host `zero three one`
  （NSMutableOrderedSet.insertObject/removeObjectAtIndex 语义，需查 host 侧
  Foundation.swift 与 Swift 调用约定）；`archives` 需要 UI dylib 集合。

### 第十三批补记：memmove 重叠安全（2027-01-02）

- `hostlibc` 的 `memmove` 之前直接 alias `memcpy`（`rep movsb` 正向拷贝），
  重叠区间（dst > src 且 dst < src+n）会被破坏。Foundation 的 Swift Array /
  NSMutableOrderedSet 的 insertObject/removeObjectAtIndex 都依赖重叠安全的
  `memmove`，导致 `objects` 探针 `moset=… zero one one`（应为 `zero three one`）。
  改为：`dst > src && dst < src+n` 时 `std; lea src+n-1; lea dst+n-1; rep movsb; cld`，
  否则正向拷贝。`objects` 探针通过，批量 Foundation QEMU 探针 **21 个全 PASS**
  （`run_foundation_probes.sh` 默认列表加入 objects）；`run_all` 116/116。

### UI 依赖探针实验记录（2027-01-02，p22 等）

尝试过的配置（均失败在 UI dylib 集合的 `map __LINKEDIT` 或 Swift 侧分配）：

- 默认 96 MiB 堆 + untyped(27, 26)：加载 libSwiftUI 前 OOM（alloc.rs:699）。
- `qemu_darwin.ncl` 加 untyped bits=28、`abi.rs` 预增长 160 MiB、mem_slot/pt_slot
  改到 startup 槽 7/6 并提高 QEMU 内存：`map __LINKEDIT at 0x13007cb000 len
  0x4c3220 failed`（`create_any` 未报失败 → 是 VSpace 映射/页表或 CNode 槽位耗尽）。
- 预增长降到 24–48 MiB 反而更早 OOM（后续按需增长依赖 `memd` 池；
  memd pool_bits=29 需要 QEMU 内存 ≥2G，默认 1G 会 `untyped retype failed for
  memd`）。
- 恢复默认（96 MiB 预增长 + pool_bits=28 + QEMU_MEM 2G/3G）：C 探针、
  print.swift.macho、Foundation headers/app、21 个 Foundation 探针全部 PASS。

后续方向：给 UI dylib 集合单独做低内存 pre-grow / 提高 memd 池 + QEMU 内存并
释放无用页（或分两次加载），或让 Vmm 在大 dylib 上不预清零全部页。

## 20. 第十四批：UI dylib 集合 + 协作式 libdispatch + 真实 pthread → Foundation 探针 30 个（2027-01-02）

### 让 UI 依赖探针在 QEMU 跑通的关键修复

1. **Vmm 直接复用 frame cap**（`src/abi.rs::vspace_map_rights`）：对 `SELF_VSPACE`
   的映射不再每页 `cnode_copy` 一个 dup cap（seL4 只要求"每个映射一个独立 cap"，
   而 in-process Swift 路径不会把同一帧映射两次），CNode 槽消耗减半；配合第三个
   RAM untyped `bits=28`（256 MiB，`qemu_darwin.ncl`，startup 槽 7/6）和 160 MiB
   堆预增长，22 个 dylib（含 AppKit/SwiftUI/Metal/QuartzCore/CoreGraphics/
   CoreText/Observation/OSLog/UTI/UserNotifications 等）全部加载成功。
2. **UI 宿主符号桩**：`GENERIC_STUB_SYMS` 增加 `_dw_ct_font_*`/`_dw_fb_*`/
   `_dw_ws_*`/`_dw_vk_*`/`_dw_input_*`/`_dw_host_dlopen/dlsym`/`_dw_net_*`/
   `__dlopen/__dlsym/__dw_sleep_ns/_setenv`；`build_host()` 为
   `darwulator_objc::symbol_table()` 的 `dw_objc_*` 增加 `_dw_objc_*` Mach-O 别名
   （`dw_objc_msg0/1/2/4`、`isKindOf`、`className`、`alloc_init`、`find_class_suffix`）。
3. **协作式 libdispatch**（`hostlibc.rs`）：`dispatch_async_f/after_f/time/
   walltime/semaphore_*/group_*/source_*` + `dw_dispatch_pump/next_ms`，由真实
   时钟 `clock_gettime_nsec_np`/`clock_gettime`（easyrt::clock）驱动；`usleep`/
   `sleep`/`nanosleep` 在睡眠期间泵队列（仅主线程泵，避免 worker 抢队列）；
   队列/信号量/组用自旋锁保护。`getenv("DW_DISPATCH_COOP")` 返回 NULL，允许
   `DispatchQueue` 使用真实 worker 线程。
4. **真实 pthread（seL4 TCB 线程）**：`abi::spawn_thread` 从 RAM untyped retype
   TCB + SchedContext + IPC buffer frame，配置为共享 SELF_CNODE / SELF_VSPACE 的
   线程；`pthread_create` 分配 256 KiB 栈并记录 `[lo,hi)→tid` 表；`pthread_self`
   按当前 rsp 查表；worker 退出时 suspend 自己的 TCB 槽（不是 SELF_TCB）。
   互斥锁为递归（owner+count），cond 用序列号 + SYS_YIELD 轮询。
5. **`qemu_darwin.ncl` 增加 `env = ["DW_P22_OFFLINE=1"]`**：easyos 无 AF_INET/
   host FS，p22 系列走 run.sh 的 OFFLINE 期望分支。
6. **runner 增强**（`run_foundation_probe.sh`）：自动检测 UI 依赖（`DW_EASYOS_FOUNDATION_UI=1`）；
   支持 `cat <<'EXP'` 带引号 heredoc、优先 OFFLINE 期望块、剥离探针末尾
   `*_TEST_DONE` 哨兵（host run.sh 的 heredoc 不含它）。

### QEMU 通过（新增 9 个，合计 30 个）

```
p22 p22b p22c p22d p27g p27h plcodable archives   (UI 集合)
nscalendar locale datecal extapi2 extapi3 extapi4 urlattr notify swiftcast
values codable notifyblock predicate collections relfmt extra enhance attach
opsdep objects ops
```

p22c 输出（关键行）：`dq_async=10 ordered=true`、`dq_sem=42 wait=true timeout=true`、
`delay=["d"] elapsed_ok=true`、`runloop=... timer=1 valid=true`、
`threads=serialOffMain=true concurrent=true finished=true`。

## 21. 第十五批：开始迁移 tests/modern/*（corevideo PASS，2027-01-02）

- `printf` 格式化修正：C `printf` 的 `%d/%i/%u/%x` 按 **32-bit int** 语义（无长度修饰符时
  截断/符号扩展 32 位，`l/ll` 才 64 位）——之前 `%d` 把 32 位无符号值当 64 位打印
  （`startAgain=-6671` 打成 `4294960625`）。
- `clock_gettime`：`CLOCK_REALTIME(0)` = 2026-01-01 基准 + monotonic；`CLOCK_MONOTONIC(1)` =
  开机 ns；`gettimeofday` 同样返回真实墙钟。CVDisplayLink 在 `pthread_cond_timedwait`
  上等待绝对时间，之前时钟为 0 导致永远等不到 → 现在 `tests/modern/corevideo`
  （CVDisplayLink 创建/回调/启停/显示切换）输出与 host `run.sh` 期望完全一致：
  `PHASE_QEMU_MODERN_corevideo_PASS`。
- `run_qemu_darwin.sh`：`DW_EASYOS_EXTRA_LIBS="libCoreVideo.dylib ..."` 从
  `tests/tier2`、`tests/ui/libs`、`tests/foundation` 拷贝额外 dylib 进 rootfs。
- 新增 `tests/easyos_qemu/run_modern_probe.sh`（modern 流通用 QEMU runner，比对
  `run.sh` 的 heredoc 期望）。
- `hostlibc` 增加 `strcasecmp/strncasecmp` 与 Fortify `*_chk` 变体
  （`__memcpy_chk/__memmove_chk/__memset_chk/__strcpy_chk/__strncpy_chk/__strcat_chk/
  __sprintf_chk`）；`dyld` 对未实现的 `_dw_*` 宿主符号回退到通用桩
  （`__dw_generic_fallback`），让更多 dylib 集合（Security/CoreData/CFNetwork 等）
  能完成加载。
- 当前仍在推进：`tests/modern/coredata` 已跑到数据持久化段但 sqlite 文件后端走宿主
  `open/write` 系统调用（easyos 无 host FS，需改走 `dw_fs_*` 内存 FS 或移植 sqlite VFS）；
  `tests/modern/net` CFNetwork 依赖 `_dw_http_simple_get` 真实网络（easyos QEMU 无网）；
  `tests/modern/sys` 依赖 `_system`/`posix_spawn` 子进程。

## 22. 第十六批：机制层对齐 unixulator（easy-abirt 架构迁移第一阶段，2027-01-02）

对照 unixulator 最新 `main`（f8f7e94）重审了 lator 分层：

```
easy-abirt   ABI 中立机制（GuestBackend / mem / slot / timer / EventLoop / Personality / HandleTable / WaitQueue / ctx / fault）
ux-unix      Unix 语义（FdTable / SignalState / path / layout）
lator        ABI 策略（syscall 表、布局、解释器路径、设备）
```

darwulator 之前只接了一半：`DarwinBackend` 存在但 `clock_ns` 返回 0、事件循环是自研轮询、fd 表有两套、ncl quota 是临时调过的 27/26/28/24。本轮按 unixulator 的 `src/abi.rs` 重写了 darwulator 的机制层：

- **src/abi.rs**（从 unixulator `src/abi.rs` 适配）：`compat_init` 按 cap kind 发现 startup 授权；`upgrade_root_cnode` 把 init 给的 radix-16 CNode 升级到 radix 20（1M 槽，不再依赖“直接映射 frame 省槽”的 hack，恢复「每映射一 dup cap」的 seL4 语义）；`memmgr_get_untyped` 在 untyped 用尽时通过 IF_MEMMGR 申请子 untyped；`create_any/retype_n/frame_map_any/vspace_*/create_task_in_vspace/recvv/recvv_nb/reply/save_caller/reply_cap/reply_recv_regs` 与 unixulator 同构；`easy_abirt::timer` 通知定时器接入 `recvv`。
- **hostlibc**：保留真实 fd 表/pipe/poll/pread/pwrite 与协作式 libdispatch，`pthread_create` 改用 `abi::spawn_thread(entry, arg, stack_top)` —— worker TCB 配置为共享主线程的 bootinfo IPC buffer（`rt::IPCBUFFER_SLOT`，因 easyrt 的 `IPC_BUF_ADDR` 为进程全局），去掉 per-thread ipb；`create_any` 自旋锁串行化并发 retype。
- **清单对齐**：`src/service.rs` 与 `tests/easyos_qemu/qemu_darwin.ncl` 改为 `own_ep / own_reply / IF_FS_OPEN / untyped(28) / untyped(28) / untyped(27, page-table for easy-alloc) / IF_MEMMGR`，memd `pool_bits=29`，`run_qemu_darwin.sh` 默认 `QEMU_MEM=2G`（Swift 3G）。init 的 `untyped retype failed` 经查是 29-bit 与 memd(pool_bits=29) 冲突，改为 28/28/27 后消失。
- **保留**：`src/winsrv.rs`（no_std winsrv）、`hostlibc` 的 UI 宿主桩、custom `_start`（SysV 16 字节栈对齐）、进程内 Swift 宿主路径。

### 验证（QEMU）

- `PHASE_QEMU_DARWINSERVER_PASS`、`PHASE_QEMU_DARWINSERVER_SWIFT_PASS`、`PHASE_QEMU_FOUNDATION_PASS`、`PHASE_QEMU_FOUNDATION_APP_PASS`
- Foundation 非 UI 21 探针全部 PASS；30 探针中的 UI 依赖子集（p22 系、p27h、plcodable、archives）在后台回归
- `tests/modern/window`、`quartzcore`、`dpi`、`corevideo` PASS
- `tests/modern/async` 已推进到 `readsource=pipe=true byte=true cancelled=true`、`userdata=seen=7 total=7 merged=true`（比迁移前多 2 行）；`concurrency` 段因大量 worker 线程 + radix-20 CNode 内存吃紧仍会 OOM，属于后续阶段（线程/IPC 模型继续向 `easy_abirt::mem` 迁移）。

## 23. 第十七批：modern/async 通过 + 每线程 pthread TLS（2027-01-02）

- **segmented malloc**（`hostlibc`）：easy-alloc 堆（memmgr 16 MiB 块、160 MiB 预增长）
  前加一层按大小类（32B..16KiB）的 segregated free-list，块头 16 字节
  （`class` + `next_or_size`），`free()` 复用而不是立刻归还；>8 KiB 走 raw 分配器。
  Swift Concurrency 的 Task/actor 生命周期短、分配频繁，缓存小块避免碎片与额外 memmgr 租约。
- **pthread TLS 每线程化**：`pthread_key_create` 分配 key（最多 1024），
  `pthread_getspecific/pthread_setspecific` 以 `stack_tid`（主线程 1，worker 2..）索引
  `MAX_TLS_THREADS × MAX_TLS_KEYS` 表；`pthread_key_init_np` 对已创建的 key 设置
  destructor 返回 0。根因：libswiftCore 的 `SwiftTLSContext::get()` 用
  `pthread_key_init_np` + `pthread_getspecific` 缓存当前 Task/executor；旧实现是全局
  单槽，所有 worker 共享主线程的 Task 指针 → `AsyncTask::flagAsRunning`（偏移
  0x4dead 处）解引用空指针 → VM fault（`fault 4 kind=6 ip=0x80004dead addr=48`），
  随后 init 重启 darwinserver。
- **验证**：`tests/modern/async` QEMU PASS：
  `concurrency=group=20 cancelAll=4 asynclet=7 actor=5 main=main stream=0,1,2
  local=local/local cont=42 yield=3 throwgroup=6 sleep=1 spins<400=true`。
  `run_all.sh` 的 modern 门禁扩展为 `corevideo window quartzcore dpi async`。
  C/Swift/Foundation headers/Foundation app 门禁仍全 PASS。

## 24. 第十八批：modern/fs 通过；sys 宿主调用 shim（2027-01-02）

- **hostlibc xattr**：`dw_xattr_set/get/list/remove` 改为内存 xattr 表（按 memfs 路径
  规范化后索引，NUL 列表语义同 Darwin）；补齐 `getxattr/setxattr/listxattr/removexattr`
  导出。`qemu_darwin.ncl` 加 `DW_TRASH_DIR=/tmp/dw_trash`。`tests/modern/fs` QEMU PASS。
- **hostlibc 进程/格式化 shim**：`system`/`_system` 与 `posix_spawn`/`_posix_spawn*` 支持
  `/bin/sh -c` 的 `echo X > PATH`、`mkdir -p`、`touch` 在 memfs 上执行；`waitpid`/`_waitpid`
  立即返回。`snprintf`/`__snprintf_chk` 原来是字面复制（不走 varargs），改为 asm
  varargs 垫片调用 `vsnprintf`（`%s`/`%d` 真实格式化）。`tests/modern/sys` 的
  `spawn=rc=0 pid=1 out=spawned-ok` 已匹配；剩余 `bundle`/`dirs`/`strings` 需要
  NSBundle/NSFileManager 目录语义（`DW_GUEST_EXE` 已加入 ncl env）。

## 25. 第十九批：modern/sys 通过（NSBundle/FileManager/ObjC 桥接，2027-01-02）

- `tests/modern/sys` QEMU PASS（bundle/os/spawn/codesign/dirs/container/strings 全行）。
  修复点：
  1. `DW_GUEST_EXE` 存在时在 memfs 种下 `.app/Contents/{Info.plist,Resources/hello.txt}`；
     `NSBundle._rootPath` 在 easyos 下用 `DW_GUEST_EXE` 确定 .app 根目录。
  2. `hostlibc` 实现 memfs-backed stdio（`fopen/fputs/fwrite/fgetc/fclose/fseek/ftell`），
     C 探针可以把 `Localizable.strings` 写进 memfs；`NSBundle.localizedStringFromTable`
     从 `en.lproj/Localizable.strings` 解析（`DW_APPLE_LANGUAGES`）。
  3. `setenv/unsetenv/putenv` + `getenv` 覆盖表；`NSProcessInfo.environment` 增加
     `DW_TRASH_DIR/DW_GUEST_EXE`。
  4. `system/posix_spawn` 支持 `echo X > 'path'`、`mkdir -p`、`touch`；`snprintf`/
     `__snprintf_chk` 改 asm varargs 垫片走 `vsnprintf`。
  5. **ObjC 桥接**：头文件里 `fileExistsAtPath:`/`createDirectoryAtPath:` 声明成
     `const char *`，但 ObjC 二进制传的是 `NSString*`；`hostlibc` 的 `objc_or_cstr`
     检测 ObjC 对象 isa，用 `dw_objc_className` + `dw_objc_msg0("UTF8String")` 取出
     C 字符串（dw_fs_exists/is_dir/mkdir/remove 都用它）。
  6. `FoundationSurfaceP28.swift` 里 `FileManager.fileExists(atPath: String)` /
     `createDirectory(atPath:...)` 的 `fatalError()` 桩换成 memfs 实现。
- `tests/run_all.sh` 的 modern 门禁扩展为 `corevideo window quartzcore dpi async fs sys`；
  全量 `run_all` 上次跑出 `122 passed, 0 failed`（corevideo/window/quartzcore/dpi/async）。
