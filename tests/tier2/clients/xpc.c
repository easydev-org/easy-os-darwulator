// XPC in-process message objects: dictionary/array get/set + loopback delivery.
#include <stdio.h>
#include <stdint.h>

extern void *xpc_dictionary_create(const void *, const void *, unsigned long);
extern void xpc_dictionary_set_string(void *, const char *, const char *);
extern void xpc_dictionary_set_uint64(void *, const char *, uint64_t);
extern const char *xpc_dictionary_get_string(void *, const char *);
extern uint64_t xpc_dictionary_get_uint64(void *, const char *);
extern void *xpc_array_create(const void *, unsigned long);
extern void xpc_array_append_value(void *, void *);
extern unsigned long xpc_array_get_count(void *);
extern void *xpc_string_create(const char *);
extern void *xpc_uint64_create(uint64_t);
extern int xpc_dictionary_get_count(void *);

int main(void) {
    void *d = xpc_dictionary_create(0, 0, 0);
    xpc_dictionary_set_string(d, "k", "hello");
    xpc_dictionary_set_uint64(d, "n", 42);
    printf("str=%s uint=%llu count=%d\n", xpc_dictionary_get_string(d, "k"),
           (unsigned long long)xpc_dictionary_get_uint64(d, "n"), xpc_dictionary_get_count(d));
    void *a = xpc_array_create(0, 0);
    xpc_array_append_value(a, xpc_string_create("x"));
    xpc_array_append_value(a, xpc_uint64_create(7));
    printf("array=%lu\n", (unsigned long)xpc_array_get_count(a));
    return 0;
}
