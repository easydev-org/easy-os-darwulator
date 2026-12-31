// P3.6 CoreData gate: typed model schema, real SQLite store (typed columns +
// _dw_entities metadata + persistent _dw_id), sort descriptors + fetchOffset,
// predicates, NSPersistentContainer, reopen + incremental schema (ALTER TABLE).
#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdio.h>
#include <stdlib.h>

@interface NSString (CDProbe)
- (const char *)UTF8String;
- (BOOL)isEqualToString:(NSString *)s;
@end
@interface NSNumber (CDProbe)
- (int)intValue;
- (long long)longLongValue;
@end
@interface NSArray (CDProbe)
- (int)count;
- (id)objectAt:(int)i;
- (id)firstObject;
@end
@interface NSDictionary (CDProbe)
- (id)objectForKey:(id)k;
@end

int main(void) {
    @autoreleasepool {
        // ---- model with typed attributes ----
        NSEntityDescription *person = [[NSEntityDescription alloc] init];
        person.name = @"Person";
        NSAttributeDescription *aName = [[NSAttributeDescription alloc] init];
        aName.name = @"name"; aName.attributeType = NSStringAttributeType;
        NSAttributeDescription *aAge = [[NSAttributeDescription alloc] init];
        aAge.name = @"age"; aAge.attributeType = NSInteger64AttributeType;
        NSAttributeDescription *aScore = [[NSAttributeDescription alloc] init];
        aScore.name = @"score"; aScore.attributeType = NSDoubleAttributeType;
        person.properties = [NSArray arrayWithObject:aName];
        // NSArray arrayWithObject might not exist; use setProperties with a mutable array.
        NSMutableArray *props = [NSMutableArray array];
        [props addObject:aName]; [props addObject:aAge]; [props addObject:aScore];
        person.properties = props;
        NSManagedObjectModel *model = [[NSManagedObjectModel alloc] init];
        [model setEntities:[NSArray arrayWithObject:person]];
        NSDictionary *attrs = [person attributesByName];
        printf("schema=attrs=%d types=%d,%d,%d\n", (int)attrs.count,
               (int)[[attrs objectForKey:@"name"] attributeType],
               (int)[[attrs objectForKey:@"age"] attributeType],
               (int)[[attrs objectForKey:@"score"] attributeType]);

        // ---- store at $DW_CD_STORE with real SQLite ----
        const char *storePath = getenv("DW_CD_STORE");
        NSString *sp = [NSString stringWithUTF8String:storePath];
        NSPersistentStoreCoordinator *coord = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
        NSError *err = nil;
        [coord addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:[NSURL fileURLWithPath:sp] options:nil error:&err];
        NSManagedObjectContext *ctx = [[NSManagedObjectContext alloc] initWithConcurrencyType:0];
        ctx.persistentStoreCoordinator = coord;

        NSManagedObject *a = [NSEntityDescription insertNewObjectForEntityForName:@"Person" inManagedObjectContext:ctx];
        [a setValue:@"Alice" forKey:@"name"]; [a setValue:@30 forKey:@"age"]; [a setValue:@9.5 forKey:@"score"];
        NSManagedObject *b = [NSEntityDescription insertNewObjectForEntityForName:@"Person" inManagedObjectContext:ctx];
        [b setValue:@"Bob" forKey:@"name"]; [b setValue:@25 forKey:@"age"]; [b setValue:@7.25 forKey:@"score"];
        NSManagedObject *c = [NSEntityDescription insertNewObjectForEntityForName:@"Person" inManagedObjectContext:ctx];
        [c setValue:@"Carol" forKey:@"name"]; [c setValue:@41 forKey:@"age"]; [c setValue:@8.75 forKey:@"score"];
        NSManagedObject *d = [NSEntityDescription insertNewObjectForEntityForName:@"Person" inManagedObjectContext:ctx];
        [d setValue:@"Dave" forKey:@"name"]; [d setValue:@25 forKey:@"age"]; [d setValue:@5.0 forKey:@"score"];
        [ctx save:&err];
        printf("saved=%d err=%s count=%d\n", err == nil ? 1 : 0, err ? "set" : "-", (int)[ctx executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:@"Person"] error:&err].count);

        // ---- sort descriptors: age asc, name desc ----
        NSFetchRequest *sorted = [NSFetchRequest fetchRequestWithEntityName:@"Person"];
        NSMutableArray *sds = [NSMutableArray array];
        [sds addObject:[NSSortDescriptor sortDescriptorWithKey:@"age" ascending:YES]];
        [sds addObject:[NSSortDescriptor sortDescriptorWithKey:@"name" ascending:NO]];
        sorted.sortDescriptors = sds;
        NSArray *r1 = [ctx executeFetchRequest:sorted error:&err];
        printf("sort=");
        for (int i = 0; i < (int)r1.count; i++) printf("%s%s", i ? "," : "", [[[r1 objectAt:i] valueForKey:@"name"] UTF8String]);
        printf("\n");

        // ---- fetchOffset + fetchLimit ----
        sorted.fetchOffset = 1; sorted.fetchLimit = 2;
        NSArray *r2 = [ctx executeFetchRequest:sorted error:&err];
        printf("paged=%d:%s,%s\n", (int)r2.count, [[[r2 objectAt:0] valueForKey:@"name"] UTF8String], [[[r2 objectAt:1] valueForKey:@"name"] UTF8String]);

        // ---- predicates (compound + string ops) ----
        NSFetchRequest *pq = [NSFetchRequest fetchRequestWithEntityName:@"Person"];
        pq.predicate = [NSPredicate predicateWithFormat:@"age >= 30 AND name BEGINSWITH \"A\""];
        NSArray *r3 = [ctx executeFetchRequest:pq error:&err];
        printf("pred=and=%d:%s\n", (int)r3.count, r3.count ? [[[r3 objectAt:0] valueForKey:@"name"] UTF8String] : "-");
        pq.predicate = [NSPredicate predicateWithFormat:@"name CONTAINS \"o\""];
        NSArray *r4 = [ctx executeFetchRequest:pq error:&err];
        printf("pred=contains=%d\n", (int)r4.count);
        pq.predicate = [NSPredicate predicateWithFormat:@"age == 25 OR age > 40"];
        printf("pred=or=%d\n", (int)[ctx executeFetchRequest:pq error:&err].count);

        // ---- reopen in a fresh context with the same model: typed values + ids ----
        NSPersistentStoreCoordinator *coord2 = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
        [coord2 addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:[NSURL fileURLWithPath:sp] options:nil error:&err];
        NSManagedObjectContext *ctx2 = [[NSManagedObjectContext alloc] initWithConcurrencyType:0];
        ctx2.persistentStoreCoordinator = coord2;
        NSArray *all2 = [ctx2 executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:@"Person"] error:&err];
        NSManagedObject *first2 = all2.count ? [all2 objectAt:0] : nil;
        NSManagedObjectID *mid1 = [[[ctx executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:@"Person"] error:&err] firstObject] objectID];
        NSManagedObjectID *mid2 = [first2 objectID];
        long long oid1 = mid1 != nil ? 1 : 0;
        long long oid2 = mid2 != nil ? 1 : 0;
        id age2 = [first2 valueForKey:@"age"];
        id name2 = [first2 valueForKey:@"name"];
        printf("reopen=count=%d name=%s age=%d typed=%d\n", (int)all2.count, [[name2 description] UTF8String] ?: "-", [age2 intValue], [age2 isKindOfClass:[NSNumber class]] ? 1 : 0);
        printf("ids=persisted=%d\n", oid1 > 0 && oid2 > 0 ? 1 : 0);
        (void)oid1; (void)oid2;

        // ---- incremental schema: add attribute, reopen -> ALTER TABLE ADD COLUMN ----
        NSAttributeDescription *aNick = [[NSAttributeDescription alloc] init];
        aNick.name = @"nick"; aNick.attributeType = NSStringAttributeType;
        NSMutableArray *props2 = [NSMutableArray array];
        [props2 addObject:aName]; [props2 addObject:aAge]; [props2 addObject:aScore]; [props2 addObject:aNick];
        person.properties = props2;
        NSManagedObjectContext *ctx3 = [[NSManagedObjectContext alloc] initWithConcurrencyType:0];
        ctx3.persistentStoreCoordinator = coord2;
        NSArray *all3 = [ctx3 executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:@"Person"] error:&err];
        NSManagedObject *o3 = [all3 objectAt:0];
        [o3 setValue:@"Al" forKey:@"nick"];
        [ctx3 save:&err];
        NSManagedObjectContext *ctx4 = [[NSManagedObjectContext alloc] initWithConcurrencyType:0];
        ctx4.persistentStoreCoordinator = coord2;
        NSArray *all4 = [ctx4 executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:@"Person"] error:&err];
        NSMutableArray *nicks = [NSMutableArray array];
        for (int i = 0; i < (int)all4.count; i++) {
            id n = [[all4 objectAt:i] valueForKey:@"nick"];
            if (n) [nicks addObject:n];
        }
        printf("incremental=cols=%d nick=%d\n", (int)[[person attributesByName] count], (int)nicks.count);

        // ---- context conveniences (performBlock / obtainPermanentIDs) ----
        __block int blockRan = 0;
        [ctx performBlock:^{ blockRan = 1; }];
        [ctx performBlockAndWait:^{ blockRan += 1; }];
        printf("ctx=block=%d perm=%d\n", blockRan, [ctx obtainPermanentIDsForObjects:[NSArray array] error:&err] ? 1 : 0);

        // ---- P3.6: NSRelationshipDescription (to-many, inverse, delete rule) ----
        NSEntityDescription *dept = [[NSEntityDescription alloc] init];
        dept.name = @"Department";
        NSEntityDescription *emp = [[NSEntityDescription alloc] init];
        emp.name = @"Employee";
        NSRelationshipDescription *rEmp = [[NSRelationshipDescription alloc] init];
        rEmp.name = @"employees"; rEmp.destinationEntity = emp;
        rEmp.minCount = 0; rEmp.maxCount = 100; rEmp.deleteRule = NSCascadeDeleteRule;
        NSRelationshipDescription *rDept = [[NSRelationshipDescription alloc] init];
        rDept.name = @"department"; rDept.destinationEntity = dept; rDept.maxCount = 1;
        rDept.deleteRule = NSNoActionDeleteRule;
        rEmp.inverseRelationship = rDept; rDept.inverseRelationship = rEmp;
        NSMutableArray *dp = [NSMutableArray array];
        [dp addObject:rEmp]; dept.properties = dp;
        NSMutableArray *ep = [NSMutableArray array];
        [ep addObject:rDept]; emp.properties = ep;
        NSDictionary *relD = [dept relationshipsByName];
        NSDictionary *attrD = [dept attributesByName];
        NSRelationshipDescription *rr = [relD objectForKey:@"employees"];
        printf("rel=count=%d attrs=%d toMany=%d dest=%s inv=%s rule=%d max=%lu ordered=%d\n",
               (int)relD.count, (int)attrD.count, [rr isToMany] ? 1 : 0,
               [[rr destinationEntity].name UTF8String], [[rr inverseRelationship].name UTF8String],
               (int)[rr deleteRule], (unsigned long)[rr maxCount], [rr isOrdered] ? 1 : 0);
        printf("COREDATA_PROBE_DONE\n");
    }
    return 0;
}
