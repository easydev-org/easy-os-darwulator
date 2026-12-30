// P28.x: Foundation global notification / KVO key string constants as real
// global data symbols (CFStringRef).  Real macOS apps (KeyCastr, Sparkle, ...)
// bind these data symbols directly, so they must be pointer variables
// initialized by a constructor (Mach-O __DATA,__mod_init_func) after
// CoreFoundation is up.
#include <stddef.h>
#include <stdint.h>

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);

static void *mk(const char *s) { return CFStringCreateWithCString(NULL, s, 0x08000100); }

void *NSKeyValueChangeNewKey;
void *NSKeyValueChangeOldKey;
void *NSKeyValueChangeKindKey;
void *NSKeyValueChangeNotificationIsPriorKey;
void *NSKeyValueChangeIndexesKey;
void *NSUserDefaultsDidChangeNotification;
void *NSBundleDidLoadNotification;
void *NSApplicationDidChangeScreenParametersNotification;
void *NSExtensionHostWillEnterBackgroundNotification;
void *NSExtensionHostWillEnterForegroundNotification;

__attribute__((constructor)) static void dw_foundation_constants_init(void) {
    NSKeyValueChangeNewKey = mk("new");
    NSKeyValueChangeOldKey = mk("old");
    NSKeyValueChangeKindKey = mk("kind");
    NSKeyValueChangeNotificationIsPriorKey = mk("notificationIsPrior");
    NSKeyValueChangeIndexesKey = mk("indexes");
    NSUserDefaultsDidChangeNotification = mk("NSUserDefaultsDidChangeNotification");
    NSBundleDidLoadNotification = mk("NSBundleDidLoadNotification");
    NSApplicationDidChangeScreenParametersNotification = mk("NSApplicationDidChangeScreenParametersNotification");
    NSExtensionHostWillEnterBackgroundNotification = mk("NSExtensionHostWillEnterBackgroundNotification");
    NSExtensionHostWillEnterForegroundNotification = mk("NSExtensionHostWillEnterForegroundNotification");
}

// ---- ObjC-visible Foundation classes that our Swift module doesn't declare ---
// Real apps (KeyCastr/KCVisualizer, ShortcutRecorder) bind these class symbols.
// Each is a real objc class object: isa -> metaclass, superclass -> NSObject,
// and its class_ro_t has the class name, so objc_msgSend / class_getName work.
// Class objects are 5 words (isa, superclass, cache, vtable, data) and the
// class_ro_t needs name@0x18.
typedef struct {
    void *isa; void *superclass; void *cache; void *vtable; void *data;
} DwClass;

typedef struct {
    unsigned int flags; unsigned int instanceStart; unsigned int instanceSize; unsigned int reserved;
    void *ivarLayout; const char *name; void *baseMethods; void *baseProtocols; void *ivars;
    void *weakIvarLayout; void *baseProperties;
} DwClassRO;

extern void *objc_getClass(const char *name);
extern void *objc_msgSend(void *obj, const char *sel, ...);

static DwClass g_stub_meta[24];
static DwClass g_stub_cls[24];
void *dw_stub_metaclass(const char *name);
static DwClassRO g_stub_ro[24];
static DwClassRO g_stub_mro[24];
static int g_stub_n;

static void *stub_class(const char *name) {
    void *nsobject = objc_getClass("NSObject");
    int i = g_stub_n++;
    if (i >= 24) return nsobject;
    DwClassRO *ro = &g_stub_ro[i];
    ro->name = name;
    ro->instanceStart = 8; ro->instanceSize = 8; ro->reserved = 0;
    DwClassRO *mro = &g_stub_mro[i];
    mro->name = name;
    mro->instanceStart = 8; mro->instanceSize = 8;
    DwClass *cls = &g_stub_cls[i];
    DwClass *meta = &g_stub_meta[i];
    cls->isa = meta; cls->superclass = nsobject; cls->cache = 0; cls->vtable = 0; cls->data = ro;
    meta->isa = meta; meta->superclass = nsobject ? ((DwClass *)nsobject)->isa : 0; meta->cache = 0; meta->vtable = 0; meta->data = mro;
    return cls;
}

// metaclass pointer for each stub (set in the constructor)
static void *g_stub_meta_ptr[19];
static void *stub_meta_of(int i) { return &g_stub_meta[i]; }

// Data symbols (pointers to class objects) initialised lazily via constructor.
void *NSValueTransformer __asm__("_OBJC_CLASS_$_NSValueTransformer");
void *NSConstantArray __asm__("_OBJC_CLASS_$_NSConstantArray");
void *NSConstantIntegerNumber __asm__("_OBJC_CLASS_$_NSConstantIntegerNumber");
void *NSXMLDocument __asm__("_OBJC_CLASS_$_NSXMLDocument");
void *NSGlassEffectView __asm__("_OBJC_CLASS_$_NSGlassEffectView");
void *OS_dispatch_queue __asm__("_OBJC_CLASS_$_OS_dispatch_queue");
void *OS_dispatch_source __asm__("_OBJC_CLASS_$_OS_dispatch_source");
void *OS_os_log __asm__("_OBJC_CLASS_$_OS_os_log");
void *SCContentFilter __asm__("_OBJC_CLASS_$_SCContentFilter");
void *SCScreenshotManager __asm__("_OBJC_CLASS_$_SCScreenshotManager");
void *SCShareableContent __asm__("_OBJC_CLASS_$_SCShareableContent");
void *SCStreamConfiguration __asm__("_OBJC_CLASS_$_SCStreamConfiguration");
void *SCWindow __asm__("_OBJC_CLASS_$_SCWindow");
void *SMAppService __asm__("_OBJC_CLASS_$_SMAppService");
void *SPUStandardUpdaterController __asm__("_OBJC_CLASS_$_SPUStandardUpdaterController");
void *WKContentRuleListStore __asm__("_OBJC_CLASS_$_WKContentRuleListStore");
void *WKUserScript __asm__("_OBJC_CLASS_$_WKUserScript");
void *WebPreferences __asm__("_OBJC_CLASS_$_WebPreferences");
void *WebView __asm__("_OBJC_CLASS_$_WebView");
void *NSCache __asm__("_OBJC_CLASS_$_NSCache");
void *NSMapTable __asm__("_OBJC_CLASS_$_NSMapTable");
void *NSLayoutDimension __asm__("_OBJC_CLASS_$_NSLayoutDimension");

void *NSValueTransformer_meta __asm__("_OBJC_METACLASS_$_NSValueTransformer");
void *NSConstantArray_meta __asm__("_OBJC_METACLASS_$_NSConstantArray");
void *NSConstantIntegerNumber_meta __asm__("_OBJC_METACLASS_$_NSConstantIntegerNumber");
void *NSXMLDocument_meta __asm__("_OBJC_METACLASS_$_NSXMLDocument");
void *NSGlassEffectView_meta __asm__("_OBJC_METACLASS_$_NSGlassEffectView");
void *OS_dispatch_queue_meta __asm__("_OBJC_METACLASS_$_OS_dispatch_queue");
void *OS_dispatch_source_meta __asm__("_OBJC_METACLASS_$_OS_dispatch_source");
void *OS_os_log_meta __asm__("_OBJC_METACLASS_$_OS_os_log");
void *SCContentFilter_meta __asm__("_OBJC_METACLASS_$_SCContentFilter");
void *SCScreenshotManager_meta __asm__("_OBJC_METACLASS_$_SCScreenshotManager");
void *SCShareableContent_meta __asm__("_OBJC_METACLASS_$_SCShareableContent");
void *SCStreamConfiguration_meta __asm__("_OBJC_METACLASS_$_SCStreamConfiguration");
void *SCWindow_meta __asm__("_OBJC_METACLASS_$_SCWindow");
void *SMAppService_meta __asm__("_OBJC_METACLASS_$_SMAppService");
void *SPUStandardUpdaterController_meta __asm__("_OBJC_METACLASS_$_SPUStandardUpdaterController");
void *WKContentRuleListStore_meta __asm__("_OBJC_METACLASS_$_WKContentRuleListStore");
void *WKUserScript_meta __asm__("_OBJC_METACLASS_$_WKUserScript");
void *WebPreferences_meta __asm__("_OBJC_METACLASS_$_WebPreferences");
void *WebView_meta __asm__("_OBJC_METACLASS_$_WebView");
void *NSCache_meta __asm__("_OBJC_METACLASS_$_NSCache");
void *NSMapTable_meta __asm__("_OBJC_METACLASS_$_NSMapTable");
void *NSLayoutDimension_meta __asm__("_OBJC_METACLASS_$_NSLayoutDimension");

__attribute__((constructor)) static void dw_foundation_stub_classes_init(void) {
    NSValueTransformer = stub_class("NSValueTransformer"); NSValueTransformer_meta = stub_meta_of(0);
    NSConstantArray = stub_class("NSConstantArray"); NSConstantArray_meta = stub_meta_of(1);
    NSConstantIntegerNumber = stub_class("NSConstantIntegerNumber"); NSConstantIntegerNumber_meta = stub_meta_of(2);
    NSXMLDocument = stub_class("NSXMLDocument"); NSXMLDocument_meta = stub_meta_of(3);
    NSGlassEffectView = stub_class("NSGlassEffectView"); NSGlassEffectView_meta = stub_meta_of(4);
    OS_dispatch_queue = stub_class("OS_dispatch_queue"); OS_dispatch_queue_meta = stub_meta_of(5);
    OS_dispatch_source = stub_class("OS_dispatch_source"); OS_dispatch_source_meta = stub_meta_of(6);
    OS_os_log = stub_class("OS_os_log"); OS_os_log_meta = stub_meta_of(7);
    SCContentFilter = stub_class("SCContentFilter"); SCContentFilter_meta = stub_meta_of(8);
    SCScreenshotManager = stub_class("SCScreenshotManager"); SCScreenshotManager_meta = stub_meta_of(9);
    SCShareableContent = stub_class("SCShareableContent"); SCShareableContent_meta = stub_meta_of(10);
    SCStreamConfiguration = stub_class("SCStreamConfiguration"); SCStreamConfiguration_meta = stub_meta_of(11);
    SCWindow = stub_class("SCWindow"); SCWindow_meta = stub_meta_of(12);
    SMAppService = stub_class("SMAppService"); SMAppService_meta = stub_meta_of(13);
    SPUStandardUpdaterController = stub_class("SPUStandardUpdaterController"); SPUStandardUpdaterController_meta = stub_meta_of(14);
    WKContentRuleListStore = stub_class("WKContentRuleListStore"); WKContentRuleListStore_meta = stub_meta_of(15);
    WKUserScript = stub_class("WKUserScript"); WKUserScript_meta = stub_meta_of(16);
    WebPreferences = stub_class("WebPreferences"); WebPreferences_meta = stub_meta_of(17);
    WebView = stub_class("WebView"); WebView_meta = stub_meta_of(18);
    NSCache = stub_class("NSCache"); NSCache_meta = stub_meta_of(19);
    NSMapTable = stub_class("NSMapTable"); NSMapTable_meta = stub_meta_of(20);
    NSLayoutDimension = stub_class("NSLayoutDimension"); NSLayoutDimension_meta = stub_meta_of(21);
}

// ---- Additional AppKit/Foundation string constants (zellij/AppKit apps) ----
void *NSFilenamesPboardType;
void *NSPasteboardTypeString;
void *NSViewFrameDidChangeNotification;
__attribute__((constructor)) static void dw_foundation_constants_init2(void) {
    NSFilenamesPboardType = mk("NSFilenamesPboardType");
    NSPasteboardTypeString = mk("public.utf8-plain-text");
    NSViewFrameDidChangeNotification = mk("NSViewFrameDidChangeNotification");
}
