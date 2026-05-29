import AppKit
import Foundation

@MainActor
final class OpenFileRouter: ObservableObject {
    static let shared = OpenFileRouter()

    @Published var pendingURLs: [URL] = []

    private init() {}

    func enqueue(_ urls: [URL]) {
        pendingURLs.append(contentsOf: urls.filter(\.isMarkdownFile))
    }

    func consumePendingURLs() -> [URL] {
        let urls = pendingURLs
        pendingURLs.removeAll()
        return urls
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        Task { @MainActor in
            OpenFileRouter.shared.enqueue(urls)
        }
    }
}
