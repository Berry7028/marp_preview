import Foundation
@preconcurrency import WebKit

enum MarpCoreBridgeError: LocalizedError {
    case missingRendererResource([String])
    case rendererUnavailable
    case invalidRendererResponse

    var errorDescription: String? {
        switch self {
        case .missingRendererResource(let searchedPaths):
            "Bundled marp-core renderer was not found. Searched: \(searchedPaths.joined(separator: ", "))"
        case .rendererUnavailable:
            "Bundled marp-core renderer did not initialize."
        case .invalidRendererResponse:
            "Bundled marp-core renderer returned an invalid response."
        }
    }
}

@MainActor
final class MarpCoreBridge: NSObject, WKNavigationDelegate {
    private let webView: WKWebView
    private var didLoadRenderer = false
    private var loadError: Error?
    private var loadContinuations: [CheckedContinuation<Void, Error>] = []

    override init() {
        let configuration = WKWebViewConfiguration()
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true

        var initializationError: Error?
        var baseURL: URL?

        do {
            let rendererURL = try Self.rendererResourceURL()
            baseURL = rendererURL.deletingLastPathComponent()
            let rendererScript = try String(contentsOf: rendererURL, encoding: .utf8)
            let userScript = WKUserScript(source: rendererScript, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
            configuration.userContentController.addUserScript(userScript)
        } catch {
            initializationError = error
        }

        webView = WKWebView(frame: .zero, configuration: configuration)
        super.init()
        webView.navigationDelegate = self

        if let initializationError {
            failLoading(initializationError)
        } else {
            webView.loadHTMLString(Self.bootstrapHTML, baseURL: baseURL)
        }
    }

    func render(markdown: String, theme: MarpTheme) async throws -> MarpDeck {
        try await waitUntilRendererLoaded()

        let markdownLiteral = try javaScriptStringLiteral(markdown)
        let themeLiteral = try javaScriptStringLiteral(theme.rawValue)
        let script = "window.MarpPreviewRenderer.renderDeck(\(markdownLiteral), \(themeLiteral));"
        let result = try await webView.evaluateJavaScript(script)

        guard let json = result as? String else {
            throw MarpCoreBridgeError.invalidRendererResponse
        }

        let payload = try JSONDecoder().decode(MarpCoreRenderPayload.self, from: Data(json.utf8))
        return payload.deck(theme: theme)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Task { @MainActor in
            do {
                let isReady = try await webView.evaluateJavaScript(
                    "typeof window.MarpPreviewRenderer === 'object' && typeof window.MarpPreviewRenderer.renderDeck === 'function'"
                )

                if (isReady as? Bool) == true {
                    finishLoading()
                } else {
                    failLoading(MarpCoreBridgeError.rendererUnavailable)
                }
            } catch {
                failLoading(error)
            }
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        failLoading(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        failLoading(error)
    }

    private func waitUntilRendererLoaded() async throws {
        if didLoadRenderer {
            return
        }

        if let loadError {
            throw loadError
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            loadContinuations.append(continuation)
        }
    }

    private func finishLoading() {
        guard !didLoadRenderer else { return }
        didLoadRenderer = true
        let continuations = loadContinuations
        loadContinuations.removeAll()
        continuations.forEach { $0.resume() }
    }

    private func failLoading(_ error: Error) {
        loadError = error
        let continuations = loadContinuations
        loadContinuations.removeAll()
        continuations.forEach { $0.resume(throwing: error) }
    }

    private func javaScriptStringLiteral(_ value: String) throws -> String {
        let data = try JSONSerialization.data(withJSONObject: [value], options: [])
        guard let arrayLiteral = String(data: data, encoding: .utf8) else {
            throw MarpCoreBridgeError.invalidRendererResponse
        }

        return String(arrayLiteral.dropFirst().dropLast())
    }

    private static func rendererResourceURL() throws -> URL {
        let fileManager = FileManager.default
        var searchedPaths: [String] = []

        if let bundled = Bundle.main.url(forResource: "marp-renderer", withExtension: "js") {
            searchedPaths.append(bundled.path)
            if fileManager.fileExists(atPath: bundled.path) {
                return bundled
            }
        }

        let workingDirectory = URL(fileURLWithPath: fileManager.currentDirectoryPath)
            .appendingPathComponent("Resources/marp-renderer.js")
        searchedPaths.append(workingDirectory.path)
        if fileManager.fileExists(atPath: workingDirectory.path) {
            return workingDirectory
        }

        let sourceRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let sourceTree = sourceRoot.appendingPathComponent("Resources/marp-renderer.js")
        searchedPaths.append(sourceTree.path)
        if fileManager.fileExists(atPath: sourceTree.path) {
            return sourceTree
        }

        throw MarpCoreBridgeError.missingRendererResource(searchedPaths)
    }

    private static let bootstrapHTML = """
    <!doctype html>
    <html>
    <head>
      <meta charset="utf-8">
    </head>
    <body></body>
    </html>
    """
}

private struct MarpCoreRenderPayload: Decodable {
    var css: String
    var source: String
    var warning: String?
    var slides: [MarpCoreSlidePayload]

    func deck(theme: MarpTheme) -> MarpDeck {
        MarpDeck(
            source: source,
            theme: theme,
            css: css,
            directives: [:],
            slides: slides.isEmpty ? MarpDeck.empty.slides : slides.map(\.slide),
            warning: warning
        )
    }
}

private struct MarpCoreSlidePayload: Decodable {
    var index: Int
    var rawMarkdown: String
    var html: String
    var title: String
    var plainText: String
    var speakerNotes: String

    var slide: MarpSlide {
        MarpSlide(
            index: index,
            rawMarkdown: rawMarkdown,
            contentMarkdown: rawMarkdown.trimmingCharacters(in: .whitespacesAndNewlines),
            html: html,
            speakerNotes: speakerNotes,
            plainText: plainText,
            titleText: title
        )
    }
}
