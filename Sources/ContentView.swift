import SwiftUI

struct ContentView: View {
    @EnvironmentObject var state: AppState
    @StateObject private var preview = PreviewController()

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()
            HSplitView {
                MarkdownEditor(text: $state.markdown, theme: state.editorTheme)
                    .frame(minWidth: 280)
                MarkdownPreview(controller: preview,
                                markdown: state.markdown,
                                theme: state.previewTheme)
                    .frame(minWidth: 280)
            }
        }
        // React to the "Copy for Email" menu/button command.
        .onChange(of: state.copyForEmailToken) { _ in
            preview.copyForEmail()
        }
    }

    private var toolbar: some View {
        HStack(spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "square.and.pencil")
                    .foregroundColor(.secondary)
                Picker("", selection: $state.editorTheme) {
                    ForEach(EditorTheme.allCases) { Text($0.rawValue).tag($0) }
                }
                .labelsHidden()
                .frame(width: 110)
                .help("Editor theme")
            }

            Divider().frame(height: 18)

            HStack(spacing: 6) {
                Image(systemName: "eye")
                    .foregroundColor(.secondary)
                Picker("", selection: $state.previewTheme) {
                    ForEach(PreviewTheme.allCases) { Text($0.rawValue).tag($0) }
                }
                .labelsHidden()
                .frame(width: 110)
                .help("Preview theme (used when copying)")
            }

            Spacer()

            if let name = state.fileURL?.lastPathComponent {
                Text(name).font(.caption).foregroundColor(.secondary)
            }

            Button {
                state.requestCopyForEmail()
            } label: {
                Label("Copy for Email", systemImage: "doc.on.clipboard")
            }
            .help("Copy the formatted preview (⇧⌘C) — paste into Mail, Gmail, Docs, Word")
            .keyboardShortcut("c", modifiers: [.command, .shift])
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
    }
}
