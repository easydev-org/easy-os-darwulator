// OpenGL framework C stubs (CGL / legacy OpenGL entry points): zellij links
// OpenGL via AppKit; apps only call CGLSetParameter/CGLGetParameter/CGLErrorString
// for display setup in headless mode.
#include <stddef.h>
#include <stdint.h>

typedef int CGLError;
typedef void *CGLContextObj;
typedef int CGLPixelFormatAttribute;

CGLError CGLSetParameter(CGLContextObj ctx, int pname, const int *params) { (void)ctx; (void)pname; (void)params; return 0; }
CGLError CGLGetParameter(CGLContextObj ctx, int pname, int *params) { (void)ctx; (void)pname; if (params) *params = 0; return 0; }
CGLError CGLSetVirtualScreen(CGLContextObj ctx, int screen) { (void)ctx; (void)screen; return 0; }
CGLError CGLChoosePixelFormat(const CGLPixelFormatAttribute *attribs, void **pix, int *npix) { (void)attribs; if (pix) *pix = NULL; if (npix) *npix = 0; return 0; }
CGLError CGLDestroyPixelFormat(void *pix) { (void)pix; return 0; }
CGLError CGLCreateContext(void *pix, CGLContextObj share, CGLContextObj *ctx) { (void)pix; (void)share; if (ctx) *ctx = NULL; return 0; }
CGLError CGLDestroyContext(CGLContextObj ctx) { (void)ctx; return 0; }
CGLError CGLSetCurrentContext(CGLContextObj ctx) { (void)ctx; return 0; }
CGLContextObj CGLGetCurrentContext(void) { return NULL; }
CGLError CGLFlushDrawable(CGLContextObj ctx) { (void)ctx; return 0; }
const char *CGLErrorString(CGLError error) { (void)error; return "no error"; }
void *CGLGetPixelFormat(CGLContextObj ctx) { (void)ctx; return NULL; }
