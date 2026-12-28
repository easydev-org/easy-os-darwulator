#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdlib.h>
#include <string.h>

#define MAXOBJ 256
typedef struct { id obj; NSString *name; NSString *ename; NSMutableDictionary *vals; id oid; id ctx; BOOL opt; } MORec;
static MORec gMO[MAXOBJ]; static int gMON;
static MORec *morec(id o) { for (int i = 0; i < gMON; i++) if (gMO[i].obj == o) return &gMO[i]; if (gMON < MAXOBJ) { MORec *r = &gMO[gMON++]; memset(r, 0, sizeof(*r)); r->obj = o; r->opt = YES; return r; } return &gMO[0]; }

typedef struct { id obj; NSMutableArray *reg; NSMutableArray *ins; NSMutableArray *del; BOOL dirty; } CTXRec;
static CTXRec gCTX[MAXOBJ]; static int gCTXN;
static CTXRec *ctxrec(id o) { for (int i = 0; i < gCTXN; i++) if (gCTX[i].obj == o) return &gCTX[i]; if (gCTXN < MAXOBJ) { CTXRec *r = &gCTX[gCTXN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->reg = [NSMutableArray array]; r->ins = [NSMutableArray array]; r->del = [NSMutableArray array]; return r; } return &gCTX[0]; }

typedef struct { id obj; id model; NSMutableArray *stores; } PSCRec;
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
    [pscrec(self)->stores addObject:s];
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

@implementation NSManagedObjectContext
- (instancetype)init { return [self initWithConcurrencyType:0]; }
- (instancetype)initWithConcurrencyType:(NSManagedObjectContextConcurrencyType)ct {
    self = [super init];
    if (self) ctxrec(self);
    return self;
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
- (BOOL)save:(NSError **)error {
    CTXRec *c = ctxrec(self);
    [c->ins removeAllObjects]; [c->del removeAllObjects]; c->dirty = NO;
    return YES;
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
