// P1.1 shell gate: NSMenu / NSStatusItem / NSPasteboard / NSOpenPanel /
// NSSavePanel / NSWorkspace.  Built like tests/tier2 clients (clang -framework).
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#include <stdio.h>

extern int dw_ws_menu_count(void);
extern int dw_ws_menu_item_flags(int i);
extern int dw_ws_clipboard_types(void);
extern int dw_ws_menu_bar_height(void);

int main(void) {
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        [app finishLaunching];

        NSMenu *main = [[NSMenu alloc] initWithTitle:@"Main"];
        NSMenuItem *appItem = [[NSMenuItem alloc] initWithTitle:@"ModernShell" action:nil keyEquivalent:@""];
        NSMenu *appMenu = [[NSMenu alloc] initWithTitle:@"ModernShell"];
        [appMenu addItemWithTitle:@"About ModernShell" action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@""];
        [appMenu addItem:[NSMenuItem separatorItem]];
        [appMenu addItemWithTitle:@"Quit ModernShell" action:@selector(terminate:) keyEquivalent:@"q"];
        [appItem setSubmenu:appMenu];
        [main addItem:appItem];

        NSMenuItem *editItem = [[NSMenuItem alloc] initWithTitle:@"Edit" action:nil keyEquivalent:@""];
        NSMenu *editMenu = [[NSMenu alloc] initWithTitle:@"Edit"];
        [editMenu addItemWithTitle:@"Copy" action:@selector(copy:) keyEquivalent:@"c"];
        [editMenu addItemWithTitle:@"Paste" action:@selector(paste:) keyEquivalent:@"v"];
        [editItem setSubmenu:editMenu];
        [main addItem:editItem];

        [app setMainMenu:main];
        printf("menu=items=%d appitems=%d ws=%d mbh=%d\n",
               (int)main.itemArray.count, (int)appMenu.itemArray.count,
               dw_ws_menu_count(), dw_ws_menu_bar_height());

        NSStatusBar *bar = [NSStatusBar systemStatusBar];
        NSStatusItem *item = [bar statusItemWithLength:24.0];
        [item setMenu:appMenu];
        printf("status=len=%.0f menu=%d\n", (double)item.length, item.menu != nil);

        NSPasteboard *pb = [NSPasteboard generalPasteboard];
        [pb clearContents];
        [pb setString:@"hello-shell" forType:NSPasteboardTypeString];
        NSString *got = [pb stringForType:NSPasteboardTypeString];
        printf("clipboard=%s types=%d\n", got ? [got UTF8String] : "(nil)", dw_ws_clipboard_types());

        NSOpenPanel *panel = [NSOpenPanel openPanel];
        [panel setTitle:@"Open"];
        NSSavePanel *save = [NSSavePanel savePanel];
        [save setTitle:@"Save"];
        printf("panels=open=%s save=%s\n",
               [[panel title] UTF8String] ?: "(nil)", [[save title] UTF8String] ?: "(nil)");

        NSWorkspace *ws = [NSWorkspace sharedWorkspace];
        NSRunningApplication *front = [ws frontmostApplication];
        printf("workspace=front=%s\n", front && front.localizedName ? [front.localizedName UTF8String] : "nil");
        printf("SHELL_PROBE_DONE\n");
    }
    return 0;
}
