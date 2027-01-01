//! objc — minimal objc4 ABI runtime (Phase 0).
//!
//! Exports the ObjC runtime symbols a Swift `@objc` Mach-O needs:
//!   * `objc_msgSend` / `objc_msgSendSuper2` (x86_64 asm dispatch, integer args)
//!   * class/method lookup over the Mach-O `class_t` / `class_ro_t` /
//!     `method_list_t` layout (absolute 24-byte method entries, selector =
//!     C-string pointer)
//!   * `objc_allocWithZone`, `objc_opt_self`, `objc_retain`, `objc_release`,
//!     `objc_retainAutoreleasedReturnValue`, `objc_autoreleaseReturnValue`,
//!     `objc_autoreleasePoolPush/Pop`, `objc_storeStrong`
//!   * the `NSObject` root class + metaclass, `__objc_empty_cache`,
//!     `swift_isaMask`, `$sBOWV` (UnknownObject value witness table)
//!
//! Reference counting is a simple atomic counter at object - 8 (the ObjC
//! "side table" is not needed while everything is in one process and we keep
//! a header word before the object).

#![cfg_attr(feature = "no-std", no_std)]
#![allow(non_snake_case)]

#[cfg(feature = "no-std")]
extern crate alloc;
#[cfg(feature = "no-std")]
use alloc::{boxed::Box, vec, vec::Vec};

mod unwind;
#[cfg(feature = "no-std")]
mod no_std_host;
pub use unwind::dw_register_unwind_image;

use core::ffi::c_void;

#[repr(C)]
pub struct Class {
    pub isa: *const Class,       // +0x00
    pub superclass: *const Class,// +0x08
    pub cache: *mut u8,          // +0x10
    pub vtable: *mut u8,         // +0x18
    /// For ObjC classes: class_ro_t pointer (low 3 bits may be set, 0x2 =
    /// Swift class). For Swift class metadata (objc_class-shaped header):
    /// `data` is not a class_ro_t; Swift's TargetClassMetadata layout puts
    /// the class name at +0x20 and the Swift metadata bits at +0x28.
    pub data: *const u8,         // +0x20
    /// Swift TargetClassMetadata tail (Apple Swift ABI offsets):
    /// flags +0x28, instanceAddressPoint +0x2c, instanceSize +0x30,
    /// instanceAlignMask +0x34, runtimeReserved +0x36, classObjectSize +0x38,
    /// classObjectAlignMask +0x3c, description/descriptor +0x40.
    pub flags: u32,
    pub instance_address_point: u32,
    pub instance_size: u32,
    pub instance_align_mask: u16,
    pub runtime_reserved: u16,
    pub class_object_size: u32,
    pub class_object_align_mask: u32,
    pub class_type: *const u8,
}

unsafe impl Sync for Class {}

#[repr(C)]
struct ClassRO {
    flags: u32,
    instance_start: u32,
    instance_size: u32,
    reserved: u32,
    ivar_layout: *const u8,
    name: *const u8,
    base_methods: *const MethodList,
    base_protocols: *const u8,
    ivars: *const u8,
    weak_ivar_layout: *const u8,
    base_properties: *const u8,
}

#[repr(C)]
pub struct RawClassRO {
    pub flags: u32,
    pub instance_start: u32,
    pub instance_size: u32,
    pub reserved: u32,
    pub ivar_layout: *const u8,
    pub name: *const u8,
    pub base_methods: *const MethodList,
    pub base_protocols: *const u8,
    pub ivars: *const u8,
    pub weak_ivar_layout: *const u8,
    pub base_properties: *const u8,
}
impl RawClassRO {
    pub const fn zeroed() -> Self {
        RawClassRO { flags: 0, instance_start: 0, instance_size: 0, reserved: 0,
            ivar_layout: core::ptr::null(), name: core::ptr::null(),
            base_methods: core::ptr::null(), base_protocols: core::ptr::null(),
            ivars: core::ptr::null(), weak_ivar_layout: core::ptr::null(),
            base_properties: core::ptr::null() }
    }
}

#[repr(C)]
pub struct MethodList {
    entsize_flags: u32,
    count: u32,
}

#[repr(C)]
#[derive(Clone, Copy)]
struct Method {
    name: *const u8,
    types: *const u8,
    imp: usize,
}

// ---- NSObject root class -------------------------------------------------

// Methods: selector name, types, imp. Built at runtime in `objc_init` so the
// static can be zero-initialized (no relocations in Rust statics).
const NS_METHOD_CAP: usize = 32;
/// Raw method list: 8-byte header followed by `Method` entries (method_list_t
/// requires the entries to be contiguous with the header).
const NS_LIST_SIZE: usize = 8 + NS_METHOD_CAP * 24;

#[repr(C)]
struct NSObjectStorage {
    class: Class,
    meta: Class,
    ro: ClassRO,
    meta_ro: ClassRO,
    method_list: [u8; NS_LIST_SIZE],
    meta_method_list: [u8; NS_LIST_SIZE],
    name: [u8; 9],
    sel_names: [[u8; 24]; NS_METHOD_CAP],
}

static mut NS: NSObjectStorage = NSObjectStorage {
    class: Class { isa: core::ptr::null(), superclass: core::ptr::null(), cache: core::ptr::null_mut(), vtable: core::ptr::null_mut(), data: core::ptr::null(), flags: 0, instance_address_point: 0, instance_size: 0, instance_align_mask: 0, runtime_reserved: 0, class_object_size: 0, class_object_align_mask: 0, class_type: core::ptr::null() },
    meta: Class { isa: core::ptr::null(), superclass: core::ptr::null(), cache: core::ptr::null_mut(), vtable: core::ptr::null_mut(), data: core::ptr::null(), flags: 0, instance_address_point: 0, instance_size: 0, instance_align_mask: 0, runtime_reserved: 0, class_object_size: 0, class_object_align_mask: 0, class_type: core::ptr::null() },
    ro: ClassRO { flags: 0, instance_start: 0, instance_size: 0, reserved: 0, ivar_layout: core::ptr::null(), name: core::ptr::null(), base_methods: core::ptr::null(), base_protocols: core::ptr::null(), ivars: core::ptr::null(), weak_ivar_layout: core::ptr::null(), base_properties: core::ptr::null() },
    meta_ro: ClassRO { flags: 0, instance_start: 0, instance_size: 0, reserved: 0, ivar_layout: core::ptr::null(), name: core::ptr::null(), base_methods: core::ptr::null(), base_protocols: core::ptr::null(), ivars: core::ptr::null(), weak_ivar_layout: core::ptr::null(), base_properties: core::ptr::null() },
    method_list: [0u8; NS_LIST_SIZE],
    meta_method_list: [0u8; NS_LIST_SIZE],
    name: *b"NSObject\0",
    sel_names: [[0u8; 24]; NS_METHOD_CAP],
};

unsafe fn write_method(list: &mut [u8; NS_LIST_SIZE], idx: usize, name: *const u8, types: *const u8, imp: usize) {
    let count = u32::from_le_bytes([list[4], list[5], list[6], list[7]]);
    let off = 8 + idx * 24;
    list[off..off+8].copy_from_slice(&(name as usize as u64).to_le_bytes());
    list[off+8..off+16].copy_from_slice(&(types as usize as u64).to_le_bytes());
    list[off+16..off+24].copy_from_slice(&(imp as u64).to_le_bytes());
    let _ = count;
}
unsafe fn set_method_count(list: &mut [u8; NS_LIST_SIZE], n: u32) {
    list[0..4].copy_from_slice(&24u32.to_le_bytes());
    list[4..8].copy_from_slice(&n.to_le_bytes());
}

/// Terminating root superclass metadata for NSObject (Swift dealloc walks up
/// the superclass chain and dereferences each class's isa word).
#[no_mangle]
pub static mut NSObjectRootSentinel: Class = Class {
    isa: core::ptr::null(), superclass: core::ptr::null(), cache: core::ptr::null_mut(),
    vtable: core::ptr::null_mut(), data: core::ptr::null(), flags: 0, instance_address_point: 0, instance_size: 0, instance_align_mask: 0, runtime_reserved: 0, class_object_size: 0, class_object_align_mask: 0, class_type: core::ptr::null(),
};

/// A class object preceded by its Swift value-witness-table slot (class-8).
#[repr(C)]
pub struct ClassBox {
    /// Minimal Swift context descriptor (TargetClassDescriptor) backing the
    /// class metadata's Description slot (+0x40) for the Swift runtime.
    pub desc: [u64; 8],
    /// Value witness table pointer, immediately before `class` (class-8).
    pub vwt: *const ValueWitnessTable,
    pub class: Class,
}

/// Exported class objects (bound by the loader to `_OBJC_CLASS_$_NSObject`).
#[no_mangle]
pub static mut NSObjectClassBox: ClassBox = ClassBox { desc: [0; 8], vwt: core::ptr::null(), class: Class {
    isa: core::ptr::null(), superclass: core::ptr::null(), cache: core::ptr::null_mut(),
    vtable: core::ptr::null_mut(), data: core::ptr::null(), flags: 0, instance_address_point: 0, instance_size: 0, instance_align_mask: 0, runtime_reserved: 0, class_object_size: 0, class_object_align_mask: 0, class_type: core::ptr::null(),
} };
#[no_mangle]
pub static mut NSObjectMetaClassBox: ClassBox = ClassBox { desc: [0; 8], vwt: core::ptr::null(), class: Class {
    isa: core::ptr::null(), superclass: core::ptr::null(), cache: core::ptr::null_mut(),
    vtable: core::ptr::null_mut(), data: core::ptr::null(), flags: 0, instance_address_point: 0, instance_size: 0, instance_align_mask: 0, runtime_reserved: 0, class_object_size: 0, class_object_align_mask: 0, class_type: core::ptr::null(),
} };

/// Native NSBundle class (declared in the Foundation Clang module, implemented
/// by Swift extensions as categories). Foundation (Apple and our overlay) is a
/// Clang-imported ObjC class there, so the class object lives in the runtime.
#[repr(C)]
struct NSBundleStorage {
    class: Class,
    meta: Class,
    ro: ClassRO,
    meta_ro: ClassRO,
    name: [u8; 16],
}

static mut NSB: NSBundleStorage = NSBundleStorage {
    class: Class { isa: core::ptr::null(), superclass: core::ptr::null(), cache: core::ptr::null_mut(), vtable: core::ptr::null_mut(), data: core::ptr::null(), flags: 0, instance_address_point: 0, instance_size: 0, instance_align_mask: 0, runtime_reserved: 0, class_object_size: 0, class_object_align_mask: 0, class_type: core::ptr::null() },
    meta: Class { isa: core::ptr::null(), superclass: core::ptr::null(), cache: core::ptr::null_mut(), vtable: core::ptr::null_mut(), data: core::ptr::null(), flags: 0, instance_address_point: 0, instance_size: 0, instance_align_mask: 0, runtime_reserved: 0, class_object_size: 0, class_object_align_mask: 0, class_type: core::ptr::null() },
    ro: ClassRO { flags: 0, instance_start: 0, instance_size: 0, reserved: 0, ivar_layout: core::ptr::null(), name: core::ptr::null(), base_methods: core::ptr::null(), base_protocols: core::ptr::null(), ivars: core::ptr::null(), weak_ivar_layout: core::ptr::null(), base_properties: core::ptr::null() },
    meta_ro: ClassRO { flags: 0, instance_start: 0, instance_size: 0, reserved: 0, ivar_layout: core::ptr::null(), name: core::ptr::null(), base_methods: core::ptr::null(), base_protocols: core::ptr::null(), ivars: core::ptr::null(), weak_ivar_layout: core::ptr::null(), base_properties: core::ptr::null() },
    name: [0u8; 16],
};

#[no_mangle]
pub static mut NSBundleClassBox: ClassBox = ClassBox { desc: [0; 8], vwt: core::ptr::null(), class: Class {
    isa: core::ptr::null(), superclass: core::ptr::null(), cache: core::ptr::null_mut(),
    vtable: core::ptr::null_mut(), data: core::ptr::null(), flags: 0, instance_address_point: 0, instance_size: 0, instance_align_mask: 0, runtime_reserved: 0, class_object_size: 0, class_object_align_mask: 0, class_type: core::ptr::null(),
} };
#[no_mangle]
pub static mut NSBundleMetaClassBox: ClassBox = ClassBox { desc: [0; 8], vwt: core::ptr::null(), class: Class {
    isa: core::ptr::null(), superclass: core::ptr::null(), cache: core::ptr::null_mut(),
    vtable: core::ptr::null_mut(), data: core::ptr::null(), flags: 0, instance_address_point: 0, instance_size: 0, instance_align_mask: 0, runtime_reserved: 0, class_object_size: 0, class_object_align_mask: 0, class_type: core::ptr::null(),
} };

#[no_mangle]
pub static mut __objc_empty_cache: [u64; 2] = [0, 0];

#[no_mangle]
pub static mut swift_isaMask: usize = 0x0000_7fff_ffff_fff8;

// ---- NSObject methods (C ABI) --------------------------------------------

#[cfg(not(feature = "no-std"))]
use darwulator_hostsys::hostlibc5::{calloc, free, write, abort, mmap};
#[cfg(feature = "no-std")]
use crate::no_std_host::{calloc, free, write, abort, mmap};

extern "C" fn ns_alloc(_self: *mut Class, _sel: *const u8) -> *mut u8 {
    objc_allocWithZone(_self)
}
extern "C" fn ns_init(self_: *mut u8, _sel: *const u8) -> *mut u8 { self_ }
extern "C" fn ns_dealloc(self_: *mut u8, _sel: *const u8) {
    objc_release(self_)
}
extern "C" fn ns_class(self_: *mut u8, _sel: *const u8) -> *const Class {
    unsafe { *(self_ as *const *const Class) }
}
/// `+class` on a class object (metaclass method): return the class itself.
/// The metaclass's isa is the metaclass, so `ns_class` would return the
/// metaclass instead of the class object.
extern "C" fn ns_meta_class(self_: *mut u8, _sel: *const u8) -> *const Class {
    self_ as *const Class
}
extern "C" fn ns_self(self_: *mut u8, _sel: *const u8) -> *mut u8 { self_ }
extern "C" fn ns_copy(self_: *mut u8, _sel: *const u8) -> *mut u8 { objc_retain(self_) }
extern "C" fn ns_mutableCopy(self_: *mut u8, _sel: *const u8) -> *mut u8 { objc_retain(self_) }
extern "C" fn ns_retain(self_: *mut u8, _sel: *const u8) -> *mut u8 {
    objc_retain(self_)
}
extern "C" fn ns_release(self_: *mut u8, _sel: *const u8) {
    objc_release(self_)
}
extern "C" fn ns_autorelease(self_: *mut u8, _sel: *const u8) -> *mut u8 { self_ }
extern "C" fn ns_responds(self_: *mut u8, _sel: *const u8, s: *const u8) -> i8 {
    let cls = unsafe { *(self_ as *const *const Class) };
    unsafe { if lookup_method(cls, s).is_some() { 1 } else { 0 } }
}
extern "C" fn ns_isKindOf(self_: *mut u8, _sel: *const u8, other: *const Class) -> i8 {
    let mut cls = unsafe { *(self_ as *const *const Class) };
    while !cls.is_null() {
        if cls == other { return 1; }
        cls = unsafe { (*cls).superclass };
    }
    0
}
extern "C" fn ns_class_alloc(_self: *const Class, _sel: *const u8) -> *mut u8 {
    objc_allocWithZone(_self)
}
extern "C" fn ns_isEqual(self_: *mut u8, _sel: *const u8, other: *mut u8) -> i8 {
    if self_ == other { 1 } else { 0 }
}
extern "C" fn ns_hash(self_: *mut u8, _sel: *const u8) -> usize {
    (self_ as usize) >> 4
}
extern "C" fn ns_description(self_: *mut u8, _sel: *const u8) -> *mut u8 {
    self_
}
extern "C" fn ns_noop(_self_: *mut u8, _sel: *const u8) {}
extern "C" fn ns_noop1(_self_: *mut u8, _sel: *const u8, _a: *mut u8) {}

extern "C" fn generic_class_imp(self_: *mut Class, _sel: *const u8) -> *mut Class {
    unsafe {
        let isa = *(self_ as *const *const Class);
        if (isa as usize & !7usize) == (self_ as usize & !7usize) { self_ } else { isa as *mut Class }
    }
}

fn set_sel(dst: &mut [u8; 24], s: &[u8]) {
    let n = core::cmp::min(s.len(), 23);
    dst[..n].copy_from_slice(&s[..n]);
    dst[n] = 0;
}

/// Initialize the NSObject root class and metaclass. Called once by the
/// runner before the guest entry point.
pub fn objc_init() {
    unsafe {
        init_bowv();
        let ns = &raw mut NS as *mut NSObjectStorage;
        let cls = &mut (*ns).class as *mut Class;
        let meta = &mut (*ns).meta as *mut Class;
        (*ns).name = *b"NSObject\0";
        (*ns).ro.flags = 2; // RO_ROOT
        (*ns).ro.instance_size = 8;
        (*ns).ro.instance_start = 8;
        (*ns).ro.name = (*ns).name.as_ptr();
        (*ns).meta_ro.flags = 1 | 2; // RO_META | RO_ROOT
        (*ns).meta_ro.instance_size = 40;
        (*ns).meta_ro.instance_start = 40;
        (*ns).meta_ro.name = (*ns).name.as_ptr();

        let inst: [(&[u8], &[u8], usize); 20] = [
            (b"init\0", b"@16@0:8\0", ns_init as *const () as usize),
            (b"dealloc\0", b"v16@0:8\0", ns_dealloc as *const () as usize),
            (b"class\0", b"#16@0:8\0", ns_class as *const () as usize),
            (b"retain\0", b"@16@0:8\0", ns_retain as *const () as usize),
            (b"release\0", b"v16@0:8\0", ns_release as *const () as usize),
            (b"autorelease\0", b"@16@0:8\0", ns_autorelease as *const () as usize),
            (b"respondsToSelector:\0", b"c24@0:8:16\0", ns_responds as *const () as usize),
            (b"isKindOfClass:\0", b"c24@0:8#16\0", ns_isKindOf as *const () as usize),
            (b"alloc\0", b"@16@0:8\0", ns_alloc as *const () as usize),
            (b"self\0", b"@16@0:8\0", ns_self as *const () as usize),
            (b"copy\0", b"@16@0:8\0", ns_copy as *const () as usize),
            (b"mutableCopy\0", b"@16@0:8\0", ns_mutableCopy as *const () as usize),
            (b"isEqual:\0", b"c24@0:8@16\0", ns_isEqual as *const () as usize),
            (b"isEqualTo:\0", b"c24@0:8@16\0", ns_isEqual as *const () as usize),
            (b"hash\0", b"Q16@0:8\0", ns_hash as *const () as usize),
            (b"description\0", b"@16@0:8\0", ns_description as *const () as usize),
            (b"willChangeValueForKey:\0", b"v24@0:8@16\0", ns_noop1 as *const () as usize),
            (b"didChangeValueForKey:\0", b"v24@0:8@16\0", ns_noop1 as *const () as usize),
            (b"willChangeValueForKey:withSetMutation:usingObjects:\0", b"v40@0:8@16Q24@32\0", ns_noop as *const () as usize),
            (b"didChangeValueForKey:withSetMutation:usingObjects:\0", b"v40@0:8@16Q24@32\0", ns_noop as *const () as usize),
        ];
        // static type strings
        static TYPES: [&[u8]; 20] = [b"@16@0:8\0", b"v16@0:8\0", b"#16@0:8\0", b"@16@0:8\0",
            b"v16@0:8\0", b"@16@0:8\0", b"c24@0:8:16\0", b"c24@0:8#16\0", b"@16@0:8\0", b"@16@0:8\0",
            b"@16@0:8\0", b"@16@0:8\0", b"c24@0:8@16\0", b"c24@0:8@16\0", b"Q16@0:8\0", b"@16@0:8\0",
            b"v24@0:8@16\0", b"v24@0:8@16\0", b"v40@0:8@16Q24@32\0", b"v40@0:8@16Q24@32\0"];
        for i in 0..inst.len() {
            set_sel(&mut (*ns).sel_names[i], inst[i].0);
            let name_ptr = (*ns).sel_names[i].as_ptr();
            write_method(&mut (*ns).method_list, i, name_ptr, TYPES[i].as_ptr(), inst[i].2);
        }
        set_method_count(&mut (*ns).method_list, inst.len() as u32);
        (*ns).ro.base_methods = (*ns).method_list.as_ptr() as *const MethodList;

        // metaclass methods: class-level alloc/class/self.  Use selector
        // slots beyond the instance method count so the two lists do not
        // alias each other (NS_METHOD_CAP = 20, instance uses 0..16).
        static MTYPES: [&[u8]; 3] = [b"@16@0:8\0", b"#16@0:8\0", b"@16@0:8\0"];
        set_sel(&mut (*ns).sel_names[24], b"alloc\0");
        set_sel(&mut (*ns).sel_names[25], b"class\0");
        set_sel(&mut (*ns).sel_names[26], b"self\0");
        write_method(&mut (*ns).meta_method_list, 0, (*ns).sel_names[24].as_ptr(), MTYPES[0].as_ptr(), ns_class_alloc as *const () as usize);
        write_method(&mut (*ns).meta_method_list, 1, (*ns).sel_names[25].as_ptr(), MTYPES[1].as_ptr(), ns_meta_class as *const () as usize);
        write_method(&mut (*ns).meta_method_list, 2, (*ns).sel_names[26].as_ptr(), MTYPES[2].as_ptr(), ns_self as *const () as usize);
        set_method_count(&mut (*ns).meta_method_list, 3);
        (*ns).meta_ro.base_methods = (*ns).meta_method_list.as_ptr() as *const MethodList;

        (*cls).isa = meta;
        (*cls).superclass = core::ptr::null();
        (*cls).cache = &raw mut __objc_empty_cache as *mut u8;
        (*cls).data = (&(*ns).ro as *const ClassRO as usize | 2) as *const u8;
        (*cls).flags = 0;
        (*cls).instance_address_point = 8;
        (*cls).instance_size = 8;
        (*cls).instance_align_mask = 7;
        (*cls).class_object_size = 40;
        (*cls).class_object_align_mask = 7;
        (*meta).isa = meta;
        (*meta).superclass = cls; // root metaclass's superclass is the root class
        (*meta).cache = &raw mut __objc_empty_cache as *mut u8;
        (*meta).data = &(*ns).meta_ro as *const ClassRO as *const u8;
        (*meta).instance_address_point = 40;
        (*meta).instance_size = 40;
        (*meta).instance_align_mask = 7;
        (*meta).class_object_size = 40;
        (*meta).class_object_align_mask = 7;

        NSObjectClassBox.vwt = &raw const BOWV;
        NSObjectMetaClassBox.vwt = &raw const BOWV;
        NSObjectClassBox.desc[0] = 0x10; // ContextDescriptorKind::Class
        NSObjectMetaClassBox.desc[0] = 0x10;
        NSObjectClassBox.class = (*cls).clone();
        NSObjectMetaClassBox.class = (*meta).clone();
        NSObjectClassBox.class.class_type = NSObjectClassBox.desc.as_ptr() as *const u8;
        NSObjectMetaClassBox.class.class_type = NSObjectMetaClassBox.desc.as_ptr() as *const u8;
        NSObjectClassBox.class.isa = &raw const NSObjectMetaClassBox.class as *const Class;
        NSObjectClassBox.class.data = (*cls).data;
        NSObjectMetaClassBox.class.isa = &raw const NSObjectMetaClassBox.class as *const Class;
        NSObjectMetaClassBox.class.superclass = &raw const NSObjectClassBox.class as *const Class;
        NSObjectClassBox.class.superclass = &raw const NSObjectRootSentinel as *const Class;
        NSObjectMetaClassBox.class.data = (*meta).data;
        (*cls).superclass = &raw const NSObjectClassBox.class as *const Class;

        // NSBundle: subclass of NSObject, instance size 8, no native methods
        // (all methods come from Foundation.swift extensions / categories).
        let nb = &raw mut NSB as *mut NSBundleStorage;
        let np = (*nb).name.as_mut_ptr(); core::ptr::copy_nonoverlapping(b"NSBundle\0".as_ptr(), np, 9);
        (*nb).ro.flags = 0;
        (*nb).ro.instance_size = 8;
        (*nb).ro.instance_start = 8;
        (*nb).ro.name = (*nb).name.as_ptr();
        (*nb).meta_ro.flags = 1; // RO_META
        (*nb).meta_ro.instance_size = 40;
        (*nb).meta_ro.instance_start = 40;
        (*nb).meta_ro.name = (*nb).name.as_ptr();
        let ncls = &mut (*nb).class as *mut Class;
        let nmeta = &mut (*nb).meta as *mut Class;
        (*ncls).isa = nmeta;
        (*ncls).superclass = &raw const NSObjectClassBox.class as *const Class;
        (*ncls).cache = &raw mut __objc_empty_cache as *mut u8;
        (*ncls).data = &(*nb).ro as *const ClassRO as *const u8;
        (*nmeta).isa = &raw const NSObjectMetaClassBox.class as *const Class;
        (*nmeta).superclass = &raw const NSObjectMetaClassBox.class as *const Class;
        (*nmeta).cache = &raw mut __objc_empty_cache as *mut u8;
        (*nmeta).data = &(*nb).meta_ro as *const ClassRO as *const u8;
        NSBundleClassBox.vwt = &raw const BOWV;
        NSBundleMetaClassBox.vwt = &raw const BOWV;
        NSBundleClassBox.desc[0] = 0x10;
        NSBundleMetaClassBox.desc[0] = 0x10;
        NSBundleClassBox.class = (*ncls).clone();
        NSBundleMetaClassBox.class = (*nmeta).clone();
        NSBundleClassBox.class.class_type = NSBundleClassBox.desc.as_ptr() as *const u8;
        NSBundleMetaClassBox.class.class_type = NSBundleMetaClassBox.desc.as_ptr() as *const u8;
        NSBundleClassBox.class.isa = &raw const NSBundleMetaClassBox.class as *const Class;
        NSBundleClassBox.class.superclass = &raw const NSObjectClassBox.class as *const Class;
        NSBundleMetaClassBox.class.isa = &raw const NSObjectMetaClassBox.class as *const Class;
        NSBundleMetaClassBox.class.superclass = &raw const NSObjectMetaClassBox.class as *const Class;
    }
    unwind::init_constant_string();
}


impl Clone for Class {
    fn clone(&self) -> Self {
        Class { isa: self.isa, superclass: self.superclass, cache: self.cache, vtable: self.vtable, data: self.data, flags: self.flags, instance_address_point: self.instance_address_point, instance_size: self.instance_size, instance_align_mask: self.instance_align_mask, runtime_reserved: self.runtime_reserved, class_object_size: self.class_object_size, class_object_align_mask: self.class_object_align_mask, class_type: self.class_type }
    }
}

// ---- method lookup -------------------------------------------------------

unsafe fn cstr_eq(a: *const u8, b: *const u8) -> bool {
    let mut i = 0usize;
    loop {
        let x = *a.add(i);
        let y = *b.add(i);
        if x != y { return false; }
        if x == 0 { return true; }
        i += 1;
        if i > 4096 { return false; }
    }
}

/// Look up `sel` starting at class `start` walking the superclass chain.
static SWIFT_CLASS_INIT: core::sync::atomic::AtomicUsize = core::sync::atomic::AtomicUsize::new(0);

/// Register libswiftCore's `swift_getInitializedObjCClass` so Swift @objc
/// classes get their runtime metadata (field offsets) initialized.
#[no_mangle]
pub extern "C" fn dw_objc_set_swift_initializer(f: usize) {
    SWIFT_CLASS_INIT.store(f, core::sync::atomic::Ordering::Relaxed);
}

core::arch::global_asm!(
    ".text",
    ".globl dw_objc_call_swift_meta",
    "dw_objc_call_swift_meta:",
    "push rbx",
    "push rbp",
    "push r12",
    "push r13",
    "push r14",
    "push r15",
    "sub rsp, 8",
    "mov rax, rsi",           // function pointer
    "mov r13, rdi",           // swiftself = metadata pointer
    "call rax",
    "add rsp, 8",
    "pop r15",
    "pop r14",
    "pop r13",
    "pop r12",
    "pop rbp",
    "pop rbx",
    "ret",
);

extern "C" {
    fn dw_objc_call_swift_meta(meta: *const Class, f: usize);
}

fn init_swift_class(cls: *const Class) {
    let f = SWIFT_CLASS_INIT.load(core::sync::atomic::Ordering::Relaxed);
    if f != 0 && !cls.is_null() {
        unsafe { dw_objc_call_swift_meta(cls, f); }
    }
}

#[no_mangle]
pub extern "C" fn dw_objc_init_swift_classes() {
    unsafe {
        #[cfg(not(feature = "no-std"))]
        if std::env::var("DW_OBJC_DEBUG").is_ok() { eprintln!("[objc] init_swift_classes f={:#x} count={}", SWIFT_CLASS_INIT.load(core::sync::atomic::Ordering::Relaxed), CLASS_COUNT); }
        for i in 0..CLASS_COUNT {
            let c = CLASS_PTRS[i];
            if !c.is_null() && ((*c).data as usize & 2) != 0 {
                init_swift_class(c);
            }
        }
        unwind::fix_constant_string_super();
    }
}


// ---- property accessors (objc_setProperty / objc_getProperty) ------------
// These are the runtime helpers clang emits for @property setters/getters
// with custom behaviours (copy/retain/atomic). They live at an offset inside
// the object; our object header is 8 bytes and ivar offsets are positive.
#[no_mangle]
pub unsafe extern "C" fn _objc_setProperty_nonatomic_copy(obj: *mut u8, _sel: *const u8, value: *mut u8, offset: isize) {
    let slot = obj.offset(offset) as *mut *mut u8;
    if !value.is_null() { objc_retain(value); }
    let old = *slot;
    *slot = value;
    if !old.is_null() && old != value { objc_release(old); }
}
#[no_mangle]
pub unsafe extern "C" fn _objc_setProperty_atomic_copy(obj: *mut u8, _sel: *const u8, value: *mut u8, offset: isize) {
    _objc_setProperty_nonatomic_copy(obj, _sel, value, offset);
}
#[no_mangle]
pub unsafe extern "C" fn _objc_setProperty_nonatomic(obj: *mut u8, _sel: *const u8, value: *mut u8, offset: isize) {
    let slot = obj.offset(offset) as *mut *mut u8;
    if !value.is_null() { objc_retain(value); }
    let old = *slot;
    *slot = value;
    if !old.is_null() && old != value { objc_release(old); }
}
#[no_mangle]
pub unsafe extern "C" fn _objc_setProperty_atomic(obj: *mut u8, _sel: *const u8, value: *mut u8, offset: isize) {
    _objc_setProperty_nonatomic(obj, _sel, value, offset);
}
#[no_mangle]
pub unsafe extern "C" fn _objc_setProperty(obj: *mut u8, sel: *const u8, value: *mut u8, offset: isize, _atomic: i8, _copy: i8) {
    _objc_setProperty_nonatomic(obj, sel, value, offset);
}
#[no_mangle]
pub unsafe extern "C" fn _objc_getProperty(obj: *mut u8, _sel: *const u8, offset: isize, _atomic: i8) -> *mut u8 {
    *(obj.offset(offset) as *const *mut u8)
}
#[no_mangle]
pub unsafe extern "C" fn _objc_copyStruct(dst: *mut c_void, src: *const c_void, size: isize, _atomic: i8, _hasStrong: i8) {
    if !dst.is_null() && !src.is_null() && size > 0 {
        core::ptr::copy_nonoverlapping(src as *const u8, dst as *mut u8, size as usize);
    }
}

#[no_mangle]
pub extern "C" fn _objc_enumerationMutation(_obj: *mut u8, _state: *mut c_void) {}
#[no_mangle]
pub extern "C" fn _objc_enumerationMutationWithState(_obj: *mut u8, _state: *mut c_void) {}
#[no_mangle]
pub extern "C" fn _objc_enumerationMutationWithStateFast(_obj: *mut u8, _state: *mut c_void) {}

/// True when `cls` has a plausible class_ro_t (guards the walk against
/// Swift metaclasses whose `data` slot is not a class_ro_t / garbage).
unsafe fn ro_is_plausible(cls: *const Class) -> bool {
    if cls.is_null() { return false; }
    let d = (*cls).data as usize & !7usize;
    if d < 0x10000 || d > 0x0000_7fff_ffff_f000 { return false; }
    let ro = d as *const ClassRO;
    let np = (*ro).name;
    let na = np as usize;
    na >= 0x10000 && na <= 0x0000_7fff_ffff_f000
}

pub unsafe fn lookup_method(start: *const Class, sel: *const u8) -> Option<usize> {
    // Swift class objects carry flag bits in the low 3 bits of the isa.
    let mut cls = (start as usize & !7usize) as *const Class;
    let mut depth = 0;
    while !cls.is_null() && depth < 64 {
        // Dynamic methods (class_addMethod / swizzling) take precedence.
        if let Some(imp) = unsafe { dyn_find(cls, sel) } { return Some(imp); }
        // Category methods (compiled extensions) take precedence per class.
        for i in 0..unsafe { CAT_COUNT } {
            let c = unsafe { CATS[i] };
            if c.cls == cls {
                if let Some(imp) = lookup_in_list(c.methods, sel) { return Some(imp); }
            }
        }
        if ro_is_plausible(cls) {
            let data = ((*cls).data as usize & !7) as *const ClassRO;
            let ml = (*data).base_methods;
            if !ml.is_null() {
                if let Some(imp) = lookup_in_list(ml, sel) { return Some(imp); }
            }
        }
        cls = (*cls).superclass;
        depth += 1;
    }
    // Last-resort fallback: Swift subclass metadata can carry an unusable
    // `superclass` pointer (Swift metadata layout), so inherited class
    // methods such as +[NSWindow standardWindowButton:] are missed by the
    // walk above.  Search every registered class's method lists (metaclass +
    // class + categories) for the selector; pointer compares only.
    let mut found_any = None;
    unsafe {
        for i in 0..CLASS_COUNT {
            let k = (CLASS_PTRS[i] as usize & !7usize) as *const Class;
            if k.is_null() { continue; }
            let isa = (*(k as *const *const Class) as usize & !7usize) as *const Class;
            for cand in [isa, k] {
                if cand.is_null() { continue; }
                if let Some(imp) = dyn_find(cand, sel) { found_any = Some(imp); break; }
                for c in 0..CAT_COUNT {
                    let cat = CATS[c];
                    if cat.cls == cand {
                        if let Some(imp) = lookup_in_list(cat.methods, sel) { found_any = Some(imp); break; }
                    }
                }
                if found_any.is_some() { break; }
                if ro_is_plausible(cand) {
                    let data = ((*cand).data as usize & !7) as *const ClassRO;
                    let ml = (*data).base_methods;
                    if !ml.is_null() {
                        if let Some(imp) = lookup_in_list(ml, sel) { found_any = Some(imp); break; }
                    }
                }
            }
            if found_any.is_some() { break; }
        }
    }
    found_any
}

#[no_mangle]
pub extern "C" fn dw_objc_lookup(start: *const Class, sel: *const u8) -> usize {
    unsafe {
        if (start as usize) == ZOMBIE_ISA {
            let pfx = b"[objc] message sent to deallocated object (zombie): ";
            let mut msg = [0u8; 160];
            msg[..pfx.len()].copy_from_slice(pfx);
            let mut n = pfx.len();
            let mut i = 0usize;
            while i < 80 {
                let c = *sel.add(i);
                if c == 0 || n >= msg.len() - 1 { break; }
                msg[n] = c; n += 1; i += 1;
            }
            msg[n] = b'\n'; n += 1;
            
            write(2, msg.as_ptr(), n);
            
            abort();
        }
        if let Some(imp) = lookup_method(start, sel) { return imp; }
        #[cfg(not(feature = "no-std"))]
        if std::env::var("DW_OBJC_DEBUG").is_ok() {
            let c = (start as usize & !7usize) as *const Class;
            let ro = if c.is_null() { core::ptr::null() } else { (((*c).data as usize) & !7) as *const ClassRO };
            let ro2 = if c.is_null() { core::ptr::null() } else { (*c).data as *const ClassRO };
            eprintln!("[objc] no method sel={:?} start={:p} isa={:p} data={:p} ro_flags={:#x} name={:?}", std::ffi::CStr::from_ptr(sel as *const i8), start, if c.is_null(){core::ptr::null()} else {(*c).isa}, if c.is_null(){core::ptr::null()} else {(*c).data}, if ro.is_null(){0}else{(*ro).flags}, if ro2.is_null(){ "?".to_string() } else { std::ffi::CStr::from_ptr((*ro2).name as *const i8).to_string_lossy().into_owned() });
        }
        // Universal fallbacks for Swift root classes (_TtCs12_SwiftObject) whose
        // metaclass chain has no NSObject root: `class` is sent during metadata
        // setup.
        {
            let mut i = 0usize;
            let want = b"class";
            let mut eq = true;
            while i <= want.len() {
                let c = *sel.add(i);
                let w = if i < want.len() { want[i] } else { 0 };
                if c != w { eq = false; break; }
                if w == 0 { break; }
                i += 1;
            }
            if eq { return generic_class_imp as *const () as usize; }
        }
        // Method not found: report and abort.
        let mut msg = [0u8; 128];
        let pfx = b"[objc] unrecognized selector: ";
        msg[..pfx.len()].copy_from_slice(pfx);
        let mut n = pfx.len();
        let mut i = 0usize;
        while i < 80 {
            let c = *sel.add(i);
            if c == 0 || n >= msg.len() { break; }
            msg[n] = c; n += 1; i += 1;
        }
        msg[n] = b'\n'; n += 1;
        
        write(2, msg.as_ptr(), n);
        
        abort()
    }
}

// ---- runtime API ---------------------------------------------------------

/// `objc_alloc` — clang emits this for `[[Class alloc] init]` (it forwards to
/// the class's `alloc` method when present; otherwise allocWithZone:nil).

#[no_mangle]
pub extern "C" fn objc_alloc(cls0: *const Class) -> *mut u8 {
    unsafe {
        if cls0.is_null() { return core::ptr::null_mut(); }
        let cls = (cls0 as usize & !7usize) as *const Class;
        if let Some(imp) = lookup_method(cls, b"alloc\0".as_ptr()) {
            let f: extern "C" fn(*const Class) -> *mut u8 = core::mem::transmute(imp);
            return f(cls);
        }
        objc_allocWithZone(cls)
    }
}


/// Best-effort value size for a Swift type metadata pointer: use the value
/// witness table size if present, else 8 bytes.
unsafe fn swift_type_size(_meta: *const u8) -> usize { 8 }

/// Realize a class the way objc4's realizeClassWithoutSwift /
/// reconcileInstanceVariables does: make sure the superclass is realized and
/// slide this class's ivars (class_ro_t instanceStart/instanceSize) if the
/// superclass has grown.  Swift subclasses of ObjC classes carry a relative
/// instanceSize (just their own fields, e.g. 8) and need the superclass size
/// added before allocation; otherwise `allocWithZone` under-allocates and
/// field stores overwrite neighbouring heap chunks.
pub unsafe fn realize_class(cls0: *const Class) {
    let cls = class_ptr(cls0);
    if cls.is_null() { return; }
    let data = (*cls).data as usize;
    let is_swift = data & 2 != 0;
    let ro = (data & !7) as *mut ClassRO;
    if ro.is_null() { return; }
    let sup = (*cls).superclass as *const Class;
    if !sup.is_null() { realize_class(sup); }
    let start = (*ro).instance_start as usize;
    // Only slide when the superclass is a real ObjC class (its `data` points
    // to a plausible class_ro_t). Swift classes' `data` is the Swift
    // metadata descriptor field, not a class_ro_t, and SwiftObject-rooted
    // classes already carry absolute sizes from the Swift compiler.
    let sup_size = if sup.is_null() {
        0
    } else {
        let sdata = (*(sup as *const Class)).data as usize;
        let sro = (sdata & !7) as *const ClassRO;
        // Plausible class_ro_t: name points into the loaded image range and
        // starts with a printable character.  Swift runtime classes (e.g.
        // SwiftObject) store a different structure in `data`; reading it as
        // class_ro_t yields garbage and must be skipped.
        if sro.is_null() {
            0
        } else {
            let nm = (*sro).name as usize;
            let plausible = nm >= 0x10000
                && nm <= 0x0000_7fff_ffff_f000
                && (nm & 0xfff) != 0xfff
                && unsafe { *((nm) as *const u8) } >= 0x20;
            if plausible && ((*sro).instance_size as usize) < 0x10000 {
                (*sro).instance_size as usize
            } else {
                0
            }
        }
    };
    if sup_size > start {
        let delta = sup_size - start;
        (*ro).instance_size = (*ro).instance_size.wrapping_add(delta as u32);
        (*ro).instance_start = sup_size as u32;
    }
    if is_swift {
        let isz = ((*ro).instance_size as usize).max(8);
        let meta_sz = *((cls as *const u8).add(0x30) as *const u32) as usize;
        let final_sz = isz.max(meta_sz);
        *((cls as *const u8).add(0x30) as *mut u32) = final_sz as u32;
    }
}

#[no_mangle]
pub extern "C" fn objc_allocWithZone(cls0: *const Class) -> *mut u8 {
    unsafe {
        let cls = (cls0 as usize & !7usize) as *const Class;
        realize_class(cls);
        let data = ((*cls).data as usize & !7) as *const ClassRO;
        let is_swift = ((*cls).data as usize & 2) != 0;
        if is_swift { init_swift_class(cls); }
        let mut size = if is_swift {
            // Swift class metadata: InstanceSize at class + 0x48
            *(cls as *const u8).add(0x30).cast::<u32>() as usize
        } else if !data.is_null() { (*data).instance_size as usize } else { 8 };
        if size == 0 && !data.is_null() { size = (*data).instance_size as usize; }
        if is_swift {
            // Swift @objc class layout: +0 = isa, +8 = Swift inline refcount
            // (RefCountBits), then stored properties at the field offsets
            // recorded in the class's field-offset vector. Only follow the
            // vector when the slot at +0x10 actually points into the loaded
            // guest image range (ObjC-style metadata uses +0x10 for the method
            // cache, which can hold a host address).
            let offp = (cls as *const u8).add(0x10) as *const *const u32;
            let pv = *offp as usize;
            if pv >= 0x1_0000_0000 && pv < 0x10_0000_0000 && pv % 4 == 0 {
                let mut max_end = 16usize;
                let mut i = 0usize;
                loop {
                    let offp = (cls as *const u8).add(0x10 + i * 8) as *const *const u32;
                    let off = *offp;
                    if off.is_null() { break; }
                    let o = *off as usize;
                    let after = off.add(1) as *const *const u8;
                    let meta = *after;
                    let sz = if meta.is_null() { 8 } else { swift_type_size(meta) };
                    if o != 0 { let e = o + sz; if e > max_end { max_end = e; } }
                    i += 1;
                    if i > 64 { break; }
                }
                if max_end > size { size = max_end; }
            }
        }
        let size = size.max(8);
        // 8-byte refcount header before the object
        let p = calloc(1, size + 8);
        if p.is_null() { return core::ptr::null_mut(); }
        *(p as *mut u64) = 1;
        let obj = p.add(8);
        *(obj as *mut *const Class) = cls;
        alloc_track(obj);
        obj
    }
}


#[no_mangle]
pub extern "C" fn objc_opt_self(cls: *const Class) -> *const Class {
    unsafe { realize_class(cls); }
    cls
}

#[no_mangle] pub extern "C" fn objc_opt_class(obj: *const c_void) -> *const Class {
    if obj.is_null() { return core::ptr::null(); }
    unsafe { *(obj as *const *const Class) }
}
#[no_mangle] pub extern "C" fn objc_opt_isKindOfClass(obj: *const c_void, cls: *const Class) -> u8 {
    if obj.is_null() || cls.is_null() { return 0; }
    let mut c = unsafe { *(obj as *const *const Class) };
    while !c.is_null() {
        if (c as usize & !7usize) == (cls as usize & !7usize) { return 1; }
        c = unsafe { (*c).superclass };
    }
    0
}
#[no_mangle] pub extern "C" fn objc_opt_new(cls: *const Class) -> *mut c_void {
    if cls.is_null() { return core::ptr::null_mut(); }
    let imp = dw_objc_lookup(cls, b"alloc\0".as_ptr());
    if imp != 0 {
        let f: extern "C" fn(*const Class, *const u8) -> *mut c_void = unsafe { core::mem::transmute(imp) };
        let o = f(cls, b"alloc\0".as_ptr());
        if !o.is_null() {
            let init = dw_objc_lookup(unsafe { *(o as *const *const Class) }, b"init\0".as_ptr());
            if init != 0 {
                let g: extern "C" fn(*mut c_void, *const u8) -> *mut c_void = unsafe { core::mem::transmute(init) };
                return g(o, b"init\0".as_ptr());
            }
        }
        return o;
    }
    core::ptr::null_mut()
}
#[no_mangle] pub extern "C" fn objc_opt_respondsToSelector(obj: *const c_void, sel: *const u8) -> u8 {
    if obj.is_null() { return 0; }
    let c = unsafe { *(obj as *const *const Class) };
    if dw_objc_lookup(c, sel) != 0 { 1 } else { 0 }
}

/// Is `cls` a Swift-compiled class (its class data has the Swift flag 0x2)?
unsafe fn cls_name(cls: *const Class) -> &'static str {
    if cls.is_null() { return "nil"; }
    let ro = ((*cls).data as usize & !7) as *const ClassRO;
    if ro.is_null() { return "<no-ro>"; }
    let np = (*ro).name;
    if np.is_null() { return "<noname>"; }
    let mut len = 0usize;
    while *np.add(len) != 0 && len < 64 { len += 1; }
    core::str::from_utf8_unchecked(core::slice::from_raw_parts(np, len))
}

/// Is `cls` a Swift-compiled class (its class data has the Swift flag 0x2)?
unsafe fn cls_is_swift(cls: *const Class) -> bool {
    if cls.is_null() { return false; }
    ((*cls).data as usize & 2) != 0
}

/// Retain an object. All objects allocated by our `objc_allocWithZone` carry
/// an 8-byte refcount header at object - 8 (both plain ObjC and Swift @objc
/// classes in this runtime). Swift-compiled classes are never freed from the
/// ObjC release path (the Swift compiler also uses the Swift runtime's own
/// retain/release on them); only the side-header count is maintained.

#[cfg(not(feature = "no-std"))]
fn alloc_table() -> &'static std::sync::Mutex<std::collections::HashSet<usize>> {
    static T: std::sync::OnceLock<std::sync::Mutex<std::collections::HashSet<usize>>> = std::sync::OnceLock::new();
    T.get_or_init(|| std::sync::Mutex::new(std::collections::HashSet::new()))
}
#[cfg(not(feature = "no-std"))]
fn alloc_track(obj: *mut u8) {
    if let Ok(mut t) = alloc_table().lock() { t.insert(obj as usize); }
}
#[cfg(not(feature = "no-std"))]
fn alloc_untrack(obj: *mut u8) {
    if let Ok(mut t) = alloc_table().lock() { t.remove(&(obj as usize)); }
}
#[cfg(not(feature = "no-std"))]
fn alloc_is_tracked(obj: *mut u8) -> bool {
    if let Ok(t) = alloc_table().lock() { t.contains(&(obj as usize)) } else { false }
}
// no_std (easyos): a small fixed-size table guarded by a spinlock.
#[cfg(feature = "no-std")]
mod alloc_tbl {
    use core::sync::atomic::{AtomicBool, AtomicUsize, Ordering};
    pub const CAP: usize = 4096;
    pub static mut TBL: [usize; CAP] = [0; CAP];
    pub static N: AtomicUsize = AtomicUsize::new(0);
    pub static LOCK: AtomicBool = AtomicBool::new(false);
    pub fn lock() { while LOCK.compare_exchange(false, true, Ordering::Acquire, Ordering::Relaxed).is_err() { core::hint::spin_loop(); } }
    pub fn unlock() { LOCK.store(false, Ordering::Release); }
}
#[cfg(feature = "no-std")]
fn alloc_track(obj: *mut u8) {
    alloc_tbl::lock();
    let n = alloc_tbl::N.load(core::sync::atomic::Ordering::Relaxed);
    if n < alloc_tbl::CAP { unsafe { alloc_tbl::TBL[n] = obj as usize; } alloc_tbl::N.store(n + 1, core::sync::atomic::Ordering::Relaxed); }
    alloc_tbl::unlock();
}
#[cfg(feature = "no-std")]
fn alloc_untrack(obj: *mut u8) {
    alloc_tbl::lock();
    let n = alloc_tbl::N.load(core::sync::atomic::Ordering::Relaxed);
    for i in 0..n { unsafe { if alloc_tbl::TBL[i] == obj as usize { alloc_tbl::TBL[i] = alloc_tbl::TBL[n - 1]; alloc_tbl::N.store(n - 1, core::sync::atomic::Ordering::Relaxed); break; } } }
    alloc_tbl::unlock();
}
#[cfg(feature = "no-std")]
fn alloc_is_tracked(obj: *mut u8) -> bool {
    alloc_tbl::lock();
    let n = alloc_tbl::N.load(core::sync::atomic::Ordering::Relaxed);
    let mut r = false;
    for i in 0..n { unsafe { if alloc_tbl::TBL[i] == obj as usize { r = true; break; } } }
    alloc_tbl::unlock();
    r
}

/// Number of live ObjC-allocated objects (tracked through objc_allocWithZone
/// and released through objc_release).  Used by the leak-check tests/hooks.
#[no_mangle]
pub extern "C" fn dw_objc_live_count() -> u64 {
    #[cfg(not(feature = "no-std"))]
    { if let Ok(t) = alloc_table().lock() { t.len() as u64 } else { 0 } }
    #[cfg(feature = "no-std")]
    { alloc_tbl::N.load(core::sync::atomic::Ordering::Relaxed) as u64 }
}

/// Reset the allocator's bookkeeping (test hook; does not free memory).
#[no_mangle]
pub extern "C" fn dw_objc_live_reset() {
    #[cfg(not(feature = "no-std"))]
    { if let Ok(mut t) = alloc_table().lock() { t.clear(); } }
    #[cfg(feature = "no-std")]
    { alloc_tbl::N.store(0, core::sync::atomic::Ordering::Relaxed); }
}

/// 1 when NSZombie-style debugging is enabled (DW_OBJC_ZOMBIE=1).  In zombie
/// mode a deallocated ObjC object is not freed: its isa is replaced with a
/// marker so a later message send reports "message sent to deallocated
/// object" instead of crashing in freed memory.
#[cfg(not(feature = "no-std"))]
fn zombie_enabled() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| std::env::var("DW_OBJC_ZOMBIE").map(|v| v == "1").unwrap_or(false))
}
#[cfg(feature = "no-std")]
fn zombie_enabled() -> bool { false }

/// Address marker written into a zombie object's isa slot (low bit set so
/// objc_lookup reports it as a deallocated object).
const ZOMBIE_ISA: usize = 0xdead_0b1e;

fn is_swift_cls(cls: *const Class) -> bool {
    if cls.is_null() { return false; }
    unsafe { ((*cls).data as usize & 2) != 0 }
}

#[no_mangle]
pub extern "C" fn objc_retain(obj: *mut u8) -> *mut u8 {
    if obj.is_null() { return obj; }
    if !alloc_is_tracked(obj) { return obj; }
    unsafe {
        let rc = obj.sub(8) as *mut u64;
        *rc = (*rc).wrapping_add(1);
    }
    obj
}

#[no_mangle]
pub extern "C" fn objc_release(obj: *mut u8) {
    if obj.is_null() { return; }
    if !alloc_is_tracked(obj) { return; }
    unsafe {
        let cls = *(obj as *const *const Class);
        if cls.is_null() { return; }
        let rc = obj.sub(8) as *mut u64;
        if *rc <= 1 {
            if is_swift_cls(cls) {
                // Swift @objc classes are also refcounted through the Swift
                // runtime; keep the allocation alive instead of racing with it.
                return;
            }
            alloc_untrack(obj);
            if zombie_enabled() {
                // NSZombie: keep the allocation and poison the isa so a later
                // message send is reported as "message sent to deallocated
                // object" by dw_objc_lookup.
                *(obj as *mut usize) = ZOMBIE_ISA;
                return;
            }
            *(obj as *mut usize) = 0;
            free(obj.sub(8));
        } else {
            *rc -= 1;
        }
    }
}


#[no_mangle]
pub extern "C" fn dw_objc_isKindOf(obj: *const u8, name: *const u8) -> i32 {
    if obj.is_null() || name.is_null() { return 0; }
    unsafe {
        // obj may be a C string / Swift String buffer (ASCII) passed as an
        // AnyObject-like pointer; only proceed when the isa looks like a
        // mapped class pointer (>= 0x10000 and page-aligned-ish readable).
        let raw_isa = *(obj as *const *const Class) as usize;
        if raw_isa < 0x10000 || raw_isa > 0x0000_7fff_ffff_f000 { return 0; }
        // Accessing a non-canonical/garbage address would SIGBUS; require the
        // first word's class name pointer to look mapped as well.
        let mut cls = class_ptr(raw_isa as *const Class);
        let mut depth = 0;
        let nb = cstr_bytes(name);
        while !cls.is_null() && depth < 32 {
            if (cls as usize) < 0x10000 { break; }
            let n = cls_name(cls);
            if n.as_bytes() == nb { return 1; }
            let sc = (*cls).superclass;
            if sc.is_null() || sc == cls { break; }
            cls = class_ptr(sc);
            depth += 1;
        }
    }
    0
}
unsafe fn cstr_bytes(p: *const u8) -> &'static [u8] {
    let mut len = 0usize;
    while *p.add(len) != 0 && len < 128 { len += 1; }
    core::slice::from_raw_parts(p, len)
}


#[no_mangle]
pub extern "C" fn dw_objc_className(obj: *const u8) -> *const u8 {
    if obj.is_null() { return core::ptr::null(); }
    unsafe {
        let cls = *(obj as *const *const Class);
        if cls.is_null() { return core::ptr::null(); }
        let ro = ((*cls).data as usize & !7) as *const ClassRO;
        if ro.is_null() { return core::ptr::null(); }
        (*ro).name
    }
}

#[no_mangle]
pub extern "C" fn objc_retainAutoreleasedReturnValue(obj: *mut u8) -> *mut u8 {
    objc_retain(obj)
}
#[no_mangle]
pub extern "C" fn objc_autoreleaseReturnValue(obj: *mut u8) -> *mut u8 { obj }
#[no_mangle]
pub extern "C" fn objc_autorelease(obj: *mut u8) -> *mut u8 { obj }
#[no_mangle]
pub extern "C" fn objc_autoreleasePoolPush() -> *mut c_void { core::ptr::null_mut() }
#[no_mangle]
pub extern "C" fn objc_autoreleasePoolPop(_p: *mut c_void) {}
#[no_mangle]
pub extern "C" fn objc_storeStrong(dst: *mut *mut u8, obj: *mut u8) {
    unsafe {
        let old = *dst;
        *dst = obj;
        if !obj.is_null() { objc_retain(obj); }
        if !old.is_null() { objc_release(old); }
    }
}
#[no_mangle]
pub extern "C" fn objc_retainBlock(b: *mut c_void) -> *mut c_void { b }
// ---- categories (__objc_catlist) -----------------------------------------

const MAX_CATS: usize = 256;
#[derive(Clone, Copy)]
struct CatEnt { cls: *const Class, methods: *const MethodList }
static mut CATS: [CatEnt; MAX_CATS] = [CatEnt { cls: core::ptr::null(), methods: core::ptr::null() }; MAX_CATS];
static mut CAT_COUNT: usize = 0;

// ---- dynamic method table (class_addMethod / class_replaceMethod / swizzling) ----
const MAX_DYN_METHODS: usize = 256;
#[repr(C)]
#[derive(Clone, Copy)]
struct DynMethod { cls: *const Class, sel: *const u8, imp: usize }
static mut DYN_METHODS: [DynMethod; MAX_DYN_METHODS] = [DynMethod { cls: core::ptr::null(), sel: core::ptr::null(), imp: 0 }; MAX_DYN_METHODS];
static mut DYN_COUNT: usize = 0;

unsafe fn dyn_find(cls: *const Class, sel: *const u8) -> Option<usize> {
    for i in 0..DYN_COUNT {
        if DYN_METHODS[i].cls == cls && cstr_eq(DYN_METHODS[i].sel, sel) { return Some(DYN_METHODS[i].imp); }
    }
    None
}
unsafe fn dyn_set(cls: *const Class, sel: *const u8, imp: usize) -> bool {
    for i in 0..DYN_COUNT {
        if DYN_METHODS[i].cls == cls && cstr_eq(DYN_METHODS[i].sel, sel) { DYN_METHODS[i].imp = imp; return true; }
    }
    if DYN_COUNT >= MAX_DYN_METHODS { return false; }
    DYN_METHODS[DYN_COUNT] = DynMethod { cls, sel, imp };
    DYN_COUNT += 1;
    true
}

// ---- associated objects (retained by the runtime for the process lifetime) ----
const MAX_ASSOC: usize = 256;
#[repr(C)]
#[derive(Clone, Copy)]
struct AssocEntry { obj: usize, key: usize, val: usize }
static mut ASSOCS: [AssocEntry; MAX_ASSOC] = [AssocEntry { obj: 0, key: 0, val: 0 }; MAX_ASSOC];
static mut ASSOC_COUNT: usize = 0;

/// Register a category's instance method list for a class (called by the
/// loader for every entry in `__objc_catlist`).
#[no_mangle]
pub extern "C" fn dw_objc_register_category(cls: *const Class, methods: *const MethodList) {
    if cls.is_null() || methods.is_null() { return; }
    unsafe {
        if CAT_COUNT < MAX_CATS {
            CATS[CAT_COUNT] = CatEnt { cls: (cls as usize & !7usize) as *const Class, methods };
            CAT_COUNT += 1;
        }
    }
}

fn lookup_in_list(ml: *const MethodList, sel: *const u8) -> Option<usize> {
    unsafe {
        let flags = (*ml).entsize_flags;
        let relative = (flags & 0x8000_0000) != 0;
        let entsize = (flags & 0x0000_ffff) as usize;
        let count = (*ml).count as usize;
        if relative {
            // Relative (small) method list: 12-byte entries with int32
            // offsets relative to the address of each field.
            if entsize < 12 { return None; }
            for i in 0..count.min(4096) {
                let e = (ml as *const u8).add(8 + i * entsize);
                let name_off = *(e as *const i32) as isize;
                // Relative method lists store the name as a selref slot
                // holding a pointer to the selector's C string.
                let slot = e.offset(name_off) as *const u64;
                let mut name = if !slot.is_null() && *slot > 0x10000 {
                    *slot as *const u8
                } else {
                    slot as *const u8
                };
                if name.is_null() { continue; }
                if !name.is_null() && cstr_eq(name, sel) {
                    let imp_off = *(e.add(8) as *const i32) as isize;
                    let imp = e.add(8).offset(imp_off) as usize;
                    return Some(imp);
                }
            }
            return None;
        }
        let entsize = (flags & !0xffff_0003) as usize;
        if entsize < 24 { return None; }
        for i in 0..count.min(4096) {
            let m = (ml as *const u8).add(8 + i * entsize) as *const Method;
            let name = (*m).name;
            if !name.is_null() && cstr_eq(name, sel) { return Some((*m).imp); }
        }
    }
    None
}

// ---- class registry (populated from loaded images' __objc_classlist) -----

const MAX_CLASSES: usize = 8192;
static mut CLASS_NAMES: [*const u8; MAX_CLASSES] = [core::ptr::null(); MAX_CLASSES];
static mut CLASS_PTRS: [*const Class; MAX_CLASSES] = [core::ptr::null(); MAX_CLASSES];
static mut CLASS_COUNT: usize = 0;

/// Register a class by name pointer (the name is stored in the image and
/// lives as long as the image). Called by the loader for every entry of a
/// Mach-O `__objc_classlist` section.
#[no_mangle]
pub extern "C" fn dw_objc_register_class(name: *const u8, cls: *const Class) {
    if name.is_null() || cls.is_null() { return; }
    unsafe {
        for i in 0..CLASS_COUNT {
            if cstr_eq(CLASS_NAMES[i], name) { CLASS_PTRS[i] = cls; return; }
        }
        if CLASS_COUNT < MAX_CLASSES {
            CLASS_NAMES[CLASS_COUNT] = name;
            CLASS_PTRS[CLASS_COUNT] = cls;
            CLASS_COUNT += 1;
        }
    }
    if unsafe { cstr_eq(name, b"NSString\0".as_ptr()) } { unwind::fix_constant_string_super(); }
}

#[no_mangle]
pub extern "C" fn objc_getClass(name: *const u8) -> *const Class {
    if name.is_null() { return core::ptr::null(); }
    unsafe {
        let ns = &raw const NS as *const NSObjectStorage;
        let cname = (*ns).name.as_ptr();
        if cstr_eq(name, cname) { return &raw const NSObjectClassBox.class; }
        if cstr_eq(name, b"NSBundle\0".as_ptr()) { return &raw const NSBundleClassBox.class; }
        for i in 0..CLASS_COUNT {
            if cstr_eq(CLASS_NAMES[i], name) { return CLASS_PTRS[i]; }
        }
    }
    core::ptr::null()
}
#[no_mangle]
pub extern "C" fn objc_lookUpClass(name: *const u8) -> *const Class { objc_getClass(name) }

/// Foundation's `NSClassFromString`: look up a class by name (Darwin exports
/// the un-underscored C symbol from libobjc/libSystem).
#[no_mangle]
pub extern "C" fn NSClassFromString(name: *const u8) -> *const Class {
    objc_getClass(name)
}

/// Foundation's `NSStringFromClass`: return the class's C name.
#[no_mangle]
pub extern "C" fn NSStringFromClass(cls: *const Class) -> *const u8 {
    if cls.is_null() { return b"nil\0".as_ptr(); }
    unsafe {
        let data = (*((cls as *const u8).add(32) as *const u64) as usize) & !7usize;
        if data < 0x10000 { return b"nil\0".as_ptr(); }
        *((data + 0x18) as *const u64) as *const u8
    }
}

/// Helper for tests / bridging: look up a class by C-string name and return
/// its class_ro name pointer (NULL when unknown).
#[no_mangle]
pub extern "C" fn dw_objc_class_name_by_name(name: *const u8) -> *const u8 {
    let c = objc_getClass(name);
    if c.is_null() { return core::ptr::null(); }
    let c = class_ptr(c);
    unsafe {
        let ro = ((*c).data as usize & !7) as *const ClassRO;
        if ro.is_null() { core::ptr::null() } else { (*ro).name }
    }
}


/// Test/bridge helpers: invoke a zero-/one-argument Objective-C method by
/// selector name string (selector = C string, as in our runtime).

#[inline]
unsafe fn msg_send_n(obj: *mut u8, sel: *const u8, a0: usize, a1: usize, a2: usize, a3: usize) -> usize {
    if obj.is_null() || sel.is_null() { return 0; }
    let isa = (*(obj as *const *const Class) as usize & !7usize) as *const Class;
    let imp = dw_objc_lookup(isa, sel);
    if imp == 0 { return 0; }
    dw_objc_invoke(imp, obj, sel, a0, a1, a2, a3)
}
#[no_mangle]
pub extern "C" fn dw_objc_msg0(obj: *mut u8, sel: *const u8) -> usize {
    unsafe { msg_send_n(obj, sel, 0, 0, 0, 0) }
}
#[no_mangle]
pub extern "C" fn dw_objc_msg1(obj: *mut u8, sel: *const u8, a0: usize) -> usize {
    unsafe { msg_send_n(obj, sel, a0, 0, 0, 0) }
}
#[no_mangle]
pub extern "C" fn dw_objc_msg2(obj: *mut u8, sel: *const u8, a0: usize, a1: usize) -> usize {
    unsafe { msg_send_n(obj, sel, a0, a1, 0, 0) }
}
#[no_mangle]
pub extern "C" fn dw_objc_msg3(obj: *mut u8, sel: *const u8, a0: usize, a1: usize, a2: usize) -> usize {
    unsafe { msg_send_n(obj, sel, a0, a1, a2, 0) }
}
#[no_mangle]
pub extern "C" fn dw_objc_msg4(obj: *mut u8, sel: *const u8, a0: usize, a1: usize, a2: usize, a3: usize) -> usize {
    unsafe { msg_send_n(obj, sel, a0, a1, a2, a3) }
}

/// Swift's value witness table for Builtin.UnknownObject (`$sBOWV`).
#[repr(C)]
pub struct ValueWitnessTable {
    // Swift ABI: slot 0 is initializeBufferWithCopyOfBuffer, slot 1 is destroy.
    initializeBufferWithCopyOfBuffer: usize,
    destroy: usize,
    initializeWithCopy: usize,
    assignWithCopy: usize,
    initializeWithTake: usize,
    assignWithTake: usize,
    getEnumTagSinglePayload: usize,
    storeEnumTagSinglePayload: usize,
    size: usize,
    stride: usize,
    flags: u32,
    extraInhabitantCount: u32,
}
unsafe impl Sync for ValueWitnessTable {}

extern "C" fn vw_destroy(p: *mut u8, _meta: *const u8) {
    unsafe { objc_release(*(p as *mut *mut u8)); }
}
extern "C" fn vw_init_copy(dest: *mut u8, src: *const u8, _meta: *const u8) -> *mut u8 {
    unsafe { *(dest as *mut *mut u8) = objc_retain(*(src as *const *mut u8)); }
    dest
}
extern "C" fn vw_assign_copy(dest: *mut u8, src: *const u8, _meta: *const u8) -> *mut u8 {
    unsafe {
        let old = *(dest as *const *mut u8);
        *(dest as *mut *mut u8) = objc_retain(*(src as *const *mut u8));
        objc_release(old);
    }
    dest
}
extern "C" fn vw_init_take(dest: *mut u8, src: *const u8, _meta: *const u8) -> *mut u8 {
    unsafe { *(dest as *mut *const u8) = *(src as *const *const u8); }
    dest
}
extern "C" fn vw_assign_take(dest: *mut u8, src: *const u8, _meta: *const u8) -> *mut u8 {
    unsafe {
        objc_release(*(dest as *const *mut u8));
        *(dest as *mut *const u8) = *(src as *const *const u8);
    }
    dest
}
/// `getEnumTagSinglePayload(_:n:_:)` for ObjC reference payloads.
/// Mirrors libswiftCore's `FixedSizeBufferValueWitnesses<ValueWitnesses<ObjCRetainableBox>>`:
/// a non-null object pointer has extra-inhabitant tag 0 (`.some`); a nil
/// pointer (or the encoded extra inhabitants) reports a non-zero tag (`.none`).
extern "C" fn vw_get_enum(p: *const u8, n: u32, _meta: *const u8) -> u32 {
    unsafe {
        if (n as i32) < 0 {
            if *p.add(8) != 0 {
                let v = *(p as *const u32);
                return 0x8000_0000u32 ^ v;
            }
        }
        let v = *(p as *const u64);
        let hi = (v >> 32) as u32;
        let low = v as u32;
        if hi == 0 && (low & 1) == 0 {
            return (low >> 1) + 1;
        }
        0
    }
}

/// `storeEnumTagSinglePayload(_:whichCase:_:)` for ObjC reference payloads.
/// For `.none` (whichCase == 1, value >= 0) this clears the pointer to nil so
/// that optionals returned by `IndexingIterator.next()` compare equal to nil.
extern "C" fn vw_store_enum(p: *mut u8, which: u32, value: u32, _meta: *const u8) {
    unsafe {
        let edx = value as i32;
        let esi = which as i32;
        if edx < 0 {
            if esi < 0 {
                *(p as *mut u32) = (esi & 0x7fff_ffff) as u32;
                *(p.add(4) as *mut u32) = 0;
                *p.add(8) = 1;
            } else {
                *p.add(8) = 0;
                if esi != 0 {
                    let v = ((esi - 1) as u64) * 2;
                    *(p as *mut u64) = v;
                }
            }
        } else if esi < 0 {
            *(p as *mut u32) = (esi & 0x7fff_ffff) as u32;
            *(p.add(4) as *mut u32) = 0;
        } else if esi != 0 {
            let v = ((esi - 1) as u64) * 2;
            *(p as *mut u64) = v;
        }
    }
}

#[no_mangle]
pub static mut BOWV: ValueWitnessTable = ValueWitnessTable {
    initializeBufferWithCopyOfBuffer: 0,
    destroy: 0,
    initializeWithCopy: 0,
    assignWithCopy: 0,
    initializeWithTake: 0,
    assignWithTake: 0,
    getEnumTagSinglePayload: 0,
    storeEnumTagSinglePayload: 0,
    size: 8,
    stride: 8,
    flags: 0x0001_0007, // alignMask 7, IsNonPOD (matches libswiftCore's $sBOWV)
    extraInhabitantCount: 0x7fff_ffff,
};

unsafe fn init_bowv() {
    BOWV.destroy = vw_destroy as *const () as usize;
    BOWV.initializeBufferWithCopyOfBuffer = vw_init_copy as *const () as usize;
    BOWV.initializeWithCopy = vw_init_copy as *const () as usize;
    BOWV.assignWithCopy = vw_assign_copy as *const () as usize;
    BOWV.initializeWithTake = vw_init_take as *const () as usize;
    BOWV.assignWithTake = vw_assign_take as *const () as usize;
    BOWV.getEnumTagSinglePayload = vw_get_enum as *const () as usize;
    BOWV.storeEnumTagSinglePayload = vw_store_enum as *const () as usize;
}

/// Stub for Swift's fatal assertion path (never reached in passing tests).
#[no_mangle]
pub extern "C" fn dw_assertion_failure(
    prefix_ptr: *const u8,
    prefix_len: usize,
    _prefix_flags: usize,
    msg_ptr: *const u8,
    msg_len: usize,
    _msg_flags: usize,
    file_ptr: *const u8,
    file_len: usize,
    _file_flags: usize,
    line: usize,
    _flags: usize,
) -> ! {
    // Swift's _assertionFailure(_:_:file:line:flags:) ABI (x86_64):
    //   rdi/rsi/rdx = prefix StaticString ("Fatal error")
    //   rcx/r8/r9   = message StaticString
    //   stack       = file StaticString (ptr,len,flags), line, flags
    // Print a readable diagnostic before aborting so crashes are actionable
    // without a debugger.
    
    unsafe {
        if !prefix_ptr.is_null() && prefix_len > 0 {
            write(2, prefix_ptr, prefix_len);
        } else {
            let p = b"Fatal error";
            write(2, p.as_ptr(), p.len());
        }
        let sep = b": ";
        write(2, sep.as_ptr(), sep.len());
        if !msg_ptr.is_null() && msg_len > 0 {
            write(2, msg_ptr, msg_len);
        } else {
            let e = b"assertion failed";
            write(2, e.as_ptr(), e.len());
        }
        if !file_ptr.is_null() && file_len > 0 {
            let sp = b"\n  in file ";
            write(2, sp.as_ptr(), sp.len());
            write(2, file_ptr, file_len);
            let mut lb = [0u8; 32];
            let mut n = 0usize;
            lb[n] = b':'; n += 1;
            let mut v = line;
            let mut tmp = [0u8; 20];
            let mut tn = 0usize;
            if v == 0 { tmp[0] = b'0'; tn = 1; }
            while v > 0 { tmp[tn] = b'0' + (v % 10) as u8; tn += 1; v /= 10; }
            while tn > 0 { tn -= 1; lb[n] = tmp[tn]; n += 1; }
            lb[n] = b'\n'; n += 1;
            write(2, lb.as_ptr(), n);
        } else {
            let nl = b"\n";
            write(2, nl.as_ptr(), 1);
        }
        abort()
    }
}

// ---- objc_msgSend (x86_64 asm) -------------------------------------------
//
// Integer-argument dispatch only (Phase 0): save rdi..r9, look up the method
// for (isa, sel), restore the argument registers and tail-jump to the IMP.
core::arch::global_asm!(
    ".text",
    ".globl objc_msgSend",
    "objc_msgSend:",
    "test rdi, rdi",             // messaging nil returns 0
    "jz 1f",
    "push rdi",
    "push rsi",
    "push rdx",
    "push rcx",
    "push r8",
    "push r9",
    "sub rsp, 136",              // 8 + 8*16 (xmm0..xmm7); entry rsp%16==8 -> aligned
    "movaps [rsp], xmm0",
    "movaps [rsp+16], xmm1",
    "movaps [rsp+32], xmm2",
    "movaps [rsp+48], xmm3",
    "movaps [rsp+64], xmm4",
    "movaps [rsp+80], xmm5",
    "movaps [rsp+96], xmm6",
    "movaps [rsp+112], xmm7",
    "mov rdi, [rdi]",            // isa (class or metaclass)
    "call dw_objc_lookup",
    "mov r11, rax",
    "movaps xmm0, [rsp]",
    "movaps xmm1, [rsp+16]",
    "movaps xmm2, [rsp+32]",
    "movaps xmm3, [rsp+48]",
    "movaps xmm4, [rsp+64]",
    "movaps xmm5, [rsp+80]",
    "movaps xmm6, [rsp+96]",
    "movaps xmm7, [rsp+112]",
    "add rsp, 136",
    "pop r9",
    "pop r8",
    "pop rcx",
    "pop rdx",
    "pop rsi",
    "pop rdi",
    "jmp r11",
    "1:",
    "xor eax, eax",
    "xor edx, edx",
    "ret",

    // dw_objc_invoke(imp, self, sel, a0, a1, a2, a3) -> usize
    // Swift @objc methods read `self` from %r13 (the Swift calling
    // convention), while ObjC passes it in %rdi.  Set %r13 = self for the
    // call and restore the caller's %r13 afterwards (callee-saved).
    ".globl dw_objc_invoke",
    "dw_objc_invoke:",
    "push rbp",
    "mov rbp, rsp",
    "push r13",
    "push rbx",
    "mov rax, rdi",              // imp
    "mov rbx, rsi",              // self
    "mov rdi, rsi",              // arg0 = self
    "mov rsi, rdx",              // arg1 = sel
    "mov rdx, rcx",              // arg2 = a0
    "mov rcx, r8",               // arg3 = a1
    "mov r8, r9",                // arg4 = a2
    "mov r9, [rbp+16]",          // arg5 = a3 (7th argument)
    "mov r13, rbx",
    "call rax",
    "pop rbx",
    "pop r13",
    "pop rbp",
    "ret",

    // x86_64 uses objc_msgSend for all argument/return classes; the
    // _stret/_fpret symbols are exported for ABI completeness and alias the
    // general entry point (SysV sret passes the hidden pointer in rdi, which
    // our prologue preserves).
    // x86_64 sret: rdi = hidden result buffer, rsi = self, rdx = sel.  The
    // callee (imp) still expects that exact convention, so look up with
    // (self=rsi, sel=rdx) and tail-jump with the original registers restored.
    ".globl objc_msgSend_stret",
    "objc_msgSend_stret:",
    "test rsi, rsi",
    "jz 2f",
    "push rdi",
    "push rsi",
    "push rdx",
    "push rcx",
    "push r8",
    "push r9",
    "sub rsp, 136",
    "movaps [rsp], xmm0",
    "movaps [rsp+16], xmm1",
    "movaps [rsp+32], xmm2",
    "movaps [rsp+48], xmm3",
    "movaps [rsp+64], xmm4",
    "movaps [rsp+80], xmm5",
    "movaps [rsp+96], xmm6",
    "movaps [rsp+112], xmm7",
    "mov rdi, [rsi]",            // isa of the receiver (rsi = self)
    "mov rsi, rdx",              // selector
    "call dw_objc_lookup",
    "mov r11, rax",
    "movaps xmm0, [rsp]",
    "movaps xmm1, [rsp+16]",
    "movaps xmm2, [rsp+32]",
    "movaps xmm3, [rsp+48]",
    "movaps xmm4, [rsp+64]",
    "movaps xmm5, [rsp+80]",
    "movaps xmm6, [rsp+96]",
    "movaps xmm7, [rsp+112]",
    "add rsp, 136",
    "pop r9",
    "pop r8",
    "pop rcx",
    "pop rdx",
    "pop rsi",
    "pop rdi",
    "jmp r11",
    "2:",
    "xor eax, eax",
    "ret",
    ".globl objc_msgSend_fpret",
    "objc_msgSend_fpret:",
    "jmp objc_msgSend",
    ".globl objc_msgSend_fpret2",
    "objc_msgSend_fpret2:",
    "jmp objc_msgSend",
    ".globl objc_msgSendSuper2_stret",
    "objc_msgSendSuper2_stret:",
    "jmp objc_msgSendSuper2",
    ".globl objc_msgSendSuper2_fpret",
    "objc_msgSendSuper2_fpret:",
    "jmp objc_msgSendSuper2",

    ".globl objc_msgSendSuper2",
    "objc_msgSendSuper2:",
    // rdi = struct objc_super* { receiver, current_class }, rsi = sel
    "push rdi",
    "push rsi",
    "push rdx",
    "push rcx",
    "push r8",
    "push r9",
    "sub rsp, 136",
    "movaps [rsp], xmm0",
    "movaps [rsp+16], xmm1",
    "movaps [rsp+32], xmm2",
    "movaps [rsp+48], xmm3",
    "movaps [rsp+64], xmm4",
    "movaps [rsp+80], xmm5",
    "movaps [rsp+96], xmm6",
    "movaps [rsp+112], xmm7",
    "mov rax, [rdi + 8]",        // current class
    "and rax, -8",               // strip Swift class flags
    "mov rax, [rax + 8]",        // -> superclass
    "and rax, -8",
    "mov rdi, rax",
    "call dw_objc_lookup",
    "mov r11, rax",
    "movaps xmm0, [rsp]",
    "movaps xmm1, [rsp+16]",
    "movaps xmm2, [rsp+32]",
    "movaps xmm3, [rsp+48]",
    "movaps xmm4, [rsp+64]",
    "movaps xmm5, [rsp+80]",
    "movaps xmm6, [rsp+96]",
    "movaps xmm7, [rsp+112]",
    "add rsp, 136",
    "pop r9",
    "pop r8",
    "pop rcx",
    "pop rdx",
    "pop rsi",
    "pop rdi",
    "mov rdi, [rdi]",            // receiver
    "jmp r11",
);

// objc_msgSendSuper: rdi = struct objc_super* { receiver, superclass },
// rsi = sel.  Unlike objc_msgSendSuper2 the second word is already the
// superclass to search (the class to start lookup from).
core::arch::global_asm!(
    ".text",
    ".globl objc_msgSendSuper",
    "objc_msgSendSuper:",
    "push rdi",
    "push rsi",
    "push rdx",
    "push rcx",
    "push r8",
    "push r9",
    "sub rsp, 136",
    "movaps [rsp], xmm0",
    "movaps [rsp+16], xmm1",
    "movaps [rsp+32], xmm2",
    "movaps [rsp+48], xmm3",
    "movaps [rsp+64], xmm4",
    "movaps [rsp+80], xmm5",
    "movaps [rsp+96], xmm6",
    "movaps [rsp+112], xmm7",
    "mov rax, [rdi + 8]",
    "and rax, -8",
    "mov rdi, rax",
    "call dw_objc_lookup",
    "mov r11, rax",
    "movaps xmm0, [rsp]",
    "movaps xmm1, [rsp+16]",
    "movaps xmm2, [rsp+32]",
    "movaps xmm3, [rsp+48]",
    "movaps xmm4, [rsp+64]",
    "movaps xmm5, [rsp+80]",
    "movaps xmm6, [rsp+96]",
    "movaps xmm7, [rsp+112]",
    "add rsp, 136",
    "pop r9",
    "pop r8",
    "pop rcx",
    "pop rdx",
    "pop rsi",
    "pop rdi",
    "mov rdi, [rdi]",
    "jmp r11",
    ".globl objc_msgSendSuper_stret",
    "objc_msgSendSuper_stret:",
    "jmp objc_msgSendSuper",
    ".globl objc_msgSendSuper_fpret",
    "objc_msgSendSuper_fpret:",
    "jmp objc_msgSendSuper",
);

// ---- extended objc4 API used by libswiftCore -----------------------------

fn class_ptr(c: *const Class) -> *const Class { (c as usize & !7usize) as *const Class }
fn class_ro(c: *const Class) -> *const ClassRO {
    let c = class_ptr(c);
    if c.is_null() { return core::ptr::null(); }
    unsafe { ((*c).data as usize & !7) as *const ClassRO }
}

#[no_mangle] pub extern "C" fn _class_getName(c: *const Class) -> *const u8 {
    let ro = class_ro(c);
    if ro.is_null() { return core::ptr::null(); }
    unsafe { (*ro).name }
}
#[no_mangle] pub extern "C" fn _class_getSuperclass(c: *const Class) -> *const Class {
    let c = class_ptr(c);
    if c.is_null() { return core::ptr::null(); }
    unsafe { (*c).superclass }
}
#[no_mangle] pub extern "C" fn _class_isMetaClass(_c: *const Class) -> i8 { 0 }
#[no_mangle] pub extern "C" fn _class_getInstanceSize(c: *const Class) -> usize {
    let c = class_ptr(c);
    if c.is_null() { return 0; }
    unsafe {
        realize_class(c);
        let data = (*c).data as usize;
        if data & 2 != 0 {
            // Swift class metadata: InstanceSize at +0x48.
            let v = *(c as *const u8).add(0x30).cast::<u32>() as usize;
            if v != 0 { return v; }
        }
        let ro = (data & !7) as *const ClassRO;
        if ro.is_null() { 0 } else { (*ro).instance_size as usize }
    }
}
#[no_mangle] pub extern "C" fn _class_getMethodImplementation(c: *const Class, sel: *const u8) -> usize {
    unsafe { lookup_method(c, sel).unwrap_or(0) }
}
#[no_mangle] pub extern "C" fn _class_respondsToSelector(c: *const Class, sel: *const u8) -> i8 {
    unsafe { if lookup_method(c, sel).is_some() { 1 } else { 0 } }
}
#[no_mangle] pub extern "C" fn _class_getClassMethod(c: *const Class, sel: *const u8) -> *const u8 {
    let c = class_ptr(c);
    if c.is_null() { return core::ptr::null(); }
    unsafe {
        let meta = (*c).isa;
        if lookup_method(meta, sel).is_some() { meta as *const u8 } else { core::ptr::null() }
    }
}
#[no_mangle] pub extern "C" fn _class_setSuperclass(_c: *const Class, _s: *const Class) -> *const Class { core::ptr::null() }
#[no_mangle] pub extern "C" fn _class_conformsToProtocol(_c: *const Class, _p: *const u8) -> i8 { 0 }
#[no_mangle] pub extern "C" fn _class_copyIvarList(_c: *const Class, out: *mut u32) -> *mut u8 {
    if !out.is_null() { unsafe { *out = 0; } }
    core::ptr::null_mut()
}
#[no_mangle] pub extern "C" fn _class_createInstance(c: *const Class, extra: usize) -> *mut u8 {
    let p = objc_allocWithZone(c);
    if p.is_null() { return p; }
    if extra == 0 { return p; }
    unsafe {
        let c2 = class_ptr(c);
        let data = (*c2).data as usize;
        let size = if data & 2 != 0 { *(c2 as *const u8).add(0x30).cast::<u32>() as usize }
                   else { let ro = (data & !7) as *const ClassRO; if ro.is_null() { 8 } else { (*ro).instance_size as usize } };
        let np = calloc(1, size + extra + 8);
        if np.is_null() { return p; }
        *(np as *mut u64) = 1;
        let obj = np.add(8);
        core::ptr::copy_nonoverlapping(p, obj, size);
        *(obj as *mut *const Class) = c;
        free(p.sub(8));
        obj
    }
}
#[no_mangle] pub extern "C" fn _method_getImplementation(m: *const u8) -> usize {
    if m.is_null() { return 0; }
    unsafe { (*(m as *const Method)).imp }
}
#[no_mangle] pub extern "C" fn _method_setImplementation(m: *mut u8, imp: usize) -> usize {
    if m.is_null() { return 0; }
    unsafe { let old = (*(m as *const Method)).imp; (*(m as *mut Method)).imp = imp; old }
}
#[no_mangle] pub extern "C" fn _class_getInstanceMethod(c: *const Class, sel: *const u8) -> *const u8 {
    // Return the method struct pointer when the method lives in a static list;
    // otherwise synthesize a stable dynamic slot in a small side table.
    unsafe {
        let mut cls = (c as usize & !7usize) as *const Class;
        while !cls.is_null() {
            let data = ((*cls).data as usize & !7) as *const ClassRO;
            if !data.is_null() {
                let ml = (*data).base_methods;
                if !ml.is_null() {
                    let entsize = ((*ml).entsize_flags & !0xffff_0003) as usize;
                    if entsize >= 24 {
                        let count = (*ml).count as usize;
                        for i in 0..count.min(4096) {
                            let mp = (ml as *const u8).add(8 + i * entsize) as *const Method;
                            if !(*mp).name.is_null() && cstr_eq((*mp).name, sel) { return mp as *const u8; }
                        }
                    }
                }
            }
            if let Some(imp) = dyn_find(cls, sel) { return dyn_slot(cls, sel, imp); }
            cls = (*cls).superclass;
        }
        core::ptr::null()
    }
}
static mut DYN_METHOD_SLOTS: [DynMethod; MAX_DYN_METHODS] = [DynMethod { cls: core::ptr::null(), sel: core::ptr::null(), imp: 0 }; MAX_DYN_METHODS];
static mut DYN_SLOT_COUNT: usize = 0;
unsafe fn dyn_slot(cls: *const Class, sel: *const u8, imp: usize) -> *const u8 {
    for i in 0..DYN_SLOT_COUNT {
        if DYN_METHOD_SLOTS[i].cls == cls && cstr_eq(DYN_METHOD_SLOTS[i].sel, sel) {
            DYN_METHOD_SLOTS[i].imp = imp;
            return &DYN_METHOD_SLOTS[i] as *const DynMethod as *const u8;
        }
    }
    if DYN_SLOT_COUNT >= MAX_DYN_METHODS { return core::ptr::null(); }
    DYN_METHOD_SLOTS[DYN_SLOT_COUNT] = DynMethod { cls, sel, imp };
    DYN_SLOT_COUNT += 1;
    &DYN_METHOD_SLOTS[DYN_SLOT_COUNT - 1] as *const DynMethod as *const u8
}
#[no_mangle] pub extern "C" fn _class_addMethod(c: *const Class, sel: *const u8, imp: usize, _types: *const u8) -> i8 {
    unsafe {
        if c.is_null() || sel.is_null() || imp == 0 { return 0; }
        let cls = (c as usize & !7usize) as *const Class;
        // Only add when the class itself doesn't already implement the selector.
        if let Some(_) = lookup_method(cls, sel) { return 0; }
        if dyn_set(cls, sel, imp) { 1 } else { 0 }
    }
}
#[no_mangle] pub extern "C" fn _class_replaceMethod(c: *const Class, sel: *const u8, imp: usize, _types: *const u8) -> usize {
    unsafe {
        if c.is_null() || sel.is_null() { return 0; }
        let cls = (c as usize & !7usize) as *const Class;
        let old = lookup_method(cls, sel).unwrap_or(0);
        let _ = dyn_set(cls, sel, imp);
        old
    }
}
#[no_mangle] pub extern "C" fn _method_exchangeImplementations(m1: *mut u8, m2: *mut u8) {
    if m1.is_null() || m2.is_null() { return; }
    unsafe {
        let a = (*(m1 as *const Method)).imp;
        let b = (*(m2 as *const Method)).imp;
        (*(m1 as *mut Method)).imp = b;
        (*(m2 as *mut Method)).imp = a;
    }
}
#[no_mangle] pub extern "C" fn _method_getName(m: *const u8) -> *const u8 {
    if m.is_null() { return core::ptr::null(); }
    unsafe { (*(m as *const Method)).name }
}
// ---- block-backed IMPs (imp_implementationWithBlock / imp_getBlock /
// imp_removeBlock) -----------------------------------------------------------
// A block's invoke function has the ABI `(block, self, _cmd, args...)`, one
// register slot wider than an ObjC IMP `(self, _cmd, args...)`. Each IMP is a
// tiny executable trampoline that shifts the argument registers, pushes the
// 4th integer argument (r9) to become the first stack argument, and calls the
// block's invoke pointer.
const MAX_IMP_BLOCKS: usize = 128;
#[repr(C)]
#[derive(Clone, Copy)]
struct ImpBlock { imp: usize, block: *mut u8 }
static mut IMP_BLOCKS: [ImpBlock; MAX_IMP_BLOCKS] = [ImpBlock { imp: 0, block: core::ptr::null_mut() }; MAX_IMP_BLOCKS];
static mut IMP_BLOCK_COUNT: usize = 0;

#[no_mangle] pub extern "C" fn _imp_implementationWithBlock(block: *mut u8) -> usize {
    if block.is_null() { return 0; }
    
    let code = unsafe { mmap(core::ptr::null_mut(), 64, 7, 0x22, -1, 0) };
    if code as isize == -1 || code.is_null() { return 0; }
    // Block invoke ABI: rdi = block, rsi = self, rdx = _cmd, rcx.. = args.
    // ObjC IMP ABI:     rdi = self,  rsi = _cmd, rdx.. = args.
    // Trampoline shifts the argument registers (and moves IMP r9 to the stack
    // as the block's first stack argument), then calls block->invoke:
    //   49 89 fb        mov r11, rdi     ; self
    //   49 89 f2        mov r10, rsi     ; _cmd
    //   48 89 d0        mov rax, rdx     ; arg0
    //   41 51           push r9          ; IMP r9 -> block stack arg0
    //   4d 89 c1        mov r9, r8       ; arg3
    //   49 89 c8        mov r8, rcx      ; arg2
    //   48 89 c1        mov rcx, rax     ; arg0
    //   4c 89 d2        mov rdx, r10     ; _cmd
    //   4c 89 de        mov rsi, r11     ; self
    //   48 bf <imm64>   mov rdi, block
    //   ff 57 10        call qword ptr [rdi+0x10]
    //   48 83 c4 08     add rsp, 8
    //   c3              ret
    let mut b: [u8; 48] = [0; 48];
    let pre: [u8; 26] = [0x49,0x89,0xfb, 0x49,0x89,0xf2, 0x48,0x89,0xd0, 0x41,0x51, 0x4d,0x89,0xc1, 0x49,0x89,0xc8, 0x48,0x89,0xc1, 0x4c,0x89,0xd2, 0x4c,0x89,0xde];
    b[..pre.len()].copy_from_slice(&pre);
    b[26] = 0x48; b[27] = 0xbf;
    let bp = block as u64;
    b[28..36].copy_from_slice(&bp.to_le_bytes());
    let post: [u8; 8] = [0xff,0x57,0x10, 0x48,0x83,0xc4,0x08, 0xc3];
    b[36..44].copy_from_slice(&post);
    unsafe { core::ptr::copy_nonoverlapping(b.as_ptr(), code, 44); }
    let imp = code as usize;
    unsafe {
        if IMP_BLOCK_COUNT < MAX_IMP_BLOCKS {
            IMP_BLOCKS[IMP_BLOCK_COUNT] = ImpBlock { imp, block };
            IMP_BLOCK_COUNT += 1;
        }
    }
    imp
}
#[no_mangle] pub extern "C" fn _imp_getBlock(imp: usize) -> *mut u8 {
    unsafe {
        for i in 0..IMP_BLOCK_COUNT {
            if IMP_BLOCKS[i].imp == imp { return IMP_BLOCKS[i].block; }
        }
    }
    core::ptr::null_mut()
}
#[no_mangle] pub extern "C" fn _imp_removeBlock(imp: usize) -> i8 {
    unsafe {
        for i in 0..IMP_BLOCK_COUNT {
            if IMP_BLOCKS[i].imp == imp { IMP_BLOCKS[i].imp = 0; IMP_BLOCKS[i].block = core::ptr::null_mut(); return 1; }
        }
    }
    0
}

#[no_mangle] pub extern "C" fn _ivar_getOffset(_ivar: *const u8) -> usize { 0 }
#[no_mangle] pub extern "C" fn _sel_getName(sel: *const u8) -> *const u8 { sel }
/// sel_registerName: Darwin interns selectors — the returned pointer stays
/// valid forever.  Callers pass temporary C strings (Swift String literals
/// bridged via withCString), so we must copy the name into a stable buffer
/// (returning the argument let the temp be reused, turning "ping" into "0").
#[no_mangle] pub extern "C" fn _sel_registerName(name: *const u8) -> *const u8 {
    if name.is_null() { return core::ptr::null(); }
    unsafe {
        let mut len = 0usize;
        while *name.add(len) != 0 { len += 1; }
        // Leak a copy so the returned selector pointer stays valid forever
        // (Darwin interns selectors; callers may pass temporary C strings).
        let mut v = Vec::with_capacity(len + 1);
        v.extend_from_slice(core::slice::from_raw_parts(name, len));
        v.push(0);
        Box::leak(v.into_boxed_slice()).as_ptr()
    }
}
#[no_mangle] pub extern "C" fn _sel_isEqual(a: *const u8, b: *const u8) -> i8 { if unsafe { cstr_eq(a, b) } { 1 } else { 0 } }
#[no_mangle] pub extern "C" fn _object_getClass(obj: *mut u8) -> *const Class {
    if obj.is_null() { return core::ptr::null(); }
    unsafe { (*(obj as *const *const Class) as usize & !7usize) as *const Class }
}
#[no_mangle] pub extern "C" fn _object_setClass(obj: *mut u8, c: *const Class) -> *const Class {
    if obj.is_null() { return core::ptr::null(); }
    unsafe { let old = *(obj as *const *const Class); *(obj as *mut *const Class) = c; old }
}
#[no_mangle] pub extern "C" fn _object_dispose(obj: *mut u8) -> *mut u8 {
    if !obj.is_null() { objc_release(obj); }
    core::ptr::null_mut()
}
#[no_mangle] pub extern "C" fn _objc_constructInstance(c: *const Class, bytes: *mut u8) -> *mut u8 {
    if bytes.is_null() { return core::ptr::null_mut(); }
    unsafe { *(bytes as *mut *const Class) = c; }
    bytes
}
#[no_mangle] pub extern "C" fn _objc_destructInstance(obj: *mut u8) -> *mut u8 { obj }
#[no_mangle] pub extern "C" fn _objc_alloc_init(c: *const Class) -> *mut u8 {
    let obj = objc_allocWithZone(c);
    if obj.is_null() { return obj; }
    let sel = b"init\0".as_ptr();
    unsafe {
        if lookup_method(c, sel).is_some() {
            let f: extern "C" fn(*mut u8, *const u8) -> *mut u8 = core::mem::transmute(dw_objc_lookup(c, sel));
            return f(obj, sel);
        }
    }
    obj
}
#[no_mangle] pub extern "C" fn _objc_readClassPair(c: *const Class, _hdr: *const u8) -> *const Class { c }
#[no_mangle] pub extern "C" fn __objc_realizeClassFromSwift(c: *const Class, _prev: *mut u8) -> *const Class { c }
#[no_mangle] pub extern "C" fn __objc_rootAutorelease(obj: *mut u8) -> *mut u8 { obj }
#[no_mangle] pub extern "C" fn _objc_getProtocol(_name: *const u8) -> *const u8 { core::ptr::null() }
#[no_mangle] pub extern "C" fn _protocol_getName(_p: *const u8) -> *const u8 { core::ptr::null() }
#[no_mangle] pub extern "C" fn _protocol_conformsToProtocol(_a: *const u8, _b: *const u8) -> i8 { 0 }
#[no_mangle] pub extern "C" fn _objc_setHook_getClass(_h: usize, _out: *mut u8) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _objc_setHook_getImageName(_h: usize, _out: *mut u8) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _objc_setHook_lazyClassNamer(_h: usize, _out: *mut u8) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _objc_initWeak(dst: *mut *mut u8, obj: *mut u8) -> *mut *mut u8 { unsafe { *dst = obj; } dst }
#[no_mangle] pub extern "C" fn _objc_destroyWeak(dst: *mut *mut u8) { unsafe { *dst = core::ptr::null_mut(); } }
#[no_mangle] pub extern "C" fn _objc_storeWeak(dst: *mut *mut u8, obj: *mut u8) -> *mut u8 { unsafe { *dst = obj; } obj }
#[no_mangle] pub extern "C" fn _objc_loadWeakRetained(dst: *mut *mut u8) -> *mut u8 {
    unsafe { let o = *dst; if !o.is_null() { objc_retain(o) } else { o } }
}
#[no_mangle] pub extern "C" fn _objc_copyWeak(dst: *mut *mut u8, src: *mut *mut u8) { unsafe { *dst = *src; } }
#[no_mangle] pub extern "C" fn _objc_moveWeak(dst: *mut *mut u8, src: *mut *mut u8) { unsafe { *dst = *src; *src = core::ptr::null_mut(); } }
#[no_mangle] pub extern "C" fn _objc_sync_enter(_obj: *mut u8) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _objc_sync_exit(_obj: *mut u8) -> i32 { 0 }
#[no_mangle] pub extern "C" fn _objc_getAssociatedObject(obj: *mut u8, key: *const u8) -> *mut u8 {
    if obj.is_null() || key.is_null() { return core::ptr::null_mut(); }
    unsafe {
        for i in 0..ASSOC_COUNT {
            if ASSOCS[i].obj == obj as usize && ASSOCS[i].key == key as usize { return ASSOCS[i].val as *mut u8; }
        }
    }
    core::ptr::null_mut()
}
#[no_mangle] pub extern "C" fn _objc_setAssociatedObject(obj: *mut u8, key: *const u8, val: *mut u8, policy: usize) {
    if obj.is_null() || key.is_null() { return; }
    unsafe {
        // OBJC_ASSOCIATION_RETAIN / RETAIN_NONATOMIC = 1 or 0x301: retain.
        if !val.is_null() && (policy == 1 || policy == 0x301) { let _ = objc_retain(val); }
        for i in 0..ASSOC_COUNT {
            if ASSOCS[i].obj == obj as usize && ASSOCS[i].key == key as usize { ASSOCS[i].val = val as usize; return; }
        }
        if ASSOC_COUNT < MAX_ASSOC {
            ASSOCS[ASSOC_COUNT] = AssocEntry { obj: obj as usize, key: key as usize, val: val as usize };
            ASSOC_COUNT += 1;
        }
    }
}
#[no_mangle] pub extern "C" fn dw_objc_setAssociatedObject(obj: *mut u8, key: *const u8, val: *mut u8, policy: usize) {
    _objc_setAssociatedObject(obj, key, val, policy)
}
#[no_mangle] pub extern "C" fn dw_objc_getAssociatedObject(obj: *mut u8, key: *const u8) -> *mut u8 {
    _objc_getAssociatedObject(obj, key)
}
#[no_mangle] pub extern "C" fn _objc_removeAssociatedObjects(obj: *mut u8) {
    if obj.is_null() { return; }
    unsafe {
        for i in 0..ASSOC_COUNT { if ASSOCS[i].obj == obj as usize { ASSOCS[i].val = 0; } }
    }
}
#[no_mangle] pub extern "C" fn _objc_retainBlock_fn(_b: *mut c_void) -> *mut c_void { _b }

/// Mach-O symbol names exported by the ObjC runtime.
pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("_objc_msgSend", objc_msgSend_addr() as usize),
        ("_objc_msgSendSuper2", objc_msgSendSuper2_addr() as usize),
        ("_objc_msgSendSuper", objc_msgSendSuper_addr() as usize),
        ("_objc_msgSendSuper_stret", objc_msgSendSuper_addr() as usize),
        ("_objc_msgSendSuper_fpret", objc_msgSendSuper_addr() as usize),
        ("_objc_msgSend_stret", objc_msgSend_stret as *const () as usize),
        ("_objc_msgSend_fpret", objc_msgSend_fpret as *const () as usize),
        ("_objc_msgSend_fpret2", objc_msgSend_fpret2 as *const () as usize),
        ("_objc_msgSendSuper2_stret", objc_msgSendSuper2_stret as *const () as usize),
        ("_objc_msgSendSuper2_fpret", objc_msgSendSuper2_fpret as *const () as usize),
        ("dw_objc_call_load", dw_objc_call_load as *const () as usize),
        ("dw_objc_call_all_loads", dw_objc_call_all_loads as *const () as usize),
        ("_objc_alloc", objc_alloc as *const () as usize),
        ("_objc_allocWithZone", objc_allocWithZone as *const () as usize),
        ("_objc_opt_self", objc_opt_self as *const () as usize),
        ("_objc_opt_class", objc_opt_class as *const () as usize),
        ("_objc_opt_isKindOfClass", objc_opt_isKindOfClass as *const () as usize),
        ("_objc_opt_new", objc_opt_new as *const () as usize),
        ("_objc_opt_respondsToSelector", objc_opt_respondsToSelector as *const () as usize),
        ("_objc_enumerationMutation", _objc_enumerationMutation as *const () as usize),
        ("_objc_enumerationMutationWithState", _objc_enumerationMutationWithState as *const () as usize),
        ("_objc_enumerationMutationWithStateFast", _objc_enumerationMutationWithStateFast as *const () as usize),
        ("_objc_setProperty_nonatomic_copy", _objc_setProperty_nonatomic_copy as *const () as usize),
        ("_objc_setProperty_atomic_copy", _objc_setProperty_atomic_copy as *const () as usize),
        ("_objc_setProperty_nonatomic", _objc_setProperty_nonatomic as *const () as usize),
        ("_objc_setProperty_atomic", _objc_setProperty_atomic as *const () as usize),
        ("_objc_setProperty", _objc_setProperty as *const () as usize),
        ("_objc_getProperty", _objc_getProperty as *const () as usize),
        ("_objc_copyStruct", _objc_copyStruct as *const () as usize),
        ("_objc_copyWeak", _objc_copyWeak as *const () as usize),
        ("_objc_initWeak", _objc_initWeak as *const () as usize),
        ("_objc_destroyWeak", _objc_destroyWeak as *const () as usize),
        ("_objc_loadWeakRetained", _objc_loadWeakRetained as *const () as usize),
        ("_objc_storeWeak", _objc_storeWeak as *const () as usize),
        ("dw_objc_set_swift_initializer", dw_objc_set_swift_initializer as *const () as usize),
        ("dw_objc_init_swift_classes", dw_objc_init_swift_classes as *const () as usize),
        ("_objc_retain", objc_retain as *const () as usize),
        ("_objc_release", objc_release as *const () as usize),
        ("_objc_retainAutoreleasedReturnValue", objc_retainAutoreleasedReturnValue as *const () as usize),
        ("_objc_unsafeClaimAutoreleasedReturnValue", objc_retainAutoreleasedReturnValue as *const () as usize),
        ("_objc_retainAutoreleaseReturnValue", objc_retainAutoreleasedReturnValue as *const () as usize),
        ("_objc_autoreleaseReturnValue", objc_autoreleaseReturnValue as *const () as usize),
        ("_objc_autorelease", objc_autorelease as *const () as usize),
        ("_objc_autoreleasePoolPush", objc_autoreleasePoolPush as *const () as usize),
        ("_objc_autoreleasePoolPop", objc_autoreleasePoolPop as *const () as usize),
        ("_objc_storeStrong", objc_storeStrong as *const () as usize),
        ("_objc_retainBlock", objc_retainBlock as *const () as usize),
        ("_objc_getClass", objc_getClass as *const () as usize),
        ("_objc_lookUpClass", objc_lookUpClass as *const () as usize),
        ("dw_objc_live_count", dw_objc_live_count as *const () as usize),
        ("dw_objc_live_reset", dw_objc_live_reset as *const () as usize),
        ("_NSClassFromString", NSClassFromString as *const () as usize),
        ("_NSStringFromClass", NSStringFromClass as *const () as usize),
        ("dw_objc_register_class", dw_objc_register_class as *const () as usize),
        ("dw_objc_class_name_by_name", dw_objc_class_name_by_name as *const () as usize),
        ("dw_objc_find_class_suffix", dw_objc_find_class_suffix as *const () as usize),
        ("dw_objc_alloc_init", dw_objc_alloc_init as *const () as usize),
        ("dw_objc_msg0", dw_objc_msg0 as *const () as usize),
        ("dw_objc_isKindOf", dw_objc_isKindOf as *const () as usize),
        ("dw_objc_className", dw_objc_className as *const () as usize),
        ("dw_objc_msg1", dw_objc_msg1 as *const () as usize),
        ("dw_objc_msg2", dw_objc_msg2 as *const () as usize),
        ("dw_objc_msg3", dw_objc_msg3 as *const () as usize),
        ("dw_objc_msg4", dw_objc_msg4 as *const () as usize),
        ("dw_objc_register_category", dw_objc_register_category as *const () as usize),
        ("_OBJC_CLASS_$_NSObject", unsafe { &NSObjectClassBox.class as *const Class as usize }),
        ("_OBJC_METACLASS_$_NSObject", unsafe { &NSObjectMetaClassBox.class as *const Class as usize }),
        ("_OBJC_CLASS_$_NSBundle", unsafe { &NSBundleClassBox.class as *const Class as usize }),
        ("_OBJC_METACLASS_$_NSBundle", unsafe { &NSBundleMetaClassBox.class as *const Class as usize }),
        ("__objc_empty_cache", &raw mut __objc_empty_cache as *const () as usize),
        ("_swift_isaMask", &raw mut swift_isaMask as *const () as usize),
        ("swift_isaMask", &raw mut swift_isaMask as *const () as usize),
        ("_$sBOWV", &raw mut BOWV as *const () as usize),
        ("$sBOWV", &raw mut BOWV as *const () as usize),
        ("_$ss17_assertionFailure__4file4line5flagss5NeverOs12StaticStringV_A2HSus6UInt32VtF", dw_assertion_failure as *const () as usize),
        ("_$ss18_fatalErrorMessage__4file4line5flagss5NeverOs12StaticStringV_A2HSus6UInt32VtF", dw_assertion_failure as *const () as usize),
        ("__objc_realizeClassFromSwift", __objc_realizeClassFromSwift as *const () as usize),
        ("__objc_rootAutorelease", __objc_rootAutorelease as *const () as usize),
        ("_class_conformsToProtocol", _class_conformsToProtocol as *const () as usize),
        ("_class_copyIvarList", _class_copyIvarList as *const () as usize),
        ("_class_createInstance", _class_createInstance as *const () as usize),
        ("_class_getClassMethod", _class_getClassMethod as *const () as usize),
        ("_class_getInstanceSize", _class_getInstanceSize as *const () as usize),
        ("_class_getMethodImplementation", _class_getMethodImplementation as *const () as usize),
        ("_class_getName", _class_getName as *const () as usize),
        ("_class_addIvar", _class_addIvar as *const () as usize),
        ("_class_addProtocol", _class_addProtocol as *const () as usize),
        ("_class_getInstanceVariable", _class_getInstanceVariable as *const () as usize),
        ("_class_copyMethodList", _class_copyMethodList as *const () as usize),
        ("_class_copyProtocolList", _class_copyProtocolList as *const () as usize),
        ("_ivar_getName", _ivar_getName as *const () as usize),
        ("_ivar_getTypeEncoding", _ivar_getTypeEncoding as *const () as usize),
        ("_property_getName", _property_getName as *const () as usize),
        ("_protocol_getMethodDescription", _protocol_getMethodDescription as *const () as usize),
        ("_objc_getMetaClass", _objc_getMetaClass as *const () as usize),
 ("_objc_allocateClassPair", _objc_allocateClassPair as *const () as usize),
 ("_objc_disposeClassPair", _objc_disposeClassPair as *const () as usize),
 ("_objc_registerClassPair", _objc_registerClassPair as *const () as usize),
        ("_class_getSuperclass", _class_getSuperclass as *const () as usize),
        ("_class_isMetaClass", _class_isMetaClass as *const () as usize),
        ("_class_respondsToSelector", _class_respondsToSelector as *const () as usize),
        ("_class_setSuperclass", _class_setSuperclass as *const () as usize),
        ("_ivar_getOffset", _ivar_getOffset as *const () as usize),
        ("_method_getImplementation", _method_getImplementation as *const () as usize),
        ("_imp_implementationWithBlock", _imp_implementationWithBlock as *const () as usize),
        ("_imp_getBlock", _imp_getBlock as *const () as usize),
        ("_imp_removeBlock", _imp_removeBlock as *const () as usize),
        ("_method_setImplementation", _method_setImplementation as *const () as usize),
        ("_method_exchangeImplementations", _method_exchangeImplementations as *const () as usize),
        ("_method_getName", _method_getName as *const () as usize),
        ("_class_getInstanceMethod", _class_getInstanceMethod as *const () as usize),
        ("_class_addMethod", _class_addMethod as *const () as usize),
        ("_class_replaceMethod", _class_replaceMethod as *const () as usize),
        ("_objc_alloc_init", _objc_alloc_init as *const () as usize),
        ("_objc_constructInstance", _objc_constructInstance as *const () as usize),
        ("_objc_copyWeak", _objc_copyWeak as *const () as usize),
        ("_objc_destroyWeak", _objc_destroyWeak as *const () as usize),
        ("_objc_destructInstance", _objc_destructInstance as *const () as usize),
        ("_objc_getAssociatedObject", _objc_getAssociatedObject as *const () as usize),
        ("_objc_getProtocol", _objc_getProtocol as *const () as usize),
        ("_objc_initWeak", _objc_initWeak as *const () as usize),
        ("_objc_loadWeakRetained", _objc_loadWeakRetained as *const () as usize),
        ("_objc_moveWeak", _objc_moveWeak as *const () as usize),
        ("_objc_readClassPair", _objc_readClassPair as *const () as usize),
        ("_objc_setAssociatedObject", _objc_setAssociatedObject as *const () as usize),
        ("_objc_removeAssociatedObjects", _objc_removeAssociatedObjects as *const () as usize),
        ("dw_objc_setAssociatedObject", dw_objc_setAssociatedObject as *const () as usize),
        ("dw_objc_getAssociatedObject", dw_objc_getAssociatedObject as *const () as usize),
        ("_objc_setHook_getClass", _objc_setHook_getClass as *const () as usize),
        ("_objc_setHook_getImageName", _objc_setHook_getImageName as *const () as usize),
        ("_objc_setHook_lazyClassNamer", _objc_setHook_lazyClassNamer as *const () as usize),
        ("_objc_storeWeak", _objc_storeWeak as *const () as usize),
        ("_objc_sync_enter", _objc_sync_enter as *const () as usize),
        ("_objc_sync_exit", _objc_sync_exit as *const () as usize),
        ("_object_dispose", _object_dispose as *const () as usize),
        ("_object_getClass", _object_getClass as *const () as usize),
        ("_object_setClass", _object_setClass as *const () as usize),
        ("_protocol_conformsToProtocol", _protocol_conformsToProtocol as *const () as usize),
        ("_protocol_getName", _protocol_getName as *const () as usize),
        ("_sel_getName", _sel_getName as *const () as usize),
        ("_sel_registerName", _sel_registerName as *const () as usize),
        ("_sel_isEqual", _sel_isEqual as *const () as usize),
        ("dw_objc_add_method", dw_objc_add_method as *const () as usize),
    ]
    .into_iter()
    .chain(unwind::symbol_table())
    .collect()
}

/// Force-add (or replace) a method on a class/metaclass (used by the ObjC
/// exception machinery to install +[NSException raise:format:]).
#[no_mangle]
pub extern "C" fn dw_objc_add_method(c: *const u8, sel: *const u8, imp: usize) -> i32 {
    unsafe {
        if c.is_null() || sel.is_null() || imp == 0 { return 0; }
        let cls = (c as usize & !7usize) as *const Class;
        if dyn_set(cls, sel, imp) { 1 } else { 0 }
    }
}

/// Called by the runner after all images' classes are registered.
#[no_mangle]
pub extern "C" fn dw_objc_install_exceptions() {
    unsafe {
        let cls = objc_getClass(b"NSException\0".as_ptr());
        if !cls.is_null() {
            unwind::dw_objc_set_ehtype_class(cls as *const u8);
        }
    }
    unwind::install_objc_exceptions();
}

extern "C" {
    fn objc_msgSend();
    fn objc_msgSendSuper();
    fn objc_msgSendSuper2();
    fn objc_msgSend_stret();
    fn objc_msgSend_fpret();
    fn objc_msgSend_fpret2();
    fn objc_msgSendSuper2_stret();
    fn objc_msgSendSuper2_fpret();
    /// asm helper in the objc_msgSend block: calls imp(self, sel, a0..) with
    /// %r13 = self (Swift @objc calling convention).
    pub fn dw_objc_invoke(imp: usize, this: *mut u8, sel: *const u8, a0: usize, a1: usize, a2: usize, a3: usize) -> usize;
}
fn objc_msgSend_addr() -> *const () { objc_msgSend as *const () }
fn objc_msgSendSuper2_addr() -> *const () { objc_msgSendSuper2 as *const () }
fn objc_msgSendSuper_addr() -> *const () { objc_msgSendSuper as *const () }

/// Call `+load` on `cls` (if implemented) with self=class, _cmd="load".
#[no_mangle]
pub extern "C" fn dw_objc_call_load(cls: *const Class) {
    unsafe {
        if cls.is_null() { return; }
        let meta = (*cls).isa;
        let sel = b"load\0".as_ptr();
        if let Some(imp) = lookup_method(meta, sel) {
            let f: extern "C" fn(*const Class, *const u8) = core::mem::transmute(imp);
            f(cls, sel);
        }
    }
}

/// Invoke +load on every registered class (once).
#[no_mangle]
pub extern "C" fn dw_objc_call_all_loads() {
    static mut DONE: bool = false;
    unsafe {
        if DONE { return; }
        DONE = true;
        let n = CLASS_COUNT;
        for i in 0..n {
            dw_objc_call_load(CLASS_PTRS[i]);
        }
    }
}

#[no_mangle] pub extern "C" fn _class_addIvar(_c: *const Class, _name: *const u8, _size: usize, _align: u8, _types: *const u8) -> i8 { 1 }
#[no_mangle] pub extern "C" fn _class_addProtocol(_c: *const Class, _p: *const u8) -> i8 { 1 }
#[no_mangle] pub extern "C" fn _class_getInstanceVariable(_c: *const Class, _name: *const u8) -> *const u8 { core::ptr::null() }
#[no_mangle] pub unsafe extern "C" fn _class_copyMethodList(_c: *const Class, _n: *mut u32) -> *mut *const u8 { if !_n.is_null() { *_n = 0; } core::ptr::null_mut() }
#[no_mangle] pub unsafe extern "C" fn _class_copyProtocolList(_c: *const Class, _n: *mut u32) -> *mut *const u8 { if !_n.is_null() { *_n = 0; } core::ptr::null_mut() }
#[no_mangle] pub extern "C" fn _ivar_getName(_ivar: *const u8) -> *const u8 { core::ptr::null() }
#[no_mangle] pub extern "C" fn _ivar_getTypeEncoding(_ivar: *const u8) -> *const u8 { core::ptr::null() }
#[no_mangle] pub extern "C" fn _property_getName(_p: *const u8) -> *const u8 { core::ptr::null() }
#[no_mangle] pub extern "C" fn _protocol_getMethodDescription(_p: *const u8, _sel: *const u8, _req: i8, _inst: i8) -> [*const u8; 2] { [core::ptr::null(), core::ptr::null()] }
#[no_mangle] pub extern "C" fn _objc_getMetaClass(name: *const u8) -> *const Class {
    let c = objc_getClass(name);
    if c.is_null() { return core::ptr::null(); }
    unsafe { *(c as *const *const Class) }
}

#[no_mangle] pub extern "C" fn _objc_allocateClassPair(_superclass: *const Class, _name: *const u8, _extra: usize) -> *const Class { core::ptr::null() }
#[no_mangle] pub extern "C" fn _objc_disposeClassPair(_c: *const Class) {}
#[no_mangle] pub extern "C" fn _objc_registerClassPair(_c: *const Class) {}

unsafe fn cstr_len(p: *const u8) -> usize { let mut n = 0usize; while *p.add(n) != 0 { n += 1; } n }

/// Find a registered class whose name ends with `suffix` (e.g. "AppDelegate").
/// Used by the AppKit startup path to instantiate the main application
/// delegate when it is declared in the app's own binary.
#[no_mangle]
pub extern "C" fn dw_objc_find_class_suffix(suffix: *const u8) -> *const Class {
    if suffix.is_null() { return core::ptr::null(); }
    unsafe {
        let n = cstr_len(suffix);
        for i in 0..CLASS_COUNT {
            let nm = CLASS_NAMES[i];
            if nm.is_null() { continue; }
            let cl = cstr_len(nm);
            if cl >= n {
                let tail = nm.add(cl - n);
                let mut ok = true;
                for k in 0..n { if *tail.add(k) != *suffix.add(k) { ok = false; break; } }
                if ok { return CLASS_PTRS[i]; }
            }
        }
    }
    core::ptr::null()
}

/// Allocate an instance of `cls` and run its `init` (objc_allocWithZone +
/// objc_msgSend(init)).  Returns the instance or NULL.
#[no_mangle]
pub extern "C" fn dw_objc_alloc_init(cls: *const Class) -> *mut u8 {
    if cls.is_null() { return core::ptr::null_mut(); }
    unsafe {
        let obj = objc_allocWithZone(cls);
        if obj.is_null() { return obj; }
        let sel = b"init\0".as_ptr();
        let isa = (*(obj as *const *const Class) as usize & !7usize) as *const Class;
        let imp = dw_objc_lookup(isa, sel);
        let r = dw_objc_invoke(imp, obj, sel, 0, 0, 0, 0);
        r as *mut u8
    }
}
