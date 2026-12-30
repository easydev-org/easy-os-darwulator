// P1.1 shell gate: NSMenu / NSStatusItem / NSPasteboard / NSOpenPanel /
// NSSavePanel / NSWorkspace.  Uses the Swift AppKit API (our modules).
import Foundation
import AppKit

@_silgen_name("dw_ws_menu_count") func wsMenuCount() -> Int32
@_silgen_name("dw_ws_clipboard_types") func wsClipboardTypes() -> Int32
@_silgen_name("dw_ws_menu_bar_height") func wsMenuBarHeight() -> Int32

@main
struct ShellProbe {
    static func main() {
        let app = NSApplication.sharedApplication()
        app.appName = "ModernShell"
        _ = app.setActivationPolicy(0)
        app.finishLaunching()

        // ---- main menu ----
        let main = NSMenu(title: "Main")
        let appItem = NSMenuItem(title: "ModernShell", action: nil, keyEquivalent: "")
        let appMenu = NSMenu(title: "ModernShell")
        _ = appMenu.addItemWithTitle("About ModernShell", action: "orderFrontStandardAboutPanel:", keyEquivalent: "")
        _ = appMenu.addItem(NSMenuItem.separator())
        _ = appMenu.addItemWithTitle("Quit ModernShell", action: "terminate:", keyEquivalent: "q")
        appItem.submenu = appMenu
        main.addItem(appItem)
        let editItem = NSMenuItem(title: "Edit", action: nil, keyEquivalent: "")
        let editMenu = NSMenu(title: "Edit")
        _ = editMenu.addItemWithTitle("Copy", action: "copy:", keyEquivalent: "c")
        _ = editMenu.addItemWithTitle("Paste", action: "paste:", keyEquivalent: "v")
        editItem.submenu = editMenu
        main.addItem(editItem)
        app.setMainMenu(main)
        app._wsSyncMenu()
        print("menu=items=\(main.items.count) app=\(appMenu.items.count) ws=\(Int(wsMenuCount())) mbh=\(Int(wsMenuBarHeight()))")

        // ---- status item (tray) ----
        let bar = NSStatusBar.system()
        let item = bar.statusItem(withLength: 24)
        item.menu = appMenu
        print("status=items=\(bar.items.count) len=\(Int(item.length)) menu=\(item.menu != nil)")

        // ---- clipboard ----
        let pb = NSPasteboard.general
        pb.clearContents()
        _ = pb.setString("hello-shell", forType: .string)
        let got = pb.string(forType: .string) ?? ""
        print("clipboard=\(got) types=\(Int(wsClipboardTypes()))")

        // ---- open/save panels ----
        let panel = NSOpenPanel.openPanel()
        panel.setTitle("Open")
        let save = NSSavePanel.savePanel()
        save.setTitle("Save")
        print("panels=open=\(panel.title) save=\(save.title)")

        // ---- workspace ----
        let ws = NSWorkspace.sharedWorkspace()
        let name = ws.frontmostApplication?.localizedName ?? "nil"
        print("workspace=front=\(name)")
        print("SHELL_PROBE_DONE")
    }
}
