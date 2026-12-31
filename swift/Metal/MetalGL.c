// P2.3 — real OpenGL ES 3 / OpenGL backend for Metal's software renderer.
//
// Loads the host EGL/GLES stack at runtime (libEGL.so.1 + Mesa llvmpipe on the
// host, no link-time dependency) and creates a surfaceless GLES 3.2 context.
// Exposes a compact "draw one indexed-free triangle batch with arbitrary GLSL,
// vertex attributes, uniforms (mat4/vec4/vec3/float), optional RGBA8 texture and
// optional depth buffer, render to an FBO and read back RGBA8" API that the
// Swift Metal layer wraps as `MTLDevice.renderGL(...)`.
//
// Everything degrades gracefully: when EGL/Mesa is unavailable (e.g. easyos
// without a GL stack) dw_gl_init() returns 0 and callers fall back to the
// software rasterizer.
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

extern void *dw_host_dlopen(const char *name, int flags);
extern void *dw_host_dlsym(void *handle, const char *name);
extern int setenv(const char *name, const char *value, int overwrite);

typedef unsigned int GLuint;
typedef int GLint;
typedef unsigned int GLenum;
typedef int GLsizei;
typedef char GLchar;
typedef float GLfloat;
typedef unsigned char GLboolean;
typedef ptrdiff_t GLsizeiptr;
typedef ptrdiff_t GLintptr;
typedef unsigned int GLbitfield;

typedef struct {
    const char *name;
    int type;            // 0 mat4, 1 vec4, 2 vec3, 3 float
    const float *data;   // 16 / 4 / 3 / 1 floats
} DWGLUniform;

typedef struct {
    int size;            // components (1..4)
    int offset_bytes;
} DWGLAttrib;

static int g_init = 0;
static int g_ok = 0;
static char g_last_error[1024] = {0};
static char g_renderer[256] = {0};
static char g_version[256] = {0};

static void *g_egl = NULL;
static void *g_egl_dpy = NULL;
static void *g_egl_ctx = NULL;

/* EGL entry points */
static void *(*p_getPlatformDisplay)(unsigned, void *, const void *);
static int (*p_initialize)(void *, int *, int *);
static int (*p_chooseConfig)(void *, const int *, void **, int, int *);
static void *(*p_createContext)(void *, void *, void *, const int *);
static int (*p_makeCurrent)(void *, void *, void *, void *);
static void *(*p_getProcAddress)(const char *);
static int (*p_bindAPI)(unsigned);

/* GLES3 entry points */
static const unsigned char *(*p_glGetString)(GLenum);
static GLenum (*p_glGetError)(void);
static GLuint (*p_glCreateShader)(GLenum);
static void (*p_glShaderSource)(GLuint, GLsizei, const GLchar *const *, const GLint *);
static void (*p_glCompileShader)(GLuint);
static void (*p_glGetShaderiv)(GLuint, GLenum, GLint *);
static void (*p_glGetShaderInfoLog)(GLuint, GLsizei, GLsizei *, GLchar *);
static void (*p_glDeleteShader)(GLuint);
static GLuint (*p_glCreateProgram)(void);
static void (*p_glAttachShader)(GLuint, GLuint);
static void (*p_glLinkProgram)(GLuint);
static void (*p_glGetProgramiv)(GLuint, GLenum, GLint *);
static void (*p_glGetProgramInfoLog)(GLuint, GLsizei, GLsizei *, GLchar *);
static void (*p_glDeleteProgram)(GLuint);
static void (*p_glUseProgram)(GLuint);
static GLint (*p_glGetAttribLocation)(GLuint, const GLchar *);
static GLint (*p_glGetUniformLocation)(GLuint, const GLchar *);
static void (*p_glUniformMatrix4fv)(GLint, GLsizei, GLboolean, const GLfloat *);
static void (*p_glUniform4fv)(GLint, GLsizei, const GLfloat *);
static void (*p_glUniform3fv)(GLint, GLsizei, const GLfloat *);
static void (*p_glUniform1fv)(GLint, GLsizei, const GLfloat *);
static void (*p_glUniform2fv)(GLint, GLsizei, const GLfloat *);
static void (*p_glUniform1i)(GLint, GLint);
static void (*p_glGenFramebuffers)(GLsizei, GLuint *);
static void (*p_glBindFramebuffer)(GLenum, GLuint);
static void (*p_glFramebufferTexture2D)(GLenum, GLenum, GLenum, GLuint, GLint);
static void (*p_glFramebufferRenderbuffer)(GLenum, GLenum, GLenum, GLuint);
static void (*p_glGenRenderbuffers)(GLsizei, GLuint *);
static void (*p_glBindRenderbuffer)(GLenum, GLuint);
static void (*p_glRenderbufferStorage)(GLenum, GLenum, GLsizei, GLsizei);
static GLenum (*p_glCheckFramebufferStatus)(GLenum);
static void (*p_glGenTextures)(GLsizei, GLuint *);
static void (*p_glBindTexture)(GLenum, GLuint);
static void (*p_glActiveTexture)(GLenum);
static void (*p_glTexImage2D)(GLenum, GLint, GLint, GLsizei, GLsizei, GLint, GLenum, GLenum, const void *);
static void (*p_glTexParameteri)(GLenum, GLenum, GLint);
static void (*p_glGenVertexArrays)(GLsizei, GLuint *);
static void (*p_glBindVertexArray)(GLuint);
static void (*p_glGenBuffers)(GLsizei, GLuint *);
static void (*p_glBindBuffer)(GLenum, GLuint);
static void (*p_glBufferData)(GLenum, GLsizeiptr, const void *, GLenum);
static void (*p_glEnableVertexAttribArray)(GLuint);
static void (*p_glVertexAttribPointer)(GLuint, GLint, GLenum, GLboolean, GLsizei, const void *);
static void (*p_glViewport)(GLint, GLint, GLsizei, GLsizei);
static void (*p_glClearColor)(GLfloat, GLfloat, GLfloat, GLfloat);
static void (*p_glClear)(GLenum);
static void (*p_glEnable)(GLenum);
static void (*p_glDisable)(GLenum);
static void (*p_glDepthFunc)(GLenum);
static void (*p_glDrawArrays)(GLenum, GLint, GLsizei);
static void (*p_glReadPixels)(GLint, GLint, GLsizei, GLsizei, GLenum, GLenum, void *);
static void (*p_glFinish)(void);
static void (*p_glPixelStorei)(GLenum, GLint);
static void (*p_glDrawElements)(GLenum, GLsizei, GLenum, const void *);
static void (*p_glDrawArraysInstanced)(GLenum, GLint, GLsizei, GLsizei);
static void (*p_glDrawElementsInstanced)(GLenum, GLsizei, GLenum, const void *, GLsizei);
static void (*p_glGenerateMipmap)(GLenum);
static void (*p_glDispatchCompute)(GLuint, GLuint, GLuint);
static void (*p_glBindBufferBase)(GLenum, GLuint, GLuint);
static void (*p_glMemoryBarrier)(GLbitfield);
static void *(*p_glMapBufferRange)(GLenum, GLintptr, GLsizeiptr, GLbitfield);
static GLboolean (*p_glUnmapBuffer)(GLenum);

static float g_clear[4] = {0, 0, 0, 1};
void dw_gl_set_clear(float r, float g, float b, float a) { g_clear[0] = r; g_clear[1] = g; g_clear[2] = b; g_clear[3] = a; }

static void *gl_proc(const char *name) {
    void *p = p_getProcAddress ? p_getProcAddress(name) : NULL;
    if (!p) p = dw_host_dlsym(g_egl, name);
    return p;
}

#define LOAD(name) do { p_##name = (void *)gl_proc(#name); if (!p_##name) { snprintf(g_last_error, sizeof g_last_error, "missing GL symbol %s", #name); return 0; } } while (0)

int dw_gl_init(void) {
    if (g_init) return g_ok;
    g_init = 1;
    g_ok = 0;
    /* Force the Mesa software EGL vendor (NVIDIA EGL cannot create a context
     * without a DRM device in this zone). */
    setenv("__EGL_VENDOR_LIBRARY_FILENAMES", "/usr/share/glvnd/egl_vendor.d/50_mesa.json", 0);
    setenv("LIBGL_ALWAYS_SOFTWARE", "1", 0);
    g_egl = dw_host_dlopen("libEGL.so.1", 2);
    if (!g_egl) g_egl = dw_host_dlopen("libEGL.so", 2);
    if (!g_egl) { snprintf(g_last_error, sizeof g_last_error, "libEGL not available"); return 0; }
    p_getPlatformDisplay = (void *)dw_host_dlsym(g_egl, "eglGetPlatformDisplay");
    p_initialize = (void *)dw_host_dlsym(g_egl, "eglInitialize");
    p_chooseConfig = (void *)dw_host_dlsym(g_egl, "eglChooseConfig");
    p_createContext = (void *)dw_host_dlsym(g_egl, "eglCreateContext");
    p_makeCurrent = (void *)dw_host_dlsym(g_egl, "eglMakeCurrent");
    p_getProcAddress = (void *)dw_host_dlsym(g_egl, "eglGetProcAddress");
    p_bindAPI = (void *)dw_host_dlsym(g_egl, "eglBindAPI");
    if (!p_getPlatformDisplay || !p_initialize || !p_chooseConfig || !p_createContext || !p_makeCurrent || !p_getProcAddress || !p_bindAPI) {
        snprintf(g_last_error, sizeof g_last_error, "incomplete EGL entry points");
        return 0;
    }
    /* EGL_PLATFORM_SURFACELESS_MESA = 0x31DD */
    g_egl_dpy = p_getPlatformDisplay(0x31DD, NULL, NULL);
    if (!g_egl_dpy) { snprintf(g_last_error, sizeof g_last_error, "eglGetPlatformDisplay failed"); return 0; }
    int maj = 0, min = 0;
    if (!p_initialize(g_egl_dpy, &maj, &min)) { snprintf(g_last_error, sizeof g_last_error, "eglInitialize failed"); return 0; }
    /* EGL_SURFACE_TYPE=0x3033 PBUFFER_BIT=0x1, EGL_RENDERABLE_TYPE=0x3040 ES3_BIT=0x40, RGBA8888 */
    int cfg_attr[] = { 0x3033, 0x0001, 0x3040, 0x0040, 0x3024, 8, 0x3023, 8, 0x3022, 8, 0x3021, 8, 0x3038 };
    void *cfg = NULL; int ncfg = 0;
    if (!p_chooseConfig(g_egl_dpy, cfg_attr, &cfg, 1, &ncfg) || ncfg == 0) {
        snprintf(g_last_error, sizeof g_last_error, "eglChooseConfig failed");
        return 0;
    }
    p_bindAPI(0x30A0 /* EGL_OPENGL_ES_API */);
    int ctx_attr[] = { 0x3098 /* EGL_CONTEXT_CLIENT_VERSION */, 3, 0x3038 };
    g_egl_ctx = p_createContext(g_egl_dpy, cfg, NULL, ctx_attr);
    if (!g_egl_ctx) { snprintf(g_last_error, sizeof g_last_error, "eglCreateContext failed"); return 0; }
    if (!p_makeCurrent(g_egl_dpy, NULL, NULL, g_egl_ctx)) { snprintf(g_last_error, sizeof g_last_error, "eglMakeCurrent failed"); return 0; }

    LOAD(glGetString); LOAD(glGetError); LOAD(glCreateShader); LOAD(glShaderSource); LOAD(glCompileShader);
    LOAD(glGetShaderiv); LOAD(glGetShaderInfoLog); LOAD(glDeleteShader); LOAD(glCreateProgram); LOAD(glAttachShader);
    LOAD(glLinkProgram); LOAD(glGetProgramiv); LOAD(glGetProgramInfoLog); LOAD(glDeleteProgram); LOAD(glUseProgram);
    LOAD(glGetAttribLocation); LOAD(glGetUniformLocation); LOAD(glUniformMatrix4fv); LOAD(glUniform4fv);
    LOAD(glUniform3fv); LOAD(glUniform2fv); LOAD(glUniform1fv); LOAD(glUniform1i); LOAD(glGenFramebuffers); LOAD(glBindFramebuffer);
    LOAD(glFramebufferTexture2D); LOAD(glFramebufferRenderbuffer); LOAD(glGenRenderbuffers); LOAD(glBindRenderbuffer);
    LOAD(glRenderbufferStorage); LOAD(glCheckFramebufferStatus); LOAD(glGenTextures); LOAD(glBindTexture);
    LOAD(glActiveTexture); LOAD(glTexImage2D); LOAD(glTexParameteri); LOAD(glGenVertexArrays); LOAD(glBindVertexArray);
    LOAD(glGenBuffers); LOAD(glBindBuffer); LOAD(glBufferData); LOAD(glEnableVertexAttribArray); LOAD(glVertexAttribPointer);
    LOAD(glViewport); LOAD(glClearColor); LOAD(glClear); LOAD(glEnable); LOAD(glDisable); LOAD(glDepthFunc);
    LOAD(glDrawArrays); LOAD(glReadPixels); LOAD(glFinish); LOAD(glPixelStorei);
    LOAD(glDrawElements); LOAD(glDrawArraysInstanced); LOAD(glDrawElementsInstanced); LOAD(glGenerateMipmap); LOAD(glDispatchCompute); LOAD(glBindBufferBase); LOAD(glMemoryBarrier); LOAD(glMapBufferRange); LOAD(glUnmapBuffer);

    const char *r = (const char *)p_glGetString(0x1F01 /* GL_RENDERER */);
    const char *v = (const char *)p_glGetString(0x1F02 /* GL_VERSION */);
    snprintf(g_renderer, sizeof g_renderer, "%s", r ? r : "unknown");
    snprintf(g_version, sizeof g_version, "%s", v ? v : "unknown");
    g_ok = 1;
    return 1;
}

int dw_gl_available(void) { return dw_gl_init(); }
const char *dw_gl_renderer(void) { if (!g_ok) return ""; return g_renderer; }
const char *dw_gl_version(void) { if (!g_ok) return ""; return g_version; }
const char *dw_gl_last_error(void) { return g_last_error; }

static GLuint compile_shader(GLenum type, const char *src) {
    GLuint sh = p_glCreateShader(type);
    p_glShaderSource(sh, 1, &src, NULL);
    p_glCompileShader(sh);
    GLint ok = 0;
    p_glGetShaderiv(sh, 0x8B81 /* GL_COMPILE_STATUS */, &ok);
    if (!ok) {
        char log[512] = {0};
        p_glGetShaderInfoLog(sh, sizeof log - 1, NULL, log);
        snprintf(g_last_error, sizeof g_last_error, "shader compile failed: %s", log);
        p_glDeleteShader(sh);
        return 0;
    }
    return sh;
}

/* Render one triangle batch through real GLES3.
 *   vs/fs         : GLSL ES 3.00 sources
 *   verts         : interleaved float vertex data (nverts * stride_floats)
 *   attrib_sizes  : component count per attribute (in declaration order)
 *   uniforms      : named uniform values
 *   tex_rgba/tex_w/tex_h : optional RGBA8 texture bound to sampler `tex`
 *   use_depth     : enable a depth renderbuffer (depth test LESS)
 *   out_rgba      : w*h*4 bytes, top-left origin (rows flipped from GL)
 * Returns 0 on success, negative on failure. */
/* Sampler state for the input texture: filters 0=nearest 1=linear, wrap
 * modes 0=clamp 1=repeat 2=mirror 3=clampToZero; mip 1 → generate mipmaps. */
typedef struct { int min_filter, mag_filter, wrap_s, wrap_t, mip; } DWGLSampler;

static GLint gl_filter(int linear) { return linear ? 0x2601 /* GL_LINEAR */ : 0x2600 /* GL_NEAREST */; }
static GLint gl_wrap(int mode) {
    switch (mode) {
    case 1: return 0x2901; /* GL_REPEAT */
    case 2: return 0x8370; /* GL_MIRRORED_REPEAT */
    case 3: return 0x812F; /* GL_CLAMP_TO_EDGE (clampToZero: transparent black is close enough for OOB texels) */
    default: return 0x812F;
    }
}

static int draw3d_impl(int w, int h,
                       const char *vs, const char *fs,
                       const float *verts, int nverts, int stride_floats,
                       const DWGLAttrib *attribs, int nattribs,
                       const DWGLUniform *uniforms, int nuniforms,
                       const unsigned char *tex_rgba, int tex_w, int tex_h,
                       int use_depth, unsigned char *out_rgba,
                       const unsigned int *indices, int nindices, int instance_count,
                       const DWGLSampler *sampler) {
    if (!dw_gl_init()) return -1;
    if (w <= 0 || h <= 0 || !vs || !fs || !verts || !out_rgba) { snprintf(g_last_error, sizeof g_last_error, "bad args"); return -2; }
    GLuint vsh = compile_shader(0x8B31 /* GL_VERTEX_SHADER */, vs);
    if (!vsh) return -3;
    GLuint fsh = compile_shader(0x8B30 /* GL_FRAGMENT_SHADER */, fs);
    if (!fsh) { p_glDeleteShader(vsh); return -4; }
    GLuint prog = p_glCreateProgram();
    p_glAttachShader(prog, vsh); p_glAttachShader(prog, fsh);
    p_glLinkProgram(prog);
    GLint linked = 0;
    p_glGetProgramiv(prog, 0x8B82 /* GL_LINK_STATUS */, &linked);
    p_glDeleteShader(vsh); p_glDeleteShader(fsh);
    if (!linked) {
        char log[512] = {0};
        p_glGetProgramInfoLog(prog, sizeof log - 1, NULL, log);
        snprintf(g_last_error, sizeof g_last_error, "link failed: %s", log);
        p_glDeleteProgram(prog);
        return -5;
    }

    GLuint tex = 0, fbo = 0, rbo = 0;
    p_glGenTextures(1, &tex);
    p_glBindTexture(0x0DE1 /* GL_TEXTURE_2D */, tex);
    p_glTexImage2D(0x0DE1, 0, 0x8058 /* GL_RGBA8 */, w, h, 0, 0x1908 /* GL_RGBA */, 0x1401 /* GL_UNSIGNED_BYTE */, NULL);
    p_glTexParameteri(0x0DE1, 0x2801 /* GL_TEXTURE_MIN_FILTER */, 0x2601 /* GL_LINEAR */);
    p_glTexParameteri(0x0DE1, 0x2800 /* GL_TEXTURE_MAG_FILTER */, 0x2601);
    p_glTexParameteri(0x0DE1, 0x2802 /* GL_TEXTURE_WRAP_S */, 0x812F /* GL_CLAMP_TO_EDGE */);
    p_glTexParameteri(0x0DE1, 0x2803 /* GL_TEXTURE_WRAP_T */, 0x812F);
    p_glGenFramebuffers(1, &fbo);
    p_glBindFramebuffer(0x8D40 /* GL_FRAMEBUFFER */, fbo);
    p_glFramebufferTexture2D(0x8D40, 0x8CE0 /* GL_COLOR_ATTACHMENT0 */, 0x0DE1, tex, 0);
    if (use_depth) {
        p_glGenRenderbuffers(1, &rbo);
        p_glBindRenderbuffer(0x8D41 /* GL_RENDERBUFFER */, rbo);
        p_glRenderbufferStorage(0x8D41, 0x81A6 /* GL_DEPTH_COMPONENT24 */, w, h);
        p_glFramebufferRenderbuffer(0x8D40, 0x8D00 /* GL_DEPTH_ATTACHMENT */, 0x8D41, rbo);
        p_glEnable(0x0B71 /* GL_DEPTH_TEST */);
        p_glDepthFunc(0x0201 /* GL_LESS */);
    } else {
        p_glDisable(0x0B71);
    }
    GLenum st = p_glCheckFramebufferStatus(0x8D40);
    if (st != 0x8CD5 /* GL_FRAMEBUFFER_COMPLETE */) {
        snprintf(g_last_error, sizeof g_last_error, "framebuffer incomplete 0x%x", st);
        return -6;
    }
    p_glViewport(0, 0, w, h);
    p_glClearColor(g_clear[0], g_clear[1], g_clear[2], g_clear[3]);
    p_glClear(0x4000 /* GL_COLOR_BUFFER_BIT */ | (use_depth ? 0x0100 /* GL_DEPTH_BUFFER_BIT */ : 0));
    p_glUseProgram(prog);

    /* vertex buffer + VAO */
    GLuint vao = 0, vbo = 0;
    p_glGenVertexArrays(1, &vao);
    p_glBindVertexArray(vao);
    p_glGenBuffers(1, &vbo);
    p_glBindBuffer(0x8892 /* GL_ARRAY_BUFFER */, vbo);
    p_glBufferData(0x8892, (GLsizeiptr)((size_t)nverts * (size_t)stride_floats * sizeof(float)), verts, 0x88E4 /* GL_STATIC_DRAW */);
    for (int i = 0; i < nattribs; i++) {
        char nm[32]; snprintf(nm, sizeof nm, "a%d", i);
        GLint loc = p_glGetAttribLocation(prog, nm);
        if (loc < 0) continue;
        p_glEnableVertexAttribArray((GLuint)loc);
        p_glVertexAttribPointer((GLuint)loc, attribs[i].size, 0x1406 /* GL_FLOAT */, 0 /* false */,
                                stride_floats * (int)sizeof(float), (const void *)(size_t)attribs[i].offset_bytes);
    }

    /* uniforms */
    int tex_unit = 0;
    for (int i = 0; i < nuniforms; i++) {
        GLint loc = p_glGetUniformLocation(prog, uniforms[i].name);
        if (loc < 0) continue;
        switch (uniforms[i].type) {
        case 0: p_glUniformMatrix4fv(loc, 1, 0, uniforms[i].data); break;
        case 1: p_glUniform4fv(loc, 1, uniforms[i].data); break;
        case 2: p_glUniform3fv(loc, 1, uniforms[i].data); break;
        case 3: p_glUniform1fv(loc, 1, uniforms[i].data); break;
        case 4: p_glUniform1i(loc, (GLint)uniforms[i].data[0]); break;
        case 5: p_glUniform2fv(loc, 1, uniforms[i].data); break;
        default: break;
        }
    }
    (void)tex_unit;

    /* optional input texture bound to sampler `tex` on unit 0 */
    if (tex_rgba && tex_w > 0 && tex_h > 0) {
        GLuint itex = 0;
        p_glGenTextures(1, &itex);
        p_glActiveTexture(0x84C0 /* GL_TEXTURE0 */);
        p_glBindTexture(0x0DE1, itex);
        p_glTexImage2D(0x0DE1, 0, 0x8058, tex_w, tex_h, 0, 0x1908, 0x1401, tex_rgba);
        int minf = sampler ? sampler->min_filter : 1;
        int magf = sampler ? sampler->mag_filter : 1;
        int ws = sampler ? sampler->wrap_s : 1;
        int wt = sampler ? sampler->wrap_t : 1;
        int mip = sampler ? sampler->mip : 0;
        if (mip) {
            p_glGenerateMipmap(0x0DE1);
            p_glTexParameteri(0x0DE1, 0x2801 /* MIN */, 0x2703 /* GL_LINEAR_MIPMAP_LINEAR */);
        } else {
            p_glTexParameteri(0x0DE1, 0x2801, gl_filter(minf));
        }
        p_glTexParameteri(0x0DE1, 0x2800 /* MAG */, gl_filter(magf));
        p_glTexParameteri(0x0DE1, 0x2802 /* WRAP_S */, gl_wrap(ws));
        p_glTexParameteri(0x0DE1, 0x2803 /* WRAP_T */, gl_wrap(wt));
        GLint tl = p_glGetUniformLocation(prog, "tex");
        if (tl >= 0) p_glUniform1i(tl, 0);
    }

    if (indices && nindices > 0) {
        GLuint ibo = 0;
        p_glGenBuffers(1, &ibo);
        p_glBindBuffer(0x8893 /* GL_ELEMENT_ARRAY_BUFFER */, ibo);
        p_glBufferData(0x8893, (GLsizeiptr)((size_t)nindices * sizeof(unsigned int)), indices, 0x88E4 /* GL_STATIC_DRAW */);
        if (instance_count > 1) {
            p_glDrawElementsInstanced(0x0004, nindices, 0x1405 /* GL_UNSIGNED_INT */, (const void *)0, instance_count);
        } else {
            p_glDrawElements(0x0004, nindices, 0x1405 /* GL_UNSIGNED_INT */, (const void *)0);
        }
    } else if (instance_count > 1) {
        p_glDrawArraysInstanced(0x0004 /* GL_TRIANGLES */, 0, nverts, instance_count);
    } else {
        p_glDrawArrays(0x0004 /* GL_TRIANGLES */, 0, nverts);
    }
    p_glFinish();
    GLenum err = p_glGetError();
    if (err != 0) { snprintf(g_last_error, sizeof g_last_error, "GL error 0x%x", err); }

    /* read back (GL rows are bottom-up; flip to top-left origin) */
    unsigned char *tmp = (unsigned char *)malloc((size_t)w * (size_t)h * 4);
    if (!tmp) return -7;
    p_glPixelStorei(0x0D05 /* GL_PACK_ALIGNMENT */, 1);
    p_glReadPixels(0, 0, w, h, 0x1908, 0x1401, tmp);
    for (int y = 0; y < h; y++) {
        memcpy(out_rgba + (size_t)y * w * 4, tmp + (size_t)(h - 1 - y) * w * 4, (size_t)w * 4);
    }
    free(tmp);
    p_glUseProgram(0);
    p_glBindVertexArray(0);
    p_glDeleteProgram(prog);
    return 0;
}


int dw_gl_draw3d(int w, int h,
                 const char *vs, const char *fs,
                 const float *verts, int nverts, int stride_floats,
                 const DWGLAttrib *attribs, int nattribs,
                 const DWGLUniform *uniforms, int nuniforms,
                 const unsigned char *tex_rgba, int tex_w, int tex_h,
                 int use_depth, unsigned char *out_rgba) {
    return draw3d_impl(w, h, vs, fs, verts, nverts, stride_floats, attribs, nattribs,
                       uniforms, nuniforms, tex_rgba, tex_w, tex_h, use_depth, out_rgba,
                       NULL, 0, 1, NULL);
}

/* Indexed / instanced variant: `indices` (nindices uint32, 0 → drawArrays) and
 * `instance_count` (>1 → glDrawArraysInstanced). */
int dw_gl_draw3d_ex(int w, int h,
                    const char *vs, const char *fs,
                    const float *verts, int nverts, int stride_floats,
                    const DWGLAttrib *attribs, int nattribs,
                    const DWGLUniform *uniforms, int nuniforms,
                    const unsigned char *tex_rgba, int tex_w, int tex_h,
                    int use_depth, unsigned char *out_rgba,
                    const unsigned int *indices, int nindices, int instance_count) {
    return draw3d_impl(w, h, vs, fs, verts, nverts, stride_floats, attribs, nattribs,
                       uniforms, nuniforms, tex_rgba, tex_w, tex_h, use_depth, out_rgba,
                       indices, nindices, instance_count < 1 ? 1 : instance_count, NULL);
}

/* Same as dw_gl_draw3d_ex but with sampler state (filters/wrap/mip). */
int dw_gl_draw3d_sampler(int w, int h,
                         const char *vs, const char *fs,
                         const float *verts, int nverts, int stride_floats,
                         const DWGLAttrib *attribs, int nattribs,
                         const DWGLUniform *uniforms, int nuniforms,
                         const unsigned char *tex_rgba, int tex_w, int tex_h,
                         int use_depth, unsigned char *out_rgba,
                         const unsigned int *indices, int nindices, int instance_count,
                         int min_filter, int mag_filter, int wrap_s, int wrap_t, int mip) {
    DWGLSampler s = { min_filter, mag_filter, wrap_s, wrap_t, mip };
    return draw3d_impl(w, h, vs, fs, verts, nverts, stride_floats, attribs, nattribs,
                       uniforms, nuniforms, tex_rgba, tex_w, tex_h, use_depth, out_rgba,
                       indices, nindices, instance_count < 1 ? 1 : instance_count, &s);
}

/* ---- real GLES 3.1 compute dispatch (SSBO based) --------------------------
 * `glsl` is a GLSL ES 3.10 compute shader using SSBO bindings:
 *   layout(std430, binding = N) buffer B<N> { float b<N>[]; };
 * `buf_sizes` / `buf_data` are the initial contents for binding 0..nbufs-1
 * (float arrays, nfloats each); after dispatch the data is read back and
 * written into `buf_out` (same sizes).  Returns 0 on success. */
int dw_gl_compute(const char *glsl, int nbufs, const int *buf_nfloats,
                  const float **buf_in, float **buf_out,
                  int nx, int ny, int nz, int lx, int ly, int lz) {
    if (!dw_gl_init()) return -1;
    if (!glsl || nbufs <= 0 || nbufs > 8) return -2;
    GLuint sh = p_glCreateShader(0x91B9 /* GL_COMPUTE_SHADER */);
    if (!sh) { snprintf(g_last_error, sizeof g_last_error, "glCreateShader(compute) failed"); return -3; }
    p_glShaderSource(sh, 1, &glsl, NULL);
    p_glCompileShader(sh);
    GLint ok = 0;
    p_glGetShaderiv(sh, 0x8B81, &ok);
    if (!ok) {
        char log[512] = {0};
        p_glGetShaderInfoLog(sh, sizeof log - 1, NULL, log);
        snprintf(g_last_error, sizeof g_last_error, "compute compile failed: %s", log);
        p_glDeleteShader(sh);
        return -4;
    }
    GLuint prog = p_glCreateProgram();
    p_glAttachShader(prog, sh);
    p_glLinkProgram(prog);
    p_glDeleteShader(sh);
    GLint linked = 0;
    p_glGetProgramiv(prog, 0x8B82, &linked);
    if (!linked) {
        char log[512] = {0};
        p_glGetProgramInfoLog(prog, sizeof log - 1, NULL, log);
        snprintf(g_last_error, sizeof g_last_error, "compute link failed: %s", log);
        p_glDeleteProgram(prog);
        return -5;
    }
    GLuint bufs[8] = {0};
    for (int i = 0; i < nbufs; i++) {
        p_glGenBuffers(1, &bufs[i]);
        p_glBindBuffer(0x90D2 /* GL_SHADER_STORAGE_BUFFER */, bufs[i]);
        p_glBufferData(0x90D2, (GLsizeiptr)((size_t)buf_nfloats[i] * sizeof(float)),
                       buf_in[i], 0x88E0 /* GL_DYNAMIC_DRAW */);
        p_glBindBufferBase(0x90D2, (GLuint)i, bufs[i]);
    }
    p_glUseProgram(prog);
    p_glDispatchCompute((GLuint)nx, (GLuint)ny, (GLuint)nz);
    p_glMemoryBarrier(0x00000008 /* GL_SHADER_STORAGE_BARRIER_BIT */ | 0x00000002 /* GL_BUFFER_UPDATE_BARRIER_BIT */);
    p_glFinish();
    GLenum err = p_glGetError();
    if (err != 0) { snprintf(g_last_error, sizeof g_last_error, "compute GL error 0x%x", err); }
    for (int i = 0; i < nbufs; i++) {
        p_glBindBuffer(0x90D2, bufs[i]);
        size_t sz = (size_t)buf_nfloats[i] * sizeof(float);
        void *mapped = p_glMapBufferRange(0x90D2, 0, (GLsizeiptr)sz, 0x0001 /* GL_MAP_READ_BIT */);
        if (mapped) {
            memcpy(buf_out[i], mapped, sz);
            p_glUnmapBuffer(0x90D2);
        } else {
            snprintf(g_last_error, sizeof g_last_error, "glMapBufferRange failed 0x%x", p_glGetError());
            err = 1;
        }
    }
    p_glUseProgram(0);
    p_glDeleteProgram(prog);
    (void)lx; (void)ly; (void)lz;
    return err == 0 ? 0 : -6;
}
