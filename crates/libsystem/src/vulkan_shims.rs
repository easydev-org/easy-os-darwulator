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

extern "C" {
    fn dlopen(filename: *const u8, flags: i32) -> *mut c_void;
    fn dlsym(handle: *mut c_void, symbol: *const u8) -> *mut c_void;
    fn setenv(name: *const u8, value: *const u8, overwrite: i32) -> i32;
    fn getenv(name: *const u8) -> *const u8;
}
const RTLD_NOW: i32 = 2;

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
    let vps = VkPipelineViewportStateCreateInfo { s_type: 21, p_next: core::ptr::null(), flags: 0, viewport_count: 1, p_viewports: core::ptr::null(), scissor_count: 1, p_scissors: core::ptr::null() };
    let rs = VkPipelineRasterizationStateCreateInfo { s_type: 22, p_next: core::ptr::null(), flags: 0, depth_clamp: 0, discard: 0, polygon_mode: 3, cull_mode: 0, front_face: 0, depth_bias: 0, bias_const: 0.0, bias_clamp: 0.0, bias_slope: 0.0, line_width: 1.0 };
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

pub fn symbol_table() -> Vec<(&'static str, usize)> {
    vec![
        ("dw_vk_init", dw_vk_init as *const () as usize),
        ("dw_vk_device_name", dw_vk_device_name as *const () as usize),
        ("dw_vk_validate_graphics", dw_vk_validate_graphics as *const () as usize),
        ("dw_vk_validate_compute", dw_vk_validate_compute as *const () as usize),
        ("dw_vk_dispatch_compute", dw_vk_dispatch_compute as *const () as usize),
    ]
}
