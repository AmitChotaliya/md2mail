import SwiftUI
import AppKit
import UniformTypeIdentifiers

enum EditorTheme: String, CaseIterable, Identifiable {
    case dark = "Dark"
    case light = "Light"
    var id: String { rawValue }
}

enum PreviewTheme: String, CaseIterable, Identifiable {
    case white = "White"
    case sepia = "Sepia"
    case dark  = "Dark"
    var id: String { rawValue }
    /// CSS class token consumed by preview.html
    var token: String {
        switch self {
        case .white: return "white"
        case .sepia: return "sepia"
        case .dark:  return "dark"
        }
    }
}

@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var markdown: String = AppState.sampleDoc
    @Published var editorTheme: EditorTheme = .dark
    @Published var previewTheme: PreviewTheme = .white   // default white, independent of editor
    @Published var fileURL: URL? = nil

    /// Bumped to ask the preview to copy its rendered content for email.
    @Published var copyForEmailToken: Int = 0

    func requestCopyForEmail() { copyForEmailToken &+= 1 }

    // MARK: - File handling

    func openFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.allowedContentTypes = AppState.markdownTypes
        if panel.runModal() == .OK, let url = panel.url {
            load(url: url)
        }
    }

    /// Load a markdown file from disk (used by the Open panel and by
    /// Finder "Open With" / double-click via the app delegate).
    func load(url: URL) {
        if let text = try? String(contentsOf: url, encoding: .utf8) {
            markdown = text
            fileURL = url
        }
    }

    func saveFile() {
        guard let url = fileURL else { saveFileAs(); return }
        try? markdown.write(to: url, atomically: true, encoding: .utf8)
    }

    func saveFileAs() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = AppState.markdownTypes
        panel.nameFieldStringValue = fileURL?.lastPathComponent ?? "Untitled.md"
        if panel.runModal() == .OK, let url = panel.url {
            try? markdown.write(to: url, atomically: true, encoding: .utf8)
            fileURL = url
        }
    }

    static var markdownTypes: [UTType] {
        var types: [UTType] = [.plainText]
        if let md = UTType(filenameExtension: "md") { types.insert(md, at: 0) }
        if let markdown = UTType("net.daringfireball.markdown") { types.insert(markdown, at: 0) }
        return types
    }

    static let sampleDoc = """
    # MD2Mail — Markdown → Mail

    Edit on the **left**, preview on the **right**.

    The editor uses a *dark* theme by default; the preview defaults to **white**
    so you can **Copy for Email** (⇧⌘C) and paste clean, formatted text into Gmail,
    Apple Mail, Google Docs or Word.

    ## Features
    - Side-by-side live preview
    - Independent editor / preview themes
    - Syntax highlighting in code blocks

    ```swift
    func greet(_ name: String) -> String {
        return "Hello, \\(name)!"
    }
    ```

    > Tip: select text in the preview and press ⌘C, or use the **Copy for Email**
    > button to copy the whole document with formatting.

    | Feature      | Supported |
    |--------------|-----------|
    | Tables       | ✅        |
    | Code blocks  | ✅        |
    | Links        | [yes](https://example.com) |
    """
}
