import SwiftUI
import UIKit
import WebKit

struct MuscleIconView: UIViewRepresentable {
    let muscles: [String]
    let side: String

    final class Coordinator {
        var lastRenderKey: RenderKey?
    }

    struct RenderKey: Equatable {
        let muscles: [String]
        let side: String
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.isUserInteractionEnabled = false
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        context.coordinator.lastRenderKey = renderKey
        loadBody(into: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.lastRenderKey != renderKey else { return }
        context.coordinator.lastRenderKey = renderKey
        loadBody(into: webView)
    }

    private func loadBody(into webView: WKWebView) {
        guard let svgURL = Bundle.main.url(
            forResource: side,
            withExtension: "svg",
            subdirectory: "WebResources"
        ) ?? Bundle.main.url(forResource: side, withExtension: "svg") else {
            loadFallback(
                into: webView,
                title: "Muscle map unavailable",
                message: "The \(side) illustration could not be found."
            )
            return
        }

        do {
            var svgContent = try String(contentsOf: svgURL)

            let baseFill = cssColor(for: .tertiarySystemFill, traits: webView.traitCollection)
            let baseStroke = cssColor(for: .separator, traits: webView.traitCollection)
            let highlight = cssColor(
                for: UIColor(named: "AccentColor") ?? .systemBlue,
                traits: webView.traitCollection
            )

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
              polygon, path, rect, ellipse, circle { fill: \(baseFill); stroke: \(baseStroke); stroke-width: 1.15; }
              .highlighted { fill: \(highlight) !important; stroke: \(highlight); stroke-width: 1.8; }
            </style>
            </head>
            <body>\(svgContent)</body>
            </html>
            """

            webView.loadHTMLString(html, baseURL: svgURL.deletingLastPathComponent())
        } catch {
            loadFallback(
                into: webView,
                title: "Muscle map unavailable",
                message: "The illustration could not be loaded."
            )
        }
    }

    private func cssColor(for color: UIColor, traits: UITraitCollection) -> String {
        let resolved = color.resolvedColor(with: traits)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        if !resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
            var white: CGFloat = 0
            resolved.getWhite(&white, alpha: &alpha)
            red = white
            green = white
            blue = white
        }

        return String(
            format: "rgba(%d,%d,%d,%.3f)",
            Int(round(red * 255)),
            Int(round(green * 255)),
            Int(round(blue * 255)),
            alpha
        )
    }

    private var renderKey: RenderKey {
        RenderKey(muscles: muscles.sorted(), side: side)
    }

    private func loadFallback(into webView: WKWebView, title: String, message: String) {
        let textColor = cssColor(for: .secondaryLabel, traits: webView.traitCollection)
        let borderColor = cssColor(for: .separator, traits: webView.traitCollection)
        let backgroundColor = cssColor(for: .secondarySystemBackground, traits: webView.traitCollection)

        let html = """
        <html>
        <head>
        <meta name='viewport' content='width=device-width, initial-scale=1.0, maximum-scale=1.0'>
        <style>
          html, body {
            margin: 0;
            padding: 0;
            width: 100%;
            height: 100%;
            background: transparent;
          }
          body {
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: -apple-system, BlinkMacSystemFont, sans-serif;
          }
          .fallback {
            max-width: 100%;
            padding: 12px;
            border: 1px solid \(borderColor);
            border-radius: 12px;
            background: \(backgroundColor);
            color: \(textColor);
            text-align: center;
            font-size: 12px;
            line-height: 1.4;
          }
          .fallback strong {
            display: block;
            margin-bottom: 4px;
          }
        </style>
        </head>
        <body>
          <div class='fallback'>
            <strong>\(title)</strong>
            <span>\(message)</span>
          </div>
        </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: nil)
    }
}
