import SwiftUI
import WebKit

/// Owns the WKWebView so SwiftUI can ask it to render / copy at any time.
@MainActor
final class PreviewController: NSObject, ObservableObject, WKNavigationDelegate {
    let webView: WKWebView
    private var loaded = false
    private var pendingMarkdown = ""
    private var theme = "white"

    override init() {
        let cfg = WKWebViewConfiguration()
        cfg.preferences.setValue(true, forKey: "developerExtrasEnabled")
        webView = WKWebView(frame: .zero, configuration: cfg)
        super.init()
        webView.navigationDelegate = self
        webView.setValue(false, forKey: "drawsBackground") // avoid white flash
        if let res = Bundle.main.resourceURL {
            let html = res.appendingPathComponent("preview.html")
            webView.loadFileURL(html, allowingReadAccessTo: res)
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loaded = true
        rerender()
    }

    func update(markdown: String, theme: String) {
        pendingMarkdown = markdown
        self.theme = theme
        if loaded { rerender() }
    }

    private func rerender() {
        guard let data = try? JSONEncoder().encode(pendingMarkdown),
              let mdJSON = String(data: data, encoding: .utf8) else { return }
        webView.evaluateJavaScript("render(\(mdJSON), '\(theme)');")
    }

    /// Selects the rendered document and copies it as rich text (HTML + RTF)
    /// so it pastes with formatting into Mail, Gmail, Docs, Word, etc.
    func copyForEmail() {
        webView.evaluateJavaScript("copyAll();")
    }
}

struct MarkdownPreview: NSViewRepresentable {
    @ObservedObject var controller: PreviewController
    var markdown: String
    var theme: PreviewTheme

    func makeNSView(context: Context) -> WKWebView {
        controller.webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {
        controller.update(markdown: markdown, theme: theme.token)
    }
}
