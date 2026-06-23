import SwiftUI
import AppKit

/// Native NSTextView-backed editor with lightweight markdown syntax highlighting.
struct MarkdownEditor: NSViewRepresentable {
    @Binding var text: String
    var theme: EditorTheme

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSTextView.scrollableTextView()
        let textView = scroll.documentView as! NSTextView

        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.allowsUndo = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.font = Self.baseFont
        textView.textContainerInset = NSSize(width: 12, height: 14)
        textView.string = text

        context.coordinator.apply(theme: theme, to: textView)
        context.coordinator.highlight(textView)
        return scroll
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let textView = scroll.documentView as? NSTextView else { return }
        if textView.string != text {
            let sel = textView.selectedRanges
            textView.string = text
            textView.selectedRanges = sel
        }
        context.coordinator.apply(theme: theme, to: textView)
        context.coordinator.highlight(textView)
    }

    static let baseFont = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)

    // MARK: - Coordinator

    final class Coordinator: NSObject, NSTextViewDelegate {
        let parent: MarkdownEditor
        private var currentTheme: EditorTheme?

        init(_ parent: MarkdownEditor) { self.parent = parent }

        func textDidChange(_ notification: Notification) {
            guard let tv = notification.object as? NSTextView else { return }
            parent.text = tv.string
            highlight(tv)
        }

        func apply(theme: EditorTheme, to tv: NSTextView) {
            let c = Palette.editor(theme)
            tv.backgroundColor = c.background
            tv.insertionPointColor = c.caret
            tv.textColor = c.text
            tv.selectedTextAttributes = [.backgroundColor: c.selection]
            // background appearance for the surrounding scroll view
            tv.enclosingScrollView?.appearance = NSAppearance(
                named: theme == .dark ? .darkAqua : .aqua)
            currentTheme = theme
        }

        func highlight(_ tv: NSTextView) {
            guard let storage = tv.textStorage else { return }
            let text = storage.string as NSString
            let full = NSRange(location: 0, length: text.length)
            let c = Palette.editor(currentTheme ?? .dark)

            storage.beginEditing()
            storage.setAttributes([.font: MarkdownEditor.baseFont,
                                   .foregroundColor: c.text], range: full)

            apply(Self.rxHeading, on: text, in: storage,
                  color: c.heading, font: Self.bold)
            apply(Self.rxBold, on: text, in: storage,
                  color: c.strong, font: Self.bold)
            apply(Self.rxItalic, on: text, in: storage,
                  color: c.text, font: Self.italic)
            apply(Self.rxFence, on: text, in: storage,
                  color: c.code, font: MarkdownEditor.baseFont)
            apply(Self.rxInlineCode, on: text, in: storage,
                  color: c.code, font: MarkdownEditor.baseFont)
            apply(Self.rxQuote, on: text, in: storage,
                  color: c.quote, font: Self.italic)
            apply(Self.rxListMarker, on: text, in: storage,
                  color: c.marker, font: Self.bold)
            apply(Self.rxLink, on: text, in: storage,
                  color: c.link, font: MarkdownEditor.baseFont)

            storage.endEditing()
        }

        private func apply(_ regex: NSRegularExpression, on text: NSString,
                           in storage: NSTextStorage, color: NSColor, font: NSFont) {
            let full = NSRange(location: 0, length: text.length)
            regex.enumerateMatches(in: text as String, range: full) { match, _, _ in
                guard let m = match else { return }
                storage.addAttribute(.foregroundColor, value: color, range: m.range)
                storage.addAttribute(.font, value: font, range: m.range)
            }
        }

        // Compiled patterns
        static let bold = NSFont.monospacedSystemFont(ofSize: 13, weight: .bold)
        static let italic: NSFont = {
            let base = MarkdownEditor.baseFont
            return NSFontManager.shared.convert(base, toHaveTrait: .italicFontMask)
        }()

        static func rx(_ p: String, _ opts: NSRegularExpression.Options = []) -> NSRegularExpression {
            try! NSRegularExpression(pattern: p, options: opts)
        }
        static let rxHeading    = rx("^#{1,6}[ \t].*$", [.anchorsMatchLines])
        static let rxBold       = rx("(\\*\\*|__)(?=\\S)(.+?)(?<=\\S)\\1")
        static let rxItalic     = rx("(?<![\\*_])([\\*_])(?=\\S)(.+?)(?<=\\S)\\1(?![\\*_])")
        static let rxFence      = rx("```[\\s\\S]*?```", [])
        static let rxInlineCode = rx("`[^`\\n]+`")
        static let rxQuote      = rx("^[ \t]*>.*$", [.anchorsMatchLines])
        static let rxListMarker = rx("^[ \t]*([-*+]|\\d+\\.)[ \t]", [.anchorsMatchLines])
        static let rxLink       = rx("\\[[^\\]]+\\]\\([^\\)]+\\)")
    }
}

/// Color palettes for the editor themes.
enum Palette {
    struct EditorColors {
        let background, text, caret, selection: NSColor
        let heading, strong, code, quote, marker, link: NSColor
    }

    static func editor(_ theme: EditorTheme) -> EditorColors {
        switch theme {
        case .dark:
            return EditorColors(
                background: hex(0x1E1E1E), text: hex(0xD4D4D4),
                caret: hex(0xAEAFAD), selection: hex(0x264F78),
                heading: hex(0x569CD6), strong: hex(0xE5C07B),
                code: hex(0xCE9178), quote: hex(0x6A9955),
                marker: hex(0xC586C0), link: hex(0x4EC9B0))
        case .light:
            return EditorColors(
                background: hex(0xFFFFFF), text: hex(0x1F2328),
                caret: hex(0x1F2328), selection: hex(0xBBDFFF),
                heading: hex(0x0550AE), strong: hex(0x953800),
                code: hex(0xA31515), quote: hex(0x116329),
                marker: hex(0x8250DF), link: hex(0x0A7EA4))
        }
    }

    static func hex(_ v: Int) -> NSColor {
        NSColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255.0,
                green: CGFloat((v >> 8) & 0xFF) / 255.0,
                blue: CGFloat(v & 0xFF) / 255.0, alpha: 1.0)
    }
}
