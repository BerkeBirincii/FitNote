import SwiftUI
import UIKit
import WebKit

struct WorkoutModeSelectionView: View {
    let onModeSelected: (WorkoutMode) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(Strings.WorkoutCreation.chooseMode)
                        .font(.title3.weight(.semibold))
                    Text(Strings.WorkoutCreation.chooseModeHint)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                ForEach(WorkoutMode.allCases) { mode in
                    Button {
                        onModeSelected(mode)
                    } label: {
                        WorkoutModeCard(mode: mode)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("creation.mode.\(mode.automationID)")
                }
            }
            .padding(16)
        }
        .navigationTitle(Strings.WorkoutCreation.newWorkout)
    }
}

private struct WorkoutModeCard: View {
    let mode: WorkoutMode

    private var isEmphasized: Bool {
        mode == .quickAdd
    }

    private var backgroundColor: Color {
        isEmphasized ? Color.accentColor.opacity(0.10) : Color(uiColor: .secondarySystemBackground)
    }

    private var borderColor: Color {
        isEmphasized ? Color.accentColor.opacity(0.24) : Color(uiColor: .separator).opacity(0.16)
    }

    private var iconBackgroundColor: Color {
        isEmphasized ? Color.accentColor.opacity(0.12) : Color(uiColor: .tertiarySystemFill)
    }

    @ViewBuilder
    private var iconView: some View {
        switch mode {
        case .quickAdd:
            AnimatedGIFWebView(resourceName: "quick-add-electricity", contentScale: 1.14)
        case .manualAdd:
            AnimatedGIFWebView(resourceName: "manual-add-swipe-down", contentScale: 0.86)
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            iconView
                .frame(width: 42, height: 42)
                .background(iconBackgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(mode.title)
                    .font(.headline)

                Text(mode.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 12)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, minHeight: 96, alignment: .leading)
        .padding(.horizontal, 18)
        .padding(.vertical, 18)
        .background(backgroundColor)
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(borderColor, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct AnimatedGIFWebView: UIViewRepresentable {
    let resourceName: String
    let contentScale: CGFloat

    final class Coordinator {
        var loadedResourceName: String?
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.isUserInteractionEnabled = false
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        updateUIView(webView, context: context)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.loadedResourceName != resourceName else { return }
        context.coordinator.loadedResourceName = resourceName
        loadGIF(named: resourceName, into: webView)
    }

    private func loadGIF(named name: String, into webView: WKWebView) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "gif") else {
            webView.loadHTMLString("", baseURL: nil)
            return
        }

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
            overflow: hidden;
          }
          body {
            display: flex;
            align-items: center;
            justify-content: center;
          }
          img {
            width: \(Int(contentScale * 100))%;
            height: \(Int(contentScale * 100))%;
            object-fit: contain;
            display: block;
          }
        </style>
        </head>
        <body>
          <img src="\(url.lastPathComponent)" alt="" />
        </body>
        </html>
        """

        webView.loadHTMLString(html, baseURL: url.deletingLastPathComponent())
    }
}

#Preview {
    NavigationStack {
        WorkoutModeSelectionView(onModeSelected: { _ in })
    }
}
