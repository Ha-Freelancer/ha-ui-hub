import SwiftUI
import UIKit
import WebKit

struct StudioWebPage: View {
    @State private var loadFailed = false
    @State private var download: StudioFileDownload?

    private let page: URL?
    private let title: String

    init(resource: String = "index", title: String = "Studio webpage") {
        self.page = Bundle.main.url(forResource: resource, withExtension: "html", subdirectory: "StudioWeb")
        self.title = title
    }

    var body: some View {
        Group {
            if let page, !loadFailed {
                StudioWebView(page: page, loadFailed: $loadFailed, download: $download)
            } else {
                ContentUnavailableView {
                    Label("Studio webpage unavailable", systemImage: "globe")
                } description: {
                    Text("The bundled webpage could not be opened.")
                } actions: {
                    if page != nil {
                        Button("Try again") { loadFailed = false }
                    }
                }
                .environment(\.colorScheme, .dark)
            }
        }
        .background(StudioTheme.canvas.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(StudioTheme.canvas, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(StudioTheme.paper)
        .sheet(item: $download) { file in
            NavigationStack {
                VStack(alignment: .leading, spacing: 14) {
                    Text(file.url.lastPathComponent).font(.headline)
                    ShareLink(item: file.url) {
                        Label("Save or share file", systemImage: "arrow.down.to.line")
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(24)
                .navigationTitle("Download file")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { download = nil }
                    }
                }
            }
            .tint(StudioTheme.canvas)
        }
    }
}

private struct StudioFileDownload: Identifiable {
    let url: URL
    var id: URL { url }
}

private struct StudioWebView: UIViewRepresentable {
    let page: URL
    @Binding var loadFailed: Bool
    @Binding var download: StudioFileDownload?

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        webView.navigationDelegate = context.coordinator
        let background = UIColor(StudioTheme.canvas)
        webView.isOpaque = false
        webView.backgroundColor = background
        webView.underPageBackgroundColor = background
        webView.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(
            directory: page.deletingLastPathComponent().appendingPathComponent("downloads", isDirectory: true),
            loadFailed: $loadFailed,
            download: $download
        )
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let directory: URL
        @Binding private var loadFailed: Bool
        @Binding private var download: StudioFileDownload?

        init(directory: URL, loadFailed: Binding<Bool>, download: Binding<StudioFileDownload?>) {
            self.directory = directory
            _loadFailed = loadFailed
            _download = download
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if (action.shouldPerformDownload || action.navigationType == .linkActivated),
               let url = action.request.url, url.isFileURL,
               url.deletingLastPathComponent().resolvingSymlinksInPath().path == directory.resolvingSymlinksInPath().path,
               FileManager.default.fileExists(atPath: url.path) {
                decisionHandler(.cancel)
                download = StudioFileDownload(url: url)
            } else {
                decisionHandler(.allow)
            }
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            recordFailure(error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            recordFailure(error)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            loadFailed = true
        }

        private func recordFailure(_ error: Error) {
            if (error as? URLError)?.code != .cancelled {
                loadFailed = true
            }
        }
    }
}
