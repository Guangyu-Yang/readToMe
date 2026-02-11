import SwiftUI
import WebKit

struct ContentWebView: NSViewRepresentable {
    let html: String?

    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        let currentHTML = html ?? ""
        if currentHTML != context.coordinator.lastHTML {
            context.coordinator.lastHTML = currentHTML
            if currentHTML.isEmpty {
                let placeholder = """
                <html><head><meta name="color-scheme" content="light dark"></head>
                <body style="font-family: -apple-system; color-scheme: light dark; color: #999;
                    display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0;">
                <p>Enter a URL or open a PDF to get started...</p>
                </body></html>
                """
                webView.loadHTMLString(placeholder, baseURL: nil)
            } else {
                webView.loadHTMLString(currentHTML, baseURL: nil)
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject, WKNavigationDelegate {
        var lastHTML = ""

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping @MainActor @Sendable (WKNavigationActionPolicy) -> Void) {
            if navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url {
                NSWorkspace.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }
    }
}
