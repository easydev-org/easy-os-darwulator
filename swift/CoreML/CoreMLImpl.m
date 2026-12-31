// P3.6 CoreML: feature values, dictionary feature provider, model
// configuration/description and MLModel with a real (tiny) predictor.
//
// Model file format (JSON-ish, parsed with plain C so it works before the
// Foundation JSON bridge is available):
//   {"type":"linear","bias":0.5,"output":"score","weights":{"x":2.0,"y":-1.0}}
//   {"type":"constant","value":42,"output":"answer"}
// predictionFromFeatures:error: reads the input dictionary, applies the
// linear combination (missing features default to 0) or emits the constant,
// and returns a dictionary feature provider with the named output feature.
// predictionsFromBatch: maps every feature provider in the batch.
#import <Foundation/Foundation.h>
#import <CoreML/CoreML.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <ctype.h>
#include <math.h>

@interface NSString (DWML)
- (const char *)UTF8String;
- (BOOL)isEqualToString:(NSString *)s;
- (NSUInteger)length;
- (double)doubleValue;
- (BOOL)hasPrefix:(NSString *)p;
@end
@interface NSNumber (DWML)
- (double)doubleValue;
- (long long)longLongValue;
- (BOOL)boolValue;
@end
@interface NSArray (DWML)
- (int)count;
- (id)objectAt:(int)i;
- (id)firstObject;
@end
@interface NSDictionary (DWML)
- (int)count;
- (id)objectForKey:(id)k;
- (NSArray *)allKeysArray;
@end
@interface NSURL (DWML)
- (const char *)pathCString;
@end
@interface NSString (DWMLFiles)
+ (instancetype)stringWithContentsOfFile:(NSString *)path;
@end
@interface NSMutableDictionary (DWML)
- (void)setObject:(id)o forKey:(id)k;
@end
@interface NSMutableArray (DWML)
- (void)addObject:(id)o;
@end

// ---- MLMultiArray ---------------------------------------------------------
typedef struct { id obj; long long shape[8]; int ndim; long long count; int dataType; double *data; } MLMARec;
static MLMARec gMA[128]; static int gMAN;
static MLMARec *marec(id o) {
    for (int i = 0; i < gMAN; i++) if ((id)gMA[i].obj == o) return &gMA[i];
    if (gMAN < 128) { MLMARec *r = &gMA[gMAN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->dataType = MLMultiArrayDataTypeDouble; return r; }
    return &gMA[0];
}
@implementation MLMultiArray
- (instancetype)initWithShape:(NSArray<NSNumber *> *)shape dataType:(MLMultiArrayDataType)dataType error:(NSError **)error {
    self = [super init];
    if (self) {
        MLMARec *r = marec(self);
        r->ndim = 0; r->count = 1;
        if (shape) {
            for (id n in shape) {
                if (r->ndim >= 8) break;
                long long v = [(NSNumber *)n longLongValue];
                r->shape[r->ndim++] = v;
                if (v > 0) r->count *= v;
            }
        }
        if (r->ndim == 0) { r->shape[0] = 1; r->ndim = 1; r->count = 1; }
        r->dataType = (int)dataType;
        r->data = (double *)calloc((size_t)(r->count > 0 ? r->count : 1), sizeof(double));
        if (error) *error = nil;
    }
    return self;
}
- (instancetype)initWithShape:(NSArray<NSNumber *> *)shape dataType:(MLMultiArrayDataType)dataType {
    return [self initWithShape:shape dataType:dataType error:nil];
}
- (MLMultiArrayDataType)dataType { return (MLMultiArrayDataType)marec(self)->dataType; }
- (NSArray<NSNumber *> *)shape {
    MLMARec *r = marec(self);
    NSMutableArray *a = [NSMutableArray array];
    for (int i = 0; i < r->ndim; i++) [a addObject:[NSNumber numberWithLongLong:r->shape[i]]];
    return a;
}
- (NSInteger)count { return (NSInteger)marec(self)->count; }
- (void *)dataPointer { return marec(self)->data; }
- (NSNumber *)objectAtIndexedSubscript:(NSInteger)idx {
    MLMARec *r = marec(self);
    if (idx < 0 || idx >= r->count) return nil;
    return [NSNumber numberWithDouble:r->data[idx]];
}
- (void)setObject:(NSNumber *)obj atIndexedSubscript:(NSInteger)idx {
    MLMARec *r = marec(self);
    if (idx < 0 || idx >= r->count || !obj) return;
    r->data[idx] = [obj doubleValue];
}
@end

// ---- MLFeatureValue -------------------------------------------------------
typedef struct { MLFeatureType type; int isUndef; long long i64; double dbl; id obj; id str; id dict; id arr; } MLFVRec;
static MLFVRec gFV[512]; static int gFVN;
static MLFVRec *fvrec(id o) {
    for (int i = 0; i < gFVN; i++) if ((id)gFV[i].obj == o) return &gFV[i];
    // side table keyed separately from obj: store object pointer in obj field
    if (gFVN < 512) { MLFVRec *r = &gFV[gFVN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gFV[0];
}

@implementation MLFeatureValue
- (instancetype)init { self = [super init]; if (self) { MLFVRec *r = fvrec(self); r->type = MLFeatureTypeInvalid; r->isUndef = 1; } return self; }
- (MLFeatureType)type { return fvrec(self)->type; }
- (BOOL)isUndefined { return fvrec(self)->isUndef ? YES : NO; }
- (int64_t)int64Value { return fvrec(self)->i64; }
- (double)doubleValue { return fvrec(self)->dbl; }
- (NSString *)stringValue { MLFVRec *r = fvrec(self); return (r->type == MLFeatureTypeString) ? (NSString *)r->str : nil; }
- (MLMultiArray *)multiArrayValue { MLFVRec *r = fvrec(self); return (r->type == MLFeatureTypeMultiArray) ? (MLMultiArray *)r->arr : nil; }
- (NSDictionary *)dictionaryValue { MLFVRec *r = fvrec(self); return (r->type == MLFeatureTypeDictionary && r->dict) ? (NSDictionary *)r->dict : [NSDictionary dictionary]; }
- (id)imageBufferValue { return nil; }

+ (instancetype)featureValueWithInt64:(int64_t)value {
    MLFeatureValue *v = [[self alloc] init]; MLFVRec *r = fvrec(v);
    r->type = MLFeatureTypeInt64; r->isUndef = 0; r->i64 = value; r->dbl = (double)value; return v;
}
+ (instancetype)featureValueWithDouble:(double)value {
    MLFeatureValue *v = [[self alloc] init]; MLFVRec *r = fvrec(v);
    r->type = MLFeatureTypeDouble; r->isUndef = 0; r->dbl = value; r->i64 = (long long)value; return v;
}
+ (instancetype)featureValueWithString:(NSString *)value {
    MLFeatureValue *v = [[self alloc] init]; MLFVRec *r = fvrec(v);
    r->type = MLFeatureTypeString; r->isUndef = 0; r->str = value; return v;
}
+ (instancetype)featureValueWithDictionary:(NSDictionary<id, NSNumber *> *)value {
    MLFeatureValue *v = [[self alloc] init]; MLFVRec *r = fvrec(v);
    r->type = MLFeatureTypeDictionary; r->isUndef = 0; r->dict = value; return v;
}
+ (instancetype)featureValueWithMultiArray:(MLMultiArray *)value {
    MLFeatureValue *v = [[self alloc] init]; MLFVRec *r = fvrec(v);
    r->type = MLFeatureTypeMultiArray; r->isUndef = 0; r->arr = value; return v;
}
+ (instancetype)featureValueWithPixelBuffer:(id)value {
    MLFeatureValue *v = [[self alloc] init]; MLFVRec *r = fvrec(v);
    r->type = MLFeatureTypeImage; r->isUndef = 0; return v;
}
+ (instancetype)undefinedFeatureValueWithType:(MLFeatureType)type {
    MLFeatureValue *v = [[self alloc] init]; MLFVRec *r = fvrec(v);
    r->type = type; r->isUndef = 1; return v;
}
- (BOOL)isEqualToFeatureValue:(MLFeatureValue *)other {
    if (!other) return NO;
    MLFVRec *a = fvrec(self), *b = fvrec(other);
    if (a->type != b->type) return NO;
    switch (a->type) {
        case MLFeatureTypeInt64: return a->i64 == b->i64;
        case MLFeatureTypeDouble: return a->dbl == b->dbl;
        case MLFeatureTypeString: return [a->str isEqualToString:b->str];
        default: return YES;
    }
}
@end

// ---- MLDictionaryFeatureProvider -----------------------------------------
typedef struct { id obj; NSDictionary *dict; } MLProvRec;
static MLProvRec gProv[128]; static int gProvN;
static MLProvRec *provrec(id o) {
    for (int i = 0; i < gProvN; i++) if ((id)gProv[i].obj == o) return &gProv[i];
    if (gProvN < 128) { MLProvRec *r = &gProv[gProvN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gProv[0];
}
@implementation MLDictionaryFeatureProvider
- (instancetype)initWithDictionary:(NSDictionary<NSString *, id> *)dictionary error:(NSError **)error {
    self = [super init];
    if (self) provrec(self)->dict = dictionary ?: [NSDictionary dictionary];
    return self;
}
- (MLFeatureValue *)objectForKeyedSubscript:(NSString *)featureName { return [provrec(self)->dict objectForKey:featureName]; }
- (MLFeatureValue *)featureValueForName:(NSString *)featureName { return [provrec(self)->dict objectForKey:featureName]; }
- (NSSet<NSString *> *)featureNames { return nil; }
- (NSDictionary *)dictionary { return provrec(self)->dict; }
@end

// ---- MLArrayBatchProvider -------------------------------------------------
typedef struct { id obj; NSArray *array; } MLBatchRec;
static MLBatchRec gBatch[64]; static int gBatchN;
static MLBatchRec *batchrec(id o) {
    for (int i = 0; i < gBatchN; i++) if ((id)gBatch[i].obj == o) return &gBatch[i];
    if (gBatchN < 64) { MLBatchRec *r = &gBatch[gBatchN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gBatch[0];
}
@implementation MLArrayBatchProvider
- (instancetype)initWithDictionary:(NSDictionary *)d error:(NSError **)error { (void)d; (void)error; self = [super init]; if (self) batchrec(self)->array = [NSArray array]; return self; }
- (instancetype)initWithFeatureProviderArray:(NSArray<id<MLFeatureProvider>> *)array { self = [super init]; if (self) batchrec(self)->array = array; return self; }
- (NSInteger)count { return (NSInteger)[batchrec(self)->array count]; }
- (id<MLFeatureProvider>)featuresAtIndex:(NSInteger)index { return [batchrec(self)->array objectAt:(int)index]; }
@end

// ---- MLModelConfiguration ------------------------------------------------
static MLComputeUnits gCfgUnits[256]; static int gCfgN = 0; static id gCfgObj[256];
@implementation MLModelConfiguration
- (instancetype)init { self = [super init]; if (self && gCfgN < 256) { gCfgObj[gCfgN] = self; gCfgUnits[gCfgN++] = MLComputeUnitsAll; } return self; }
- (MLComputeUnits)computeUnits {
    for (int i = 0; i < gCfgN; i++) if ((id)gCfgObj[i] == self) return gCfgUnits[i];
    return MLComputeUnitsAll;
}
- (void)setComputeUnits:(MLComputeUnits)u {
    for (int i = 0; i < gCfgN; i++) if ((id)gCfgObj[i] == self) { gCfgUnits[i] = u; return; }
}
@end

// ---- MLFeatureDescription / MLModelDescription ----------------------------
@implementation MLFeatureDescription
- (instancetype)init { self = [super init]; if (self) { _name = nil; _type = MLFeatureTypeInvalid; } return self; }
- (void)setName:(NSString *)n { _name = n; }
- (void)setType:(MLFeatureType)t { _type = t; }
@end

@implementation MLModelDescription
- (instancetype)init {
    self = [super init];
    if (self) {
        _inputDescriptionsByName = [NSDictionary dictionary];
        _outputDescriptionsByName = [NSDictionary dictionary];
        _metadata = [NSDictionary dictionary];
        _predictedFeatureName = nil;
        _predictedProbabilitiesName = nil;
    }
    return self;
}
- (void)setInputDescriptionsByName:(NSDictionary *)d { _inputDescriptionsByName = d; }
- (void)setOutputDescriptionsByName:(NSDictionary *)d { _outputDescriptionsByName = d; }
- (void)setPredictedFeatureName:(NSString *)n { _predictedFeatureName = n; }
- (void)setPredictedProbabilitiesName:(NSString *)n { _predictedProbabilitiesName = n; }
@end

// ---- model file parsing ---------------------------------------------------
#define ML_MAX_LAYERS 4
#define ML_MAX_UNITS 8
#define ML_MAX_INPUTS 16
typedef struct {
    int in_dim, out_dim;
    double w[ML_MAX_UNITS][ML_MAX_INPUTS];   // w[out][in]
    double b[ML_MAX_UNITS];
    int act;                                  // 0 none, 1 relu, 2 sigmoid, 3 tanh
} MLLayer;

typedef struct {
    char type[32];           // "linear", "constant", "mlp", "classifier"
    int hasBias; double bias;
    int hasConst; double constant;
    char output[64];
    char wnames[16][64];
    double wvals[16];
    int nweights;
    // multi-layer models (mlp / classifier)
    MLLayer layers[ML_MAX_LAYERS];
    int nlayers;
    int in_dim;
    char in_names[ML_MAX_INPUTS][64];
    int ninputs;
    char classes[ML_MAX_UNITS][64];
    int nclasses;
} MLSpec;

static const char *ml_skip_ws(const char *p) { while (*p && isspace((unsigned char)*p)) p++; return p; }
static const char *ml_find_key(const char *p, const char *key) {
    char pat[80]; snprintf(pat, sizeof pat, "\"%s\"", key);
    return strstr(p, pat);
}
static int ml_parse_string(const char *p, char *out, size_t cap) {
    p = ml_skip_ws(p);
    if (*p != '"') return 0;
    p++;
    size_t o = 0;
    while (*p && *p != '"' && o + 1 < cap) out[o++] = *p++;
    out[o] = 0;
    return *p == '"';
}
static int ml_parse_number(const char *p, double *out) {
    p = ml_skip_ws(p);
    char *end = NULL;
    double v = strtod(p, &end);
    if (end == p) return 0;
    *out = v;
    return 1;
}
static int ml_parse_spec(NSString *text, MLSpec *s) {
    memset(s, 0, sizeof *s);
    if (!text) return 0;
    const char *p = [text UTF8String];
    if (!p) return 0;
    snprintf(s->output, sizeof s->output, "%s", "output");
    const char *tk = ml_find_key(p, "type");
    if (tk) {
        const char *c = strchr(tk, ':');
        if (c) ml_parse_string(c + 1, s->type, sizeof s->type);
    }
    if (!s->type[0]) snprintf(s->type, sizeof s->type, "%s", "linear");
    const char *ok = ml_find_key(p, "output");
    if (ok) { const char *c = strchr(ok, ':'); if (c) ml_parse_string(c + 1, s->output, sizeof s->output); }
    const char *bk = ml_find_key(p, "bias");
    if (bk) { const char *c = strchr(bk, ':'); if (c && ml_parse_number(c + 1, &s->bias)) s->hasBias = 1; }
    const char *ck = ml_find_key(p, "value");
    if (ck) { const char *c = strchr(ck, ':'); if (c && ml_parse_number(c + 1, &s->constant)) s->hasConst = 1; }
    const char *wk = ml_find_key(p, "weights");
    if (wk) {
        const char *b = strchr(wk, '{');
        if (b) {
            const char *q = b + 1;
            while (*q && *q != '}' && s->nweights < 16) {
                q = ml_skip_ws(q);
                if (*q == ',') { q++; continue; }
                if (*q == '}') break;
                if (*q == '"') {
                    char name[64];
                    if (!ml_parse_string(q, name, sizeof name)) break;
                    q = strchr(q + 1, ':');
                    if (!q) break;
                    double v = 0;
                    if (!ml_parse_number(q + 1, &v)) break;
                    snprintf(s->wnames[s->nweights], 64, "%s", name);
                    s->wvals[s->nweights] = v;
                    s->nweights++;
                    q = strchr(q + 1, ',');
                    if (!q) break;
                    q++;
                } else break;
            }
        }
    }
    // "inputs": ["x", "y"] — input feature names in order
    {
        const char *ik = ml_find_key(p, "inputs");
        if (ik) {
            const char *b = strchr(ik, '[');
            if (b) {
                const char *q = b + 1;
                while (*q && *q != ']' && s->ninputs < ML_MAX_INPUTS) {
                    q = ml_skip_ws(q);
                    if (*q == ',') { q++; continue; }
                    if (*q == '"') {
                        char nm[64];
                        if (!ml_parse_string(q, nm, sizeof nm)) break;
                        snprintf(s->in_names[s->ninputs++], 64, "%s", nm);
                        q++;
                        while (*q && *q != '"') q++;
                        if (*q == '"') q++;
                        q = ml_skip_ws(q);
                        if (*q == ',') { q++; continue; }
                        if (*q == ']') break;
                    } else break;
                }
            }
        }
    }
    // "layers": [ {"weights": [[...],[...]], "bias": [...], "activation": "relu"}, ... ]
    {
        const char *lk = ml_find_key(p, "layers");
        if (lk) {
            const char *lb = strchr(lk, '[');
            if (lb) {
                const char *q = lb + 1;
                while (*q && s->nlayers < ML_MAX_LAYERS) {
                    q = ml_skip_ws(q);
                    if (*q == ']') break;
                    if (*q == ',') { q++; continue; }
                    if (*q != '{') break;
                    const char *le = strchr(q, '}');
                    if (!le) break;
                    MLLayer *L = &s->layers[s->nlayers];
                    memset(L, 0, sizeof *L);
                    // weights: [[..],[..]]
                    const char *wk = ml_find_key(q, "weights");
                    if (wk && wk < le) {
                        const char *wb = strchr(wk, '[');
                        if (wb && wb < le) {
                            const char *r = wb + 1;
                            int out = 0;
                            while (*r && r <= le && out < ML_MAX_UNITS) {
                                r = ml_skip_ws(r);
                                if (*r == ']') break;
                                if (*r == ',') { r++; continue; }
                                if (*r == '[') {
                                    r++;
                                    int in = 0;
                                    while (*r && r <= le && in < ML_MAX_INPUTS) {
                                        r = ml_skip_ws(r);
                                        if (*r == ']') { r++; break; }
                                        if (*r == ',') { r++; continue; }
                                        double v = 0;
                                        if (!ml_parse_number(r, &v)) break;
                                        L->w[out][in++] = v;
                                        r = strchr(r, ',');
                                        if (!r) break;
                                        r++;
                                    }
                                    if (in > L->in_dim) L->in_dim = in;
                                    out++;
                                } else break;
                            }
                            L->out_dim = out;
                        }
                    }
                    // bias: [..]
                    const char *bk2 = ml_find_key(q, "bias");
                    if (bk2 && bk2 < le) {
                        const char *bb = strchr(bk2, '[');
                        if (bb && bb < le) {
                            const char *r = bb + 1;
                            int k = 0;
                            while (*r && r <= le && k < ML_MAX_UNITS) {
                                r = ml_skip_ws(r);
                                if (*r == ']') break;
                                if (*r == ',') { r++; continue; }
                                double v = 0;
                                if (!ml_parse_number(r, &v)) break;
                                L->b[k++] = v;
                                r = strchr(r, ',');
                                if (!r) break;
                                r++;
                            }
                        }
                    }
                    // activation
                    const char *ak = ml_find_key(q, "activation");
                    if (ak && ak < le) {
                        const char *c = strchr(ak, ':');
                        if (c && c < le) {
                            char an[32];
                            if (ml_parse_string(c + 1, an, sizeof an)) {
                                if (strcmp(an, "relu") == 0) L->act = 1;
                                else if (strcmp(an, "sigmoid") == 0) L->act = 2;
                                else if (strcmp(an, "tanh") == 0) L->act = 3;
                            }
                        }
                    }
                    if (L->out_dim > 0) s->nlayers++;
                    q = le + 1;
                }
            }
        }
    }
    // "classes": ["cat", "dog"]
    {
        const char *ck2 = ml_find_key(p, "classes");
        if (ck2) {
            const char *b = strchr(ck2, '[');
            if (b) {
                const char *q = b + 1;
                while (*q && *q != ']' && s->nclasses < ML_MAX_UNITS) {
                    q = ml_skip_ws(q);
                    if (*q == ',') { q++; continue; }
                    if (*q == '"') {
                        char nm[64];
                        if (!ml_parse_string(q, nm, sizeof nm)) break;
                        snprintf(s->classes[s->nclasses++], 64, "%s", nm);
                        q++;
                        while (*q && *q != '"') q++;
                        if (*q == '"') q++;
                        q = ml_skip_ws(q);
                        if (*q == ',') { q++; continue; }
                        if (*q == ']') break;
                    } else break;
                }
            }
        }
    }
    if (strcmp(s->type, "vector") == 0 && s->nlayers == 0) {
        // {"type":"vector","weights":[[..],[..]],"bias":[..],"output":"vec"} — one layer, no activation
        const char *wk = ml_find_key(p, "weights");
        if (wk) {
            const char *wb = strchr(wk, '[');
            if (wb) {
                const char *r = wb + 1;
                MLLayer *L = &s->layers[0];
                memset(L, 0, sizeof *L);
                int out = 0;
                while (*r && out < ML_MAX_UNITS) {
                    r = ml_skip_ws(r);
                    if (*r == ']') break;
                    if (*r == ',') { r++; continue; }
                    if (*r == '[') {
                        r++;
                        int in = 0;
                        while (*r && in < ML_MAX_INPUTS) {
                            r = ml_skip_ws(r);
                            if (*r == ']') { r++; break; }
                            if (*r == ',') { r++; continue; }
                            double v = 0;
                            if (!ml_parse_number(r, &v)) break;
                            L->w[out][in++] = v;
                            r = strchr(r, ',');
                            if (!r) break;
                            r++;
                        }
                        if (in > L->in_dim) L->in_dim = in;
                        out++;
                    } else break;
                }
                L->out_dim = out;
            }
        }
        const char *bk = ml_find_key(p, "bias");
        if (bk) {
            const char *bb = strchr(bk, '[');
            if (bb) {
                const char *r = bb + 1;
                int k = 0;
                while (*r && k < ML_MAX_UNITS) {
                    r = ml_skip_ws(r);
                    if (*r == ']') break;
                    if (*r == ',') { r++; continue; }
                    double v = 0;
                    if (!ml_parse_number(r, &v)) break;
                    s->layers[0].b[k++] = v;
                    r = strchr(r, ',');
                    if (!r) break;
                    r++;
                }
            }
        }
        if (s->layers[0].out_dim > 0) s->nlayers = 1;
    }
    if (s->nlayers > 0 && strcmp(s->type, "linear") == 0) snprintf(s->type, sizeof s->type, "%s", "mlp");
    if (s->nlayers > 0 && s->nclasses > 0) snprintf(s->type, sizeof s->type, "%s", "classifier");
    return 1;
}

// Forward pass through the MLP layers; returns the number of outputs.
static int ml_forward(const MLSpec *spec, const double *in, int nin, double *out, int cap) {
    double cur[ML_MAX_UNITS];
    int n = nin < ML_MAX_UNITS ? nin : ML_MAX_UNITS;
    for (int i = 0; i < n; i++) cur[i] = i < nin ? in[i] : 0;
    for (int l = 0; l < spec->nlayers; l++) {
        const MLLayer *L = &spec->layers[l];
        double next[ML_MAX_UNITS];
        for (int o = 0; o < L->out_dim; o++) {
            double v = L->b[o];
            for (int i = 0; i < L->in_dim; i++) v += L->w[o][i] * (i < n ? cur[i] : 0);
            if (L->act == 1) { if (v < 0) v = 0; }
            else if (L->act == 2) { v = 1.0 / (1.0 + exp(-v)); }
            else if (L->act == 3) { double e = exp(2 * v); v = (e - 1) / (e + 1); }
            next[o] = v;
        }
        n = L->out_dim;
        for (int i = 0; i < n; i++) cur[i] = next[i];
    }
    int m = n < cap ? n : cap;
    for (int i = 0; i < m; i++) out[i] = cur[i];
    return m;
}

// ---- MLModel --------------------------------------------------------------
typedef struct { id obj; MLSpec spec; MLModelConfiguration *cfg; MLModelDescription *desc; } MLModelRec;
static MLModelRec gModel[64]; static int gModelN;
static MLModelRec *modelrec(id o) {
    for (int i = 0; i < gModelN; i++) if (gModel[i].obj == o) return &gModel[i];
    if (gModelN < 64) { MLModelRec *r = &gModel[gModelN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gModel[0];
}

static NSError *ml_error(NSString *msg) {
    NSMutableDictionary *ui = [NSMutableDictionary dictionary];
    [ui setObject:msg forKey:@"NSLocalizedDescription"];
    return [[NSError alloc] initWithDomain:@"com.apple.CoreML" code:1 userInfo:ui];
}

@implementation MLModel
+ (instancetype)modelWithContentsOfURL:(NSURL *)url error:(NSError **)error {
    return [self modelWithContentsOfURL:url configuration:[[MLModelConfiguration alloc] init] error:error];
}
+ (instancetype)modelWithContentsOfURL:(NSURL *)url configuration:(MLModelConfiguration *)configuration error:(NSError **)error {
    const char *pc = url ? [url pathCString] : NULL;
    if (!pc) { if (error) *error = ml_error(@"no model URL"); return nil; }
    NSString *path = [NSString stringWithUTF8String:pc];
    NSString *text = [NSString stringWithContentsOfFile:path];
    if (!text) { if (error) *error = ml_error(@"model file not readable"); return nil; }
    MLSpec spec;
    if (!ml_parse_spec(text, &spec)) { if (error) *error = ml_error(@"invalid model file"); return nil; }
    MLModel *m = [[self alloc] init];
    MLModelRec *r = modelrec(m);
    r->spec = spec;
    r->cfg = configuration ?: [[MLModelConfiguration alloc] init];
    r->desc = [[MLModelDescription alloc] init];
    // Fill model description: input/output feature descriptions.
    NSMutableDictionary *ins = [NSMutableDictionary dictionary];
    NSMutableDictionary *outs = [NSMutableDictionary dictionary];
    if (spec.ninputs > 0) {
        for (int i = 0; i < spec.ninputs; i++) {
            MLFeatureDescription *fd = [[MLFeatureDescription alloc] init];
            NSString *nm = [NSString stringWithUTF8String:spec.in_names[i]];
            [fd setName:nm];
            [fd setType:MLFeatureTypeDouble];
            [ins setObject:fd forKey:nm];
        }
    } else if (strcmp(spec.type, "linear") == 0) {
        for (int i = 0; i < spec.nweights; i++) {
            MLFeatureDescription *fd = [[MLFeatureDescription alloc] init];
            NSString *nm = [NSString stringWithUTF8String:spec.wnames[i]];
            [fd setName:nm];
            [fd setType:MLFeatureTypeDouble];
            [ins setObject:fd forKey:nm];
        }
    } else if (strcmp(spec.type, "mlp") == 0 && spec.nlayers > 0) {
        for (int i = 0; i < spec.layers[0].in_dim; i++) {
            char buf[32]; snprintf(buf, sizeof buf, "x%d", i);
            MLFeatureDescription *fd = [[MLFeatureDescription alloc] init];
            NSString *nm = [NSString stringWithUTF8String:buf];
            [fd setName:nm];
            [fd setType:MLFeatureTypeDouble];
            [ins setObject:fd forKey:nm];
        }
    }
    if (strcmp(spec.type, "classifier") == 0) {
        MLFeatureDescription *ld = [[MLFeatureDescription alloc] init];
        [ld setName:@"classLabel"]; [ld setType:MLFeatureTypeString];
        [outs setObject:ld forKey:@"classLabel"];
        MLFeatureDescription *pd = [[MLFeatureDescription alloc] init];
        [pd setName:@"classProbability"]; [pd setType:MLFeatureTypeDictionary];
        [outs setObject:pd forKey:@"classProbability"];
        [r->desc setPredictedFeatureName:@"classLabel"];
        [r->desc setPredictedProbabilitiesName:@"classProbability"];
    } else {
        MLFeatureDescription *od = [[MLFeatureDescription alloc] init];
        NSString *on = [NSString stringWithUTF8String:spec.output];
        [od setName:on];
        [od setType:strcmp(spec.type, "vector") == 0 ? MLFeatureTypeMultiArray : MLFeatureTypeDouble];
        [outs setObject:od forKey:on];
    }
    [r->desc setInputDescriptionsByName:ins];
    [r->desc setOutputDescriptionsByName:outs];
    return m;
}
+ (void)loadContentsOfURL:(NSURL *)url configuration:(MLModelConfiguration *)configuration completionHandler:(void (^)(MLModel *, NSError *))handler {
    NSError *e = nil;
    MLModel *m = [self modelWithContentsOfURL:url configuration:configuration error:&e];
    if (handler) handler(m, e);
}
- (MLModelConfiguration *)configuration { return modelrec(self)->cfg; }
- (MLModelDescription *)modelDescription { return modelrec(self)->desc; }
- (id<MLFeatureProvider>)predictionFromFeatures:(id<MLFeatureProvider>)input error:(NSError **)error {
    return [self predictionFromFeatures:input options:nil error:error];
}
- (id<MLFeatureProvider>)predictionFromFeatures:(id<MLFeatureProvider>)input options:(MLPredictionOptions *)options error:(NSError **)error {
    (void)options;
    if (!input) { if (error) *error = ml_error(@"no input features"); return nil; }
    MLModelRec *rec = modelrec(self);
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    NSString *outName = [NSString stringWithUTF8String:rec->spec.output];
    if (strcmp(rec->spec.type, "constant") == 0) {
        [out setObject:[MLFeatureValue featureValueWithDouble:(rec->spec.hasConst ? rec->spec.constant : 0.0)] forKey:outName];
        MLDictionaryFeatureProvider *p = [[MLDictionaryFeatureProvider alloc] initWithDictionary:out error:nil];
        return p;
    }
    if (rec->spec.nlayers > 0) {
        // gather inputs in declared order (inputs[] names, else x0..xN)
        double in[ML_MAX_INPUTS];
        int nin = 0;
        if (rec->spec.ninputs > 0) {
            for (int i = 0; i < rec->spec.ninputs; i++) {
                NSString *k = [NSString stringWithUTF8String:rec->spec.in_names[i]];
                MLFeatureValue *fv = [(id)input featureValueForName:k];
                double x = 0;
                if (fv) {
                    if ([fv type] == MLFeatureTypeDouble) x = [fv doubleValue];
                    else if ([fv type] == MLFeatureTypeInt64) x = (double)[fv int64Value];
                }
                in[nin++] = x;
            }
        } else {
            int dim = rec->spec.layers[0].in_dim;
            for (int i = 0; i < dim && i < ML_MAX_INPUTS; i++) {
                char buf[32]; snprintf(buf, sizeof buf, "x%d", i);
                NSString *k = [NSString stringWithUTF8String:buf];
                MLFeatureValue *fv = [(id)input featureValueForName:k];
                double x = 0;
                if (fv) {
                    if ([fv type] == MLFeatureTypeDouble) x = [fv doubleValue];
                    else if ([fv type] == MLFeatureTypeInt64) x = (double)[fv int64Value];
                }
                in[nin++] = x;
            }
        }
        double res[ML_MAX_UNITS];
        int n = ml_forward(&rec->spec, in, nin, res, ML_MAX_UNITS);
        if (strcmp(rec->spec.type, "vector") == 0) {
            MLMultiArray *ma = [[MLMultiArray alloc] initWithShape:@[[NSNumber numberWithInt:n]] dataType:MLMultiArrayDataTypeDouble error:nil];
            for (int i = 0; i < n; i++) [ma setObject:[NSNumber numberWithDouble:res[i]] atIndexedSubscript:i];
            [out setObject:[MLFeatureValue featureValueWithMultiArray:ma] forKey:outName];
            MLDictionaryFeatureProvider *p = [[MLDictionaryFeatureProvider alloc] initWithDictionary:out error:nil];
            return p;
        }
        if (rec->spec.nclasses > 0) {
            // classifier: argmax over classes
            int best = 0;
            for (int i = 1; i < n && i < rec->spec.nclasses; i++) if (res[i] > res[best]) best = i;
            NSString *label = [NSString stringWithUTF8String:rec->spec.classes[best < rec->spec.nclasses ? best : 0]];
            [out setObject:[MLFeatureValue featureValueWithString:label] forKey:@"classLabel"];
            NSMutableDictionary *probs = [NSMutableDictionary dictionary];
            for (int i = 0; i < n && i < rec->spec.nclasses; i++) {
                NSString *cn = [NSString stringWithUTF8String:rec->spec.classes[i]];
                [probs setObject:[MLFeatureValue featureValueWithDouble:res[i]] forKey:cn];
            }
            [out setObject:[MLFeatureValue featureValueWithDictionary:probs] forKey:@"classProbability"];
        } else {
            [out setObject:[MLFeatureValue featureValueWithDouble:res[0]] forKey:outName];
        }
        MLDictionaryFeatureProvider *p = [[MLDictionaryFeatureProvider alloc] initWithDictionary:out error:nil];
        return p;
    }
    double sum = rec->spec.hasBias ? rec->spec.bias : 0.0;
    for (int i = 0; i < rec->spec.nweights; i++) {
        NSString *k = [NSString stringWithUTF8String:rec->spec.wnames[i]];
        MLFeatureValue *fv = [(id)input featureValueForName:k];
        if (!fv) continue;
        double x = 0;
        if ([fv type] == MLFeatureTypeDouble) x = [fv doubleValue];
        else if ([fv type] == MLFeatureTypeInt64) x = (double)[fv int64Value];
        sum += rec->spec.wvals[i] * x;
    }
    [out setObject:[MLFeatureValue featureValueWithDouble:sum] forKey:outName];
    MLDictionaryFeatureProvider *p = [[MLDictionaryFeatureProvider alloc] initWithDictionary:out error:nil];
    return p;
}
- (void)predictionFromFeatures:(id<MLFeatureProvider>)input completionHandler:(void (^)(id<MLFeatureProvider>, NSError *))completionHandler {
    NSError *e = nil;
    id<MLFeatureProvider> out = [self predictionFromFeatures:input error:&e];
    if (completionHandler) completionHandler(out, e);
}
- (id<MLBatchProvider>)predictionsFromBatch:(id<MLBatchProvider>)inputBatch error:(NSError **)error {
    return [self predictionsFromBatch:inputBatch options:nil error:error];
}
- (id<MLBatchProvider>)predictionsFromBatch:(id<MLBatchProvider>)inputBatch options:(MLPredictionOptions *)options error:(NSError **)error {
    (void)options;
    if (!inputBatch) { if (error) *error = ml_error(@"no batch"); return nil; }
    NSInteger n = [inputBatch count];
    NSMutableArray *outs = [NSMutableArray array];
    for (NSInteger i = 0; i < n; i++) {
        id<MLFeatureProvider> in = [inputBatch featuresAtIndex:i];
        id<MLFeatureProvider> o = [self predictionFromFeatures:in error:error];
        if (o) [outs addObject:o];
    }
    return [[MLArrayBatchProvider alloc] initWithFeatureProviderArray:outs];
}
@end
