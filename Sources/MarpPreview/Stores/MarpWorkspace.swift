import AppKit
import Combine
import Foundation
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class MarpWorkspace: ObservableObject {
    @Published var mode: AppMode = .edit
    @Published var sidebarTab: SidebarTab = .slides
    @Published var columnVisibility: NavigationSplitViewVisibility = .all
    @Published var markdown: String
    @Published var theme: MarpTheme = .default
    @Published var currentSlideIndex: Int = 0
    @Published var zoom: Double = 1
    @Published var showNotes: Bool = true
    @Published var showCommandPalette: Bool = false
    @Published var showExportSheet: Bool = false
    @Published var isPresenting: Bool = false
    @Published var exportStatus: ExportStatus?
    @Published var language: AppLanguage
    @Published private(set) var deck: MarpDeck
    @Published private(set) var currentFileURL: URL?
    @Published private(set) var projectFolderURL: URL?
    @Published private(set) var projectFiles: [URL] = []
    @Published private(set) var recentFiles: [URL] = []

    private var savedMarkdown: String
    private var cancellables = Set<AnyCancellable>()
    private let recentFilesKey = "MarpPreview.recentFiles"
    private static let languageKey = "MarpPreview.language"
    private let marpCoreBridge = MarpCoreBridge()
    private var renderTask: Task<Void, Never>?
    private var presentationWindow: NSWindow?

    init() {
        let initial = Self.defaultDocument
        markdown = initial
        savedMarkdown = initial
        deck = .empty
        language = AppLanguage(rawValue: UserDefaults.standard.string(forKey: Self.languageKey) ?? "") ?? .english

        $markdown
            .dropFirst()
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.refreshDeck()
            }
            .store(in: &cancellables)

        $theme
            .dropFirst()
            .sink { [weak self] _ in
                self?.refreshDeck()
            }
            .store(in: &cancellables)

        $language
            .dropFirst()
            .sink { language in
                UserDefaults.standard.set(language.rawValue, forKey: Self.languageKey)
            }
            .store(in: &cancellables)

        loadRecentFiles()
        refreshDeck()
    }

    deinit {
        renderTask?.cancel()
    }

    var hasUnsavedChanges: Bool {
        markdown != savedMarkdown
    }

    var documentTitle: String {
        let base = currentFileURL?.deletingPathExtension().lastPathComponent ?? "Untitled"
        return hasUnsavedChanges ? "\(base) *" : base
    }

    var currentSlide: MarpSlide {
        deck.slide(at: currentSlideIndex)
    }

    func text(_ key: AppString) -> String {
        AppLocalizer.text(key, language: language)
    }

    func refreshDeck() {
        let source = markdown
        let selectedTheme = theme
        renderTask?.cancel()
        renderTask = Task { [weak self] in
            guard let self else { return }

            do {
                let renderedDeck = try await marpCoreBridge.render(markdown: source, theme: selectedTheme)
                guard !Task.isCancelled else { return }
                applyRenderedDeck(renderedDeck)
            } catch {
                guard !Task.isCancelled else { return }
                applyRenderFailure(error, source: source, theme: selectedTheme)
            }
        }
    }

    func toggleMode() {
        mode = mode == .edit ? .preview : .edit
    }

    func toggleSidebar() {
        columnVisibility = columnVisibility == .all ? .detailOnly : .all
    }

    func nextSlide() {
        currentSlideIndex = deck.clamped(index: currentSlideIndex + 1)
    }

    func previousSlide() {
        currentSlideIndex = deck.clamped(index: currentSlideIndex - 1)
    }

    func firstSlide() {
        currentSlideIndex = 0
    }

    func lastSlide() {
        currentSlideIndex = max(deck.slideCount - 1, 0)
    }

    func startPresentation() {
        guard presentationWindow == nil else {
            presentationWindow?.makeKeyAndOrderFront(nil)
            return
        }

        let source = markdown
        let selectedTheme = theme
        isPresenting = true

        Task { [weak self] in
            guard let self else { return }

            do {
                let renderedDeck = try await marpCoreBridge.render(markdown: source, theme: selectedTheme)
                applyRenderedDeck(renderedDeck)
                openPresentationWindow()
            } catch {
                isPresenting = false
                applyRenderFailure(error, source: source, theme: selectedTheme)
                exportStatus = ExportStatus(title: text(.exportFailed), message: error.localizedDescription, isError: true)
            }
        }
    }

    private func openPresentationWindow() {
        guard presentationWindow == nil else {
            presentationWindow?.makeKeyAndOrderFront(nil)
            return
        }

        let screenFrame = NSScreen.main?.frame ?? NSRect(x: 0, y: 0, width: 1280, height: 720)
        let window = PresentationWindow(
            contentRect: screenFrame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.title = "Marp Presentation"
        window.level = .screenSaver
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.backgroundColor = .black
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: PresentationOverlayView(workspace: self))
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
        presentationWindow = window
    }

    func stopPresentation() {
        presentationWindow?.orderOut(nil)
        presentationWindow?.close()
        presentationWindow = nil
        isPresenting = false
    }

    func setSlide(_ index: Int) {
        currentSlideIndex = deck.clamped(index: index)
    }

    func setZoom(_ value: Double) {
        zoom = min(max(value, 0.5), 2.0)
    }

    func openFilePanel() {
        guard confirmDiscardIfNeeded() else { return }

        let panel = NSOpenPanel()
        panel.title = text(.openMarkdown)
        panel.allowedContentTypes = [.marpMarkdown, .plainText]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true

        if panel.runModal() == .OK, let url = panel.url {
            openFile(url)
        }
    }

    func openFolderPanel() {
        let panel = NSOpenPanel()
        panel.title = text(.openProjectFolder)
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = true
        panel.canChooseFiles = false

        if panel.runModal() == .OK, let url = panel.url {
            loadProjectFolder(url)
        }
    }

    func openFile(_ url: URL) {
        guard confirmDiscardIfNeeded() else { return }

        do {
            let text = try String(contentsOf: url, encoding: .utf8)
            markdown = text
            savedMarkdown = text
            currentFileURL = url
            currentSlideIndex = 0
            addRecentFile(url)
            refreshDeck()
        } catch {
            exportStatus = ExportStatus(title: text(.openFailed), message: error.localizedDescription, isError: true)
        }
    }

    func openRecentFile(_ url: URL) {
        if FileManager.default.fileExists(atPath: url.path) {
            openFile(url)
        } else {
            recentFiles.removeAll { $0 == url }
            persistRecentFiles()
            exportStatus = ExportStatus(title: text(.openRecentMissing), message: url.path, isError: true)
        }
    }

    func save() {
        if let currentFileURL {
            writeMarkdown(to: currentFileURL)
        } else {
            saveAs()
        }
    }

    func saveAs() {
        let panel = NSSavePanel()
        panel.title = text(.save)
        panel.allowedContentTypes = [.marpMarkdown]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = currentFileURL?.lastPathComponent ?? "slides.md"

        if panel.runModal() == .OK, let url = panel.url {
            writeMarkdown(to: url)
        }
    }

    func export(format: ExportFormat, to destination: URL) {
        let source = markdown
        let selectedTheme = theme

        Task { [weak self] in
            guard let self else { return }

            do {
                let renderedDeck = try await marpCoreBridge.render(markdown: source, theme: selectedTheme)
                applyRenderedDeck(renderedDeck)
                let output = try ExportService.export(deck: renderedDeck, format: format, to: destination)
                exportStatus = ExportStatus(title: text(.exportComplete), message: output.path, isError: false)
            } catch {
                applyRenderFailure(error, source: source, theme: selectedTheme)
                exportStatus = ExportStatus(title: text(.exportFailed), message: error.localizedDescription, isError: true)
            }
        }
    }

    func insertSnippet(_ snippet: String) {
        markdown += markdown.hasSuffix("\n") ? snippet : "\n\(snippet)"
    }

    func insertSlideBreak() {
        insertSnippet("\n---\n# \(text(.newSlideTitle))\n")
    }

    func loadProjectFolder(_ url: URL) {
        projectFolderURL = url
        sidebarTab = .files

        let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        )

        let files = (enumerator?.compactMap { $0 as? URL } ?? [])
            .filter(\.isMarkdownFile)
            .sorted { $0.path.localizedStandardCompare($1.path) == .orderedAscending }

        projectFiles = files
        if currentFileURL == nil, let first = files.first {
            openFile(first)
        }
    }

    func handleDroppedURLs(_ urls: [URL]) -> Bool {
        if let folder = urls.first(where: { isDirectory($0) }) {
            loadProjectFolder(folder)
            return true
        }

        if let markdownURL = urls.first(where: \.isMarkdownFile) {
            openFile(markdownURL)
            return true
        }

        return false
    }

    func handlePendingOpenURLs(_ urls: [URL]) {
        guard let first = urls.first(where: \.isMarkdownFile) else { return }
        openFile(first)
    }

    private func writeMarkdown(to url: URL) {
        do {
            try markdown.write(to: url, atomically: true, encoding: .utf8)
            savedMarkdown = markdown
            currentFileURL = url
            addRecentFile(url)
            exportStatus = ExportStatus(title: text(.saved), message: url.path, isError: false)
        } catch {
            exportStatus = ExportStatus(title: text(.saveFailed), message: error.localizedDescription, isError: true)
        }
    }

    private func applyRenderedDeck(_ renderedDeck: MarpDeck) {
        deck = renderedDeck
        currentSlideIndex = renderedDeck.clamped(index: currentSlideIndex)
    }

    private func applyRenderFailure(_ error: Error, source: String, theme: MarpTheme) {
        deck = MarpDeck.renderingFailure(message: error.localizedDescription, source: source, theme: theme)
        currentSlideIndex = 0
    }

    private func confirmDiscardIfNeeded() -> Bool {
        guard hasUnsavedChanges else { return true }

        let alert = NSAlert()
        alert.messageText = text(.unsavedChanges)
        alert.informativeText = text(.unsavedChangesQuestion)
        alert.addButton(withTitle: text(.save))
        alert.addButton(withTitle: text(.discard))
        alert.addButton(withTitle: text(.cancel))

        switch alert.runModal() {
        case .alertFirstButtonReturn:
            save()
            return !hasUnsavedChanges
        case .alertSecondButtonReturn:
            return true
        default:
            return false
        }
    }

    private func isDirectory(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
    }

    private func addRecentFile(_ url: URL) {
        recentFiles.removeAll { $0 == url }
        recentFiles.insert(url, at: 0)
        recentFiles = Array(recentFiles.prefix(8))
        persistRecentFiles()
    }

    private func loadRecentFiles() {
        let paths = UserDefaults.standard.stringArray(forKey: recentFilesKey) ?? []
        recentFiles = paths.map(URL.init(fileURLWithPath:))
    }

    private func persistRecentFiles() {
        UserDefaults.standard.set(recentFiles.map(\.path), forKey: recentFilesKey)
    }

    static let defaultDocument = """
    ---
    marp: true
    theme: default
    paginate: true
    ---

    # Marp Preview

    SwiftUI + WKWebView preview for Marp-style Markdown.

    - Edit on the left
    - Preview on the right
    - Export to PDF, PNG, PPTX, or HTML

    <!-- Speaker note: Start by showing live editing. -->

    ---

    ## Editor Mode

    Type Markdown and the preview updates after a short debounce.

    ```swift
    print("Marp Preview")
    ```

    ---

    ## Presentation Mode

    Use the arrow keys or toolbar buttons to move between slides.

    | Feature | Status |
    | --- | --- |
    | Themes | Default / Gaia / Uncover |
    | Notes | Current slide |
    | Export | Local files |
    """
}
