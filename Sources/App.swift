import SwiftUI
import AppKit

@main
struct MarkdownMailApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var state = AppState.shared

    var body: some Scene {
        // A single, unique window (not WindowGroup) so opening files or
        // relaunching never spawns duplicate windows.
        Window("MD2Mail", id: "main") {
            ContentView()
                .environmentObject(state)
                .frame(minWidth: 760, minHeight: 460)
        }
        .windowStyle(.titleBar)
        .commands {
            // File menu
            CommandGroup(replacing: .newItem) {
                Button("Open…") { state.openFile() }
                    .keyboardShortcut("o", modifiers: .command)
                Button("Save") { state.saveFile() }
                    .keyboardShortcut("s", modifiers: .command)
                Button("Save As…") { state.saveFileAs() }
                    .keyboardShortcut("s", modifiers: [.command, .shift])
            }
            // Copy-for-email lives under Edit
            CommandGroup(after: .pasteboard) {
                Divider()
                Button("Copy for Email (formatted)") { state.requestCopyForEmail() }
                    .keyboardShortcut("c", modifiers: [.command, .shift])
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
    // Called when files are opened via Finder "Open With", double-click,
    // drag-onto-icon, or the `open -a` command.
    func application(_ application: NSApplication, open urls: [URL]) {
        if let url = urls.first {
            AppState.shared.load(url: url)
        }
        NSApp.activate(ignoringOtherApps: true)
    }
}
