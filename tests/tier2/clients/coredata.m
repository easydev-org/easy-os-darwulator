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
    }
    return 0;
}
