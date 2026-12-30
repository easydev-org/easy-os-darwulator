// Minimal stubs for frameworks that Rust apps link via AppKit/objc but only
// touch lightly or not at all when running headless (CloudKit, libcurl.4).
#include <stddef.h>
#include <stdint.h>

// ---- CloudKit ----
void *CKContainerCreate(const void *identifier) { (void)identifier; return NULL; }
void *CKContainerDefault(void) { return NULL; }
void *CKRecordZoneCreate(const void *name) { (void)name; return NULL; }
void *CKRecordCreate(const void *type, const void *zoneID) { (void)type; (void)zoneID; return NULL; }
void CKContainerAccountStatus(void) {}
int CKContainerAccountStatusStub(void) { return 0; }

// ---- libcurl.4 (real HTTP not needed for --version; xh uses its own TLS) ----
int curl_global_init(long flags) { (void)flags; return 0; }
void curl_global_cleanup(void) {}
void *curl_easy_init(void) { return NULL; }
int curl_easy_cleanup(void *h) { (void)h; return 0; }
int curl_easy_setopt(void *h, int opt, ...) { (void)h; (void)opt; return 0; }
int curl_easy_perform(void *h) { (void)h; return 23; }
const char *curl_easy_strerror(int code) { (void)code; return "curl stub"; }
void *curl_multi_init(void) { return NULL; }
int curl_multi_add_handle(void *m, void *h) { (void)m; (void)h; return 0; }
int curl_multi_perform(void *m, int *running) { (void)m; if (running) *running = 0; return 0; }
int curl_multi_cleanup(void *m) { (void)m; return 0; }
int curl_version_info_stub(void) { return 0; }

// AppKit version constant (double) linked by AppKit clients.
double NSAppKitVersionNumber = 2020.0;

// ---- libcurl.4 remaining symbols (opaque handles; real HTTP not needed) ----
int curl_easy_getinfo(void *h, int info, void *out) { (void)h; (void)info; if (out) *(void **)out = NULL; return 0; }
int curl_easy_pause(void *h, int bitmask) { (void)h; (void)bitmask; return 0; }
void curl_formfree(void *form) { (void)form; }
void *curl_multi_info_read(void *m, int *msgs) { (void)m; if (msgs) *msgs = 0; return NULL; }
int curl_multi_remove_handle(void *m, void *h) { (void)m; (void)h; return 0; }
int curl_multi_setopt(void *m, int opt, ...) { (void)m; (void)opt; return 0; }
int curl_multi_socket_action(void *m, int fd, int ev, int *running) { (void)m; (void)fd; (void)ev; if (running) *running = 0; return 0; }
const char *curl_multi_strerror(int code) { (void)code; return "curl stub"; }
void *curl_slist_append(void *list, const char *s) { (void)s; return list; }
void curl_slist_free_all(void *list) { (void)list; }
const void *curl_version_info(int age) { (void)age; static const void *v[24]; return v; }
