// P3.6 AVFoundation: real video codecs (VP8 / VP9) through libvpx, loaded at
// runtime with dw_host_dlopen("libvpx.so.12").
//
// The libvpx C structs are accessed through fixed offsets (ABI: encoder 39,
// decoder 12, image 5, codec 9 — verified with a C probe):
//   vpx_codec_enc_cfg_t : 504 bytes, g_threads@4, g_profile@8, g_w@12, g_h@16,
//                         g_bit_depth@20, g_input_bit_depth@24, g_timebase@28,
//                         g_error_resilient@36, g_pass@40, g_lag_in_frames@44,
//                         rc_end_usage@72, rc_target_bitrate@112,
//                         rc_min_quantizer@116, rc_max_quantizer@120,
//                         rc_buf_sz@132, rc_buf_initial_sz@136,
//                         kf_mode@160, kf_min_dist@164, kf_max_dist@168.
//   vpx_image_t         : 136 bytes, fmt@0, w@12, h@16, d_w@24, d_h@28,
//                         planes@48 (4 pointers), stride@80 (4 ints).
//   vpx_codec_ctx_t     : 56 bytes.
//   vpx_codec_cx_pkt_t  : 136 bytes, kind@0, data.frame.buf@8, sz@16, pts@24.
//
// API (used by AVAssetWriter pixel-buffer adaptor and AVAssetReaderTrackOutput):
//   dw_vpx_enc_create(codec "vp8"/"vp9", w, h, kbps, fps) -> handle
//   dw_vpx_enc_frame(enc, rgba, w, h, pts, out, cap) -> compressed bytes
//   dw_vpx_enc_destroy(enc)
//   dw_vpx_dec_create(codec) -> handle
//   dw_vpx_dec_frame(dec, data, len, rgbaOut, w, h) -> 1 ok / 0 fail
//   dw_vpx_dec_destroy(dec)
#import <Foundation/Foundation.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

extern void *dw_host_dlopen(const char *name, int flags);
extern void *dw_host_dlsym(void *handle, const char *name);

typedef struct {
    int tried, ok;
    void *lib;
    void *(*enc_config_default)(void *iface, void *cfg, int usage);
    int (*enc_init_ver)(void *ctx, void *iface, const void *cfg, long flags, int ver);
    int (*enc_encode)(void *ctx, void *img, long pts, unsigned long dur, long flags, unsigned long deadline);
    const void *(*get_cx_data)(void *ctx, void **iter);
    int (*dec_init_ver)(void *ctx, void *iface, const void *cfg, long flags, int ver);
    int (*dec_decode)(void *ctx, const unsigned char *data, unsigned int size, void *user, long deadline);
    void *(*get_frame)(void *ctx, void **iter);
    int (*destroy)(void *ctx);
    void *(*vp8_cx)(void);
    void *(*vp9_cx)(void);
    void *(*vp8_dx)(void);
    void *(*vp9_dx)(void);
    void *(*img_alloc)(void *img, int fmt, unsigned int w, unsigned int h, unsigned int align);
    void (*img_free)(void *img);
    const char *(*error)(void *ctx);
} DwVpx;

static DwVpx gVpx;
static void dw_vpx_load(void) {
    if (gVpx.tried) return;
    gVpx.tried = 1;
    void *h = dw_host_dlopen("libvpx.so.12", 2);
    if (!h) h = dw_host_dlopen("libvpx.so.9", 2);
    if (!h) h = dw_host_dlopen("libvpx.so", 2);
    if (!h) return;
    gVpx.lib = h;
#define DW_VPX_SYM(field, name) gVpx.field = (void *)dw_host_dlsym(h, name); if (!gVpx.field) return;
    DW_VPX_SYM(enc_config_default, "vpx_codec_enc_config_default");
    DW_VPX_SYM(enc_init_ver, "vpx_codec_enc_init_ver");
    DW_VPX_SYM(enc_encode, "vpx_codec_encode");
    DW_VPX_SYM(get_cx_data, "vpx_codec_get_cx_data");
    DW_VPX_SYM(dec_init_ver, "vpx_codec_dec_init_ver");
    DW_VPX_SYM(dec_decode, "vpx_codec_decode");
    DW_VPX_SYM(get_frame, "vpx_codec_get_frame");
    DW_VPX_SYM(destroy, "vpx_codec_destroy");
    DW_VPX_SYM(vp8_cx, "vpx_codec_vp8_cx");
    DW_VPX_SYM(vp9_cx, "vpx_codec_vp9_cx");
    DW_VPX_SYM(vp8_dx, "vpx_codec_vp8_dx");
    DW_VPX_SYM(vp9_dx, "vpx_codec_vp9_dx");
    DW_VPX_SYM(img_alloc, "vpx_img_alloc");
    DW_VPX_SYM(img_free, "vpx_img_free");
    DW_VPX_SYM(error, "vpx_codec_error");
#undef DW_VPX_SYM
    gVpx.ok = 1;
}

int dw_vpx_available(void) { dw_vpx_load(); return gVpx.ok; }

// ---- colour conversion RGBA8 → I420 (BT.601, full range) -------------------
static void dw_rgba_to_i420(const unsigned char *rgba, int w, int h, unsigned char *Y, unsigned char *U, unsigned char *V) {
    for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
            const unsigned char *p = rgba + ((size_t)y * w + x) * 4;
            int r = p[0], g = p[1], b = p[2];
            int yy = (77 * r + 150 * g + 29 * b + 128) >> 8;
            if (yy > 255) yy = 255;
            Y[y * w + x] = (unsigned char)yy;
        }
    }
    for (int y = 0; y < h / 2; y++) {
        for (int x = 0; x < w / 2; x++) {
            int sr = 0, sg = 0, sb = 0, n = 0;
            for (int dy = 0; dy < 2; dy++) for (int dx = 0; dx < 2; dx++) {
                int px = x * 2 + dx, py = y * 2 + dy;
                if (px >= w || py >= h) continue;
                const unsigned char *p = rgba + ((size_t)py * w + px) * 4;
                sr += p[0]; sg += p[1]; sb += p[2]; n++;
            }
            if (n == 0) n = 1;
            int r = sr / n, g = sg / n, b = sb / n;
            int u = ((-43 * r - 85 * g + 128 * b + 128) >> 8) + 128;
            int v = ((128 * r - 107 * g - 21 * b + 128) >> 8) + 128;
            if (u < 0) u = 0; if (u > 255) u = 255;
            if (v < 0) v = 0; if (v > 255) v = 255;
            U[y * (w / 2) + x] = (unsigned char)u;
            V[y * (w / 2) + x] = (unsigned char)v;
        }
    }
}

static void dw_i420_to_rgba(const unsigned char *Y, const unsigned char *U, const unsigned char *V, int w, int h, unsigned char *rgba) {
    for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
            int yy = Y[y * w + x];
            int u = U[(y / 2) * (w / 2) + (x / 2)] - 128;
            int v = V[(y / 2) * (w / 2) + (x / 2)] - 128;
            int r = yy + ((359 * v) >> 8);
            int g = yy - ((88 * u + 183 * v) >> 8);
            int b = yy + ((454 * u) >> 8);
            if (r < 0) r = 0; if (r > 255) r = 255;
            if (g < 0) g = 0; if (g > 255) g = 255;
            if (b < 0) b = 0; if (b > 255) b = 255;
            unsigned char *p = rgba + ((size_t)y * w + x) * 4;
            p[0] = (unsigned char)r; p[1] = (unsigned char)g; p[2] = (unsigned char)b; p[3] = 255;
        }
    }
}

// ---- encoder ---------------------------------------------------------------
typedef struct {
    unsigned char ctx[64];     // vpx_codec_ctx_t (56 bytes)
    void *img;                 // vpx_image_t* from vpx_img_alloc
    int w, h;
    int codec;                 // 0 vp8, 1 vp9
    unsigned long frameIdx;
    int inited;
} DwVpxEnc;

void *dw_vpx_enc_create(const char *codec, int w, int h, int kbps, int fps) {
    dw_vpx_load();
    if (!gVpx.ok || w < 2 || h < 2) return NULL;
    int isVp9 = codec && (codec[2] == '9' || strstr(codec, "vp09") != NULL);
    void *iface = isVp9 ? gVpx.vp9_cx() : gVpx.vp8_cx();
    if (!iface) return NULL;
    unsigned char cfg[512];
    memset(cfg, 0, sizeof cfg);
    if (gVpx.enc_config_default(iface, cfg, 0) != 0) return NULL;
    unsigned int *u = (unsigned int *)cfg;
    u[4 / 4] = 1;                         // g_threads
    u[12 / 4] = (unsigned int)w;          // g_w
    u[16 / 4] = (unsigned int)h;          // g_h
    u[20 / 4] = 8;                        // g_bit_depth = VPX_BITS_8
    u[24 / 4] = 8;                        // g_input_bit_depth
    int *tb = (int *)(cfg + 28);          // g_timebase {num, den}
    tb[0] = 1; tb[1] = fps > 0 ? fps : 30;
    u[36 / 4] = 0;                        // g_error_resilient
    u[40 / 4] = 0;                        // g_pass = VPX_RC_ONE_PASS
    u[44 / 4] = 0;                        // g_lag_in_frames
    u[72 / 4] = 0;                        // rc_end_usage = VPX_VBR (0)
    u[112 / 4] = (unsigned int)(kbps > 0 ? kbps : 500); // rc_target_bitrate
    u[116 / 4] = 4;                       // rc_min_quantizer
    u[120 / 4] = 56;                      // rc_max_quantizer
    u[132 / 4] = 600;                     // rc_buf_sz
    u[136 / 4] = 600;                     // rc_buf_initial_sz
    u[160 / 4] = 1;                       // kf_mode = VPX_KF_AUTO
    u[164 / 4] = 0;                       // kf_min_dist
    u[168 / 4] = (unsigned int)(fps > 0 ? fps * 2 : 60); // kf_max_dist
    if (isVp9) { u[8 / 4] = 0; u[12 / 4] = (unsigned int)w; u[16 / 4] = (unsigned int)h; }
    DwVpxEnc *e = (DwVpxEnc *)calloc(1, sizeof(DwVpxEnc));
    if (!e) return NULL;
    int rc = gVpx.enc_init_ver(e->ctx, iface, cfg, 0, 39 /* VPX_ENCODER_ABI_VERSION */);
    if (rc != 0) { free(e); return NULL; }
    // VPX_IMG_FMT_I420 = 0x100 | 2 = 258
    e->img = gVpx.img_alloc(NULL, 0x102, (unsigned int)w, (unsigned int)h, 1);
    if (!e->img) { gVpx.destroy(e->ctx); free(e); return NULL; }
    e->w = w; e->h = h; e->codec = isVp9; e->inited = 1;
    return e;
}

int dw_vpx_enc_frame(void *handle, const unsigned char *rgba, int w, int h, long pts, unsigned char *out, int outCap) {
    DwVpxEnc *e = (DwVpxEnc *)handle;
    if (!e || !e->inited || !rgba || !out || outCap <= 0) return -1;
    if (w != e->w || h != e->h) return -1;
    unsigned char *img = (unsigned char *)e->img;
    unsigned char *Y = *(unsigned char **)(img + 48);
    int ys = *(int *)(img + 80);
    unsigned char *U = *(unsigned char **)(img + 48 + 8);
    int us = *(int *)(img + 80 + 4);
    unsigned char *V = *(unsigned char **)(img + 48 + 16);
    int vs = *(int *)(img + 80 + 8);
    // convert into the vpx_image planes (row by row because of stride)
    unsigned char *tmpY = (unsigned char *)malloc((size_t)w * h);
    unsigned char *tmpU = (unsigned char *)malloc((size_t)(w / 2) * (h / 2));
    unsigned char *tmpV = (unsigned char *)malloc((size_t)(w / 2) * (h / 2));
    dw_rgba_to_i420(rgba, w, h, tmpY, tmpU, tmpV);
    for (int y = 0; y < h; y++) memcpy(Y + (size_t)y * ys, tmpY + (size_t)y * w, (size_t)w);
    for (int y = 0; y < h / 2; y++) {
        memcpy(U + (size_t)y * us, tmpU + (size_t)y * (w / 2), (size_t)(w / 2));
        memcpy(V + (size_t)y * vs, tmpV + (size_t)y * (w / 2), (size_t)(w / 2));
    }
    free(tmpY); free(tmpU); free(tmpV);
    int rc = gVpx.enc_encode(e->ctx, e->img, pts, 1, 0, 1 /* VPX_DL_REALTIME */);
    if (rc != 0) return -1;
    int total = 0;
    void *it = NULL;
    const void *pkt;
    while ((pkt = gVpx.get_cx_data(e->ctx, &it))) {
        const unsigned char *pk = (const unsigned char *)pkt;
        int kind = *(const int *)pk;
        if (kind == 0 /* VPX_CODEC_CX_FRAME_PKT */) {
            const unsigned char *buf = *(const unsigned char *const *)(pk + 8);
            size_t sz = *(const size_t *)(pk + 16);
            if (buf && sz > 0 && total + (int)sz <= outCap) {
                memcpy(out + total, buf, sz);
                total += (int)sz;
            }
        }
    }
    e->frameIdx++;
    return total;
}

void dw_vpx_enc_destroy(void *handle) {
    DwVpxEnc *e = (DwVpxEnc *)handle;
    if (!e) return;
    if (e->inited) {
        // flush any delayed frame
        gVpx.enc_encode(e->ctx, NULL, 0, 0, 0, 1);
        gVpx.destroy(e->ctx);
    }
    if (e->img) gVpx.img_free(e->img);
    free(e);
}

// ---- decoder ---------------------------------------------------------------
typedef struct {
    unsigned char ctx[64];
    int codec;
    int inited;
} DwVpxDec;

void *dw_vpx_dec_create(const char *codec) {
    dw_vpx_load();
    if (!gVpx.ok) return NULL;
    int isVp9 = codec && (codec[2] == '9' || strstr(codec, "vp09") != NULL);
    void *iface = isVp9 ? gVpx.vp9_dx() : gVpx.vp8_dx();
    if (!iface) return NULL;
    DwVpxDec *d = (DwVpxDec *)calloc(1, sizeof(DwVpxDec));
    if (!d) return NULL;
    int rc = gVpx.dec_init_ver(d->ctx, iface, NULL, 0, 12 /* VPX_DECODER_ABI_VERSION */);
    if (rc != 0) { free(d); return NULL; }
    d->codec = isVp9; d->inited = 1;
    return d;
}

int dw_vpx_dec_frame(void *handle, const unsigned char *data, int len, unsigned char *rgbaOut, int w, int h) {
    DwVpxDec *d = (DwVpxDec *)handle;
    if (!d || !d->inited || !data || len <= 0 || !rgbaOut) return 0;
    int rc = gVpx.dec_decode(d->ctx, data, (unsigned int)len, NULL, 1);
    if (rc != 0) return 0;
    void *it = NULL;
    unsigned char *img = (unsigned char *)gVpx.get_frame(d->ctx, &it);
    if (!img) return 0;
    int iw = *(int *)(img + 24);   // d_w
    int ih = *(int *)(img + 28);   // d_h
    unsigned char *Y = *(unsigned char **)(img + 48);
    int ys = *(int *)(img + 80);
    unsigned char *U = *(unsigned char **)(img + 48 + 8);
    int us = *(int *)(img + 80 + 4);
    unsigned char *V = *(unsigned char **)(img + 48 + 16);
    int vs = *(int *)(img + 80 + 8);
    if (iw <= 0 || ih <= 0) return 0;
    if (iw != w || ih != h) {
        // nearest-neighbour scale into the caller's dimensions
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
            int sx = x * iw / w, sy = y * ih / h;
            int yy = Y[(size_t)sy * ys + sx];
            int u = U[(size_t)(sy / 2) * us + (sx / 2)] - 128;
            int v = V[(size_t)(sy / 2) * vs + (sx / 2)] - 128;
            int r = yy + ((359 * v) >> 8);
            int g = yy - ((88 * u + 183 * v) >> 8);
            int b = yy + ((454 * u) >> 8);
            if (r < 0) r = 0; if (r > 255) r = 255;
            if (g < 0) g = 0; if (g > 255) g = 255;
            if (b < 0) b = 0; if (b > 255) b = 255;
            unsigned char *p = rgbaOut + ((size_t)y * w + x) * 4;
            p[0] = (unsigned char)r; p[1] = (unsigned char)g; p[2] = (unsigned char)b; p[3] = 255;
        }
        return 1;
    }
    unsigned char *tmpY = (unsigned char *)malloc((size_t)w * h);
    unsigned char *tmpU = (unsigned char *)malloc((size_t)(w / 2) * (h / 2));
    unsigned char *tmpV = (unsigned char *)malloc((size_t)(w / 2) * (h / 2));
    for (int y = 0; y < h; y++) memcpy(tmpY + (size_t)y * w, Y + (size_t)y * ys, (size_t)w);
    for (int y = 0; y < h / 2; y++) {
        memcpy(tmpU + (size_t)y * (w / 2), U + (size_t)y * us, (size_t)(w / 2));
        memcpy(tmpV + (size_t)y * (w / 2), V + (size_t)y * vs, (size_t)(w / 2));
    }
    dw_i420_to_rgba(tmpY, tmpU, tmpV, w, h, rgbaOut);
    free(tmpY); free(tmpU); free(tmpV);
    return 1;
}

void dw_vpx_dec_destroy(void *handle) {
    DwVpxDec *d = (DwVpxDec *)handle;
    if (!d) return;
    if (d->inited) gVpx.destroy(d->ctx);
    free(d);
}
