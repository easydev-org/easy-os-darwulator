#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
extern void *dw_host_dlopen(const char *name, int flags);
extern void *dw_host_dlsym(void *handle, const char *name);

#define MAXOBJ 256
typedef struct { id obj; NSString *name; NSString *ename; NSMutableDictionary *vals; id oid; id ctx; BOOL opt; long long oidnum;
               id destEntity; id inverse; int toMany; int ordered; int maxCount; int minCount; int deleteRule; } MORec;
static MORec gMO[MAXOBJ]; static int gMON;
static long long gNextOid = 1;
static MORec *morec(id o) { for (int i = 0; i < gMON; i++) if (gMO[i].obj == o) return &gMO[i]; if (gMON < MAXOBJ) { MORec *r = &gMO[gMON++]; memset(r, 0, sizeof(*r)); r->obj = o; r->opt = YES; return r; } return &gMO[0]; }

typedef struct { id obj; NSMutableArray *reg; NSMutableArray *ins; NSMutableArray *del; BOOL dirty; id coord; } CTXRec;
static CTXRec gCTX[MAXOBJ]; static int gCTXN;
static CTXRec *ctxrec(id o) { for (int i = 0; i < gCTXN; i++) if (gCTX[i].obj == o) return &gCTX[i]; if (gCTXN < MAXOBJ) { CTXRec *r = &gCTX[gCTXN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->reg = [NSMutableArray array]; r->ins = [NSMutableArray array]; r->del = [NSMutableArray array]; return r; } return &gCTX[0]; }

typedef struct { id obj; id model; NSMutableArray *stores; NSString *url; } PSCRec;
static PSCRec gPSC[MAXOBJ]; static int gPSCN;
static PSCRec *pscrec(id o) { for (int i = 0; i < gPSCN; i++) if (gPSC[i].obj == o) return &gPSC[i]; if (gPSCN < MAXOBJ) { PSCRec *r = &gPSC[gPSCN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->stores = [NSMutableArray array]; return r; } return &gPSC[0]; }

typedef struct { id obj; NSArray *entities; } MOMRec;
static long long dw_atoll(const char *p) {
    if (!p) return 0;
    while (*p == ' ' || *p == '\t') p++;
    int neg = 0;
    if (*p == '-') { neg = 1; p++; } else if (*p == '+') p++;
    long long v = 0;
    while (*p >= '0' && *p <= '9') { v = v * 10 + (*p - '0'); p++; }
    return neg ? -v : v;
}
static double dw_atof(const char *p) {
    if (!p) return 0;
    while (*p == ' ' || *p == '\t') p++;
    int neg = 0;
    if (*p == '-') { neg = 1; p++; } else if (*p == '+') p++;
    double v = 0;
    while (*p >= '0' && *p <= '9') { v = v * 10 + (*p - '0'); p++; }
    if (*p == '.') { p++; double f = 0, sc = 1; while (*p >= '0' && *p <= '9') { f = f * 10 + (*p - '0'); sc *= 10; p++; } v += f / sc; }
    return neg ? -v : v;
}

typedef struct { id obj; NSString *name; NSMutableArray *attrs; } MOMEntRec;
static MOMEntRec gMOMEnt[MAXOBJ]; static int gMOMEntN;
static MOMEntRec *momentrec(id o) { for (int i = 0; i < gMOMEntN; i++) if (gMOMEnt[i].obj == o) return &gMOMEnt[i]; if (gMOMEntN < MAXOBJ) { MOMEntRec *r = &gMOMEnt[gMOMEntN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->attrs = [NSMutableArray array]; return r; } return &gMOMEnt[0]; }

static MOMRec gMOM[MAXOBJ]; static int gMOMN;
static MOMRec *momrec(id o) { for (int i = 0; i < gMOMN; i++) if (gMOM[i].obj == o) return &gMOM[i]; if (gMOMN < MAXOBJ) { MOMRec *r = &gMOM[gMOMN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->entities = [NSArray array]; return r; } return &gMOM[0]; }

typedef struct { id obj; NSString *ename; id pred; NSUInteger limit; NSArray *sorts; NSUInteger offset; } FRRec;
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
- (NSAttributeType)attributeType { return (NSAttributeType)morec(self)->oidnum; }
- (void)setAttributeType:(NSAttributeType)t { morec(self)->oidnum = (long long)t; }
@end
@implementation NSRelationshipDescription
- (instancetype)init { self = [super init]; if (self) morec(self)->maxCount = 1; return self; }
- (NSEntityDescription *)destinationEntity { return morec(self)->destEntity; }
- (void)setDestinationEntity:(NSEntityDescription *)e { morec(self)->destEntity = e; }
- (NSRelationshipDescription *)inverseRelationship { return morec(self)->inverse; }
- (void)setInverseRelationship:(NSRelationshipDescription *)r { morec(self)->inverse = r; }
// Apple: to-many is derived from maxCount (maxCount != 1 → to-many); maxCount 0
// means "undefined" which is also treated as to-many.
- (BOOL)isToMany { return (morec(self)->toMany || morec(self)->maxCount != 1) ? YES : NO; }
- (void)setToMany:(BOOL)b { morec(self)->toMany = b ? 1 : 0; }
- (BOOL)isOrdered { return morec(self)->ordered ? YES : NO; }
- (void)setOrdered:(BOOL)b { morec(self)->ordered = b ? 1 : 0; }
- (NSUInteger)maxCount { return (NSUInteger)morec(self)->maxCount; }
- (void)setMaxCount:(NSUInteger)c { morec(self)->maxCount = (int)c; }
- (NSUInteger)minCount { return (NSUInteger)morec(self)->minCount; }
- (void)setMinCount:(NSUInteger)c { morec(self)->minCount = (int)c; }
- (NSDeleteRule)deleteRule { return (NSDeleteRule)morec(self)->deleteRule; }
- (void)setDeleteRule:(NSDeleteRule)r { morec(self)->deleteRule = (int)r; }
- (NSData *)versionHash { return nil; }
@end

@implementation NSEntityDescription
- (instancetype)init {
    self = [super init];
    if (self) { morec(self); momentrec(self); }
    return self;
}
- (NSString *)name { return morec(self)->name; }
- (void)setName:(NSString *)n { morec(self)->name = n; }
- (NSString *)managedObjectClassName { return morec(self)->ename ?: @"NSManagedObject"; }
- (void)setManagedObjectClassName:(NSString *)c { morec(self)->ename = c; }
- (NSArray *)properties { return [momentrec(self)->attrs copy]; }
- (void)setProperties:(NSArray *)p { momentrec(self)->attrs = [p mutableCopy]; }
- (NSDictionary *)propertiesByName {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    for (NSPropertyDescription *p in momentrec(self)->attrs) if ([p name]) [d setObject:p forKey:[p name]];
    return d;
}
- (NSDictionary *)attributesByName {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    for (NSPropertyDescription *p in momentrec(self)->attrs) {
        if ([p isKindOfClass:[NSAttributeDescription class]] && [p name]) [d setObject:p forKey:[p name]];
    }
    return d;
}
- (NSDictionary *)relationshipsByName {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    for (NSPropertyDescription *p in momentrec(self)->attrs) {
        if ([p isKindOfClass:[NSRelationshipDescription class]] && [p name]) [d setObject:p forKey:[p name]];
    }
    return d;
}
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
        r->oidnum = gNextOid++;
        r->oid = [[NSManagedObjectID alloc] initWithEntityName:name objectNumber:(NSInteger)r->oidnum];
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
- (NSEntityDescription *)entity { return nil; }
- (BOOL)isDeleted { return NO; }
- (void)setValue:(id)value forKeyPath:(NSString *)keyPath { [self setValue:value forKey:keyPath]; }
- (id)valueForKeyPath:(NSString *)keyPath { return [self valueForKey:keyPath]; }
- (void)setPrimitiveValue:(id)value forKey:(NSString *)key { [self setValue:value forKey:key]; }
- (id)primitiveValueForKey:(NSString *)key { return [self valueForKey:key]; }
- (NSManagedObjectContext *)managedObjectContext { return morec(self)->ctx; }
@end

static int dw_cmp_values(id a, id b) {
    if (a == b) return 0;
    if (!a) return -1;
    if (!b) return 1;
    if ([a isKindOfClass:[NSNumber class]] && [b isKindOfClass:[NSNumber class]]) {
        long long x = [a longLongValue], y = [b longLongValue];
        return x < y ? -1 : (x > y ? 1 : 0);
    }
    const char *sa = [a isKindOfClass:[NSString class]] ? [a UTF8String] : NULL;
    const char *sb = [b isKindOfClass:[NSString class]] ? [b UTF8String] : NULL;
    if (sa && sb) return strcmp(sa, sb);
    return 0;
}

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
        if (pc) r->url = [NSString stringWithUTF8String:pc];
    }
    return s;
}
- (BOOL)destroyPersistentStoreAtURL:(NSURL *)url ofType:(NSString *)type options:(NSDictionary *)opts error:(NSError **)error { return YES; }
- (void)addPersistentStoreWithDescription:(NSPersistentStoreDescription *)desc completionHandler:(void (^)(NSPersistentStoreDescription *, NSError *))block {
    NSError *err = nil;
    [self addPersistentStoreWithType:desc.type ?: NSSQLiteStoreType configuration:nil URL:desc.URL options:nil error:&err];
    if (block) block(desc, err);
}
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
- (NSArray *)sortDescriptors { return frrec(self)->sorts; }
- (void)setSortDescriptors:(NSArray *)s { frrec(self)->sorts = [s copy]; }
- (NSUInteger)fetchOffset { return frrec(self)->offset; }
- (void)setFetchOffset:(NSUInteger)n { frrec(self)->offset = n; }
- (NSFetchRequestResultType)resultType { return 0; }
- (void)setResultType:(NSFetchRequestResultType)t {}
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
// entity, columns named/typed from the model's schema (NSAttributeDescription
// attributeType) or inferred from values, rows keyed by _dw_id (the managed
// object's persistent id).  Existing _dw_id rows are updated and rows whose
// objects were deleted are removed.  Returns an NSString* error message or
// nil on success (the caller flips it into **error on failure).
static void dw_sql_quote_ident(NSMutableString *out, NSString *s);
static void dw_sql_quote_str(NSMutableString *out, NSString *s) {
    [out appendString:@"'"];
    const char *p = [s UTF8String];
    if (p) for (; *p; p++) { if (*p == '\'') [out appendString:@"''"]; else { char b[2] = {*p, 0}; [out appendString:[NSString stringWithUTF8String:b]]; } }
    [out appendString:@"'"];
}
static BOOL dw_is_int_type(NSAttributeType t) {
    return t == NSInteger16AttributeType || t == NSInteger32AttributeType || t == NSInteger64AttributeType ||
           t == NSBooleanAttributeType;
}
static NSString *dw_sqlite_save(NSString *path, NSDictionary *root, NSManagedObjectModel *model) {
    int (*open_fn)(const char *, void **) = dw_sql_sym("sqlite3_open");
    int (*exec_fn)(void *, const char *, void *, void *, char **) = dw_sql_sym("sqlite3_exec");
    int (*close_fn)(void *) = dw_sql_sym("sqlite3_close");
    void (*free_fn)(void *) = dw_sql_sym("sqlite3_free");
    if (!open_fn || !exec_fn) return @"libsqlite3 unavailable";
    void *db = NULL;
    if (open_fn([path UTF8String], &db) != 0) return @"sqlite3_open failed";
    char *err = NULL;
    exec_fn(db, "PRAGMA busy_timeout=3000", NULL, NULL, &err);
    if (err) { free_fn(err); err = NULL; }
    // schema metadata table
    exec_fn(db, "CREATE TABLE IF NOT EXISTS _dw_entities (name TEXT PRIMARY KEY, attrs TEXT)", NULL, NULL, &err);
    if (err) { free_fn(err); err = NULL; }
    // On a brand-new database (no _dw_entities rows yet) start from an empty
    // graph so entities not present in this context's registered objects do
    // not keep stale rows from a previous save into the same file.
    {
        int haveSchema = 0;
        void *st = NULL;
        void *(*prep_fn)(void *, const char *, int, void **, const char **) = dw_sql_sym("sqlite3_prepare_v2");
        int (*step_fn)(void *) = dw_sql_sym("sqlite3_step");
        void (*final_fn)(void *) = dw_sql_sym("sqlite3_finalize");
        if (prep_fn && prep_fn(db, "SELECT count(*) FROM _dw_entities", -1, &st, NULL) == 0) {
            if (step_fn && step_fn(st) == 100) haveSchema = 1;
            if (final_fn) final_fn(st);
        }
        if (!haveSchema) {
            NSArray *all = [root allKeysArray];
            for (int i = 0; i < [all count]; i++) {
                NSMutableString *dq = [[NSMutableString alloc] init];
                [dq appendString:@"DELETE FROM "];
                dw_sql_quote_ident(dq, [all objectAt:i]);
                exec_fn(db, [dq UTF8String], NULL, NULL, &err);
                if (err) { free_fn(err); err = NULL; }
            }
        }
    }
    NSArray *ents = [root allKeysArray];
    for (int ei = 0; ei < [ents count]; ei++) {
        NSString *en = [ents objectAt:ei];
        NSArray *rows = [root objectForKey:en];
        NSEntityDescription *ent = model ? [model entityNamed:en] : nil;
        NSDictionary *attrTypes = ent ? [ent attributesByName] : nil;
        // Collect column names (model attributes first, in order, then values).
        NSMutableArray *cols = [NSMutableArray array];
        NSMutableArray *types = [NSMutableArray array];
        if (ent) {
            for (NSPropertyDescription *p in [ent properties]) {
                if (![p isKindOfClass:[NSAttributeDescription class]] || ![p name]) continue;
                if ([p.name isEqualToString:@"_dw_id"]) continue;
                BOOL dup = NO;
                for (int di = 0; di < (int)[cols count]; di++) if ([[cols objectAt:di] isEqualToString:p.name]) { dup = YES; break; }
                if (dup) continue;
                [cols addObject:p.name];
                [types addObject:@(((NSAttributeDescription *)p).attributeType)];
            }
        }
        for (int ri = 0; ri < [rows count]; ri++) {
            NSDictionary *d = [rows objectAt:ri];
            NSArray *ks = [d allKeysArray];
            for (int ki = 0; ki < [ks count]; ki++) {
                id k = [ks objectAt:ki];
                if ([k isEqualToString:@"_dw_id"]) continue;
                BOOL dup = NO;
                for (int di = 0; di < (int)[cols count]; di++) if ([[cols objectAt:di] isEqualToString:k]) { dup = YES; break; }
                if (dup) continue;
                id v = [d objectForKey:k];
                NSAttributeType t = (NSAttributeType)0;
                if ([v isKindOfClass:[NSNumber class]]) t = NSInteger64AttributeType;
                else if ([v isKindOfClass:[NSString class]]) t = NSStringAttributeType;
                [cols addObject:k];
                [types addObject:@(t)];
            }
        }
        NSMutableString *q = [[NSMutableString alloc] init];
        [q appendString:@"CREATE TABLE IF NOT EXISTS "];
        dw_sql_quote_ident(q, en);
        [q appendString:@" (_dw_id INTEGER PRIMARY KEY AUTOINCREMENT"];
        for (int ci = 0; ci < [cols count]; ci++) {
            NSAttributeType t = (NSAttributeType)[[types objectAt:ci] longLongValue];
            if (t == (NSAttributeType)0) t = (NSAttributeType)NSStringAttributeType;
            [q appendString:@", "];
            dw_sql_quote_ident(q, [cols objectAt:ci]);
            if (dw_is_int_type(t)) [q appendString:@" INTEGER"];
            else if (t == NSDoubleAttributeType || t == NSFloatAttributeType) [q appendString:@" REAL"];
            else [q appendString:@" TEXT"];
        }
        [q appendString:@")"];
        exec_fn(db, [q UTF8String], NULL, NULL, &err);
        if (err) { free_fn(err); err = NULL; }
        // record the schema in _dw_entities (for introspection / migrations)
        NSArray *existing = nil;
        {
            void *st = NULL;
            void *(*prep_fn)(void *, const char *, int, void **, const char **) = dw_sql_sym("sqlite3_prepare_v2");
            int (*step_fn)(void *) = dw_sql_sym("sqlite3_step");
            const unsigned char *(*ctext_fn)(void *, int) = dw_sql_sym("sqlite3_column_text");
            void (*final_fn)(void *) = dw_sql_sym("sqlite3_finalize");
            NSMutableString *sq = [[NSMutableString alloc] init];
            [sq appendString:@"SELECT attrs FROM _dw_entities WHERE name="];
            dw_sql_quote_str(sq, en);
            if (prep_fn && prep_fn(db, [sq UTF8String], -1, &st, NULL) == 0) {
                if (step_fn && step_fn(st) == 100) {
                    const unsigned char *t = ctext_fn ? ctext_fn(st, 0) : NULL;
                    if (t) {
                        existing = [NSMutableArray array];
                        const char *p = (const char *)t;
                        while (*p) {
                            const char *c = strchr(p, ',');
                            size_t n = c ? (size_t)(c - p) : strlen(p);
                            char buf[256];
                            if (n >= sizeof buf) n = sizeof buf - 1;
                            memcpy(buf, p, n); buf[n] = 0;
                            if (n > 0) [(NSMutableArray *)existing addObject:[NSString stringWithUTF8String:buf]];
                            p = c ? c + 1 : p + n;
                        }
                    }
                }
                if (final_fn) final_fn(st);
            }
        }
        if (existing) {
            // New attribute not present in the table yet: ALTER TABLE ADD COLUMN.
            for (int ci = 0; ci < [cols count]; ci++) {
                NSString *cname = [cols objectAt:ci];
                if ([cname isEqualToString:@"_dw_id"] || [existing containsObject:cname]) continue;
                NSAttributeType t = (NSAttributeType)[[types objectAt:ci] longLongValue];
                if (t == (NSAttributeType)0) t = (NSAttributeType)NSStringAttributeType;
                NSMutableString *aq = [[NSMutableString alloc] init];
                [aq appendString:@"ALTER TABLE "];
                dw_sql_quote_ident(aq, en);
                [aq appendString:@" ADD COLUMN "];
                dw_sql_quote_ident(aq, cname);
                if (dw_is_int_type(t)) [aq appendString:@" INTEGER"];
                else if (t == NSDoubleAttributeType || t == NSFloatAttributeType) [aq appendString:@" REAL"];
                else [aq appendString:@" TEXT"];
                exec_fn(db, [aq UTF8String], NULL, NULL, &err);
                if (err) { free_fn(err); err = NULL; }
            }
        }
        NSMutableString *meta = [[NSMutableString alloc] init];
        for (int ci = 0; ci < [cols count]; ci++) { if (ci) [meta appendString:@","]; [meta appendString:[cols objectAt:ci]]; }
        NSMutableString *mq = [[NSMutableString alloc] init];
        [mq appendString:@"INSERT OR REPLACE INTO _dw_entities (name, attrs) VALUES ("];
        dw_sql_quote_str(mq, en);
        [mq appendString:@", "];
        dw_sql_quote_str(mq, meta);
        [mq appendString:@")"];
        exec_fn(db, [mq UTF8String], NULL, NULL, &err);
        if (err) { free_fn(err); err = NULL; }

        // Replace the rows of entities present in this context's graph.
        NSMutableString *cq = [[NSMutableString alloc] init];
        [cq appendString:@"DELETE FROM "];
        dw_sql_quote_ident(cq, en);
        exec_fn(db, [cq UTF8String], NULL, NULL, &err);
        if (err) { free_fn(err); err = NULL; }
        for (int ri = 0; ri < [rows count]; ri++) {
            NSDictionary *d = [rows objectAt:ri];
            NSMutableString *iq = [[NSMutableString alloc] init];
            [iq appendString:@"INSERT INTO "];
            dw_sql_quote_ident(iq, en);
            [iq appendString:@" (_dw_id,"];
            for (int ci = 0; ci < [cols count]; ci++) { if (ci) [iq appendString:@","]; dw_sql_quote_ident(iq, [cols objectAt:ci]); }
            [iq appendString:@") VALUES ("];
            id rowid = [d objectForKey:@"_dw_id"];
            if (rowid) { char nb[32]; snprintf(nb, sizeof nb, "%lld", (long long)[rowid longLongValue]); [iq appendString:[NSString stringWithUTF8String:nb]]; } else [iq appendString:@"NULL"];
            for (int ci = 0; ci < [cols count]; ci++) {
                [iq appendString:@","];
                id v = [d objectForKey:[cols objectAt:ci]];
                if ([v isKindOfClass:[NSNumber class]]) {
                    char nb[64];
                    if ([v longLongValue] < 9007199254740992LL) snprintf(nb, sizeof nb, "%lld", (long long)[v longLongValue]);
                    else snprintf(nb, sizeof nb, "%.17g", [v doubleValue]);
                    [iq appendString:[NSString stringWithUTF8String:nb]];
                } else if ([v isKindOfClass:[NSString class]]) {
                    dw_sql_quote_str(iq, v);
                } else [iq appendString:@"NULL"];
            }
            [iq appendString:@")"];
            exec_fn(db, [iq UTF8String], NULL, NULL, &err);
            if (err) {
                NSString *msg = [NSString stringWithUTF8String:err];
                free_fn(err); err = NULL;
                close_fn(db);
                return msg ?: @"sqlite insert failed";
            }
        }
    }
    close_fn(db);
    return nil;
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
    if (prep_fn(db, "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE '_dw_%'", -1, &st, NULL) != 0) { close_fn(db); return nil; }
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
            [d setObject:[NSNumber numberWithLongLong:(long long)m->oidnum] forKey:@"_dw_id"];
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
        id model = c->coord ? pscrec(c->coord)->model : nil;
        // Prefer a real SQLite database (host libsqlite3 via dlopen); if
        // libsqlite3 is unavailable fall back to the JSON store file.
        if (dw_sql_sym("sqlite3_open") != NULL) {
            NSString *msg = dw_sqlite_save(path, root, model);
            if (msg) {
                if (error) {
                    NSMutableDictionary *ui = [NSMutableDictionary dictionary];
                    [ui setObject:[NSString stringWithUTF8String:[msg UTF8String]] forKey:@"NSLocalizedDescription"];
                    *error = [[NSError alloc] initWithDomain:@"NSSQLiteErrorDomain" code:134060 userInfo:ui];
                }
                return NO;
            }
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
    id model = nil;
    {
        id coord = ctxrec(self)->coord;
        model = coord ? pscrec(coord)->model : nil;
    }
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
                id v = [d objectForKey:k];
                [o setValue:v forKey:k];
            }
            // SQLite text columns come back as strings: coerce numeric-looking
            // values using the model's attribute types.
            if (model) {
                NSEntityDescription *ent = [model entityNamed:en];
                NSDictionary *attrs = ent ? [ent attributesByName] : nil;
                if (attrs) {
                    for (NSString *an in attrs) {
                        NSAttributeDescription *ad = [attrs objectForKey:an];
                        id v = [o valueForKey:an];
                        if (!v || ![v isKindOfClass:[NSString class]]) continue;
                        NSAttributeType t = ad.attributeType;
                        if (dw_is_int_type(t)) {
                            [o setValue:[NSNumber numberWithLongLong:dw_atoll([v UTF8String])] forKey:an];
                        } else if (t == NSDoubleAttributeType || t == NSFloatAttributeType) {
                            [o setValue:[NSNumber numberWithDouble:dw_atof([v UTF8String])] forKey:an];
                        }
                    }
                }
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
    }
    NSArray *sorts = [request sortDescriptors];
    if (sorts && sorts.count > 0) {
        // Apply sort descriptors in order (stable insertion sort; last
        // descriptor first per NSSortDescriptor semantics).
        for (int si = (int)sorts.count - 1; si >= 0; si--) {
            NSSortDescriptor *sd = [sorts objectAt:si];
            NSString *key = [sd key];
            BOOL asc = [sd ascending];
            NSMutableArray *sorted = [NSMutableArray array];
            for (int i = 0; i < (int)out.count; i++) {
                NSManagedObject *cur = [out objectAt:i];
                id cv = [cur valueForKey:key];
                int pos = (int)sorted.count;
                while (pos > 0) {
                    NSManagedObject *prev = [sorted objectAt:pos - 1];
                    int r = dw_cmp_values([prev valueForKey:key], cv);
                    if (asc ? (r > 0) : (r < 0)) pos--; else break;
                }
                NSMutableArray *rebuilt = [NSMutableArray array];
                for (int k = 0; k < pos; k++) [rebuilt addObject:[sorted objectAt:k]];
                [rebuilt addObject:cur];
                for (int k = pos; k < (int)sorted.count; k++) [rebuilt addObject:[sorted objectAt:k]];
                sorted = rebuilt;
            }
            out = sorted;
        }
    }
    NSUInteger offset = [request fetchOffset];
    if (offset > 0) {
        NSMutableArray *sub = [NSMutableArray array];
        for (NSUInteger i = offset; i < out.count; i++) [sub addObject:[out objectAt:(int)i]];
        out = sub;
    }
    if (limit > 0 && out.count > limit) {
        NSMutableArray *sub = [NSMutableArray array];
        for (NSUInteger i = 0; i < limit; i++) [sub addObject:[out objectAt:(int)i]];
        out = sub;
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

// ---- NSPersistentContainer (macOS 10.12 convenience stack) ----------------
typedef struct { id obj; NSString *name; NSManagedObjectModel *model; NSPersistentStoreCoordinator *coord; NSManagedObjectContext *view; NSArray *descs; NSString *storePath; } PCContainerRec;
static PCContainerRec gPC[MAXOBJ]; static int gPCN;
static PCContainerRec *pcrec(id o) { for (int i = 0; i < gPCN; i++) if (gPC[i].obj == o) return &gPC[i]; if (gPCN < MAXOBJ) { PCContainerRec *r = &gPC[gPCN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->descs = [NSArray array]; return r; } return &gPC[0]; }

typedef struct { id obj; NSString *type; NSURL *url; NSDictionary *options; NSString *configuration; } PSDRec;
static PSDRec gPSD[MAXOBJ]; static int gPSDN;
static PSDRec *psdrec(id o) { for (int i = 0; i < gPSDN; i++) if (gPSD[i].obj == o) return &gPSD[i]; if (gPSDN < MAXOBJ) { PSDRec *r = &gPSD[gPSDN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->type = NSSQLiteStoreType; r->options = [NSDictionary dictionary]; return r; } return &gPSD[0]; }
@implementation NSPersistentStoreDescription
- (instancetype)init { self = [super init]; if (self) psdrec(self); return self; }
- (instancetype)initWithURL:(NSURL *)url { self = [self init]; if (self) psdrec(self)->url = url; return self; }
+ (instancetype)persistentStoreDescriptionWithURL:(NSURL *)url { return [[self alloc] initWithURL:url]; }
- (NSString *)type { return psdrec(self)->type; }
- (void)setType:(NSString *)t { psdrec(self)->type = [t copy]; }
- (NSURL *)URL { return psdrec(self)->url; }
- (void)setURL:(NSURL *)u { psdrec(self)->url = u; }
- (NSString *)configuration { return psdrec(self)->configuration; }
- (void)setConfiguration:(NSString *)c { psdrec(self)->configuration = [c copy]; }
- (NSDictionary *)options { return psdrec(self)->options; }
- (void)setOption:(NSObject *)opt forKey:(NSString *)key { if (opt && key) [(NSMutableDictionary *)psdrec(self)->options setObject:opt forKey:key]; }
@end

@implementation NSPersistentContainer
+ (NSString *)defaultDirectoryURLPath { return @"Library/Application Support"; }
+ (NSURL *)defaultDirectoryURL { return [NSURL fileURLWithPath:@"Library/Application Support"]; }
+ (instancetype)persistentContainerWithName:(NSString *)name { return [[self alloc] initWithName:name]; }
+ (instancetype)persistentContainerWithName:(NSString *)name managedObjectModel:(NSManagedObjectModel *)model { return [[self alloc] initWithName:name managedObjectModel:model]; }
- (instancetype)init { return [self initWithName:@"Model"]; }
- (instancetype)initWithName:(NSString *)name {
    NSManagedObjectModel *m = [[NSManagedObjectModel alloc] init];
    return [self initWithName:name managedObjectModel:m];
}
- (instancetype)initWithName:(NSString *)name managedObjectModel:(NSManagedObjectModel *)model {
    self = [super init];
    if (self) {
        PCContainerRec *r = pcrec(self);
        r->name = [name copy];
        r->model = model ?: [[NSManagedObjectModel alloc] init];
        r->coord = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:r->model];
        r->view = [[NSManagedObjectContext alloc] initWithConcurrencyType:0];
        r->view.persistentStoreCoordinator = r->coord;
        // default store URL: <DW_CD_STORE_DIR or TMPDIR>/<name>.sqlite
        const char *dir = getenv("DW_CD_STORE_DIR");
        if (!dir || !*dir) dir = getenv("TMPDIR");
        if (!dir || !*dir) dir = "/tmp";
        char pbuf[1200];
        snprintf(pbuf, sizeof pbuf, "%s/%s.sqlite", dir, [[name description] UTF8String] ?: "Model");
        r->storePath = [NSString stringWithUTF8String:pbuf];
        NSPersistentStoreDescription *sd = [NSPersistentStoreDescription persistentStoreDescriptionWithURL:[NSURL fileURLWithPath:r->storePath]];
        r->descs = [NSArray arrayWithObject:sd];
    }
    return self;
}
- (NSString *)name { return pcrec(self)->name; }
- (NSManagedObjectModel *)managedObjectModel { return pcrec(self)->model; }
- (NSPersistentStoreCoordinator *)persistentStoreCoordinator { return pcrec(self)->coord; }
- (NSManagedObjectContext *)viewContext { return pcrec(self)->view; }
- (NSArray *)persistentStoreDescriptions { return pcrec(self)->descs; }
- (void)setPersistentStoreDescriptions:(NSArray *)d { pcrec(self)->descs = [d copy]; }
- (void)loadPersistentStoresWithCompletionHandler:(void (^)(NSPersistentStoreDescription *, NSError *))block {
    PCContainerRec *r = pcrec(self);
    for (NSPersistentStoreDescription *sd in r->descs) {
        NSError *err = nil;
        [r->coord addPersistentStoreWithType:sd.type ?: NSSQLiteStoreType configuration:nil URL:sd.URL options:nil error:&err];
        if (block) block(sd, err);
    }
}
- (NSManagedObjectContext *)newBackgroundContext {
    PCContainerRec *r = pcrec(self);
    NSManagedObjectContext *c = [[NSManagedObjectContext alloc] initWithConcurrencyType:1];
    c.persistentStoreCoordinator = r->coord;
    return c;
}
- (void)performBackgroundTask:(void (^)(NSManagedObjectContext *))block {
    NSManagedObjectContext *c = [self newBackgroundContext];
    if (block) block(c);
    [c save:NULL];
}
@end

@implementation NSManagedObjectContext (DWContainer)
- (void)performBlock:(void (^)(void))block { if (block) block(); }
- (void)performBlockAndWait:(void (^)(void))block { if (block) block(); }
- (BOOL)obtainPermanentIDsForObjects:(NSArray *)objects error:(NSError **)error { return YES; }
- (NSManagedObject *)objectWithID:(NSManagedObjectID *)oid { return nil; }
- (NSManagedObject *)existingObjectWithID:(NSManagedObjectID *)oid error:(NSError **)error { return nil; }
@end
