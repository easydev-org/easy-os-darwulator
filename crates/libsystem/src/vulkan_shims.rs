//! vulkan_shims — real Vulkan execution backend for the Metal→Vulkan path.
//!
//! Loads the host `libvulkan.so.1` (lavapipe/llvmpipe in CI), creates an
//! instance + device with a compute-capable queue, and exposes C ABI helpers
//! that let the Swift Metal layer validate its emitted SPIR-V modules through
//! real `vkCreateShaderModule` / `vkCreateGraphicsPipelines` /
//! `vkCreateComputePipelines` and dispatch a compute pipeline on the device.
//!
//! When no Vulkan loader/device is present (e.g. inside easyos) the helpers
//! return negative / 0 so callers degrade gracefully.

#![allow(non_snake_case, dead_code)]

use core::ffi::c_void;

type VkResult = i32;

const RTLD_NOW: i32 = 2;
#[inline] unsafe fn dlopen(filename: *const u8, flags: i32) -> *mut c_void { darwulator_hostsys::host().dlopen_host(filename as *const core::ffi::c_char, flags) }
#[inline] unsafe fn dlsym(handle: *mut c_void, symbol: *const u8) -> *mut c_void { darwulator_hostsys::host().dlsym_host(handle, symbol as *const core::ffi::c_char) }
#[inline] unsafe fn getenv(name: *const u8) -> *const u8 { darwulator_hostsys::host().getenv(name) }
#[inline] unsafe fn setenv(name: *const u8, value: *const u8, overwrite: i32) -> i32 {
    darwulator_hostsys::host().setenv_host(name, value, overwrite)
}

// ---- Vulkan structs (x86_64 C ABI layouts) ----
#[repr(C)] struct VkApplicationInfo { s_type: i32, p_next: *const c_void, p_app: *const u8, app_ver: u32, p_engine: *const u8, engine_ver: u32, api_ver: u32 }
#[repr(C)] struct VkInstanceCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, p_app_info: *const VkApplicationInfo, layer_count: u32, pp_layers: *const *const u8, ext_count: u32, pp_exts: *const *const u8 }
#[repr(C)] struct VkDeviceQueueCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, family: u32, count: u32, p_prio: *const f32 }
#[repr(C)] struct VkDeviceCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, q_count: u32, p_q: *const VkDeviceQueueCreateInfo, layer_count: u32, pp_layers: *const *const u8, ext_count: u32, pp_exts: *const *const u8, p_features: *const c_void }
#[repr(C)] struct VkShaderModuleCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, code_size: usize, p_code: *const u32 }
#[repr(C)] struct VkPipelineShaderStageCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, stage: i32, module: *mut c_void, p_name: *const u8, p_spec: *const c_void }
#[repr(C)] struct VkPipelineLayoutCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, set_layout_count: u32, p_set_layouts: *const c_void, push_range_count: u32, p_push_ranges: *const c_void }
#[repr(C)] struct VkAttachmentDescription { flags: u32, format: i32, samples: u32, load_op: i32, store_op: i32, stencil_load: i32, stencil_store: i32, initial_layout: i32, final_layout: i32 }
#[repr(C)] struct VkAttachmentReference { attachment: u32, layout: i32 }
#[repr(C)] struct VkSubpassDescription { flags: u32, bind_point: i32, input_count: u32, p_input: *const c_void, color_count: u32, p_color: *const VkAttachmentReference, p_resolve: *const c_void, p_depth: *const c_void, preserve_count: u32, p_preserve: *const c_void }
#[repr(C)] struct VkRenderPassCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, attachment_count: u32, p_attachments: *const VkAttachmentDescription, subpass_count: u32, p_subpasses: *const VkSubpassDescription, dep_count: u32, p_deps: *const c_void }
#[repr(C)] struct VkPipelineVertexInputStateCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, binding_count: u32, p_bindings: *const c_void, attr_count: u32, p_attrs: *const c_void }
#[repr(C)] struct VkPipelineInputAssemblyStateCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, topology: i32, restart: u32 }
#[repr(C)] struct VkPipelineViewportStateCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, viewport_count: u32, p_viewports: *const c_void, scissor_count: u32, p_scissors: *const c_void }
#[repr(C)] struct VkPipelineRasterizationStateCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, depth_clamp: u32, discard: u32, polygon_mode: i32, cull_mode: u32, front_face: u32, depth_bias: u32, bias_const: f32, bias_clamp: f32, bias_slope: f32, line_width: f32 }
#[repr(C)] struct VkPipelineMultisampleStateCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, samples: u32, sample_shading: u32, min_sample_shading: f32, p_sample_mask: *const c_void, alpha_to_coverage: u32, alpha_to_one: u32 }
#[repr(C)] struct VkPipelineColorBlendAttachmentState { blend_enable: u32, src_color: i32, dst_color: i32, color_op: i32, src_alpha: i32, dst_alpha: i32, alpha_op: i32, write_mask: u32 }
#[repr(C)] struct VkPipelineColorBlendStateCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, logic_op_enable: u32, logic_op: i32, attachment_count: u32, p_attachments: *const VkPipelineColorBlendAttachmentState, blend_constants: [f32; 4] }
#[repr(C)] struct VkPipelineDynamicStateCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, count: u32, p_states: *const i32 }
#[repr(C)] struct VkGraphicsPipelineCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, stage_count: u32, p_stages: *const VkPipelineShaderStageCreateInfo, p_vertex_input: *const VkPipelineVertexInputStateCreateInfo, p_input_assembly: *const VkPipelineInputAssemblyStateCreateInfo, p_tess: *const c_void, p_viewport: *const VkPipelineViewportStateCreateInfo, p_raster: *const VkPipelineRasterizationStateCreateInfo, p_multisample: *const VkPipelineMultisampleStateCreateInfo, p_depth_stencil: *const c_void, p_color_blend: *const VkPipelineColorBlendStateCreateInfo, p_dynamic: *const VkPipelineDynamicStateCreateInfo, layout: *mut c_void, render_pass: *mut c_void, subpass: u32, base_pipeline: *mut c_void, base_index: i32 }
#[repr(C)] struct VkComputePipelineCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, stage: VkPipelineShaderStageCreateInfo, layout: *mut c_void, base_pipeline: *mut c_void, base_index: i32 }
#[repr(C)] struct VkCommandPoolCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, family: u32 }
#[repr(C)] struct VkCommandBufferAllocateInfo { s_type: i32, p_next: *const c_void, pool: *mut c_void, level: i32, count: u32 }
#[repr(C)] struct VkCommandBufferBeginInfo { s_type: i32, p_next: *const c_void, flags: u32, p_inherit: *const c_void }
#[repr(C)] struct VkSubmitInfo { s_type: i32, p_next: *const c_void, wait_count: u32, p_waits: *const c_void, p_wait_stages: *const c_void, cmd_count: u32, p_cmds: *const *mut c_void, signal_count: u32, p_signals: *const c_void }

struct Vk {
    create_instance: unsafe extern "C" fn(*const VkInstanceCreateInfo, *const c_void, *mut *mut c_void) -> VkResult,
    enum_phys: unsafe extern "C" fn(*mut c_void, *mut u32, *mut *mut c_void) -> VkResult,
    get_phys_props: unsafe extern "C" fn(*mut c_void, *mut u8),
    get_qf_props: unsafe extern "C" fn(*mut c_void, *mut u32, *mut u8),
    create_device: unsafe extern "C" fn(*mut c_void, *const VkDeviceCreateInfo, *const c_void, *mut *mut c_void) -> VkResult,
    get_device_queue: unsafe extern "C" fn(*mut c_void, u32, u32, *mut *mut c_void),
    create_shader_module: unsafe extern "C" fn(*mut c_void, *const VkShaderModuleCreateInfo, *const c_void, *mut *mut c_void) -> VkResult,
    destroy_shader_module: unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void),
    create_pipeline_layout: unsafe extern "C" fn(*mut c_void, *const VkPipelineLayoutCreateInfo, *const c_void, *mut *mut c_void) -> VkResult,
    destroy_pipeline_layout: unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void),
    create_graphics_pipelines: unsafe extern "C" fn(*mut c_void, *mut c_void, u32, *const VkGraphicsPipelineCreateInfo, *const c_void, *mut *mut c_void) -> VkResult,
    create_compute_pipelines: unsafe extern "C" fn(*mut c_void, *mut c_void, u32, *const VkComputePipelineCreateInfo, *const c_void, *mut *mut c_void) -> VkResult,
    destroy_pipeline: unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void),
    create_render_pass: unsafe extern "C" fn(*mut c_void, *const VkRenderPassCreateInfo, *const c_void, *mut *mut c_void) -> VkResult,
    destroy_render_pass: unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void),
    create_command_pool: unsafe extern "C" fn(*mut c_void, *const VkCommandPoolCreateInfo, *const c_void, *mut *mut c_void) -> VkResult,
    destroy_command_pool: unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void),
    allocate_command_buffers: unsafe extern "C" fn(*mut c_void, *const VkCommandBufferAllocateInfo, *mut *mut c_void) -> VkResult,
    begin_command_buffer: unsafe extern "C" fn(*mut c_void, *const VkCommandBufferBeginInfo) -> VkResult,
    end_command_buffer: unsafe extern "C" fn(*mut c_void) -> VkResult,
    cmd_bind_pipeline: unsafe extern "C" fn(*mut c_void, i32, *mut c_void),
    cmd_dispatch: unsafe extern "C" fn(*mut c_void, u32, u32, u32),
    queue_submit: unsafe extern "C" fn(*mut c_void, u32, *const VkSubmitInfo, *mut c_void) -> VkResult,
    queue_wait_idle: unsafe extern "C" fn(*mut c_void) -> VkResult,
    device_wait_idle: unsafe extern "C" fn(*mut c_void) -> VkResult,
}

struct State {
    vk: Option<Vk>,
    device: *mut c_void,
    queue: *mut c_void,
    queue_family: u32,
    name: [u8; 256],
    name_len: usize,
}
static mut STATE: State = State { vk: None, device: core::ptr::null_mut(), queue: core::ptr::null_mut(), queue_family: 0, name: [0; 256], name_len: 0 };
static mut INITED: i32 = 0;

unsafe fn load_vk(h: *mut c_void) -> Option<Vk> {
    macro_rules! f {
        ($n:expr) => {{
            let p = dlsym(h, concat!($n, "\0").as_bytes().as_ptr());
            if p.is_null() { return None; }
            core::mem::transmute(p)
        }};
    }
    Some(Vk {
        create_instance: f!("vkCreateInstance"),
        enum_phys: f!("vkEnumeratePhysicalDevices"),
        get_phys_props: f!("vkGetPhysicalDeviceProperties"),
        get_qf_props: f!("vkGetPhysicalDeviceQueueFamilyProperties"),
        create_device: f!("vkCreateDevice"),
        get_device_queue: f!("vkGetDeviceQueue"),
        create_shader_module: f!("vkCreateShaderModule"),
        destroy_shader_module: f!("vkDestroyShaderModule"),
        create_pipeline_layout: f!("vkCreatePipelineLayout"),
        destroy_pipeline_layout: f!("vkDestroyPipelineLayout"),
        create_graphics_pipelines: f!("vkCreateGraphicsPipelines"),
        create_compute_pipelines: f!("vkCreateComputePipelines"),
        destroy_pipeline: f!("vkDestroyPipeline"),
        create_render_pass: f!("vkCreateRenderPass"),
        destroy_render_pass: f!("vkDestroyRenderPass"),
        create_command_pool: f!("vkCreateCommandPool"),
        destroy_command_pool: f!("vkDestroyCommandPool"),
        allocate_command_buffers: f!("vkAllocateCommandBuffers"),
        begin_command_buffer: f!("vkBeginCommandBuffer"),
        end_command_buffer: f!("vkEndCommandBuffer"),
        cmd_bind_pipeline: f!("vkCmdBindPipeline"),
        cmd_dispatch: f!("vkCmdDispatch"),
        queue_submit: f!("vkQueueSubmit"),
        queue_wait_idle: f!("vkQueueWaitIdle"),
        device_wait_idle: f!("vkDeviceWaitIdle"),
    })
}

/// Initialise the Vulkan backend. Returns 1 when a device is ready, 0 otherwise.
#[no_mangle]
pub unsafe extern "C" fn dw_vk_init() -> i32 {
    if INITED != 0 { return if STATE.vk.is_some() && !STATE.device.is_null() { 1 } else { 0 }; }
    INITED = 1;
    // lavapipe (llvmpipe) spawns one JIT thread per CPU; under tight address-space
    // limits that exhausts virtual memory, so default it to a single thread
    // unless the caller already configured LP_NUM_THREADS.
    if getenv(b"LP_NUM_THREADS\0".as_ptr()).is_null() {
        setenv(b"LP_NUM_THREADS\0".as_ptr(), b"1\0".as_ptr(), 0);
    }
    let h = dlopen(b"libvulkan.so.1\0".as_ptr(), RTLD_NOW);
    if h.is_null() { return 0; }
    let Some(vk) = load_vk(h) else { return 0; };
    let app = VkApplicationInfo { s_type: 0, p_next: core::ptr::null(), p_app: b"darwulator\0".as_ptr(), app_ver: 1, p_engine: b"darwulator\0".as_ptr(), engine_ver: 1, api_ver: (1 << 22) | (1 << 12) };
    let ci = VkInstanceCreateInfo { s_type: 1, p_next: core::ptr::null(), flags: 0, p_app_info: &app, layer_count: 0, pp_layers: core::ptr::null(), ext_count: 0, pp_exts: core::ptr::null() };
    let mut inst: *mut c_void = core::ptr::null_mut();
    if (vk.create_instance)(&ci, core::ptr::null(), &mut inst) != 0 || inst.is_null() { return 0; }
    let mut n: u32 = 0;
    if (vk.enum_phys)(inst, &mut n, core::ptr::null_mut()) != 0 || n == 0 { return 0; }
    let mut devs: [*mut c_void; 8] = [core::ptr::null_mut(); 8];
    let want = n.min(8);
    if (vk.enum_phys)(inst, &mut n, devs.as_mut_ptr()) != 0 { return 0; }
    let phys = devs[0];
    if phys.is_null() { return 0; }
    let mut qn: u32 = 0;
    (vk.get_qf_props)(phys, &mut qn, core::ptr::null_mut());
    let mut qprops = [0u8; 24 * 8];
    let mut qn2 = qn.min(8);
    (vk.get_qf_props)(phys, &mut qn2, qprops.as_mut_ptr());
    let mut fam: Option<u32> = None;
    for i in 0..qn2 as usize {
        let flags = *(qprops.as_ptr().add(i * 24) as *const u32);
        if flags & 0x2 != 0 { fam = Some(i as u32); break; }
    }
    let Some(qf) = fam else { return 0; };
    let prio: f32 = 1.0;
    let qci = VkDeviceQueueCreateInfo { s_type: 2, p_next: core::ptr::null(), flags: 0, family: qf, count: 1, p_prio: &prio };
    let dci = VkDeviceCreateInfo { s_type: 3, p_next: core::ptr::null(), flags: 0, q_count: 1, p_q: &qci, layer_count: 0, pp_layers: core::ptr::null(), ext_count: 0, pp_exts: core::ptr::null(), p_features: core::ptr::null() };
    let mut dev: *mut c_void = core::ptr::null_mut();
    if (vk.create_device)(phys, &dci, core::ptr::null(), &mut dev) != 0 || dev.is_null() { return 0; }
    let mut queue: *mut c_void = core::ptr::null_mut();
    (vk.get_device_queue)(dev, qf, 0, &mut queue);
    if queue.is_null() { return 0; }
    let mut props = [0u8; 1024];
    (vk.get_phys_props)(phys, props.as_mut_ptr());
    let mut name = [0u8; 256];
    let mut nl = 0usize;
    for i in 0..255 {
        let c = props[20 + i];
        if c == 0 { break; }
        name[i] = c;
        nl = i + 1;
    }
    STATE = State { vk: Some(vk), device: dev, queue, queue_family: qf, name, name_len: nl };
    1
}

/// Copy the Vulkan device name (e.g. "llvmpipe (...)") into `buf`; returns length.
#[no_mangle]
pub unsafe extern "C" fn dw_vk_device_name(buf: *mut u8, cap: usize) -> i32 {
    let s = &raw const STATE;
    let n = (*s).name_len.min(cap);
    for i in 0..n { *buf.add(i) = (*s).name[i]; }
    n as i32
}

unsafe fn make_module(vk: &Vk, dev: *mut c_void, words: *const u32, count: usize) -> Result<*mut c_void, i32> {
    let sci = VkShaderModuleCreateInfo { s_type: 16, p_next: core::ptr::null(), flags: 0, code_size: count * 4, p_code: words };
    let mut module: *mut c_void = core::ptr::null_mut();
    let r = (vk.create_shader_module)(dev, &sci, core::ptr::null(), &mut module);
    if r != 0 || module.is_null() { Err(-100 - r) } else { Ok(module) }
}

unsafe fn make_layout(vk: &Vk, dev: *mut c_void) -> Result<*mut c_void, i32> {
    let plci = VkPipelineLayoutCreateInfo { s_type: 30, p_next: core::ptr::null(), flags: 0, set_layout_count: 0, p_set_layouts: core::ptr::null(), push_range_count: 0, p_push_ranges: core::ptr::null() };
    let mut layout: *mut c_void = core::ptr::null_mut();
    let r = (vk.create_pipeline_layout)(dev, &plci, core::ptr::null(), &mut layout);
    if r != 0 || layout.is_null() { Err(-200 - r) } else { Ok(layout) }
}

/// Validate a graphics pipeline's SPIR-V against the real Vulkan driver:
/// vertex module `vwords`/`ventry` + fragment module `fwords`/`fentry`.
/// Returns 0 on success, negative on failure.
#[no_mangle]
pub unsafe extern "C" fn dw_vk_validate_graphics(
    vwords: *const u32, vcount: usize, ventry: *const u8,
    fwords: *const u32, fcount: usize, fentry: *const u8,
) -> i32 {
    if dw_vk_init() == 0 { return -1; }
    let s = &raw const STATE;
    let vk = match (*s).vk.as_ref() { Some(v) => v, None => return -1 };
    let dev = (*s).device;
    let vmod = match make_module(vk, dev, vwords, vcount) { Ok(m) => m, Err(e) => return e };
    let fmod = match make_module(vk, dev, fwords, fcount) { Ok(m) => m, Err(e) => { (vk.destroy_shader_module)(dev, vmod, core::ptr::null()); return e; } };
    let layout = match make_layout(vk, dev) { Ok(l) => l, Err(e) => { (vk.destroy_shader_module)(dev, vmod, core::ptr::null()); (vk.destroy_shader_module)(dev, fmod, core::ptr::null()); return e; } };
    // Render pass: one rgba8Unorm color attachment.
    let ad = VkAttachmentDescription { flags: 0, format: 37, samples: 1, load_op: 0, store_op: 0, stencil_load: 0, stencil_store: 0, initial_layout: 0, final_layout: 1000 };
    let aref = VkAttachmentReference { attachment: 0, layout: 1 };
    let sd = VkSubpassDescription { flags: 0, bind_point: 0, input_count: 0, p_input: core::ptr::null(), color_count: 1, p_color: &aref, p_resolve: core::ptr::null(), p_depth: core::ptr::null(), preserve_count: 0, p_preserve: core::ptr::null() };
    let rpci = VkRenderPassCreateInfo { s_type: 38, p_next: core::ptr::null(), flags: 0, attachment_count: 1, p_attachments: &ad, subpass_count: 1, p_subpasses: &sd, dep_count: 0, p_deps: core::ptr::null() };
    let mut rp: *mut c_void = core::ptr::null_mut();
    let r = (vk.create_render_pass)(dev, &rpci, core::ptr::null(), &mut rp);
    if r != 0 || rp.is_null() {
        (vk.destroy_pipeline_layout)(dev, layout, core::ptr::null());
        (vk.destroy_shader_module)(dev, vmod, core::ptr::null());
        (vk.destroy_shader_module)(dev, fmod, core::ptr::null());
        return -400 - r;
    }
    let stages = [
        VkPipelineShaderStageCreateInfo { s_type: 18, p_next: core::ptr::null(), flags: 0, stage: 0x1, module: vmod, p_name: ventry, p_spec: core::ptr::null() },
        VkPipelineShaderStageCreateInfo { s_type: 18, p_next: core::ptr::null(), flags: 0, stage: 0x10, module: fmod, p_name: fentry, p_spec: core::ptr::null() },
    ];
    let vis = VkPipelineVertexInputStateCreateInfo { s_type: 19, p_next: core::ptr::null(), flags: 0, binding_count: 0, p_bindings: core::ptr::null(), attr_count: 0, p_attrs: core::ptr::null() };
    let ias = VkPipelineInputAssemblyStateCreateInfo { s_type: 20, p_next: core::ptr::null(), flags: 0, topology: 3, restart: 0 };
    let vps = VkPipelineViewportStateCreateInfo { s_type: 22, p_next: core::ptr::null(), flags: 0, viewport_count: 1, p_viewports: core::ptr::null(), scissor_count: 1, p_scissors: core::ptr::null() };
    let rs = VkPipelineRasterizationStateCreateInfo { s_type: 23, p_next: core::ptr::null(), flags: 0, depth_clamp: 0, discard: 0, polygon_mode: 3, cull_mode: 0, front_face: 0, depth_bias: 0, bias_const: 0.0, bias_clamp: 0.0, bias_slope: 0.0, line_width: 1.0 };
    let ms = VkPipelineMultisampleStateCreateInfo { s_type: 24, p_next: core::ptr::null(), flags: 0, samples: 1, sample_shading: 0, min_sample_shading: 0.0, p_sample_mask: core::ptr::null(), alpha_to_coverage: 0, alpha_to_one: 0 };
    let cba = VkPipelineColorBlendAttachmentState { blend_enable: 0, src_color: 0, dst_color: 0, color_op: 0, src_alpha: 0, dst_alpha: 0, alpha_op: 0, write_mask: 0xf };
    let cbs = VkPipelineColorBlendStateCreateInfo { s_type: 26, p_next: core::ptr::null(), flags: 0, logic_op_enable: 0, logic_op: 0, attachment_count: 1, p_attachments: &cba, blend_constants: [0.0; 4] };
    let dyns: [i32; 2] = [0, 1]; // VIEWPORT, SCISSOR
    let ds = VkPipelineDynamicStateCreateInfo { s_type: 27, p_next: core::ptr::null(), flags: 0, count: 2, p_states: dyns.as_ptr() };
    let gpci = VkGraphicsPipelineCreateInfo {
        s_type: 28, p_next: core::ptr::null(), flags: 0, stage_count: 2, p_stages: stages.as_ptr(),
        p_vertex_input: &vis, p_input_assembly: &ias, p_tess: core::ptr::null(), p_viewport: &vps,
        p_raster: &rs, p_multisample: &ms, p_depth_stencil: core::ptr::null(), p_color_blend: &cbs,
        p_dynamic: &ds, layout, render_pass: rp, subpass: 0, base_pipeline: core::ptr::null_mut(), base_index: -1,
    };
    let mut pipe: *mut c_void = core::ptr::null_mut();
    let r = (vk.create_graphics_pipelines)(dev, core::ptr::null_mut(), 1, &gpci, core::ptr::null(), &mut pipe);
    let result = if r == 0 && !pipe.is_null() { 0 } else { -500 - r };
    let _ = (vk.device_wait_idle)(dev);
    if !pipe.is_null() { (vk.destroy_pipeline)(dev, pipe, core::ptr::null()); }
    (vk.destroy_render_pass)(dev, rp, core::ptr::null());
    (vk.destroy_pipeline_layout)(dev, layout, core::ptr::null());
    (vk.destroy_shader_module)(dev, vmod, core::ptr::null());
    (vk.destroy_shader_module)(dev, fmod, core::ptr::null());
    result
}

/// Validate a compute pipeline's SPIR-V against the real Vulkan driver.
#[no_mangle]
pub unsafe extern "C" fn dw_vk_validate_compute(words: *const u32, count: usize, entry: *const u8) -> i32 {
    if dw_vk_init() == 0 { return -1; }
    let s = &raw const STATE;
    let vk = match (*s).vk.as_ref() { Some(v) => v, None => return -1 };
    let dev = (*s).device;
    let module = match make_module(vk, dev, words, count) { Ok(m) => m, Err(e) => return e };
    let layout = match make_layout(vk, dev) { Ok(l) => l, Err(e) => { (vk.destroy_shader_module)(dev, module, core::ptr::null()); return e; } };
    let stage = VkPipelineShaderStageCreateInfo { s_type: 18, p_next: core::ptr::null(), flags: 0, stage: 0x20, module, p_name: entry, p_spec: core::ptr::null() };
    let cpci = VkComputePipelineCreateInfo { s_type: 29, p_next: core::ptr::null(), flags: 0, stage, layout, base_pipeline: core::ptr::null_mut(), base_index: -1 };
    let mut pipe: *mut c_void = core::ptr::null_mut();
    let r = (vk.create_compute_pipelines)(dev, core::ptr::null_mut(), 1, &cpci, core::ptr::null(), &mut pipe);
    let result = if r == 0 && !pipe.is_null() { 0 } else { -300 - r };
    let _ = (vk.device_wait_idle)(dev);
    if !pipe.is_null() { (vk.destroy_pipeline)(dev, pipe, core::ptr::null()); }
    (vk.destroy_pipeline_layout)(dev, layout, core::ptr::null());
    (vk.destroy_shader_module)(dev, module, core::ptr::null());
    result
}

/// Really dispatch a compute shader on the Vulkan device (1x1x1 workgroup) and
/// wait for completion. Returns 0 on success, negative on failure.
#[no_mangle]
pub unsafe extern "C" fn dw_vk_dispatch_compute(words: *const u32, count: usize, entry: *const u8) -> i32 {
    if dw_vk_init() == 0 { return -1; }
    let s = &raw const STATE;
    let vk = match (*s).vk.as_ref() { Some(v) => v, None => return -1 };
    let dev = (*s).device;
    let module = match make_module(vk, dev, words, count) { Ok(m) => m, Err(e) => return e };
    let layout = match make_layout(vk, dev) { Ok(l) => l, Err(e) => { (vk.destroy_shader_module)(dev, module, core::ptr::null()); return e; } };
    let stage = VkPipelineShaderStageCreateInfo { s_type: 18, p_next: core::ptr::null(), flags: 0, stage: 0x20, module, p_name: entry, p_spec: core::ptr::null() };
    let cpci = VkComputePipelineCreateInfo { s_type: 29, p_next: core::ptr::null(), flags: 0, stage, layout, base_pipeline: core::ptr::null_mut(), base_index: -1 };
    let mut pipe: *mut c_void = core::ptr::null_mut();
    let r = (vk.create_compute_pipelines)(dev, core::ptr::null_mut(), 1, &cpci, core::ptr::null(), &mut pipe);
    if r != 0 || pipe.is_null() {
        (vk.destroy_pipeline_layout)(dev, layout, core::ptr::null());
        (vk.destroy_shader_module)(dev, module, core::ptr::null());
        return -12;
    }
    let cpci2 = VkCommandPoolCreateInfo { s_type: 39, p_next: core::ptr::null(), flags: 0, family: (*s).queue_family };
    let mut pool: *mut c_void = core::ptr::null_mut();
    if (vk.create_command_pool)(dev, &cpci2, core::ptr::null(), &mut pool) != 0 { return -13; }
    let ai = VkCommandBufferAllocateInfo { s_type: 40, p_next: core::ptr::null(), pool, level: 0, count: 1 };
    let mut cmd: *mut c_void = core::ptr::null_mut();
    if (vk.allocate_command_buffers)(dev, &ai, &mut cmd) != 0 { return -14; }
    let bi = VkCommandBufferBeginInfo { s_type: 42, p_next: core::ptr::null(), flags: 0, p_inherit: core::ptr::null() };
    if (vk.begin_command_buffer)(cmd, &bi) != 0 { return -15; }
    (vk.cmd_bind_pipeline)(cmd, 1 /* COMPUTE */, pipe);
    (vk.cmd_dispatch)(cmd, 1, 1, 1);
    if (vk.end_command_buffer)(cmd) != 0 { return -16; }
    let cmds = [cmd];
    let si = VkSubmitInfo { s_type: 4, p_next: core::ptr::null(), wait_count: 0, p_waits: core::ptr::null(), p_wait_stages: core::ptr::null(), cmd_count: 1, p_cmds: cmds.as_ptr(), signal_count: 0, p_signals: core::ptr::null() };
    let r = (vk.queue_submit)((*s).queue, 1, &si, core::ptr::null_mut());
    if r != 0 { return -17; }
    let r = (vk.queue_wait_idle)((*s).queue);
    let _ = (vk.device_wait_idle)(dev);
    (vk.destroy_command_pool)(dev, pool, core::ptr::null());
    (vk.destroy_pipeline)(dev, pipe, core::ptr::null());
    (vk.destroy_pipeline_layout)(dev, layout, core::ptr::null());
    (vk.destroy_shader_module)(dev, module, core::ptr::null());
    if r != 0 { -18 } else { 0 }
}

// ---- P20: real Vulkan rendering (lavapipe) with readback ----
//
// Builds a vertex + fragment SPIR-V module pair in Rust, creates a real
// VkRenderPass / VkPipeline / VkImage color target / vertex buffer, draws a
// triangle through vkCmdDraw, copies the image to a host-visible staging
// buffer and returns RGBA8 pixels.  Proves the Metal→Vulkan path renders real
// geometry, not just validates modules.

#[repr(C)] struct VkExtent2D { width: u32, height: u32 }
#[repr(C)] struct VkExtent3D { width: u32, height: u32, depth: u32 }
#[repr(C)] struct VkOffset3D { x: i32, y: i32, z: i32 }
#[repr(C)] struct VkRect2D { offset: VkOffset2D, extent: VkExtent2D }
#[repr(C)] struct VkOffset2D { x: i32, y: i32 }
#[repr(C)] struct VkImageViewCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, image: *mut c_void, view_type: i32, format: i32, r: u32, g: u32, b: u32, a: u32, aspect: u32, base_mip: u32, level_count: u32, base_layer: u32, layer_count: u32 }
#[repr(C)] struct VkImageCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, image_type: i32, format: i32, extent: VkExtent3D, mip_levels: u32, array_layers: u32, samples: u32, tiling: i32, usage: u32, sharing_mode: i32, queue_count: u32, p_queue_families: *const u32, initial_layout: i32 }
#[repr(C)] struct VkMemoryRequirements { size: u64, alignment: u64, memory_type_bits: u32 }
#[repr(C)] #[derive(Clone, Copy)] struct VkMemoryType { property_flags: u32, heap_index: u32 }
#[repr(C)] #[derive(Clone, Copy)] struct VkMemoryHeap { size: u64, flags: u32 }
#[repr(C)] struct VkPhysicalDeviceMemoryProperties { type_count: u32, memory_types: [VkMemoryType; 32], heap_count: u32, memory_heaps: [VkMemoryHeap; 16] }
#[repr(C)] struct VkMemoryAllocateInfo { s_type: i32, p_next: *const c_void, allocation_size: u64, memory_type_index: u32 }
#[repr(C)] struct VkBufferCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, size: u64, usage: u32, sharing_mode: i32, queue_count: u32, p_queue_families: *const u32 }
#[repr(C)] struct VkFramebufferCreateInfo { s_type: i32, p_next: *const c_void, flags: u32, render_pass: *mut c_void, attachment_count: u32, p_attachments: *const *mut c_void, width: u32, height: u32, layers: u32 }
#[repr(C)] struct VkViewport { x: f32, y: f32, width: f32, height: f32, min_depth: f32, max_depth: f32 }
#[repr(C)] struct VkClearValue { color: [f32; 4] }
#[repr(C)] struct VkRenderPassBeginInfo { s_type: i32, p_next: *const c_void, render_pass: *mut c_void, framebuffer: *mut c_void, render_area: VkRect2D, clear_count: u32, p_clears: *const VkClearValue }
#[repr(C)] struct VkBufferImageCopy { buffer_offset: u64, buffer_row_length: u32, buffer_image_height: u32, image_subresource: VkImageSubresourceLayers, image_offset: VkOffset3D, image_extent: VkExtent3D }
#[repr(C)] struct VkImageSubresourceLayers { aspect: u32, mip_level: u32, base_array_layer: u32, layer_count: u32 }
#[repr(C)] struct VkImageMemoryBarrier { s_type: i32, p_next: *const c_void, src_access: u32, dst_access: u32, old_layout: i32, new_layout: i32, src_qf: u32, dst_qf: u32, image: *mut c_void, subresource: VkImageSubresourceRange }
#[repr(C)] struct VkImageSubresourceRange { aspect: u32, base_mip: u32, level_count: u32, base_layer: u32, layer_count: u32 }
#[repr(C)] struct VkVertexInputBindingDescription { binding: u32, stride: u32, input_rate: u32 }
#[repr(C)] struct VkVertexInputAttributeDescription { location: u32, binding: u32, format: i32, offset: u32 }
#[repr(C)] struct VkPipelineVertexInputStateCreateInfo2 { s_type: i32, p_next: *const c_void, flags: u32, binding_count: u32, p_bindings: *const VkVertexInputBindingDescription, attr_count: u32, p_attrs: *const VkVertexInputAttributeDescription }

fn spv_header(bound: u32) -> Vec<u32> {
    vec![0x0723_0203, 0x0001_0000, 0x0008_0001, bound, 0]
}
fn spv_str(s: &str, out: &mut Vec<u32>) {
    let b = s.as_bytes();
    let total = b.len() + 1;
    let mut i = 0;
    while i < total {
        let mut w = 0u32;
        let mut k = 0;
        while k < 4 && i + k < b.len() { w |= (b[i + k] as u32) << (8 * k); k += 1; }
        out.push(w);
        i += 4;
    }
}
fn w(op: u32, wc: u32) -> u32 { (wc << 16) | op }

/// Vertex shader: `layout(location=0) in vec4 pos; void main(){ gl_Position = pos; }`
fn spv_vertex() -> Vec<u32> {
    // ids: 1 void, 2 float, 3 v4float, 4 ptrOut, 5 main, 6 fnType, 7 outVar,
    //      8 ptrIn, 9 inVar, 10 label, 11 loaded, 12 entry
    let mut m = spv_header(13);
    m.extend_from_slice(&[w(17, 2), 1]);
    m.extend_from_slice(&[w(14, 3), 0, 1]);
    let pos = m.len();
    m.extend_from_slice(&[w(15, 0), 0, 5]);
    spv_str("vs", &mut m);
    m.push(7);
    m.push(9);
    m[pos] = w(15, (m.len() - pos) as u32);
    m.extend_from_slice(&[w(71, 4), 7, 11, 0]);  // gl_Position
    m.extend_from_slice(&[w(71, 4), 9, 30, 0]);  // Location 0
    m.extend_from_slice(&[w(19, 2), 1]);
    m.extend_from_slice(&[w(22, 3), 2, 32]);
    m.extend_from_slice(&[w(23, 4), 3, 2, 4]);
    m.extend_from_slice(&[w(32, 4), 4, 3, 3]);
    m.extend_from_slice(&[w(32, 4), 8, 1, 3]);
    m.extend_from_slice(&[w(33, 3), 6, 1]);
    m.extend_from_slice(&[w(59, 4), 4, 7, 3]);
    m.extend_from_slice(&[w(59, 4), 8, 9, 1]);
    m.extend_from_slice(&[w(54, 5), 1, 5, 0, 6]);
    m.extend_from_slice(&[w(248, 2), 10]);
    m.extend_from_slice(&[w(61, 4), 3, 11, 9]);
    m.extend_from_slice(&[w(62, 3), 7, 11]);
    m.extend_from_slice(&[w(253, 1), w(56, 1)]);
    m
}

/// Fragment shader: outputs constant vec4(r,g,b,a).
fn spv_fragment(color: [f32; 4]) -> Vec<u32> {
    let mut m = spv_header(14);
    m.extend_from_slice(&[w(17, 2), 1]);
    m.extend_from_slice(&[w(14, 3), 0, 1]);
    let pos = m.len();
    m.extend_from_slice(&[w(15, 0), 4, 5]);
    spv_str("fs", &mut m);
    m.push(1);
    m[pos] = w(15, (m.len() - pos) as u32);
    m.extend_from_slice(&[w(16, 3), 5, 7]);  // OriginUpperLeft
    m.extend_from_slice(&[w(71, 4), 1, 30, 0]); // Location 0
    m.extend_from_slice(&[w(19, 2), 2]); // void
    m.extend_from_slice(&[w(22, 3), 3, 32]); // float
    m.extend_from_slice(&[w(23, 4), 4, 3, 4]); // v4float
    m.extend_from_slice(&[w(32, 4), 6, 3, 4]); // ptrOutput v4float
    m.extend_from_slice(&[w(33, 3), 7, 2]); // fnType
    for (i, c) in color.iter().enumerate() {
        m.extend_from_slice(&[w(43, 4), 3, 8 + i as u32, c.to_bits()]);
    }
    m.extend_from_slice(&[w(44, 7), 4, 12, 8, 9, 10, 11]);
    m.extend_from_slice(&[w(59, 4), 6, 1, 3]);
    m.extend_from_slice(&[w(54, 5), 2, 5, 0, 7]);
    m.extend_from_slice(&[w(248, 2), 13]);
    m.extend_from_slice(&[w(62, 3), 1, 12]);
    m.extend_from_slice(&[w(253, 1), w(56, 1)]);
    m
}

unsafe fn vk_render_triangle_impl(width: u32, height: u32, color: [f32; 4], out: *mut u8, out_len: usize) -> i32 {
    if dw_vk_init() == 0 { return -1; }
    let s = &raw const STATE;
    let vk = match (*s).vk.as_ref() { Some(v) => v, None => return -1 };
    let dev = (*s).device;
    // Dynamically resolved extra entry points.
    let h = dlopen(b"libvulkan.so.1\0".as_ptr(), RTLD_NOW);
    if h.is_null() { return -1; }
    macro_rules! lf { ($n:expr, $t:ty) => {{
        let p = dlsym(h, concat!($n, "\0").as_bytes().as_ptr());
        if p.is_null() { return -2; }
        core::mem::transmute::<*mut c_void, $t>(p)
    }}; }
    type FnCreateImage = unsafe extern "C" fn(*mut c_void, *const VkImageCreateInfo, *const c_void, *mut *mut c_void) -> i32;
    type FnCreateImageView = unsafe extern "C" fn(*mut c_void, *const VkImageViewCreateInfo, *const c_void, *mut *mut c_void) -> i32;
    type FnCreateBuffer = unsafe extern "C" fn(*mut c_void, *const VkBufferCreateInfo, *const c_void, *mut *mut c_void) -> i32;
    type FnGetImageMemReq = unsafe extern "C" fn(*mut c_void, *mut c_void, *mut VkMemoryRequirements);
    type FnGetBufMemReq = unsafe extern "C" fn(*mut c_void, *mut c_void, *mut VkMemoryRequirements);
    type FnGetPhysMemProps = unsafe extern "C" fn(*mut c_void, *mut VkPhysicalDeviceMemoryProperties);
    type FnAllocMem = unsafe extern "C" fn(*mut c_void, *const VkMemoryAllocateInfo, *const c_void, *mut *mut c_void) -> i32;
    type FnBindImageMem = unsafe extern "C" fn(*mut c_void, *mut c_void, *mut c_void, u64) -> i32;
    type FnBindBufMem = unsafe extern "C" fn(*mut c_void, *mut c_void, *mut c_void, u64) -> i32;
    type FnMapMem = unsafe extern "C" fn(*mut c_void, *mut c_void, u64, u64, u32, *mut *mut c_void) -> i32;
    type FnUnmapMem = unsafe extern "C" fn(*mut c_void, *mut c_void);
    type FnCreateFramebuffer = unsafe extern "C" fn(*mut c_void, *const VkFramebufferCreateInfo, *const c_void, *mut *mut c_void) -> i32;
    type FnCmdBeginRP = unsafe extern "C" fn(*mut c_void, *const VkRenderPassBeginInfo, i32);
    type FnCmdEndRP = unsafe extern "C" fn(*mut c_void);
    type FnCmdSetViewport = unsafe extern "C" fn(*mut c_void, u32, u32, *const VkViewport);
    type FnCmdSetScissor = unsafe extern "C" fn(*mut c_void, u32, u32, *const VkRect2D);
    type FnCmdBindVB = unsafe extern "C" fn(*mut c_void, u32, u32, *const *mut c_void, *const u64);
    type FnCmdDraw = unsafe extern "C" fn(*mut c_void, u32, u32, u32, u32);
    type FnCmdCopyImageToBuffer = unsafe extern "C" fn(*mut c_void, *mut c_void, i32, *mut c_void, u32, *const VkBufferImageCopy);
    type FnCmdPipelineBarrier = unsafe extern "C" fn(*mut c_void, u32, u32, u32, u32, *const c_void, u32, *const c_void, u32, *const VkImageMemoryBarrier);
    type FnDestroyImage = unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void);
    type FnDestroyImageView = unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void);
    type FnDestroyBuffer = unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void);
    type FnDestroyFramebuffer = unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void);
    type FnFreeMemory = unsafe extern "C" fn(*mut c_void, *mut c_void, *const c_void);
    let create_image: FnCreateImage = lf!("vkCreateImage", FnCreateImage);
    let create_image_view: FnCreateImageView = lf!("vkCreateImageView", FnCreateImageView);
    let create_buffer: FnCreateBuffer = lf!("vkCreateBuffer", FnCreateBuffer);
    let get_image_req: FnGetImageMemReq = lf!("vkGetImageMemoryRequirements", FnGetImageMemReq);
    let get_buf_req: FnGetBufMemReq = lf!("vkGetBufferMemoryRequirements", FnGetBufMemReq);
    let get_mem_props: FnGetPhysMemProps = lf!("vkGetPhysicalDeviceMemoryProperties", FnGetPhysMemProps);
    let alloc_mem: FnAllocMem = lf!("vkAllocateMemory", FnAllocMem);
    let bind_image_mem: FnBindImageMem = lf!("vkBindImageMemory", FnBindImageMem);
    let bind_buf_mem: FnBindBufMem = lf!("vkBindBufferMemory", FnBindBufMem);
    let map_mem: FnMapMem = lf!("vkMapMemory", FnMapMem);
    let unmap_mem: FnUnmapMem = lf!("vkUnmapMemory", FnUnmapMem);
    let create_framebuffer: FnCreateFramebuffer = lf!("vkCreateFramebuffer", FnCreateFramebuffer);
    let cmd_begin_rp: FnCmdBeginRP = lf!("vkCmdBeginRenderPass", FnCmdBeginRP);
    let cmd_end_rp: FnCmdEndRP = lf!("vkCmdEndRenderPass", FnCmdEndRP);
    let cmd_set_viewport: FnCmdSetViewport = lf!("vkCmdSetViewport", FnCmdSetViewport);
    let cmd_set_scissor: FnCmdSetScissor = lf!("vkCmdSetScissor", FnCmdSetScissor);
    let cmd_bind_vb: FnCmdBindVB = lf!("vkCmdBindVertexBuffers", FnCmdBindVB);
    let cmd_draw: FnCmdDraw = lf!("vkCmdDraw", FnCmdDraw);
    let cmd_copy: FnCmdCopyImageToBuffer = lf!("vkCmdCopyImageToBuffer", FnCmdCopyImageToBuffer);
    let cmd_barrier: FnCmdPipelineBarrier = lf!("vkCmdPipelineBarrier", FnCmdPipelineBarrier);
    let destroy_image: FnDestroyImage = lf!("vkDestroyImage", FnDestroyImage);
    let destroy_image_view: FnDestroyImageView = lf!("vkDestroyImageView", FnDestroyImageView);
    let destroy_buffer: FnDestroyBuffer = lf!("vkDestroyBuffer", FnDestroyBuffer);
    let destroy_framebuffer: FnDestroyFramebuffer = lf!("vkDestroyFramebuffer", FnDestroyFramebuffer);
    let free_memory: FnFreeMemory = lf!("vkFreeMemory", FnFreeMemory);
    let _ = get_mem_props;
    let phys: *mut c_void = core::ptr::null_mut();
    let _ = phys;
    // We need the physical device for memory properties: re-enumerate via the instance.
    // STATE doesn't keep phys/instance; enumerate again through a cached helper.
    let (phys, _inst) = match phys_device() { Some(p) => p, None => return -3 };
    let mut mprops = VkPhysicalDeviceMemoryProperties {
        type_count: 0,
        memory_types: [VkMemoryType { property_flags: 0, heap_index: 0 }; 32],
        heap_count: 0,
        memory_heaps: [VkMemoryHeap { size: 0, flags: 0 }; 16],
    };
    get_mem_props(phys, &mut mprops);
    let find_mem = |bits: u32, want_host: bool| -> Option<u32> {
        for i in 0..mprops.type_count.min(32) {
            if bits & (1 << i) == 0 { continue; }
            let fl = mprops.memory_types[i as usize].property_flags;
            let host_visible = fl & 0x2 != 0; // HOST_VISIBLE
            let host_coherent = fl & 0x4 != 0; // HOST_COHERENT
            if want_host && host_visible && host_coherent { return Some(i); }
            if !want_host && (fl & 1 != 0) { return Some(i); }
        }
        None
    };
    // Image
    let img_ci = VkImageCreateInfo {
        s_type: 14, p_next: core::ptr::null(), flags: 0, image_type: 1 /*2D*/, format: 37 /*R8G8B8A8_UNORM*/,
        extent: VkExtent3D { width, height, depth: 1 }, mip_levels: 1, array_layers: 1, samples: 1,
        tiling: 0 /*OPTIMAL*/, usage: 0x10 | 0x1 /*COLOR_ATTACHMENT|TRANSFER_SRC*/, sharing_mode: 0, queue_count: 0,
        p_queue_families: core::ptr::null(), initial_layout: 0,
    };
    let mut img: *mut c_void = core::ptr::null_mut();
    let r = create_image(dev, &img_ci, core::ptr::null(), &mut img);
    if r != 0 || img.is_null() { return -10; }
    let mut ireq = VkMemoryRequirements { size: 0, alignment: 0, memory_type_bits: 0 };
    get_image_req(dev, img, &mut ireq);
    let itype = match find_mem(ireq.memory_type_bits, false) { Some(t) => t, None => return -11 };
    let ialloc = VkMemoryAllocateInfo { s_type: 5, p_next: core::ptr::null(), allocation_size: ireq.size, memory_type_index: itype };
    let mut imem: *mut c_void = core::ptr::null_mut();
    if alloc_mem(dev, &ialloc, core::ptr::null(), &mut imem) != 0 || imem.is_null() { return -12; }
    if bind_image_mem(dev, img, imem, 0) != 0 { return -13; }
    let iv_ci = VkImageViewCreateInfo {
        s_type: 15, p_next: core::ptr::null(), flags: 0, image: img, view_type: 1 /*2D*/, format: 37,
        r: 0, g: 0, b: 0, a: 0, aspect: 0x1 /*COLOR*/, base_mip: 0, level_count: 1, base_layer: 0, layer_count: 1,
    };
    let mut view: *mut c_void = core::ptr::null_mut();
    if create_image_view(dev, &iv_ci, core::ptr::null(), &mut view) != 0 || view.is_null() { return -14; }
    // Vertex buffer (3 vertices, NDC positions)
    let verts: [[f32; 4]; 3] = [[-0.8, -0.8, 0.0, 1.0], [0.8, -0.8, 0.0, 1.0], [0.0, 0.8, 0.0, 1.0]];
    let vb_ci = VkBufferCreateInfo { s_type: 12, p_next: core::ptr::null(), flags: 0, size: 48, usage: 0x1 /*VERTEX_BUFFER*/, sharing_mode: 0, queue_count: 0, p_queue_families: core::ptr::null() };
    let mut vb: *mut c_void = core::ptr::null_mut();
    if create_buffer(dev, &vb_ci, core::ptr::null(), &mut vb) != 0 || vb.is_null() { return -15; }
    let mut breq = VkMemoryRequirements { size: 0, alignment: 0, memory_type_bits: 0 };
    get_buf_req(dev, vb, &mut breq);
    let btype = match find_mem(breq.memory_type_bits, true) { Some(t) => t, None => return -16 };
    let balloc = VkMemoryAllocateInfo { s_type: 5, p_next: core::ptr::null(), allocation_size: breq.size, memory_type_index: btype };
    let mut bmem: *mut c_void = core::ptr::null_mut();
    if alloc_mem(dev, &balloc, core::ptr::null(), &mut bmem) != 0 || bmem.is_null() { return -17; }
    if bind_buf_mem(dev, vb, bmem, 0) != 0 { return -18; }
    let mut vb_ptr: *mut c_void = core::ptr::null_mut();
    if map_mem(dev, bmem, 0, 48, 0, &mut vb_ptr) != 0 || vb_ptr.is_null() { return -19; }
    let vdst = core::slice::from_raw_parts_mut(vb_ptr as *mut f32, 12);
    for (i, v) in verts.iter().enumerate() { for j in 0..4 { vdst[i * 4 + j] = v[j]; } }
    unmap_mem(dev, bmem);
    // Staging readback buffer
    let bytes = (width * height * 4) as usize;
    let sb_ci = VkBufferCreateInfo { s_type: 12, p_next: core::ptr::null(), flags: 0, size: bytes as u64, usage: 0x2 /*TRANSFER_DST*/, sharing_mode: 0, queue_count: 0, p_queue_families: core::ptr::null() };
    let mut sb: *mut c_void = core::ptr::null_mut();
    if create_buffer(dev, &sb_ci, core::ptr::null(), &mut sb) != 0 || sb.is_null() { return -20; }
    let mut sreq = VkMemoryRequirements { size: 0, alignment: 0, memory_type_bits: 0 };
    get_buf_req(dev, sb, &mut sreq);
    let stype = match find_mem(sreq.memory_type_bits, true) { Some(t) => t, None => return -21 };
    let salloc = VkMemoryAllocateInfo { s_type: 5, p_next: core::ptr::null(), allocation_size: sreq.size, memory_type_index: stype };
    let mut smem: *mut c_void = core::ptr::null_mut();
    if alloc_mem(dev, &salloc, core::ptr::null(), &mut smem) != 0 || smem.is_null() { return -22; }
    if bind_buf_mem(dev, sb, smem, 0) != 0 { return -23; }
    // Shaders + pipeline
    let vs = spv_vertex();
    let fs = spv_fragment(color);
    let vmod = match make_module(vk, dev, vs.as_ptr(), vs.len()) { Ok(m) => m, Err(e) => return e };
    let fmod = match make_module(vk, dev, fs.as_ptr(), fs.len()) { Ok(m) => m, Err(e) => return e };
    let layout = match make_layout(vk, dev) { Ok(l) => l, Err(e) => return e };
    let ad = VkAttachmentDescription { flags: 0, format: 37, samples: 1, load_op: 1 /*CLEAR*/, store_op: 1 /*STORE*/, stencil_load: 0, stencil_store: 0, initial_layout: 0, final_layout: 1000 /*TRANSFER_SRC_OPTIMAL? use COLOR_ATTACHMENT_OPTIMAL=2*/ };
    let ad = VkAttachmentDescription { final_layout: 2, ..ad };
    let aref = VkAttachmentReference { attachment: 0, layout: 2 };
    let sd = VkSubpassDescription { flags: 0, bind_point: 0, input_count: 0, p_input: core::ptr::null(), color_count: 1, p_color: &aref, p_resolve: core::ptr::null(), p_depth: core::ptr::null(), preserve_count: 0, p_preserve: core::ptr::null() };
    let rpci = VkRenderPassCreateInfo { s_type: 38, p_next: core::ptr::null(), flags: 0, attachment_count: 1, p_attachments: &ad, subpass_count: 1, p_subpasses: &sd, dep_count: 0, p_deps: core::ptr::null() };
    let mut rp: *mut c_void = core::ptr::null_mut();
    if (vk.create_render_pass)(dev, &rpci, core::ptr::null(), &mut rp) != 0 || rp.is_null() { return -30; }
    let stages = [
        VkPipelineShaderStageCreateInfo { s_type: 18, p_next: core::ptr::null(), flags: 0, stage: 0x1, module: vmod, p_name: b"vs\0".as_ptr(), p_spec: core::ptr::null() },
        VkPipelineShaderStageCreateInfo { s_type: 18, p_next: core::ptr::null(), flags: 0, stage: 0x10, module: fmod, p_name: b"fs\0".as_ptr(), p_spec: core::ptr::null() },
    ];
    let binding = VkVertexInputBindingDescription { binding: 0, stride: 16, input_rate: 0 };
    let attr = VkVertexInputAttributeDescription { location: 0, binding: 0, format: 109 /*R32G32B32A32_SFLOAT*/, offset: 0 };
    let vis_plain = VkPipelineVertexInputStateCreateInfo { s_type: 19, p_next: core::ptr::null(), flags: 0, binding_count: 1, p_bindings: &binding as *const _ as *const c_void, attr_count: 1, p_attrs: &attr as *const _ as *const c_void };
    let ias = VkPipelineInputAssemblyStateCreateInfo { s_type: 20, p_next: core::ptr::null(), flags: 0, topology: 3 /*TRIANGLE_LIST*/, restart: 0 };
    let static_vp = VkViewport { x: 0.0, y: 0.0, width: width as f32, height: height as f32, min_depth: 0.0, max_depth: 1.0 };
    let static_sc = VkRect2D { offset: VkOffset2D { x: 0, y: 0 }, extent: VkExtent2D { width, height } };
    let vps = VkPipelineViewportStateCreateInfo { s_type: 22, p_next: core::ptr::null(), flags: 0, viewport_count: 1, p_viewports: &static_vp as *const _ as *const c_void, scissor_count: 1, p_scissors: &static_sc as *const _ as *const c_void };
    let rs = VkPipelineRasterizationStateCreateInfo { s_type: 23, p_next: core::ptr::null(), flags: 0, depth_clamp: 0, discard: 0, polygon_mode: 0 /*FILL*/, cull_mode: 0, front_face: 0, depth_bias: 0, bias_const: 0.0, bias_clamp: 0.0, bias_slope: 0.0, line_width: 1.0 };
    let ms = VkPipelineMultisampleStateCreateInfo { s_type: 24, p_next: core::ptr::null(), flags: 0, samples: 1, sample_shading: 0, min_sample_shading: 0.0, p_sample_mask: core::ptr::null(), alpha_to_coverage: 0, alpha_to_one: 0 };
    let cba = VkPipelineColorBlendAttachmentState { blend_enable: 0, src_color: 0, dst_color: 0, color_op: 0, src_alpha: 0, dst_alpha: 0, alpha_op: 0, write_mask: 0xf };
    let cbs = VkPipelineColorBlendStateCreateInfo { s_type: 26, p_next: core::ptr::null(), flags: 0, logic_op_enable: 0, logic_op: 0, attachment_count: 1, p_attachments: &cba, blend_constants: [0.0; 4] };
    let dynamic_states: [i32; 0] = [];
    let ds = VkPipelineDynamicStateCreateInfo { s_type: 27, p_next: core::ptr::null(), flags: 0, count: 0, p_states: dynamic_states.as_ptr() };
    let gpci = VkGraphicsPipelineCreateInfo {
        s_type: 28, p_next: core::ptr::null(), flags: 0, stage_count: 2, p_stages: stages.as_ptr(),
        p_vertex_input: &vis_plain, p_input_assembly: &ias, p_tess: core::ptr::null(), p_viewport: &vps,
        p_raster: &rs, p_multisample: &ms, p_depth_stencil: core::ptr::null(), p_color_blend: &cbs,
        p_dynamic: &ds, layout, render_pass: rp, subpass: 0, base_pipeline: core::ptr::null_mut(), base_index: -1,
    };
    let mut pipe: *mut c_void = core::ptr::null_mut();
    let r = (vk.create_graphics_pipelines)(dev, core::ptr::null_mut(), 1, &gpci, core::ptr::null(), &mut pipe);
    if r != 0 || pipe.is_null() { return -31; }
    // Framebuffer
    let fb_ci = VkFramebufferCreateInfo { s_type: 37, p_next: core::ptr::null(), flags: 0, render_pass: rp, attachment_count: 1, p_attachments: &view, width, height, layers: 1 };
    let mut fb: *mut c_void = core::ptr::null_mut();
    if create_framebuffer(dev, &fb_ci, core::ptr::null(), &mut fb) != 0 || fb.is_null() { return -32; }
    // Command buffer
    let cpci = VkCommandPoolCreateInfo { s_type: 39, p_next: core::ptr::null(), flags: 0, family: (*s).queue_family };
    let mut pool: *mut c_void = core::ptr::null_mut();
    if (vk.create_command_pool)(dev, &cpci, core::ptr::null(), &mut pool) != 0 { return -33; }
    let ai = VkCommandBufferAllocateInfo { s_type: 40, p_next: core::ptr::null(), pool, level: 0, count: 1 };
    let mut cmd: *mut c_void = core::ptr::null_mut();
    if (vk.allocate_command_buffers)(dev, &ai, &mut cmd) != 0 { return -34; }
    let bi = VkCommandBufferBeginInfo { s_type: 42, p_next: core::ptr::null(), flags: 0, p_inherit: core::ptr::null() };
    if (vk.begin_command_buffer)(cmd, &bi) != 0 { return -35; }
    let clear = VkClearValue { color: [0.0, 0.0, 0.0, 1.0] };
    let rp_begin = VkRenderPassBeginInfo {
        s_type: 43, p_next: core::ptr::null(), render_pass: rp, framebuffer: fb,
        render_area: VkRect2D { offset: VkOffset2D { x: 0, y: 0 }, extent: VkExtent2D { width, height } },
        clear_count: 1, p_clears: &clear,
    };
    cmd_begin_rp(cmd, &rp_begin, 0);
    (vk.cmd_bind_pipeline)(cmd, 0 /*GRAPHICS*/, pipe);
    let vp = VkViewport { x: 0.0, y: 0.0, width: width as f32, height: height as f32, min_depth: 0.0, max_depth: 1.0 };
    cmd_set_viewport(cmd, 0, 1, &vp);
    let sc = VkRect2D { offset: VkOffset2D { x: 0, y: 0 }, extent: VkExtent2D { width, height } };
    cmd_set_scissor(cmd, 0, 1, &sc);
    let vbs = [vb];
    let offs = [0u64];
    cmd_bind_vb(cmd, 0, 1, vbs.as_ptr(), offs.as_ptr());
    cmd_draw(cmd, 3, 1, 0, 0);
    cmd_end_rp(cmd);
    // Barrier: color attachment write -> transfer read
    let barrier = VkImageMemoryBarrier {
        s_type: 45, p_next: core::ptr::null(), src_access: 0x100 /*COLOR_ATTACHMENT_WRITE*/, dst_access: 0x1000 /*TRANSFER_READ*/,
        old_layout: 2, new_layout: 6 /*TRANSFER_SRC_OPTIMAL*/, src_qf: u32::MAX, dst_qf: u32::MAX, image: img,
        subresource: VkImageSubresourceRange { aspect: 0x1, base_mip: 0, level_count: 1, base_layer: 0, layer_count: 1 },
    };
    cmd_barrier(cmd, 0x400 /*COLOR_ATTACHMENT_OUTPUT*/, 0x1000 /*TRANSFER*/, 0, 0, core::ptr::null(), 0, core::ptr::null(), 1, &barrier);
    let region = VkBufferImageCopy {
        buffer_offset: 0, buffer_row_length: 0, buffer_image_height: 0,
        image_subresource: VkImageSubresourceLayers { aspect: 0x1, mip_level: 0, base_array_layer: 0, layer_count: 1 },
        image_offset: VkOffset3D { x: 0, y: 0, z: 0 },
        image_extent: VkExtent3D { width, height, depth: 1 },
    };
    cmd_copy(cmd, img, 6 /*TRANSFER_SRC_OPTIMAL*/, sb, 1, &region);
    if (vk.end_command_buffer)(cmd) != 0 { return -36; }
    let cmds = [cmd];
    let si = VkSubmitInfo { s_type: 4, p_next: core::ptr::null(), wait_count: 0, p_waits: core::ptr::null(), p_wait_stages: core::ptr::null(), cmd_count: 1, p_cmds: cmds.as_ptr(), signal_count: 0, p_signals: core::ptr::null() };
    if (vk.queue_submit)((*s).queue, 1, &si, core::ptr::null_mut()) != 0 { return -37; }
    let _ = (vk.queue_wait_idle)((*s).queue);
    // Read back
    let mut mapped: *mut c_void = core::ptr::null_mut();
    if map_mem(dev, smem, 0, bytes as u64, 0, &mut mapped) != 0 || mapped.is_null() { return -38; }
    if !out.is_null() && out_len >= bytes {
        core::ptr::copy_nonoverlapping(mapped as *const u8, out, bytes);
    }
    unmap_mem(dev, smem);
    let _ = (vk.device_wait_idle)(dev);
    (vk.destroy_command_pool)(dev, pool, core::ptr::null());
    destroy_framebuffer(dev, fb, core::ptr::null());
    (vk.destroy_pipeline)(dev, pipe, core::ptr::null());
    (vk.destroy_render_pass)(dev, rp, core::ptr::null());
    destroy_buffer(dev, sb, core::ptr::null());
    free_memory(dev, smem, core::ptr::null());
    destroy_buffer(dev, vb, core::ptr::null());
    free_memory(dev, bmem, core::ptr::null());
    destroy_image_view(dev, view, core::ptr::null());
    destroy_image(dev, img, core::ptr::null());
    free_memory(dev, imem, core::ptr::null());
    (vk.destroy_pipeline_layout)(dev, layout, core::ptr::null());
    (vk.destroy_shader_module)(dev, vmod, core::ptr::null());
    (vk.destroy_shader_module)(dev, fmod, core::ptr::null());
    0
}

static mut PHYS_DEVICE: *mut c_void = core::ptr::null_mut();
static mut INSTANCE: *mut c_void = core::ptr::null_mut();

fn phys_device() -> Option<(*mut c_void, *mut c_void)> {
    unsafe {
        if !PHYS_DEVICE.is_null() { return Some((PHYS_DEVICE, INSTANCE)); }
        // Re-create instance/device to discover the physical device handle.
        let h = dlopen(b"libvulkan.so.1\0".as_ptr(), RTLD_NOW);
        if h.is_null() { return None; }
        let p = dlsym(h, b"vkCreateInstance\0".as_ptr());
        if p.is_null() { return None; }
        let create_instance: unsafe extern "C" fn(*const VkInstanceCreateInfo, *const c_void, *mut *mut c_void) -> i32 = core::mem::transmute(p);
        let app = VkApplicationInfo { s_type: 0, p_next: core::ptr::null(), p_app: b"darwulator\0".as_ptr(), app_ver: 1, p_engine: b"darwulator\0".as_ptr(), engine_ver: 1, api_ver: (1 << 22) | (1 << 12) };
        let ci = VkInstanceCreateInfo { s_type: 1, p_next: core::ptr::null(), flags: 0, p_app_info: &app, layer_count: 0, pp_layers: core::ptr::null(), ext_count: 0, pp_exts: core::ptr::null() };
        let mut inst: *mut c_void = core::ptr::null_mut();
        if create_instance(&ci, core::ptr::null(), &mut inst) != 0 || inst.is_null() { return None; }
        let pe = dlsym(h, b"vkEnumeratePhysicalDevices\0".as_ptr());
        if pe.is_null() { return None; }
        let enum_phys: unsafe extern "C" fn(*mut c_void, *mut u32, *mut *mut c_void) -> i32 = core::mem::transmute(pe);
        let mut n: u32 = 1;
        let mut devs: [*mut c_void; 1] = [core::ptr::null_mut()];
        if enum_phys(inst, &mut n, devs.as_mut_ptr()) != 0 || devs[0].is_null() { return None; }
        PHYS_DEVICE = devs[0];
        INSTANCE = inst;
        Some((PHYS_DEVICE, INSTANCE))
    }
}

/// Render a triangle to an RGBA8 buffer using real Vulkan (lavapipe).
/// Returns 0 on success, negative on failure.
#[no_mangle]
pub unsafe extern "C" fn dw_vk_render_triangle(width: u32, height: u32, r: f32, g: f32, b: f32, a: f32, out: *mut u8, out_len: usize) -> i32 {
    vk_render_triangle_impl(width, height, [r, g, b, a], out, out_len)
}


pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_vk_init", dw_vk_init as *const () as usize),
        ("dw_vk_device_name", dw_vk_device_name as *const () as usize),
        ("dw_vk_validate_graphics", dw_vk_validate_graphics as *const () as usize),
        ("dw_vk_validate_compute", dw_vk_validate_compute as *const () as usize),
        ("dw_vk_dispatch_compute", dw_vk_dispatch_compute as *const () as usize),
        ("dw_vk_render_triangle", dw_vk_render_triangle as *const () as usize),
    ]
}
