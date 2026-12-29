#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
extern void *dw_host_dlopen(const char *name, int flags);
extern void *dw_host_dlsym(void *handle, const char *name);

#define MAXOBJ 256
typedef struct { id obj; NSString *name; NSString *ename; NSMutableDictionary *vals; id oid; id ctx; BOOL opt; } MORec;
static MORec gMO[MAXOBJ]; static int gMON;
static MORec *morec(id o) { for (int i = 0; i < gMON; i++) if (gMO[i].obj == o) return &gMO[i]; if (gMON < MAXOBJ) { MORec *r = &gMO[gMON++]; memset(r, 0, sizeof(*r)); r->obj = o; r->opt = YES; return r; } return &gMO[0]; }

typedef struct { id obj; NSMutableArray *reg; NSMutableArray *ins; NSMutableArray *del; BOOL dirty; id coord; } CTXRec;
static CTXRec gCTX[MAXOBJ]; static int gCTXN;
static CTXRec *ctxrec(id o) { for (int i = 0; i < gCTXN; i++) if (gCTX[i].obj == o) return &gCTX[i]; if (gCTXN < MAXOBJ) { CTXRec *r = &gCTX[gCTXN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->reg = [NSMutableArray array]; r->ins = [NSMutableArray array]; r->del = [NSMutableArray array]; return r; } return &gCTX[0]; }

typedef struct { id obj; id model; NSMutableArray *stores; NSString *url; } PSCRec;
static PSCRec gPSC[MAXOBJ]; static int gPSCN;
static PSCRec *pscrec(id o) { for (int i = 0; i < gPSCN; i++) if (gPSC[i].obj == o) return &gPSC[i]; if (gPSCN < MAXOBJ) { PSCRec *r = &gPSC[gPSCN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->stores = [NSMutableArray array]; return r; } return &gPSC[0]; }

typedef struct { id obj; NSArray *entities; } MOMRec;
static MOMRec gMOM[MAXOBJ]; static int gMOMN;
static MOMRec *momrec(id o) { for (int i = 0; i < gMOMN; i++) if (gMOM[i].obj == o) return &gMOM[i]; if (gMOMN < MAXOBJ) { MOMRec *r = &gMOM[gMOMN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->entities = [NSArray array]; return r; } return &gMOM[0]; }

typedef struct { id obj; NSString *ename; id pred; NSUInteger limit; } FRRec;
static FRRec gFR[MAXOBJ]; static int gFRN;
static FRRec *frrec(id o) { for (int i = 0; i < gFRN; i++) if (gFR[i].obj == o) return &gFR[i]; if (gFRN < MAXOBJ) { FRRec *r = &gFR[gFRN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gFR[0]; }

typedef struct { id obj; NSString *ename; NSInteger num; } IDRec;
static IDRec gID[MAXOBJ]; static int gIDN;
static IDRec *idrec(id o) { for (int i = 0; i < gIDN; i++) if (gID[i].obj == o) return &gID[i]; if (gIDN < MAXOBJ) { IDRec *r = &gID[gIDN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gID[0]; }

@interface NSManagedObject (DWInit)
- (instancetype)initWithEntityName:(NSString *)name;
@end



@interface NSDictionary (DWCoreData)
- (NSArray *)allKeysArray;
- (id)objectForKey:(id)key;
- (void)setObject:(id)obj forKey:(id)key;
@end
@interface NSMutableDictionary (DWCoreData)
- (void)removeObjectForKey:(id)key;
@end
@interface NSMutableArray (DWCoreData)
- (void)addObject:(id)o;
- (void)removeAllObjects;
- (int)count;
- (id)objectAt:(int)i;
@end
@interface NSArray (DWCoreData)
- (int)count;
- (id)objectAt:(int)i;
@end
@interface NSEnumerator (DWCoreData)
- (id)nextObject;
@end
@interface NSMutableString (DWCoreData)
- (void)appendString:(id)s;
@end
@interface NSString (DWCoreDataAdd)
- (BOOL)isEqualToString:(NSString *)s;
@end
@interface NSURL (DWCoreData)
- (const char *)pathCString;
@end
@interface NSData (DWCoreData)
- (int)writeToFile:(const char *)path;
@end
@interface NSString (DWCoreData)
- (const char *)UTF8String;
@end
@interface NSJSONSerialization (DWCoreData)
+ (NSData *)dataWithJSONObject:(id)obj options:(NSJSONReadingOptions)opt;
+ (id)JSONObjectWithData:(NSData *)data options:(NSJSONReadingOptions)opt;
@end

@implementation NSPersistentStoreRequest
@end

@implementation NSPropertyDescription
- (instancetype)init { self = [super init]; if (self) morec(self)->opt = YES; return self; }
- (instancetype)initWithName:(NSString *)name { self = [self init]; if (self) morec(self)->name = name; return self; }
- (NSString *)name { return morec(self)->name; }
- (void)setName:(NSString *)n { morec(self)->name = n; }
- (BOOL)isOptional { return morec(self)->opt; }
- (void)setIsOptional:(BOOL)v { morec(self)->opt = v; }
@end
@implementation NSAttributeDescription
@end
@implementation NSRelationshipDescription
@end

@implementation NSEntityDescription
- (NSString *)name { return morec(self)->name; }
- (void)setName:(NSString *)n { morec(self)->name = n; }
- (NSString *)managedObjectClassName { return morec(self)->ename ?: @"NSManagedObject"; }
- (void)setManagedObjectClassName:(NSString *)c { morec(self)->ename = c; }
+ (instancetype)insertNewObjectForEntityForName:(NSString *)entityName inManagedObjectContext:(NSManagedObjectContext *)context {
    NSManagedObject *o = [[NSManagedObject alloc] initWithEntityName:entityName];
    [context insertObject:o];
    return o;
}
@end

@implementation NSManagedObjectModel
- (NSArray *)entities { return momrec(self)->entities; }
- (void)setEntities:(NSArray *)e { momrec(self)->entities = [e copy]; }
- (NSEntityDescription *)entityNamed:(NSString *)name {
    for (NSEntityDescription *e in [self entities]) if ([[e name] isEqualToString:name]) return e;
    return nil;
}
+ (instancetype)mergedModelFromBundles:(NSArray *)bundles { return [[self alloc] init]; }
@end

@implementation NSManagedObjectID
- (instancetype)init { return [self initWithEntityName:@"" objectNumber:0]; }
- (instancetype)initWithEntityName:(NSString *)name objectNumber:(NSInteger)n {
    self = [super init];
    if (self) { IDRec *r = idrec(self); r->ename = [name copy]; r->num = n; }
    return self;
}
- (NSString *)entityName { return idrec(self)->ename; }
- (NSInteger)objectNumber { return idrec(self)->num; }
- (BOOL)isTemporaryID { return NO; }
@end

@implementation NSManagedObject
- (instancetype)init {
    self = [super init];
    if (self) { MORec *r = morec(self); r->vals = [NSMutableDictionary dictionary]; r->oid = [[NSManagedObjectID alloc] initWithEntityName:@"" objectNumber:0]; }
    return self;
}
- (instancetype)initWithEntityName:(NSString *)name {
    self = [self init];
    if (self) {
        MORec *r = morec(self);
        r->ename = [name copy];
        r->oid = [[NSManagedObjectID alloc] initWithEntityName:name objectNumber:(NSInteger)(arc4random() % 1000000) + 1];
    }
    return self;
}
- (NSString *)entityName { return morec(self)->ename; }
- (void)setEntityName:(NSString *)n { morec(self)->ename = n; }
- (NSManagedObjectID *)objectID { return morec(self)->oid; }
- (id)valueForKey:(NSString *)key { return [morec(self)->vals objectForKey:key]; }
- (void)setValue:(id)value forKey:(NSString *)key { NSMutableDictionary *d = morec(self)->vals; if (value) [d setObject:value forKey:key]; else [d removeObjectForKey:key]; }
- (BOOL)isInserted { return morec(self)->ctx != nil; }
- (BOOL)hasChanges { return NO; }
@end

@implementation NSPersistentStoreCoordinator
- (instancetype)init { self = [super init]; if (self) { pscrec(self); } return self; }
- (instancetype)initWithManagedObjectModel:(NSManagedObjectModel *)model {
    self = [self init];
    if (self) pscrec(self)->model = model;
    return self;
}
- (NSManagedObjectModel *)managedObjectModel { return pscrec(self)->model; }
- (NSArray *)persistentStores { return [pscrec(self)->stores copy]; }
- (id)addPersistentStoreWithType:(NSString *)storeType configuration:(NSString *)configuration URL:(NSURL *)storeURL options:(NSDictionary *)options error:(NSError **)error {
    NSObject *s = [[NSObject alloc] init];
    PSCRec *r = pscrec(self);
    [r->stores addObject:s];
    if (storeURL) {
        const char *pc = [storeURL pathCString];
        fprintf(stderr, "[cd] storeURL pc=%s\n", pc ? pc : "(nil)");
        if (pc) r->url = [NSString stringWithUTF8String:pc];
    }
    return s;
}
- (BOOL)destroyPersistentStoreAtURL:(NSURL *)url ofType:(NSString *)type options:(NSDictionary *)opts error:(NSError **)error { return YES; }
@end

@implementation NSFetchRequest
- (instancetype)init { return [self initWithEntityName:nil]; }
- (instancetype)initWithEntityName:(NSString *)entityName {
    self = [super init];
    if (self) { FRRec *r = frrec(self); r->ename = [entityName copy]; r->limit = 0; }
    return self;
}
+ (instancetype)fetchRequestWithEntityName:(NSString *)name { return [[self alloc] initWithEntityName:name]; }
- (NSString *)entityName { return frrec(self)->ename; }
- (void)setEntityName:(NSString *)n { frrec(self)->ename = n; }
- (NSPredicate *)predicate { return frrec(self)->pred; }
- (void)setPredicate:(NSPredicate *)p { frrec(self)->pred = p; }
- (NSUInteger)fetchLimit { return frrec(self)->limit; }
- (void)setFetchLimit:(NSUInteger)n { frrec(self)->limit = n; }
@end

@interface NSManagedObjectContext (DWPriv)
- (void)_dwLoadFromStore;
@end
@implementation NSManagedObjectContext
- (instancetype)init { return [self initWithConcurrencyType:0]; }
- (instancetype)initWithConcurrencyType:(NSManagedObjectContextConcurrencyType)ct {
    self = [super init];
    if (self) ctxrec(self);
    return self;
}
- (NSPersistentStoreCoordinator *)persistentStoreCoordinator { return ctxrec(self)->coord; }
- (void)setPersistentStoreCoordinator:(NSPersistentStoreCoordinator *)coord {
    ctxrec(self)->coord = coord;
    if (coord) [self _dwLoadFromStore];
}
- (NSString *)_dwStoreURL {
    id coord = ctxrec(self)->coord;
    if (coord) return pscrec(coord)->url;
    return nil;
}
- (NSArray *)registeredObjects { return [ctxrec(self)->reg copy]; }
- (NSSet *)insertedObjects { return [NSSet setWithArray:ctxrec(self)->ins]; }
- (NSSet *)deletedObjects { return [NSSet setWithArray:ctxrec(self)->del]; }
- (BOOL)hasChanges { return ctxrec(self)->dirty; }
- (void)insertObject:(NSManagedObject *)object {
    morec(object)->ctx = self;
    CTXRec *c = ctxrec(self);
    if (![c->reg containsObject:object]) [c->reg addObject:object];
    if (![c->ins containsObject:object]) [c->ins addObject:object];
    c->dirty = YES;
}
- (void)deleteObject:(NSManagedObject *)object {
    morec(object)->ctx = nil;
    CTXRec *c = ctxrec(self);
    [c->reg removeObject:object];
    if (![c->del containsObject:object]) [c->del addObject:object];
    c->dirty = YES;
}

// ---- SQLite backend (host libsqlite3 via dlopen; JSON fallback) ----------
typedef struct { void *lib; int ok; } DwSql;
static DwSql gSql;
static void dw_sql_init(void) {
    if (gSql.ok || gSql.lib) return;
    gSql.lib = dw_host_dlopen("libsqlite3.so.0", 2);
    if (!gSql.lib) gSql.lib = dw_host_dlopen("libsqlite3.so", 2);
    gSql.ok = gSql.lib != NULL;
}
static void *dw_sql_sym(const char *n) { dw_sql_init(); return gSql.lib ? dw_host_dlsym(gSql.lib, n) : NULL; }

static void dw_sql_quote_ident(NSMutableString *out, NSString *s) {
    [out appendString:@"\""];
    const char *p = [s UTF8String];
    if (p) for (; *p; p++) { if (*p == '"') [out appendString:@"\"\""]; else { char b[2] = {*p, 0}; [out appendString:[NSString stringWithUTF8String:b]]; } }
    [out appendString:@"\""];
}

// Persist the whole object graph to a real SQLite database: one table per
// entity, columns for the string/number attributes seen, rows for each object.
static BOOL dw_sqlite_save(NSString *path, NSDictionary *root) {
    void *lib = dw_sql_sym("sqlite3_open");
    if (!lib) return NO;
    int (*open_fn)(const char *, void **) = dw_sql_sym("sqlite3_open");
    int (*exec_fn)(void *, const char *, void *, void *, char **) = dw_sql_sym("sqlite3_exec");
    int (*close_fn)(void *) = dw_sql_sym("sqlite3_close");
    void (*free_fn)(void *) = dw_sql_sym("sqlite3_free");
    void *db = NULL;
    int orc = open_fn([path UTF8String], &db);
    if (orc != 0) return NO;
    char *err = NULL;
    NSArray *ents = [root allKeysArray];
    for (int ei = 0; ei < [ents count]; ei++) {
        NSString *en = [ents objectAt:ei];
        NSArray *rows = [root objectForKey:en];
        // Collect column names from the union of keys.
        NSMutableArray *cols = [NSMutableArray array];
        for (int ri = 0; ri < [rows count]; ri++) {
            NSDictionary *d = [rows objectAt:ri];
            NSArray *ks = [d allKeysArray];
            for (int ki = 0; ki < [ks count]; ki++) {
                id k = [ks objectAt:ki];
                if (![cols containsObject:k]) [cols addObject:k];
            }
        }
        NSMutableString *q = [[NSMutableString alloc] init];
        [q appendString:@"CREATE TABLE IF NOT EXISTS "];
        dw_sql_quote_ident(q, en);
        [q appendString:@" (_dw_id INTEGER PRIMARY KEY AUTOINCREMENT"];
        for (int ci = 0; ci < [cols count]; ci++) {
            [q appendString:@", "];
            dw_sql_quote_ident(q, [cols objectAt:ci]);
            [q appendString:@" TEXT"];
        }
        [q appendString:@")"];
        exec_fn(db, [q UTF8String], NULL, NULL, &err);
        if (err) { free_fn(err); err = NULL; }
        // Replace existing rows.
        NSMutableString *cq = [[NSMutableString alloc] init];
        [cq appendString:@"DELETE FROM "];
        dw_sql_quote_ident(cq, en);
        exec_fn(db, [cq UTF8String], NULL, NULL, &err);
        for (int ri = 0; ri < [rows count]; ri++) {
            NSDictionary *d = [rows objectAt:ri];
            NSMutableString *iq = [[NSMutableString alloc] init];
            [iq appendString:@"INSERT INTO "];
            dw_sql_quote_ident(iq, en);
            [iq appendString:@" ("];
            for (int ci = 0; ci < [cols count]; ci++) { if (ci) [iq appendString:@","]; dw_sql_quote_ident(iq, [cols objectAt:ci]); }
            [iq appendString:@") VALUES ("];
            for (int ci = 0; ci < [cols count]; ci++) {
                if (ci) [iq appendString:@","];
                id v = [d objectForKey:[cols objectAt:ci]];
                if ([v isKindOfClass:[NSNumber class]]) { char nb[32]; snprintf(nb, sizeof(nb), "%lld", (long long)[v longLongValue]); [iq appendString:[NSString stringWithUTF8String:nb]]; }
                else if ([v isKindOfClass:[NSString class]]) {
                    [iq appendString:@"'"];
                    const char *p = [v UTF8String];
                    if (p) for (; *p; p++) { if (*p == '\'') [iq appendString:@"''"]; else { char b[2] = {*p, 0}; [iq appendString:[NSString stringWithUTF8String:b]]; } }
                    [iq appendString:@"'"];
                } else [iq appendString:@"NULL"];
            }
            [iq appendString:@")"];
            exec_fn(db, [iq UTF8String], NULL, NULL, &err);
            if (err) { free_fn(err); err = NULL; }
        }
    }
    close_fn(db);
    return YES;
}

// Read all tables (entities) and rows back as { entity: [ {col: value} ] }.
static id dw_sqlite_load(NSString *path) {
    void *lib = dw_sql_sym("sqlite3_open");
    if (!lib) return nil;
    int (*open_fn)(const char *, void **) = dw_sql_sym("sqlite3_open");
    int (*exec_fn)(void *, const char *, void *, void *, char **) = dw_sql_sym("sqlite3_exec");
    int (*prep_fn)(void *, const char *, int, void **, const char **) = dw_sql_sym("sqlite3_prepare_v2");
    int (*step_fn)(void *) = dw_sql_sym("sqlite3_step");
    const unsigned char *(*ctext_fn)(void *, int) = dw_sql_sym("sqlite3_column_text");
    int (*ccount_fn)(void *) = dw_sql_sym("sqlite3_column_count");
    const char *(*cname_fn)(void *, int) = dw_sql_sym("sqlite3_column_name");
    int (*final_fn)(void *) = dw_sql_sym("sqlite3_finalize");
    int (*close_fn)(void *) = dw_sql_sym("sqlite3_close");
    void (*free_fn)(void *) = dw_sql_sym("sqlite3_free");
    void *db = NULL;
    if (open_fn([path UTF8String], &db) != 0) return nil;
    NSMutableDictionary *root = [NSMutableDictionary dictionary];
    // list tables
    void *st = NULL;
    if (prep_fn(db, "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'", -1, &st, NULL) != 0) { close_fn(db); return nil; }
    NSMutableArray *tables = [NSMutableArray array];
    while (step_fn(st) == 100) {
        const unsigned char *t = ctext_fn(st, 0);
        if (t) [tables addObject:[NSString stringWithUTF8String:(const char *)t]];
    }
    final_fn(st);
    for (int ti = 0; ti < [tables count]; ti++) {
        NSString *tn = [tables objectAt:ti];
        NSMutableString *sq = [[NSMutableString alloc] init];
        [sq appendString:@"SELECT * FROM "];
        dw_sql_quote_ident(sq, tn);
        void *ps = NULL;
        if (prep_fn(db, [sq UTF8String], -1, &ps, NULL) != 0) continue;
        int nc = ccount_fn(ps);
        NSMutableArray *colnames = [NSMutableArray array];
        for (int c = 0; c < nc; c++) { const char *cn = cname_fn(ps, c); [colnames addObject:cn ? [NSString stringWithUTF8String:cn] : @""]; }
        NSMutableArray *rows = [NSMutableArray array];
        while (step_fn(ps) == 100) {
            NSMutableDictionary *row = [NSMutableDictionary dictionary];
            for (int c = 0; c < nc; c++) {
                NSString *cn = [colnames objectAt:c];
                if ([cn isEqualToString:@"_dw_id"]) continue;
                const unsigned char *v = ctext_fn(ps, c);
                if (v) [row setObject:[NSString stringWithUTF8String:(const char *)v] forKey:cn];
            }
            [rows addObject:row];
        }
        final_fn(ps);
        [root setObject:rows forKey:tn];
    }
    close_fn(db);
    return root;
}

- (BOOL)save:(NSError **)error {
    CTXRec *c = ctxrec(self);
    // Persist registered objects as JSON (entity -> [ {key: value} ]) when the
    // coordinator has a file URL.
    NSString *path = [self _dwStoreURL];
    if (path && path.length > 0) {
        NSMutableDictionary *root = [NSMutableDictionary dictionary];
        for (NSManagedObject *o in [c->reg copy]) {
            NSString *en = [o entityName] ?: @"";
            NSMutableArray *arr = [root objectForKey:en];
            if (!arr) { arr = [NSMutableArray array]; [root setObject:arr forKey:en]; }
            NSMutableDictionary *d = [NSMutableDictionary dictionary];
            MORec *m = morec(o);
            if (m->vals) {
                NSArray *keys = [m->vals allKeysArray];
                for (int i = 0; i < [keys count]; i++) {
                    id k = [keys objectAt:i];
                    id v = [m->vals objectForKey:k];
                    if ([v isKindOfClass:[NSString class]] || [v isKindOfClass:[NSNumber class]]) [d setObject:v forKey:k];
                }
            }
            [arr addObject:d];
        }
        // Prefer a real SQLite database (host libsqlite3 via dlopen); if
        // libsqlite3 is unavailable fall back to the JSON store file.
        if (dw_sql_sym("sqlite3_open") != NULL) {
            dw_sqlite_save(path, root);
        } else {
            NSData *json = [NSJSONSerialization dataWithJSONObject:root options:0];
            if (json) [json writeToFile:[path UTF8String]];
        }
    }
    [c->ins removeAllObjects]; [c->del removeAllObjects]; c->dirty = NO;
    return YES;
}
- (void)_dwLoadFromStore {
    NSString *path = [self _dwStoreURL];
    if (!path || path.length == 0) return;
    id root = nil;
    if (dw_sql_sym("sqlite3_open") != NULL) {
        root = dw_sqlite_load(path);
    }
    if (!root) {
        NSData *json = [[NSData alloc] initWithContentsOfFile:path];
        if (!json) return;
        root = [NSJSONSerialization JSONObjectWithData:json options:0];
    }
    if (!root) return;
    CTXRec *c = ctxrec(self);
    NSArray *ents = [root allKeysArray];
    for (int ei = 0; ei < [ents count]; ei++) {
        id en = [ents objectAt:ei];
        NSArray *arr = [root objectForKey:en];
        for (int ai = 0; ai < [arr count]; ai++) {
            NSDictionary *d = [arr objectAt:ai];
            NSManagedObject *o = [[NSManagedObject alloc] initWithEntityName:en];
            NSArray *keys = [d allKeysArray];
            for (int ki = 0; ki < [keys count]; ki++) {
                id k = [keys objectAt:ki];
                [o setValue:[d objectForKey:k] forKey:k];
            }
            morec(o)->ctx = self;
            [c->reg addObject:o];
        }
    }
    c->dirty = NO;
}
- (void)rollback {
    CTXRec *c = ctxrec(self);
    for (NSManagedObject *o in [c->ins copy]) { morec(o)->ctx = nil; [c->reg removeObject:o]; }
    [c->ins removeAllObjects]; [c->del removeAllObjects]; c->dirty = NO;
}
- (NSArray *)executeFetchRequest:(NSFetchRequest *)request error:(NSError **)error {
    NSMutableArray *out = [NSMutableArray array];
    CTXRec *c = ctxrec(self);
    NSString *en = [request entityName];
    NSPredicate *pred = [request predicate];
    NSUInteger limit = [request fetchLimit];
    for (NSManagedObject *o in [c->reg copy]) {
        if (en && ![[o entityName] isEqualToString:en]) continue;
        if (pred && ![pred evaluateWithObject:o]) continue;
        [out addObject:o];
        if (limit > 0 && out.count >= limit) break;
    }
    return out;
}
- (NSUInteger)countForFetchRequest:(NSFetchRequest *)request error:(NSError **)error {
    return [[self executeFetchRequest:request error:error] count];
}
- (void)reset {
    CTXRec *c = ctxrec(self);
    [c->reg removeAllObjects]; [c->ins removeAllObjects]; [c->del removeAllObjects]; c->dirty = NO;
}
@end
