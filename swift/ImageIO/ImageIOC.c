// P28.2: PNG decode/encode helpers for ImageIO (self-contained inflate/deflate).
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <setjmp.h>
#include <dlfcn.h>
#include <stdlib.h>
#include <stdio.h>
#include <unistd.h>
#include <sys/stat.h>

void dw_free(void *p) { free(p); }

// ---- inflate (RFC 1951) ----
typedef struct { const uint8_t *in; size_t len, bitpos; } BS;
static int bs_bit(BS *b) { if (b->bitpos >= b->len * 8) return 0; int v = (b->in[b->bitpos >> 3] >> (b->bitpos & 7)) & 1; b->bitpos++; return v; }
static int bs_bits(BS *b, int n) { int v = 0; for (int i = 0; i < n; i++) v |= bs_bit(b) << i; return v; }
typedef struct { int sym, len; } Huff;
static int huff_build(const int *lengths, int n, Huff *tab, int *maxlen) {
    int count[16] = {0}, ml = 0;
    for (int i = 0; i < n; i++) { if (lengths[i] > 15) return -1; if (lengths[i]) { count[lengths[i]]++; if (lengths[i] > ml) ml = lengths[i]; } }
    int code[16] = {0}, next[16] = {0};
    for (int l = 1; l <= ml; l++) { code[l] = (code[l-1] + count[l-1]) << 1; next[l] = code[l]; }
    int t = 0;
    for (int i = 0; i < n; i++) if (lengths[i]) { tab[t].sym = i; tab[t].len = lengths[i]; t++; }
    // store codes in sorted-by-length order; decode via canonical codes
    int idx = 0;
    for (int l = 1; l <= ml; l++) for (int i = 0; i < n; i++) if (lengths[i] == l) { tab[idx].sym = i; tab[idx].len = l; idx++; }
    *maxlen = ml;
    return 0;
}
static int huff_decode(BS *b, Huff *tab, int n, int *lengths, int maxlen) {
    int code = 0;
    int count[16] = {0}, first[16] = {0}, index[16] = {0}, offs[16] = {0};
    for (int i = 0; i < n; i++) if (lengths[i]) count[lengths[i]]++;
    int c = 0, idx = 0;
    for (int l = 1; l <= maxlen; l++) { c = (c + count[l-1]) << 1; first[l] = c; offs[l] = idx; idx += count[l]; }
    for (int l = 1; l <= maxlen; l++) {
        code = (code << 1) | bs_bit(b);
        if (code - first[l] < count[l] && code >= first[l]) {
            int i = offs[l] + (code - first[l]);
            return tab[i].sym;
        }
    }
    return -1;
}
static uint8_t *inflate_raw(const uint8_t *in, size_t inlen, size_t *outlen) {
    BS b = { in, inlen, 0 };
    size_t cap = 65536, len = 0;
    uint8_t *out = (uint8_t*)malloc(cap);
    if (!out) return NULL;
    int final = 0;
    while (!final) {
        final = bs_bit(&b);
        int type = bs_bits(&b, 2);
        if (type == 0) {
            b.bitpos = (b.bitpos + 7) & ~7u;
            size_t p = b.bitpos >> 3;
            if (p + 4 > inlen) break;
            uint16_t l = in[p] | (in[p+1] << 8);
            p += 4;
            if (len + l > cap) { cap = (len + l) * 2; out = (uint8_t*)realloc(out, cap); }
            if (p + l > inlen) l = inlen - p;
            memcpy(out + len, in + p, l); len += l; b.bitpos = (p + l) * 8;
        } else {
            int nlit = type == 1 ? 288 : 0, ndist = type == 1 ? 32 : 0;
            int ll[288], dl[32], maxll = 0, maxdl = 0;
            Huff ltab[288], dtab[32];
            if (type == 1) {
                for (int i = 0; i < 144; i++) ll[i] = 8;
                for (int i = 144; i < 256; i++) ll[i] = 9;
                for (int i = 256; i < 280; i++) ll[i] = 7;
                for (int i = 280; i < 288; i++) ll[i] = 8;
                for (int i = 0; i < 32; i++) dl[i] = 5;
            } else {
                int hlit = bs_bits(&b, 5) + 257, hdist = bs_bits(&b, 5) + 1, hclen = bs_bits(&b, 4) + 4;
                static const int order[19] = {16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15};
                int cl[19] = {0};
                for (int i = 0; i < hclen; i++) cl[order[i]] = bs_bits(&b, 3);
                int maxcl = 0; for (int i = 0; i < 19; i++) if (cl[i] > maxcl) maxcl = cl[i];
                Huff cltab[19];
                huff_build(cl, 19, cltab, &maxcl);
                int lengths[320] = {0};
                int idx = 0, total = hlit + hdist;
                while (idx < total) {
                    int s = huff_decode(&b, cltab, 19, cl, maxcl);
                    if (s < 0) break;
                    if (s < 16) lengths[idx++] = s;
                    else if (s == 16) { int rep = bs_bits(&b, 2) + 3; int prev = idx ? lengths[idx-1] : 0; while (rep-- > 0 && idx < total) lengths[idx++] = prev; }
                    else if (s == 17) { int rep = bs_bits(&b, 3) + 3; while (rep-- > 0 && idx < total) lengths[idx++] = 0; }
                    else { int rep = bs_bits(&b, 7) + 11; while (rep-- > 0 && idx < total) lengths[idx++] = 0; }
                }
                nlit = hlit; ndist = hdist;
                for (int i = 0; i < nlit; i++) ll[i] = lengths[i];
                for (int i = 0; i < ndist; i++) dl[i] = lengths[nlit + i];
                huff_build(ll, nlit, ltab, &maxll);
                huff_build(dl, ndist, dtab, &maxdl);
            }
            if (type == 1) { huff_build(ll, 288, ltab, &maxll); huff_build(dl, 32, dtab, &maxdl); }
            static const int lbase[29] = {3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258};
            static const int lext[29] = {0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0};
            static const int dbase[30] = {1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577};
            static const int dext[30] = {0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13};
            for (;;) {
                int s = huff_decode(&b, ltab, nlit, ll, maxll);
                if (s < 0) break;
                if (s < 256) {
                    if (len + 1 > cap) { cap *= 2; out = (uint8_t*)realloc(out, cap); }
                    out[len++] = (uint8_t)s;
                } else if (s == 256) break;
                else {
                    int li = s - 257; if (li >= 29) break;
                    int l = lbase[li] + bs_bits(&b, lext[li]);
                    int ds = huff_decode(&b, dtab, ndist, dl, maxdl);
                    if (ds < 0 || ds >= 30) break;
                    int dist = dbase[ds] + bs_bits(&b, dext[ds]);
                    if (dist > (int)len) break;
                    if (len + l > cap) { cap = (len + l) * 2; out = (uint8_t*)realloc(out, cap); }
                    for (int i = 0; i < l; i++) { out[len] = out[len - dist]; len++; }
                }
            }
        }
    }
    *outlen = len;
    return out;
}

// ---- PNG decode to RGBA8 ----
uint8_t *dw_png_decode_rgba(const uint8_t *data, int len, int *outW, int *outH, int *outLen) {
    if (len < 33) return NULL;
    int w = 0, h = 0, bitdepth = 0, ctype = 0;
    size_t idat_cap = 65536, idat_len = 0;
    uint8_t *idat = (uint8_t*)malloc(idat_cap);
    if (!idat) return NULL;
    size_t p = 8;
    while (p + 8 <= (size_t)len) {
        uint32_t clen = ((uint32_t)data[p] << 24) | ((uint32_t)data[p+1] << 16) | ((uint32_t)data[p+2] << 8) | data[p+3];
        const uint8_t *type = data + p + 4;
        if (p + 12 + clen > (size_t)len) break;
        const uint8_t *cd = data + p + 8;
        if (!memcmp(type, "IHDR", 4)) {
            w = ((int)cd[0] << 24) | ((int)cd[1] << 16) | ((int)cd[2] << 8) | cd[3];
            h = ((int)cd[4] << 24) | ((int)cd[5] << 16) | ((int)cd[6] << 8) | cd[7];
            bitdepth = cd[8]; ctype = cd[9];
        } else if (!memcmp(type, "IDAT", 4)) {
            if (idat_len + clen > idat_cap) { idat_cap = (idat_len + clen) * 2; idat = (uint8_t*)realloc(idat, idat_cap); }
            memcpy(idat + idat_len, cd, clen); idat_len += clen;
        } else if (!memcmp(type, "IEND", 4)) break;
        p += 12 + clen;
    }
    if (w <= 0 || h <= 0 || bitdepth != 8) { free(idat); return NULL; }
    int ch = ctype == 6 ? 4 : ctype == 2 ? 3 : ctype == 0 ? 1 : ctype == 4 ? 2 : 0;
    if (!ch) { free(idat); return NULL; }
    size_t rawlen = 0;
    uint8_t *raw = inflate_raw(idat, idat_len, &rawlen);
    free(idat);
    if (!raw) return NULL;
    int stride = w * ch;
    if (rawlen < (size_t)(stride + 1) * h) { free(raw); return NULL; }
    uint8_t *rgba = (uint8_t*)malloc((size_t)w * h * 4);
    uint8_t *prev = (uint8_t*)calloc(stride, 1), *cur = (uint8_t*)malloc(stride);
    for (int y = 0; y < h; y++) {
        const uint8_t *row = raw + (size_t)y * (stride + 1);
        int f = row[0];
        const uint8_t *src = row + 1;
        for (int x = 0; x < stride; x++) {
            int a = x >= ch ? cur[x - ch] : 0, b = prev[x], c = x >= ch ? prev[x - ch] : 0;
            int v = src[x];
            if (f == 1) v += a;
            else if (f == 2) v += b;
            else if (f == 3) v += (a + b) / 2;
            else if (f == 4) { int pp = a + b - c, pa = abs(pp - a), pb = abs(pp - b), pc = abs(pp - c); v += (pa <= pb && pa <= pc) ? a : (pb <= pc ? b : c); }
            cur[x] = (uint8_t)v;
        }
        for (int x = 0; x < w; x++) {
            uint8_t *o = rgba + ((size_t)y * w + x) * 4;
            if (ch == 4) { memcpy(o, cur + x * 4, 4); }
            else if (ch == 3) { o[0] = cur[x*3]; o[1] = cur[x*3+1]; o[2] = cur[x*3+2]; o[3] = 255; }
            else if (ch == 2) { o[0] = o[1] = o[2] = cur[x*2]; o[3] = cur[x*2+1]; }
            else { o[0] = o[1] = o[2] = cur[x]; o[3] = 255; }
        }
        uint8_t *t = prev; prev = cur; cur = t;
    }
    free(prev); free(cur); free(raw);
    *outW = w; *outH = h; *outLen = w * h * 4;
    return rgba;
}

// ---- PNG encode RGBA8 (stored deflate blocks) ----
static uint32_t crc32_buf(const uint8_t *d, size_t n) {
    uint32_t c = 0xFFFFFFFFu;
    for (size_t i = 0; i < n; i++) { c ^= d[i]; for (int k = 0; k < 8; k++) c = (c & 1) ? (c >> 1) ^ 0xEDB88320u : c >> 1; }
    return c ^ 0xFFFFFFFFu;
}
static void put32(uint8_t *p, uint32_t v) { p[0] = v >> 24; p[1] = v >> 16; p[2] = v >> 8; p[3] = v; }
static void chunk(uint8_t *out, size_t *pos, const char *type, const uint8_t *data, size_t n) {
    put32(out + *pos, (uint32_t)n); memcpy(out + *pos + 4, type, 4);
    if (n) memcpy(out + *pos + 8, data, n);
    uint32_t c = crc32_buf(out + *pos + 4, n + 4); put32(out + *pos + 8 + n, c);
    *pos += 12 + n;
}
uint8_t *dw_png_encode_rgba(const uint8_t *rgba, int w, int h, int *outLen) {
    if (w <= 0 || h <= 0) return NULL;
    size_t stride = (size_t)w * 4 + 1;
    size_t rawlen = stride * h;
    uint8_t *raw = (uint8_t*)malloc(rawlen);
    for (int y = 0; y < h; y++) { raw[(size_t)y * stride] = 0; memcpy(raw + (size_t)y * stride + 1, rgba + (size_t)y * w * 4, (size_t)w * 4); }
    size_t nblocks = (rawlen + 65534) / 65535;
    size_t zlen = 2 + rawlen + nblocks * 5 + 4;
    uint8_t *z = (uint8_t*)malloc(zlen);
    size_t zp = 0; z[zp++] = 0x78; z[zp++] = 0x01;
    size_t off = 0;
    while (off < rawlen) {
        size_t n = rawlen - off; if (n > 65535) n = 65535;
        z[zp++] = (off + n >= rawlen) ? 1 : 0;
        z[zp++] = (uint8_t)(n & 0xff); z[zp++] = (uint8_t)(n >> 8);
        z[zp++] = (uint8_t)(~n & 0xff); z[zp++] = (uint8_t)((~n >> 8) & 0xff);
        memcpy(z + zp, raw + off, n); zp += n; off += n;
    }
    uint32_t a = 1, b = 0;
    for (size_t i = 0; i < rawlen; i++) { a = (a + raw[i]) % 65521; b = (b + a) % 65521; }
    put32(z + zp, (b << 16) | a); zp += 4;
    free(raw);
    uint8_t *out = (uint8_t*)malloc(zp + 64 + 13 + 25);
    size_t pos = 0;
    static const uint8_t sig[8] = {0x89,'P','N','G',0x0d,0x0a,0x1a,0x0a};
    memcpy(out, sig, 8); pos = 8;
    uint8_t ihdr[13];
    put32(ihdr, w); put32(ihdr + 4, h); ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
    chunk(out, &pos, "IHDR", ihdr, 13);
    chunk(out, &pos, "IDAT", z, zp);
    chunk(out, &pos, "IEND", NULL, 0);
    free(z);
    *outLen = (int)pos;
    return out;
}


extern void *dw_host_dlopen(const char *name, int flags);
extern void *dw_host_dlsym(void *handle, const char *name);
static void *dw_jpeg_lib(void);
static jmp_buf *dw_jpeg_jmp;
static void dw_jpeg_error_exit(void *cinfo);

// ---- BMP decode (24/32 bpp BI_RGB, bottom-up or top-down; 8bpp palette) ----
uint8_t *dw_bmp_decode_rgba(const uint8_t *data, int len, int *outW, int *outH, int *outLen) {
    if (len < 54 || data[0] != 'B' || data[1] != 'M') return NULL;
    uint32_t off = (uint32_t)data[10] | ((uint32_t)data[11] << 8) | ((uint32_t)data[12] << 16) | ((uint32_t)data[13] << 24);
    uint32_t hdr = (uint32_t)data[14] | ((uint32_t)data[15] << 8) | ((uint32_t)data[16] << 16) | ((uint32_t)data[17] << 24);
    if (hdr < 40) return NULL;
    int w = (int)((uint32_t)data[18] | ((uint32_t)data[19] << 8) | ((uint32_t)data[20] << 16) | ((uint32_t)data[21] << 24));
    int hraw = (int)((uint32_t)data[22] | ((uint32_t)data[23] << 8) | ((uint32_t)data[24] << 16) | ((uint32_t)data[25] << 24));
    int topdown = 0;
    int h = hraw;
    if (h < 0) { h = -h; topdown = 1; }
    int bpp = data[28] | (data[29] << 8);
    uint32_t comp = (uint32_t)data[30] | ((uint32_t)data[31] << 8) | ((uint32_t)data[32] << 16) | ((uint32_t)data[33] << 24);
    if (w <= 0 || h <= 0 || w > 32768 || h > 32768) return NULL;
    if (comp != 0 && comp != 3) return NULL;
    if (bpp != 24 && bpp != 32 && bpp != 8) return NULL;
    int bytespp = bpp / 8;
    size_t stride = ((size_t)w * bytespp + 3) & ~(size_t)3;
    if ((size_t)off + stride * (size_t)h > (size_t)len) {
        // tolerate truncated tail for 24bpp
        if ((size_t)off >= (size_t)len) return NULL;
    }
    uint8_t *rgba = (uint8_t*)malloc((size_t)w * h * 4);
    if (!rgba) return NULL;
    const uint8_t *pal = (bpp == 8) ? (data + 54) : NULL;
    for (int y = 0; y < h; y++) {
        int sy = topdown ? y : (h - 1 - y);
        const uint8_t *row = data + off + (size_t)sy * stride;
        const uint8_t *src = row;
        size_t avail = (off + (size_t)(sy + 1) * stride <= (size_t)len) ? stride : ((size_t)len > off + (size_t)sy * stride ? (size_t)len - off - (size_t)sy * stride : 0);
        for (int x = 0; x < w; x++) {
            uint8_t *o = rgba + ((size_t)y * w + x) * 4;
            if (bpp == 24) {
                size_t i = (size_t)x * 3;
                if (i + 2 < avail) { o[0] = src[i + 2]; o[1] = src[i + 1]; o[2] = src[i]; }
                else { o[0] = o[1] = o[2] = 0; }
                o[3] = 255;
            } else if (bpp == 32) {
                size_t i = (size_t)x * 4;
                if (i + 3 < avail) { o[0] = src[i + 2]; o[1] = src[i + 1]; o[2] = src[i]; o[3] = src[i + 3]; }
                else { o[0] = o[1] = o[2] = 0; o[3] = 255; }
            } else {
                size_t i = (size_t)x;
                int idx = (i < avail) ? src[i] : 0;
                if (pal && 54 + idx * 4 + 2 < len) { o[0] = pal[idx*4+2]; o[1] = pal[idx*4+1]; o[2] = pal[idx*4]; }
                else { o[0] = o[1] = o[2] = 0; }
                o[3] = 255;
            }
        }
    }
    *outW = w; *outH = h; *outLen = w * h * 4;
    return rgba;
}

// ---- ICO decode (first entry; PNG-compressed or BMP DIB) ----
uint8_t *dw_ico_decode_rgba(const uint8_t *data, int len, int *outW, int *outH, int *outLen) {
    if (len < 22 || data[0] != 0 || data[1] != 0 || data[2] != 1 || data[3] != 0) return NULL;
    int count = data[4] | (data[5] << 8);
    if (count < 1) return NULL;
    // entry 0 at offset 6
    int e = 6;
    uint32_t size = (uint32_t)data[e+8] | ((uint32_t)data[e+9] << 8) | ((uint32_t)data[e+10] << 16) | ((uint32_t)data[e+11] << 24);
    uint32_t off = (uint32_t)data[e+12] | ((uint32_t)data[e+13] << 8) | ((uint32_t)data[e+14] << 16) | ((uint32_t)data[e+15] << 24);
    if (off + size > (uint32_t)len || size < 8) return NULL;
    const uint8_t *p = data + off;
    // PNG inside ICO
    if (p[0] == 0x89 && p[1] == 'P' && p[2] == 'N' && p[3] == 'G') {
        return dw_png_decode_rgba(p, (int)size, outW, outH, outLen);
    }
    // BMP DIB without the BITMAPFILEHEADER: 40-byte header, height is doubled (XOR+AND masks)
    if (size < 40) return NULL;
    uint32_t hdr = (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
    if (hdr < 40) return NULL;
    int w = (int)((uint32_t)p[4] | ((uint32_t)p[5] << 8) | ((uint32_t)p[6] << 16) | ((uint32_t)p[7] << 24));
    int hraw = (int)((uint32_t)p[8] | ((uint32_t)p[9] << 8) | ((uint32_t)p[10] << 16) | ((uint32_t)p[11] << 24));
    int bpp = p[14] | (p[15] << 8);
    int h = hraw / 2;
    if (w <= 0 || h <= 0 || w > 1024 || h > 1024) return NULL;
    if (bpp != 32 && bpp != 24) return NULL;
    int bytespp = bpp / 8;
    size_t stride = ((size_t)w * bytespp + 3) & ~(size_t)3;
    uint8_t *rgba = (uint8_t*)calloc((size_t)w * h, 4);
    if (!rgba) return NULL;
    const uint8_t *src0 = p + hdr;
    for (int y = 0; y < h; y++) {
        const uint8_t *row = src0 + (size_t)(h - 1 - y) * stride;
        for (int x = 0; x < w; x++) {
            uint8_t *o = rgba + ((size_t)y * w + x) * 4;
            if (bpp == 32) { o[0] = row[x*4+2]; o[1] = row[x*4+1]; o[2] = row[x*4]; o[3] = row[x*4+3]; }
            else { o[0] = row[x*3+2]; o[1] = row[x*3+1]; o[2] = row[x*3]; o[3] = 255; }
        }
    }
    *outW = w; *outH = h; *outLen = w * h * 4;
    return rgba;
}

// ---- BMP encode (24-bit BI_RGB, bottom-up) ----
uint8_t *dw_bmp_encode_rgba(const uint8_t *rgba, int w, int h, int *outLen) {
    if (w <= 0 || h <= 0) return NULL;
    size_t stride = ((size_t)w * 3 + 3) & ~(size_t)3;
    size_t remap = stride * (size_t)h;
    size_t total = 54 + remap;
    uint8_t *out = (uint8_t*)calloc(1, total);
    if (!out) return NULL;
    out[0] = 'B'; out[1] = 'M';
    uint32_t fsz = (uint32_t)total;
    out[2] = fsz & 0xff; out[3] = (fsz >> 8) & 0xff; out[4] = (fsz >> 16) & 0xff; out[5] = (fsz >> 24) & 0xff;
    out[10] = 54;
    out[14] = 40;
    out[18] = w & 0xff; out[19] = (w >> 8) & 0xff; out[20] = (w >> 16) & 0xff; out[21] = (w >> 24) & 0xff;
    out[22] = h & 0xff; out[23] = (h >> 8) & 0xff; out[24] = (h >> 16) & 0xff; out[25] = (h >> 24) & 0xff;
    out[26] = 1; out[28] = 24;
    out[34] = (uint8_t)(remap & 0xff); out[35] = (uint8_t)((remap >> 8) & 0xff); out[36] = (uint8_t)((remap >> 16) & 0xff); out[37] = (uint8_t)((remap >> 24) & 0xff);
    for (int y = 0; y < h; y++) {
        uint8_t *row = out + 54 + (size_t)(h - 1 - y) * stride;
        for (int x = 0; x < w; x++) {
            const uint8_t *s = rgba + ((size_t)y * w + x) * 4;
            row[x*3] = s[2]; row[x*3+1] = s[1]; row[x*3+2] = s[0];
        }
    }
    *outLen = (int)total;
    return out;
}

// ---- JPEG encode via dlopen(libjpeg.so.8) (compress API) ----
// struct jpeg_compress_struct offsets (libjpeg 8 / x86_64, sizeof 584).
#define JC_SIZEOF 584
#define JC_ERR 0
#define JC_MEM 8
#define JC_DEST 40
#define JC_IMAGE_WIDTH 48
#define JC_IMAGE_HEIGHT 52
#define JC_INPUT_COMPONENTS 56
#define JC_IN_COLOR_SPACE 60
#define JC_NEXT_SCANLINE 340

uint8_t *dw_jpeg_encode_rgba(const uint8_t *rgba, int w, int h, int quality, int *outLen) {
    void *lib = dw_jpeg_lib();
    if (!lib) return NULL;
    void (*create)(void *, int, size_t) = (void (*)(void *, int, size_t))dw_host_dlsym(lib, "jpeg_CreateCompress");
    void (*dtor)(void *) = (void (*)(void *))dw_host_dlsym(lib, "jpeg_destroy_compress");
    void (*set_defaults)(void *) = (void (*)(void *))dw_host_dlsym(lib, "jpeg_set_defaults");
    void (*set_quality)(void *, int, int) = (void (*)(void *, int, int))dw_host_dlsym(lib, "jpeg_set_quality");
    void (*out_dest)(void *, unsigned char **, unsigned long *) = (void (*)(void *, unsigned char **, unsigned long *))dw_host_dlsym(lib, "jpeg_mem_dest");
    void (*start)(void *, int) = (void (*)(void *, int))dw_host_dlsym(lib, "jpeg_start_compress");
    unsigned int (*write_lines)(void *, void **, unsigned int) = (unsigned int (*)(void *, void **, unsigned int))dw_host_dlsym(lib, "jpeg_write_scanlines");
    void (*finish)(void *) = (void (*)(void *))dw_host_dlsym(lib, "jpeg_finish_compress");
    void *(*std_err)(void *) = (void *(*)(void *))dw_host_dlsym(lib, "jpeg_std_error");
    if (!create || !set_defaults || !set_quality || !out_dest || !start || !write_lines || !finish || !std_err) return NULL;
    unsigned char cinfo[JC_SIZEOF];
    unsigned char jerr[256];
    jmp_buf jb;
    memset(cinfo, 0, sizeof(cinfo));
    memset(jerr, 0, sizeof(jerr));
    std_err(jerr);
    *(void **)(jerr + 0) = dw_jpeg_error_exit;
    *(void **)cinfo = jerr;
    dw_jpeg_jmp = &jb;
    if (setjmp(jb) != 0) { dw_jpeg_jmp = NULL; return NULL; }
    create(cinfo, 80, sizeof(cinfo));
    *(int *)(cinfo + JC_IMAGE_WIDTH) = w;
    *(int *)(cinfo + JC_IMAGE_HEIGHT) = h;
    *(int *)(cinfo + JC_INPUT_COMPONENTS) = 3;
    *(int *)(cinfo + JC_IN_COLOR_SPACE) = 2; // JCS_RGB
    set_defaults(cinfo);
    set_quality(cinfo, quality, 1);
    unsigned char *volatile outbuf = NULL;
    unsigned long outsize = 0;
    out_dest(cinfo, &outbuf, &outsize);
    start(cinfo, 1);
    unsigned char *row = (unsigned char *)malloc((size_t)w * 3);
    if (!row) { dw_jpeg_jmp = NULL; return NULL; }
    while (*(int *)(cinfo + JC_NEXT_SCANLINE) < h) {
        int y = *(int *)(cinfo + JC_NEXT_SCANLINE);
        for (int x = 0; x < w; x++) {
            const uint8_t *s = rgba + ((size_t)y * w + x) * 4;
            row[x*3] = s[0]; row[x*3+1] = s[1]; row[x*3+2] = s[2];
        }
        unsigned char *rp = row;
        void *rpp = &rp;
        write_lines(cinfo, &rpp, 1);
    }
    free(row);
    finish(cinfo);
    dw_jpeg_jmp = NULL;
    if (dtor) dtor(cinfo);
    if (!outbuf || outsize == 0) return NULL;
    uint8_t *res = (uint8_t *)malloc(outsize);
    if (res) memcpy(res, outbuf, outsize);
    free(outbuf);
    *outLen = (int)outsize;
    return res;
}

// ---- CGImage handle + C ABI surface ----
typedef struct DWImage { int w, h; uint8_t *rgba; } DWImage;
typedef struct DWImageSource { uint8_t *data; size_t len; } DWImageSource;
typedef struct DWImageDest { uint8_t *data; size_t len, cap; int count; const void *out; int kind; char path[1024]; double quality; int hasQuality; } DWImageDest;
// destination kinds
#define DW_ENC_PNG 0
#define DW_ENC_JPEG 1
#define DW_ENC_BMP 2
#define DW_ENC_WEBP 3
#define DW_ENC_HEIC 4

typedef const void *CFTypeRef;
typedef const void *CFDataRef;
typedef const void *CFStringRef;
typedef const void *CFURLRef;
extern CFTypeRef CFRetain(CFTypeRef);
extern void CFRelease(CFTypeRef);
extern long CFDataGetLength(CFDataRef);
extern const uint8_t *CFDataGetBytePtr(CFDataRef);
extern void *CFDataCreateMutable(void *alloc, long cap);
extern void CFDataAppendBytes(void *d, const uint8_t *b, long n);
extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
extern int CFStringGetCString(CFStringRef s, char *buf, long n, uint32_t enc);

void *CGImageSourceCreateWithData(CFDataRef data, void *options) {
    if (!data) return NULL;
    DWImageSource *s = (DWImageSource*)calloc(1, sizeof(DWImageSource));
    long n = CFDataGetLength(data);
    const uint8_t *b = CFDataGetBytePtr(data);
    s->data = (uint8_t*)malloc(n > 0 ? n : 1);
    if (n > 0 && b) memcpy(s->data, b, n);
    s->len = (size_t)(n > 0 ? n : 0);
    return s;
}
// File-path helpers via the fs shims (works in guest and on the host runner).
extern int dw_fs_write_file(const char *path, const uint8_t *data, size_t len);
extern uint8_t *dw_fs_read_file(const char *path, size_t *out_len);
extern void dw_fs_free(uint8_t *p);
extern int CFURLCopyFileSystemPath(CFURLRef url, char *buf, long n);
extern int CFStringGetCString(CFStringRef s, char *buf, long n, uint32_t enc);
extern CFTypeRef CFURLGetString(CFURLRef url);

static void dw_url_path(CFURLRef url, char *buf, int cap) {
    buf[0] = 0;
    if (!url) return;
    // file:// URLs: ask CFURL for the filesystem path; fall back to stripping file://.
    if (CFURLCopyFileSystemPath(url, buf, cap) && buf[0]) return;
    char tmp[1024];
    if (CFURLGetString(url) && CFStringGetCString((CFStringRef)CFURLGetString(url), tmp, sizeof(tmp), 0x08000100)) {
        const char *p = tmp;
        if (!strncmp(p, "file://", 7)) p += 7;
        snprintf(buf, cap, "%s", p);
    }
}

void *CGImageSourceCreateWithURL(CFURLRef url, void *options) {
    (void)options;
    char path[1024];
    dw_url_path(url, path, sizeof(path));
    if (!path[0]) return NULL;
    size_t len = 0;
    uint8_t *data = dw_fs_read_file(path, &len);
    if (!data || len == 0) return NULL;
    DWImageSource *s = (DWImageSource*)calloc(1, sizeof(DWImageSource));
    s->data = data;
    s->len = len;
    return s;
}
long CGImageSourceGetCount(void *src) { return src ? 1 : 0; }
// Format sniffing: returns a static CFStringRef-like tag ("public.png", ...).
static const char *dw_sniff_type(const uint8_t *d, size_t n) {
    if (!d || n < 4) return NULL;
    if (n >= 8 && d[0] == 0x89 && d[1] == 'P' && d[2] == 'N' && d[3] == 'G') return "public.png";
    if (d[0] == 0xFF && d[1] == 0xD8) return "public.jpeg";
    if (n >= 6 && (!memcmp(d, "GIF87a", 6) || !memcmp(d, "GIF89a", 6))) return "com.compuserve.gif";
    if (n >= 12 && !memcmp(d, "RIFF", 4) && !memcmp(d + 8, "WEBP", 4)) return "org.webmproject.webp";
    if (n >= 2 && d[0] == 'B' && d[1] == 'M') return "com.microsoft.bmp";
    if (n >= 6 && d[0] == 0 && d[1] == 0 && d[2] == 1 && d[3] == 0) return "com.microsoft.ico";
    return NULL;
}
static CFTypeRef dw_intern(const char *s) { return s ? CFStringCreateWithCString(NULL, s, 0x08000100) : NULL; }
void *CGImageSourceGetType(void *src) {
    DWImageSource *s = (DWImageSource*)src;
    if (!s) return NULL;
    return (void*)dw_intern(dw_sniff_type(s->data, s->len));
}
int CGImageSourceGetStatus(void *src) { return src ? 0 : 4; }
int CGImageSourceGetStatusAtIndex(void *src, long idx) { return src ? 0 : 4; }
// Decode just enough to learn the dimensions (PNG IHDR, GIF, BMP, JPEG SOF, WEBP VP8X).
static int dw_image_dims(const uint8_t *d, size_t n, int *ow, int *oh) {
    if (!d || n < 10) return 0;
    if (n >= 24 && d[0] == 0x89 && d[1] == 'P') {
        *ow = (d[16] << 24) | (d[17] << 16) | (d[18] << 8) | d[19];
        *oh = (d[20] << 24) | (d[21] << 16) | (d[22] << 8) | d[23];
        return 1;
    }
    if (n >= 10 && (!memcmp(d, "GIF87a", 6) || !memcmp(d, "GIF89a", 6))) {
        *ow = d[6] | (d[7] << 8); *oh = d[8] | (d[9] << 8); return 1;
    }
    if (n >= 26 && d[0] == 'B' && d[1] == 'M') {
        *ow = d[18] | (d[19] << 8) | (d[20] << 16) | ((unsigned)d[21] << 24);
        *oh = d[22] | (d[23] << 8) | (d[24] << 16) | ((unsigned)d[25] << 24);
        if (*oh < 0) *oh = -*oh;
        return 1;
    }
    if (d[0] == 0xFF && d[1] == 0xD8) {
        size_t p = 2;
        while (p + 9 < n) {
            if (d[p] != 0xFF) { p++; continue; }
            uint8_t m = d[p + 1];
            if (m == 0xC0 || m == 0xC1 || m == 0xC2) {
                *oh = (d[p + 5] << 8) | d[p + 6];
                *ow = (d[p + 7] << 8) | d[p + 8];
                return 1;
            }
            uint16_t len = (d[p + 2] << 8) | d[p + 3];
            if (len < 2) break;
            p += 2 + len;
        }
    }
    if (n >= 30 && !memcmp(d, "RIFF", 4) && !memcmp(d + 8, "WEBP", 4)) {
        if (!memcmp(d + 12, "VP8X", 4)) {
            *ow = (d[24] | (d[25] << 8) | (d[26] << 16)) + 1;
            *oh = (d[27] | (d[28] << 8) | (d[29] << 16)) + 1;
            return 1;
        }
        if (!memcmp(d + 12, "VP8 ", 4) && n >= 30) {
            *ow = (d[26] | (d[27] << 8)) & 0x3fff; *oh = (d[28] | (d[29] << 8)) & 0x3fff; return 1;
        }
    }
    return 0;
}

extern void *CFDictionaryCreateMutable(void *alloc, long cap, const void *kcb, const void *vcb);
extern void CFDictionarySetValue(void *d, const void *k, const void *v);
extern void *CFNumberCreate(void *alloc, int type, void *value);
// ImageIO option/property key constants (exported as CFString-like constants;
// __CFConstantString layout { isa, flags, cstr, length } as in the headers).
typedef struct { const void *isa; unsigned long flags; const char *cstr; long length; } DWCFStr;
/* The exported symbol is a CFStringRef *variable* pointing at the constant
 * record (Apple's headers declare `extern const CFStringRef k...`). */
#define DW_CFSTR(name, text) \
    static const DWCFStr _dw_cf_##name = { (const void *)0, 0x7c8, text, (long)(sizeof(text) - 1) }; \
    const void *const name = (const void *)&_dw_cf_##name
DW_CFSTR(kCGImagePropertyPixelWidth, "PixelWidth");
DW_CFSTR(kCGImagePropertyPixelHeight, "PixelHeight");
DW_CFSTR(kCGImageSourceThumbnailMaxPixelSize, "kCGImageSourceThumbnailMaxPixelSize");
DW_CFSTR(kCGImageSourceCreateThumbnailFromImageAlways, "kCGImageSourceCreateThumbnailFromImageAlways");
DW_CFSTR(kCGImageSourceCreateThumbnailWithTransform, "kCGImageSourceCreateThumbnailWithTransform");
DW_CFSTR(kCGImageDestinationLossyCompressionQuality, "kCGImageDestinationLossyCompressionQuality");

// kCGImagePropertyPixelWidth/Height CFSTR constants live in the ImageIO
// headers as __CFConstantString records; use CFStringCreateWithCString.
void *CGImageSourceCopyPropertiesAtIndex(void *src, long idx, void *options) {
    (void)idx; (void)options;
    DWImageSource *s = (DWImageSource*)src;
    if (!s || !s->data) return NULL;
    int w = 0, h = 0;
    if (!dw_image_dims(s->data, s->len, &w, &h)) return NULL;
    void *dict = CFDictionaryCreateMutable(NULL, 0, NULL, NULL);
    if (!dict) return NULL;
    void *kw = dw_intern("PixelWidth");
    void *kh = dw_intern("PixelHeight");
    int w32 = w, h32 = h;
    void *nw = CFNumberCreate(NULL, 3 /* kCFNumberIntType */, &w32);
    void *nh = CFNumberCreate(NULL, 3, &h32);
    if (kw && nw) CFDictionarySetValue(dict, kw, nw);
    if (kh && nh) CFDictionarySetValue(dict, kh, nh);
    // kCGImagePropertyFileSize = total bytes of the source data
    {
        long long fsz = (long long)s->len;
        void *kf = dw_intern("FileSize");
        void *nf = CFNumberCreate(NULL, 4 /* kCFNumberSInt64Type */, &fsz);
        if (kf && nf) CFDictionarySetValue(dict, kf, nf);
    }
    // kCGImagePropertyOrientation = 1 (up; no EXIF parsing)
    {
        int orient = 1;
        void *ko = dw_intern("Orientation");
        void *no = CFNumberCreate(NULL, 3, &orient);
        if (ko && no) CFDictionarySetValue(dict, ko, no);
    }
    // format-specific dictionary: kCGImagePropertyPNGDictionary / JPEG / GIF /
    // WebP / BMP with the format's key fields (depth, hasAlpha, …)
    {
        const char *type = dw_sniff_type(s->data, s->len);
        if (type && strcmp(type, "public.png") == 0 && s->len >= 26) {
            int depth = s->data[24], ctype = s->data[25];
            void *inner = CFDictionaryCreateMutable(NULL, 0, NULL, NULL);
            void *kd = dw_intern("Depth"), *ka = dw_intern("HasAlpha"), *km = dw_intern("Interlaced");
            int a = (ctype == 4 || ctype == 6) ? 1 : 0, il = s->data[28] ? 1 : 0;
            void *nd = CFNumberCreate(NULL, 3, &depth);
            void *na = CFNumberCreate(NULL, 3, &a);
            void *ni = CFNumberCreate(NULL, 3, &il);
            if (kd && nd) CFDictionarySetValue(inner, kd, nd);
            if (ka && na) CFDictionarySetValue(inner, ka, na);
            if (km && ni) CFDictionarySetValue(inner, km, ni);
            void *kp = dw_intern("PNG");
            if (kp) CFDictionarySetValue(dict, kp, inner);
        } else if (type && strcmp(type, "com.compuserve.gif") == 0 && s->len >= 10) {
            void *inner = CFDictionaryCreateMutable(NULL, 0, NULL, NULL);
            void *kd = dw_intern("Depth");
            int depth = (s->data[10] & 0x07) + 1;
            void *nd = CFNumberCreate(NULL, 3, &depth);
            if (kd && nd) CFDictionarySetValue(inner, kd, nd);
            void *kp = dw_intern("GIF");
            if (kp) CFDictionarySetValue(dict, kp, inner);
        } else if (type && strcmp(type, "public.jpeg") == 0) {
            // JFIF/EXIF dictionary with estimated depth (8) and DPI (72)
            void *inner = CFDictionaryCreateMutable(NULL, 0, NULL, NULL);
            void *kd = dw_intern("Depth"), *kdx = dw_intern("JFIFUnit"), *kx = dw_intern("JFIFXDensity");
            int depth = 8, unit = 0, dens = 72;
            void *nd = CFNumberCreate(NULL, 3, &depth);
            void *nu = CFNumberCreate(NULL, 3, &unit);
            void *nx = CFNumberCreate(NULL, 3, &dens);
            if (kd && nd) CFDictionarySetValue(inner, kd, nd);
            if (kdx && nu) CFDictionarySetValue(inner, kdx, nu);
            if (kx && nx) CFDictionarySetValue(inner, kx, nx);
            void *kp = dw_intern("JFIF");
            if (kp) CFDictionarySetValue(dict, kp, inner);
        }
    }
    return dict;
}

// ---- CGImageSource utility surface ----------------------------------------
void *CGImageSourceCopyTypeIdentifiers(void) {
    // CFArray of the image types we can decode/encode.
    extern void *CFArrayCreate(void *alloc, const void **values, long numValues, const void *callbacks);
    void *vals[8];
    vals[0] = dw_intern("public.png");
    vals[1] = dw_intern("public.jpeg");
    vals[2] = dw_intern("com.compuserve.gif");
    vals[3] = dw_intern("com.microsoft.bmp");
    vals[4] = dw_intern("com.microsoft.ico");
    vals[5] = dw_intern("org.webmproject.webp");
    vals[6] = dw_intern("public.heic");
    return CFArrayCreate(NULL, (const void **)vals, 7, NULL);
}
void *CGImageSourceCreateIncremental(void *options) {
    (void)options;
    DWImageSource *s = (DWImageSource*)calloc(1, sizeof(DWImageSource));
    return s;
}
void CGImageSourceUpdateData(void *src, void *data, int final) {
    (void)final;
    DWImageSource *s = (DWImageSource*)src;
    if (!s || !data) return;
    const unsigned char *p = CFDataGetBytePtr(data);
    long n = CFDataGetLength(data);
    if (!p || n <= 0) return;
    s->data = (uint8_t*)malloc((size_t)n);
    memcpy(s->data, p, (size_t)n);
    s->len = (size_t)n;
}
size_t CGImageSourceGetPrimaryImageIndex(void *src) { (void)src; return 0; }
void CGImageSourceRemoveCacheAtIndex(void *src, long idx) { (void)src; (void)idx; }
int CGImageSourceSetAllowableTypes(void *src, void *types) { (void)src; (void)types; return 1; }
void *CGImageSourceCopyAuxiliaryDataInfoAtIndex(void *src, long idx, void *type) { (void)src; (void)idx; (void)type; return NULL; }
void *CGImageSourceCopyProperties(void *src, void *options) { return CGImageSourceCopyPropertiesAtIndex(src, 0, options); }

// ---- CGImageSourceCreateThumbnailAtIndex: decode + nearest-neighbour scale --
uint8_t *dw_gif_decode_rgba(const uint8_t *data, int len, int *outW, int *outH, int *outLen);
uint8_t *dw_webp_decode_rgba(const uint8_t *data, int len, int *outW, int *outH, int *outLen);
uint8_t *dw_jpeg_decode_rgba(const uint8_t *data, int len, int *outW, int *outH, int *outLen);
void *CGImageSourceCreateThumbnailAtIndex(void *src, long idx, void *options) {
    (void)idx;
    DWImageSource *s = (DWImageSource*)src;
    if (!s || !s->data) return NULL;
    int w = 0, h = 0, n = 0;
    uint8_t *rgba = dw_png_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_gif_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_webp_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_jpeg_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_bmp_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_ico_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) return NULL;
    int maxpx = 0;
    if (options) {
        extern void *CFDictionaryGetValue(void *d, const void *k);
        extern int CFNumberGetValue(void *n, int type, void *out);
        void *k = dw_intern("kCGImageSourceThumbnailMaxPixelSize");
        void *v = k ? CFDictionaryGetValue(options, k) : NULL;
        if (v) CFNumberGetValue(v, 3, &maxpx);
    }
    if (maxpx <= 0) maxpx = (w > h ? w : h);
    int tw = w, th = h;
    if (w > maxpx || h > maxpx) {
        if (w >= h) { tw = maxpx; th = (int)((double)h * maxpx / w + 0.5); }
        else { th = maxpx; tw = (int)((double)w * maxpx / h + 0.5); }
        if (tw < 1) tw = 1;
        if (th < 1) th = 1;
    }
    uint8_t *out = (uint8_t*)malloc((size_t)tw * th * 4);
    for (int y = 0; y < th; y++) for (int x = 0; x < tw; x++) {
        int sx = (int)((double)x * w / tw), sy = (int)((double)y * h / th);
        if (sx >= w) sx = w - 1;
        if (sy >= h) sy = h - 1;
        memcpy(out + ((size_t)y * tw + x) * 4, rgba + ((size_t)sy * w + sx) * 4, 4);
    }
    free(rgba);
    DWImage *img = (DWImage*)calloc(1, sizeof(DWImage));
    img->w = tw; img->h = th; img->rgba = out;
    return img;
}
// ---- JPEG decode via dlopen(libjpeg.so.8) -------------------------------
// Optional: when libjpeg is present on the host, decode any baseline or
// progressive JPEG to RGBA8 with the classic libjpeg decompressor API.  We
// access the struct by field offsets (libjpeg 8 / x86_64, verified against
// libjpeg-turbo 2.1.5 headers) so the build does not need jpeglib.h.
extern void *dw_host_dlopen(const char *name, int flags);
extern void *dw_host_dlsym(void *handle, const char *name);

static void dw_jpeg_error_exit(void *cinfo) {
    (void)cinfo;
    if (dw_jpeg_jmp) longjmp(*dw_jpeg_jmp, 1);
    abort();
}

static void *dw_jpeg_lib(void) {
    static void *lib = NULL;
    static int tried = 0;
    if (!tried) {
        tried = 1;
        lib = dw_host_dlopen("libjpeg.so.8", 2);
        if (!lib) lib = dw_host_dlopen("libjpeg.so.62", 2);
        if (!lib) lib = dw_host_dlopen("libjpeg.so", 2);
    }
    return lib;
}

// Field offsets in struct jpeg_decompress_struct (libjpeg 8, x86_64).
#define JD_ERR 0
#define JD_MEM 8
#define JD_SRC 40
#define JD_IMAGE_WIDTH 48
#define JD_IMAGE_HEIGHT 52
#define JD_NUM_COMPONENTS 56
#define JD_JPEG_COLOR_SPACE 60
#define JD_OUT_COLOR_SPACE 64
#define JD_OUTPUT_WIDTH 136
#define JD_OUTPUT_HEIGHT 140
#define JD_OUTPUT_COMPONENTS 148
#define JD_OUTPUT_SCANLINE 168
#define JD_SIZEOF 656

// ---- GIF decode (self-contained LZW, first frame) -----------------------
static int dw_gif_lzw(const uint8_t *in, size_t inlen, size_t *pos, int min_code, uint8_t *out, size_t outcap, size_t *outlen) {
    // GIF LZW: LSB-first codes of width (min_code+1), clear = 1<<min_code, EOI = clear+1.
    size_t bitpos = *pos * 8;
    int code_size = min_code + 1;
    int clear = 1 << min_code, eoi = clear + 1;
    int next = eoi + 1;
    static int prefix[4096];
    static uint8_t suffix[4096];
    uint8_t stack[4096];
    for (int i = 0; i < clear; i++) { prefix[i] = -1; suffix[i] = (uint8_t)i; }
    int old = -1, first = 0;
    size_t o = 0;
    while (1) {
        if (bitpos + code_size > inlen * 8) break;
        int code = 0;
        for (int i = 0; i < code_size; i++) {
            size_t bp = bitpos + i;
            code |= ((in[bp >> 3] >> (bp & 7)) & 1) << i;
        }
        bitpos += code_size;
        if (code == clear) { code_size = min_code + 1; next = eoi + 1; old = -1; continue; }
        if (code == eoi) break;
        int cur = code;
        int sp = 0;
        if (code >= next) {
            if (old < 0) break;
            int t = old;
            while (prefix[t] >= 0) { stack[sp++] = suffix[t]; t = prefix[t]; }
            stack[sp++] = suffix[t];
            first = suffix[t];
            if (code > next) break;
        } else {
            int t = code;
            while (prefix[t] >= 0) { stack[sp++] = suffix[t]; t = prefix[t]; }
            first = suffix[t];
            stack[sp++] = (uint8_t)first;
        }
        while (sp > 0) { if (o < outcap) out[o++] = stack[--sp]; }
        if (old >= 0 && next < 4096) {
            prefix[next] = old;
            suffix[next] = (uint8_t)first;
            next++;
            if (next == (1 << code_size) && code_size < 12) code_size++;
        }
        old = cur;
    }
    *outlen = o;
    // skip to next sub-block boundary from the current bit position
    size_t bytepos = (bitpos + 7) / 8;
    while (bytepos < inlen) {
        size_t blen = in[bytepos];
        bytepos += 1 + blen;
        if (blen == 0) break;
    }
    *pos = bytepos;
    return 1;
}

uint8_t *dw_gif_decode_rgba(const uint8_t *data, int len, int *outW, int *outH, int *outLen) {
    if (len < 13 || memcmp(data, "GIF8", 4) != 0) return NULL;
    int w = data[6] | (data[7] << 8);
    int h = data[8] | (data[9] << 8);
    int packed = data[10];
    if (w <= 0 || h <= 0 || w > 16384 || h > 16384) return NULL;
    uint8_t gct[256][3];
    int gct_n = 0;
    size_t pos = 13;
    if (packed & 0x80) {
        gct_n = 1 << ((packed & 7) + 1);
        if (pos + (size_t)gct_n * 3 > (size_t)len) return NULL;
        memcpy(gct, data + pos, (size_t)gct_n * 3);
        pos += (size_t)gct_n * 3;
    }
    while (pos < (size_t)len) {
        uint8_t sep = data[pos++];
        if (sep == 0x3B) break;
        if (sep == 0x21) { // extension
            if (pos >= (size_t)len) break;
            pos++; // label
            while (pos < (size_t)len) { uint8_t bl = data[pos++]; if (bl == 0) break; pos += bl; }
            continue;
        }
        if (sep != 0x2C) break;
        if (pos + 9 > (size_t)len) return NULL;
        int ix = data[pos] | (data[pos+1] << 8);
        int iy = data[pos+2] | (data[pos+3] << 8);
        int iw = data[pos+4] | (data[pos+5] << 8);
        int ih = data[pos+6] | (data[pos+7] << 8);
        int ipacked = data[pos+8];
        pos += 9;
        uint8_t lct[256][3];
        int lct_n = 0;
        if (ipacked & 0x80) {
            lct_n = 1 << ((ipacked & 7) + 1);
            if (pos + (size_t)lct_n * 3 > (size_t)len) return NULL;
            memcpy(lct, data + pos, (size_t)lct_n * 3);
            pos += (size_t)lct_n * 3;
        }
        if (pos >= (size_t)len) return NULL;
        int min_code = data[pos++];
        // Gather all sub-blocks into one buffer for the LZW decoder.
        size_t cap = 65536, used = 0;
        uint8_t *sub = (uint8_t *)malloc(cap);
        if (!sub) return NULL;
        while (pos < (size_t)len) {
            uint8_t bl = data[pos++];
            if (bl == 0) break;
            if (used + bl > cap) { cap = (used + bl) * 2; sub = (uint8_t *)realloc(sub, cap); }
            memcpy(sub + used, data + pos, bl);
            used += bl;
            pos += bl;
        }
        size_t sc = 0;
        size_t maxpix = (size_t)iw * ih;
        uint8_t *pix = (uint8_t *)malloc(maxpix + 8);
        if (!pix) { free(sub); return NULL; }
        dw_gif_lzw(sub, used, &sc, min_code, pix, maxpix, &maxpix);
        free(sub);
        uint8_t *rgba = (uint8_t *)malloc((size_t)w * h * 4);
        if (!rgba) { free(pix); return NULL; }
        memset(rgba, 0, (size_t)w * h * 4);
        // Non-interlaced write (interlaced GIFs are rare; add pass order if needed).
        (void)ipacked;
        for (int y = 0; y < ih; y++) {
            for (int x = 0; x < iw; x++) {
                int px = x + ix, py = y + iy;
                if (px < 0 || py < 0 || px >= w || py >= h) continue;
                size_t si = (size_t)y * iw + x;
                if (si >= maxpix) continue;
                int idx = pix[si];
                uint8_t r = 0, g = 0, b = 0;
                if (idx < lct_n) { r = lct[idx][0]; g = lct[idx][1]; b = lct[idx][2]; }
                else if (idx < gct_n) { r = gct[idx][0]; g = gct[idx][1]; b = gct[idx][2]; }
                uint8_t *o = rgba + ((size_t)py * w + px) * 4;
                o[0] = r; o[1] = g; o[2] = b; o[3] = 255;
            }
        }
        free(pix);
        *outW = w; *outH = h; *outLen = w * h * 4;
        return rgba;
    }
    return NULL;
}

// ---- WebP decode via dlopen(libwebp.so.7) --------------------------------
// Optional: libwebp exposes a flat API (WebPGetInfo / WebPDecodeRGBA).
static void *dw_webp_lib(void) {
    static void *lib = NULL;
    static int tried = 0;
    if (!tried) {
        tried = 1;
        lib = dw_host_dlopen("libwebp.so.7", 2);
        if (!lib) lib = dw_host_dlopen("libwebp.so", 2);
    }
    return lib;
}
uint8_t *dw_webp_decode_rgba(const uint8_t *data, int len, int *outW, int *outH, int *outLen) {
    void *lib = dw_webp_lib();
    if (!lib) return NULL;
    int (*get_info)(const uint8_t *, size_t, int *, int *) = (int (*)(const uint8_t *, size_t, int *, int *))dw_host_dlsym(lib, "WebPGetInfo");
    uint8_t *(*decode)(const uint8_t *, size_t, int *, int *) = (uint8_t *(*)(const uint8_t *, size_t, int *, int *))dw_host_dlsym(lib, "WebPDecodeRGBA");
    if (!get_info || !decode) return NULL;
    int w = 0, h = 0;
    if (!get_info(data, (size_t)len, &w, &h) || w <= 0 || h <= 0) return NULL;
    int dw = 0, dh = 0;
    uint8_t *rgba = decode(data, (size_t)len, &dw, &dh);
    if (!rgba) return NULL;
    *outW = dw; *outH = dh; *outLen = dw * dh * 4;
    return rgba;
}

/* WebP encode (lossy quality 90, or lossless when quality < 0) via libwebp.
 *
 * libwebp's flat API signatures (webp/encode.h):
 *   size_t WebPEncodeRGBA(const uint8_t* rgba, int width, int height,
 *                         int stride, float quality_factor, uint8_t** output);
 *   size_t WebPEncodeLosslessRGBA(const uint8_t* rgba, int width, int height,
 *                         int stride, uint8_t** output);
 * Both *return the encoded size* and store a newly allocated buffer in
 * `*output` (freed with WebPFree).  Getting this wrong (declaring a
 * uint8_t* return with size_t* out) was the earlier "broken libwebp"
 * misdiagnosis. */
uint8_t *dw_webp_encode_rgba(const uint8_t *rgba, int w, int h, int quality, int *outLen) {
    void *lib = dw_webp_lib();
    if (!lib || w <= 0 || h <= 0) return NULL;
    size_t (*enc)(const uint8_t *, int, int, int, float, uint8_t **) =
        (size_t (*)(const uint8_t *, int, int, int, float, uint8_t **))dw_host_dlsym(lib, "WebPEncodeRGBA");
    size_t (*encLossless)(const uint8_t *, int, int, int, uint8_t **) =
        (size_t (*)(const uint8_t *, int, int, int, uint8_t **))dw_host_dlsym(lib, "WebPEncodeLosslessRGBA");
    void (*free_fn)(void *) = (void (*)(void *))dw_host_dlsym(lib, "WebPFree");
    if (!enc) return NULL;
    uint8_t *out = NULL;
    size_t n = 0;
    if (quality < 0 && encLossless) n = encLossless(rgba, w, h, w * 4, &out);
    else n = enc(rgba, w, h, w * 4, (float)(quality > 100 ? 100 : (quality < 0 ? 90 : quality)), &out);
    if (!out || n == 0) return NULL;
    uint8_t *copy = (uint8_t *)malloc(n);
    if (!copy) { if (free_fn) free_fn(out); return NULL; }
    memcpy(copy, out, n);
    /* WebPFree is libwebp's own allocator free (host-side); it must be the
     * library's function, never the guest free(). */
    if (free_fn) free_fn(out);
    *outLen = (int)n;
    return copy;
}

/* HEIF encode via libheif (heif_context + heif_image_create(RGB interleaved
 * RGBA) + heif_context_encode_image), choosing the first codec the host
 * libheif has an encoder for: HEVC (1), AV1 (4) or JPEG (9).  `heif_compression_
 * HEVC` is only available when an x265/libde265 encoder plugin is installed;
 * on hosts with only the aomenc plugin the AV1 encoder (format 4) produces a
 * .heic/.avif (ftyp) container.  Optional: NULL when libheif is absent. */
typedef struct heif_context heif_ctx;
typedef struct heif_image heif_img;
typedef struct heif_image_handle heif_handle;
typedef struct heif_encoder heif_enc;
typedef struct heif_error { int code; int subcode; const char *message; } heif_error;

uint8_t *dw_heic_encode_rgba(const uint8_t *rgba, int w, int h, int quality, int *outLen) {
    static void *lib = NULL; static int tried = 0;
    if (!tried) { tried = 1; lib = dw_host_dlopen("libheif.so.1", 2); if (!lib) lib = dw_host_dlopen("libheif.so", 2); }
    if (!lib || w <= 0 || h <= 0) return NULL;
    void *(*ctx_alloc)(void) = dw_host_dlsym(lib, "heif_context_alloc");
    void (*ctx_free)(void *) = dw_host_dlsym(lib, "heif_context_free");
    heif_error (*get_encoder)(void *, int, heif_enc **) = dw_host_dlsym(lib, "heif_context_get_encoder_for_format");
    heif_error (*img_create)(int, int, int, int, heif_img **) = dw_host_dlsym(lib, "heif_image_create");
    heif_error (*add_plane)(heif_img *, int, int, int, int) = dw_host_dlsym(lib, "heif_image_add_plane");
    uint8_t *(*get_plane)(heif_img *, int, int *) = dw_host_dlsym(lib, "heif_image_get_plane");
    heif_error (*encode_image)(void *, const heif_img *, heif_enc *, void *, heif_handle **) = dw_host_dlsym(lib, "heif_context_encode_image");
    void (*img_release)(void *) = dw_host_dlsym(lib, "heif_image_release");
    void (*enc_release)(void *) = dw_host_dlsym(lib, "heif_encoder_release");
    void (*handle_release)(void *) = dw_host_dlsym(lib, "heif_image_handle_release");
    void *(*writer_alloc)(void **) = dw_host_dlsym(lib, "heif_context_get_writer"); /* not used */
    (void)writer_alloc;
    if (!ctx_alloc || !get_encoder || !img_create || !add_plane || !get_plane || !encode_image) return NULL;
    /* heif_colorspace_RGB=1, heif_chroma_interleaved_RGBA=11 (public enums) */
    heif_ctx *ctx = ctx_alloc();
    if (!ctx) return NULL;
    heif_enc *enc = NULL;
    static const int fmts[] = { 1, 4, 9 }; /* HEVC, AV1, JPEG */
    heif_error e = { 1, 0, NULL };
    for (int fi = 0; fi < 3 && !enc; fi++) {
        heif_enc *cand = NULL;
        heif_error fe = get_encoder(ctx, fmts[fi], &cand);
        if (fe.code == 0 && cand) { enc = cand; e = fe; }
    }
    if (!enc) { if (ctx_free) ctx_free(ctx); return NULL; }
    heif_img *img = NULL;
    e = img_create(w, h, 1, 11, &img);
    if (e.code != 0 || !img) { if (enc_release) enc_release(enc); if (ctx_free) ctx_free(ctx); return NULL; }
    if (add_plane(img, 10 /* heif_channel_interleaved */, w, h, 8).code != 0) {
        if (img_release) img_release(img); if (enc_release) enc_release(enc); if (ctx_free) ctx_free(ctx); return NULL;
    }
    int stride = 0;
    uint8_t *plane = get_plane(img, 10, &stride);
    if (!plane) { if (img_release) img_release(img); if (enc_release) enc_release(enc); if (ctx_free) ctx_free(ctx); return NULL; }
    for (int y = 0; y < h; y++) memcpy(plane + (size_t)y * stride, rgba + (size_t)y * w * 4, (size_t)w * 4);
    heif_handle *handle = NULL;
    e = encode_image(ctx, img, enc, NULL, &handle);
    int ok = (e.code == 0 && handle != NULL);
    /* write to memory: heif_context_write(ctx, writer) is complex; use temp file via heif_context_write_to_file */
    int (*write_file)(void *, const char *) = dw_host_dlsym(lib, "heif_context_write_to_file");
    uint8_t *res = NULL;
    if (ok && write_file) {
        static int seq = 0;
        static const char *tmpdir = NULL;
        if (!tmpdir) { tmpdir = getenv("TMPDIR"); if (!tmpdir || !*tmpdir) tmpdir = "/tmp"; }
        char tmp[1200];
        snprintf(tmp, sizeof tmp, "%s/dw_heic_%d_%d.heic", tmpdir, (int)getpid(), ++seq);
        if (write_file(ctx, tmp) == 0) {
            uint8_t *d = NULL; long n = 0;
            FILE *f = fopen(tmp, "rb");
            if (f) { fseek(f, 0, SEEK_END); n = ftell(f); fseek(f, 0, SEEK_SET); d = (uint8_t *)malloc((size_t)n); if (d && fread(d, 1, (size_t)n, f) == (size_t)n) { res = d; *outLen = (int)n; } else { free(d); } fclose(f); }
        }
        remove(tmp);
    }
    if (handle_release && handle) handle_release(handle);
    if (img_release) img_release(img);
    if (enc_release) enc_release(enc);
    if (ctx_free) ctx_free(ctx);
    return res;
}

uint8_t *dw_jpeg_decode_rgba(const uint8_t *data, int len, int *outW, int *outH, int *outLen) {
    void *lib = dw_jpeg_lib();
    if (!lib) return NULL;
    void (*init_dt)(void *, int, size_t) = (void (*)(void *, int, size_t))dw_host_dlsym(lib, "jpeg_CreateDecompress");
    void (*dtor)(void *, int) = (void (*)(void *, int))dw_host_dlsym(lib, "jpeg_destroy_decompress");
    void (*mem_src)(void *, const unsigned char *, unsigned long) = (void (*)(void *, const unsigned char *, unsigned long))dw_host_dlsym(lib, "jpeg_mem_src");
    int (*read_header)(void *, int) = (int (*)(void *, int))dw_host_dlsym(lib, "jpeg_read_header");
    int (*start)(void *, int) = (int (*)(void *, int))dw_host_dlsym(lib, "jpeg_start_decompress");
    int (*read_lines)(void *, void **, unsigned int) = (int (*)(void *, void **, unsigned int))dw_host_dlsym(lib, "jpeg_read_scanlines");
    int (*finish)(void *, int) = (int (*)(void *, int))dw_host_dlsym(lib, "jpeg_finish_decompress");
    void *(*std_err)(void *) = (void *(*)(void *))dw_host_dlsym(lib, "jpeg_std_error");
    if (!init_dt || !mem_src || !read_header || !start || !read_lines || !finish || !std_err) return NULL;
    unsigned char cinfo[JD_SIZEOF];
    unsigned char jerr[256];
    jmp_buf jb;
    memset(cinfo, 0, sizeof(cinfo));
    memset(jerr, 0, sizeof(jerr));
    std_err(jerr);
    *(void **)(jerr + 0) = dw_jpeg_error_exit;   // error_exit
    *(void **)cinfo = jerr;                      // cinfo.err
    dw_jpeg_jmp = &jb;
    if (setjmp(jb) != 0) { dw_jpeg_jmp = NULL; return NULL; }
    init_dt(cinfo, 80, sizeof(cinfo));
    mem_src(cinfo, data, (unsigned long)len);
    read_header(cinfo, 1);
    *(int *)(cinfo + JD_OUT_COLOR_SPACE) = 2;    // JCS_RGB
    start(cinfo, 0);
    int w = *(int *)(cinfo + JD_OUTPUT_WIDTH);
    int h = *(int *)(cinfo + JD_OUTPUT_HEIGHT);
    if (w <= 0 || h <= 0 || w > 32768 || h > 32768) { dw_jpeg_jmp = NULL; if (dtor) dtor(cinfo, 0); return NULL; }
    uint8_t *rgba = (uint8_t *)malloc((size_t)w * h * 4);
    if (!rgba) { dw_jpeg_jmp = NULL; if (dtor) dtor(cinfo, 0); return NULL; }
    unsigned char *row = (unsigned char *)malloc((size_t)w * 3);
    if (!row) { free(rgba); dw_jpeg_jmp = NULL; if (dtor) dtor(cinfo, 0); return NULL; }
    while (*(int *)(cinfo + JD_OUTPUT_SCANLINE) < h) {
        unsigned char *rp = row;
        void *rpp = &rp;
        read_lines(cinfo, &rpp, 1);
        int y = *(int *)(cinfo + JD_OUTPUT_SCANLINE) - 1;
        if (y < 0) continue;
        for (int x = 0; x < w; x++) {
            uint8_t *o = rgba + ((size_t)y * w + x) * 4;
            o[0] = row[x*3]; o[1] = row[x*3+1]; o[2] = row[x*3+2]; o[3] = 255;
        }
    }
    free(row);
    finish(cinfo, 0);
    dw_jpeg_jmp = NULL;
    if (dtor) dtor(cinfo, 0);
    *outW = w; *outH = h; *outLen = w * h * 4;
    return rgba;
}

void *CGImageSourceCreateImageAtIndex(void *src, long idx, void *options) {
    DWImageSource *s = (DWImageSource*)src;
    if (!s) return NULL;
    int w = 0, h = 0, n = 0;
    uint8_t *rgba = dw_png_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_gif_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_webp_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_jpeg_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_bmp_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) rgba = dw_ico_decode_rgba(s->data, (int)s->len, &w, &h, &n);
    if (!rgba) return NULL;
    DWImage *img = (DWImage*)calloc(1, sizeof(DWImage));
    img->w = w; img->h = h; img->rgba = rgba;
    return img;
}
unsigned long CGImageSourceGetTypeID(void) { return 0x49494F53; }

static int dw_type_kind(CFStringRef type) {
    char t[128];
    t[0] = 0;
    if (type) {
        if (!CFStringGetCString(type, t, sizeof(t), 0x08000100) || !t[0]) {
            // CFSTR("public.jpeg") literals in C clients are __CFConstantString
            // records ({isa, flags, cstr (+16), length (+24)}) rather than
            // runtime CFString objects; read the cstr pointer directly.
            const unsigned long *w = (const unsigned long *)type;
            const char *c = (const char *)w[2];
            if (c) {
                int i = 0;
                while (i < 127 && c[i]) { t[i] = c[i]; i++; }
                t[i] = 0;
            }
        }
    }
    /* NOTE: check webp BEFORE bmp: "org.webmproject.webp" contains "bmp"
     * across "webm|p" (w-e-b-m-p), so a substring test for "bmp" first
     * misroutes WebP to the BMP encoder. */
    if (strstr(t, "webp") || !strcmp(t, "WebP") || !strcmp(t, "webp")) return DW_ENC_WEBP;
    if (strstr(t, "heic") || strstr(t, "heif") || !strcmp(t, "HEIC") || !strcmp(t, "heic")) return DW_ENC_HEIC;
    if (strstr(t, "jpeg") || strstr(t, "jpg")) return DW_ENC_JPEG;
    if (strstr(t, "bmp") || strstr(t, "bitmap")) return DW_ENC_BMP;
    return DW_ENC_PNG; // ico: fall back to PNG (PNG-in-ICO expected by readers)
}

void *CGImageDestinationCreateWithData(CFDataRef data, CFStringRef type, long count, void *options) {
    DWImageDest *d = (DWImageDest*)calloc(1, sizeof(DWImageDest));
    d->count = (int)count; d->out = data;
    d->kind = dw_type_kind(type);
    return d;
}
void *CGImageDestinationCreateWithURL(CFURLRef url, CFStringRef type, long count, void *options) {
    DWImageDest *d = (DWImageDest*)calloc(1, sizeof(DWImageDest));
    d->count = (int)count; d->kind = dw_type_kind(type);
    dw_url_path(url, d->path, sizeof(d->path));
    return d;
}
void CGImageDestinationAddImage(void *dst, void *image, void *props) {
    DWImageDest *d = (DWImageDest*)dst; DWImage *img = (DWImage*)image;
    if (!d || !img) return;
    int n = 0;
    uint8_t *enc = NULL;
    double qd = d->hasQuality ? d->quality : 0.9;
    if (props) {
        /* kCGImageDestinationLossyCompressionQuality = 1 (CFNumber double) */
        extern void *CFDictionaryGetValue(void *d, const void *k);
        extern int CFNumberGetValue(void *n, int type, void *out);
        void *k = dw_intern("kCGImageDestinationLossyCompressionQuality");
        void *v = k ? CFDictionaryGetValue(props, k) : NULL;
        double qv = 0;
        if (v && CFNumberGetValue(v, 13 /* kCFNumberDoubleType */, &qv) && qv > 0) qd = qv;
    }
    if (d->kind == DW_ENC_JPEG) {
        int q = (int)(qd * 100.0 + 0.5);
        if (q < 1) q = 1;
        if (q > 100) q = 100;
        enc = dw_jpeg_encode_rgba(img->rgba, img->w, img->h, q, &n);
    } else if (d->kind == DW_ENC_BMP) {
        enc = dw_bmp_encode_rgba(img->rgba, img->w, img->h, &n);
    } else if (d->kind == DW_ENC_WEBP) {
        int q = (int)(qd * 100.0 + 0.5);
        if (q < 1) q = 1;
        if (q > 100) q = 100;
        enc = dw_webp_encode_rgba(img->rgba, img->w, img->h, q, &n);
    } else if (d->kind == DW_ENC_HEIC) {
        enc = dw_heic_encode_rgba(img->rgba, img->w, img->h, (int)(qd * 100.0 + 0.5), &n);
    }
    if (!enc) enc = dw_png_encode_rgba(img->rgba, img->w, img->h, &n);
    if (!enc) return;
    if (d->data) free(d->data);
    d->data = enc; d->len = (size_t)n;
}
void CGImageDestinationSetProperties(void *dst, void *properties) {
    DWImageDest *d = (DWImageDest*)dst;
    if (!d || !properties) return;
    extern void *CFDictionaryGetValue(void *d, const void *k);
    extern int CFNumberGetValue(void *n, int type, void *out);
    void *k = dw_intern("kCGImageDestinationLossyCompressionQuality");
    void *v = k ? CFDictionaryGetValue(properties, k) : NULL;
    double qv = 0;
    if (v && CFNumberGetValue(v, 13, &qv) && qv > 0) { d->quality = qv; d->hasQuality = 1; }
}
void CGImageDestinationAddImageFromSource(void *dst, void *src, long idx, void *props) {
    if (!dst || !src) return;
    void *img = CGImageSourceCreateImageAtIndex(src, idx, NULL);
    if (!img) return;
    if (props) CGImageDestinationSetProperties(dst, props);
    CGImageDestinationAddImage(dst, img, props);
    free(img);
}
int CGImageDestinationFinalize(void *dst);
int CGImageDestinationCopyImageSource(void *dst, void *src, void *options, void *err) {
    (void)options; (void)err;
    if (!dst || !src) return 0;
    CGImageDestinationAddImageFromSource(dst, src, 0, NULL);
    return CGImageDestinationFinalize(dst);
}
int CGImageDestinationFinalize(void *dst) {
    DWImageDest *d = (DWImageDest*)dst;
    if (!d || !d->data) return 0;
    if (d->out) { CFDataAppendBytes((void*)d->out, d->data, (long)d->len); return 1; }
    if (d->path[0]) {
        if (dw_fs_write_file(d->path, d->data, d->len) == 0) return 1;
    }
    return 0;
}
unsigned long CGImageDestinationGetTypeID(void) { return 0x49494F44; }

size_t CGImageGetWidth(void *img) { return img ? (size_t)((DWImage*)img)->w : 0; }
size_t CGImageGetHeight(void *img) { return img ? (size_t)((DWImage*)img)->h : 0; }
size_t CGImageGetBitsPerComponent(void *img) { return 8; }
size_t CGImageGetBitsPerPixel(void *img) { return 32; }
size_t CGImageGetBytesPerRow(void *img) { return img ? (size_t)((DWImage*)img)->w * 4 : 0; }
void CGImageRelease(void *img) { if (img) { DWImage *i = (DWImage*)img; free(i->rgba); free(i); } }
void *CGImageRetain(void *img) { return img; }

void *dw_cfdata_create_mutable_empty(void) { return CFDataCreateMutable(NULL, 0); }
void dw_cfdata_append_bytes(void *d, const uint8_t *b, long n) { CFDataAppendBytes(d, b, n); }
long dw_cfdata_length(CFDataRef d) { return CFDataGetLength(d); }
void *dw_cfstr_create(const char *s) { return CFStringCreateWithCString(NULL, s, 0x08000100); }
