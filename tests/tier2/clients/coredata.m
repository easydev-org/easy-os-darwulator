#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdio.h>
int main(void) {
    @autoreleasepool {
        NSEntityDescription *person = [[NSEntityDescription alloc] init];
        person.name = @"Person";
        NSManagedObjectModel *model = [[NSManagedObjectModel alloc] init];
        [model setEntities:@[person]];
        NSPersistentStoreCoordinator *coord = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
        NSError *err = nil;
        [coord addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:nil options:nil error:&err];
        NSManagedObjectContext *ctx = [[NSManagedObjectContext alloc] initWithConcurrencyType:0];
        ctx.persistentStoreCoordinator = coord;
        NSManagedObject *a = [NSEntityDescription insertNewObjectForEntityForName:@"Person" inManagedObjectContext:ctx];
        NSManagedObject *b = [NSEntityDescription insertNewObjectForEntityForName:@"Person" inManagedObjectContext:ctx];
        [a setValue:@"Alice" forKey:@"name"];
        [a setValue:@30 forKey:@"age"];
        [b setValue:@"Bob" forKey:@"name"];
        printf("inserted=%d changes=%d\n", (int)ctx.insertedObjects.count, ctx.hasChanges ? 1 : 0);
        [ctx save:&err];
        NSFetchRequest *req = [[NSFetchRequest alloc] initWithEntityName:@"Person"];
        NSPredicate *pred = [NSPredicate predicateWithFormat:@"name == \"Alice\""];
        req.predicate = pred;
        NSArray *res = [ctx executeFetchRequest:req error:&err];
        printf("fetched=%d name=%s age=%d\n", (int)res.count, [[[res firstObject] valueForKey:@"name"] UTF8String], [[[res firstObject] valueForKey:@"age"] intValue]);
        [ctx deleteObject:b];
        printf("afterdel=%d\n", (int)[ctx executeFetchRequest:req error:&err].count);

        // Real persistence: save to a file-backed store, reopen a new context
        // and confirm the object survives (JSON store behind the SQLite type).
        const char *storePath = getenv("DW_CD_STORE");
        if (storePath && storePath[0]) {
            NSError *e2 = nil;
            NSString *sp = [NSString stringWithUTF8String:storePath];
            NSPersistentStoreCoordinator *coord2 = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
            [coord2 addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:[NSURL fileURLWithPath:sp] options:nil error:&e2];
            NSManagedObjectContext *ctx2 = [[NSManagedObjectContext alloc] initWithConcurrencyType:0];
            ctx2.persistentStoreCoordinator = coord2;
            NSManagedObject *c = [NSEntityDescription insertNewObjectForEntityForName:@"Person" inManagedObjectContext:ctx2];
            [c setValue:@"Carol" forKey:@"name"];
            [c setValue:@41 forKey:@"age"];
            [ctx2 save:&e2];
            NSFetchRequest *reqAll = [NSFetchRequest fetchRequestWithEntityName:@"Person"];
            NSArray *res2 = [ctx2 executeFetchRequest:reqAll error:&e2];
            int foundCarol = 0;
            for (NSManagedObject *o in res2) if ([[o valueForKey:@"name"] isEqualToString:@"Carol"] && [[o valueForKey:@"age"] intValue] == 41) foundCarol = 1;
            printf("saved=%d\n", foundCarol);
            NSManagedObjectContext *ctx3 = [[NSManagedObjectContext alloc] initWithConcurrencyType:0];
            ctx3.persistentStoreCoordinator = coord2;
            NSArray *res3 = [ctx3 executeFetchRequest:reqAll error:&e2];
            printf("reloaded=%d\n", (int)res3.count);
            for (NSManagedObject *o in res3) printf("persisted name=%s age=%d\n", [[o valueForKey:@"name"] UTF8String], (int)[[o valueForKey:@"age"] intValue]);
        }
    }
    return 0;
}
