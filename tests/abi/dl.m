#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>

int main(void) {
    void *h = dlopen("/usr/lib/libobjc.A.dylib", RTLD_NOW);
    printf("h=%d\n", h != NULL);
    void *sym = dlsym(RTLD_DEFAULT, "objc_getClass");
    printf("dlsym=%d\n", sym != NULL);
    void *cls = NULL;
    if (sym) {
        void *(*f)(const char *) = (void *(*)(const char *))sym;
        cls = f("NSException");
    }
    printf("cls=%d\n", cls != NULL);
    // Self lookup via dlopen of a loaded library's install name.
    void *h2 = dlopen("/usr/lib/libFoundation.dylib", RTLD_NOW);
    printf("h2=%d\n", h2 != NULL);
    void *sym2 = dlsym(h2, "_OBJC_CLASS_$_NSString");
    printf("sym2=%d\n", sym2 != NULL);
    void *bad = dlsym(RTLD_DEFAULT, "no_such_symbol_xyz");
    printf("bad=%d err=%d\n", bad == NULL, dlerror() != NULL);
    return 0;
}
