import SwiftUI
import WebKit

struct MuscleIconView: UIViewRepresentable {
    let muscles: [String]
    let side: String

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.isUserInteractionEnabled = false
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        loadBody(into: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        loadBody(into: webView)
    }

    private func loadBody(into webView: WKWebView) {
        guard let svgURL = Bundle.main.url(
            forResource: side,
            withExtension: "svg",
            subdirectory: "WebResources"
        ) ?? Bundle.main.url(forResource: side, withExtension: "svg") else {
            return
        }

        guard var svgContent = try? String(contentsOf: svgURL) else { return }

        for muscle in muscles {
            svgContent = svgContent.replacingOccurrences(
                of: "id=\"\(muscle)\"",
                with: "id=\"\(muscle)\" class=\"highlighted\""
            )
        }

        let html = """
        <html>
        <head>
        <meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0'>
        <style>
          * { margin: 0; padding: 0; }
          html, body { background: transparent; width: 100%; height: 100%; overflow: hidden; }
          svg { width: 100%; height: 100%; }
          polygon, path, rect, ellipse, circle { fill: #C8C8D0; }
          .highlighted { fill: #1A82F7 !important; stroke: #0044BB; stroke-width: 2; }
        </style>
        </head>
        <body>\(svgContent)</body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: svgURL.deletingLastPathComponent())
    }
}
