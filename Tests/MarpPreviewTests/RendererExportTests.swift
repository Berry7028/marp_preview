import Foundation
import Testing
@testable import MarpPreview

struct RendererExportTests {
    @Test
    @MainActor
    func rendererSplitsSlidesAndNotes() async throws {
        let markdown = """
        ---
        marp: true
        paginate: true
        ---

        # First

        Body

        <!-- Note one -->

        ---

        ## Second

        - Item
        """

        let deck = try await MarpCoreBridge().render(markdown: markdown, theme: .default)

        #expect(deck.slideCount == 2)
        #expect(deck.slide(at: 0).title == "First")
        #expect(deck.slide(at: 0).speakerNotes == "Note one")
        #expect(deck.slide(at: 1).html.contains("<ul>"))
        #expect(deck.css.contains("div.marpit"))
    }

    @Test
    @MainActor
    func exportsAllSupportedFormats() async throws {
        let deck = try await MarpCoreBridge().render(markdown: Self.fixtureMarkdown, theme: .gaia)
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("MarpPreviewTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let html = try ExportService.export(deck: deck, format: .html, to: root.appendingPathComponent("slides.html"))
        let pdf = try ExportService.export(deck: deck, format: .pdf, to: root.appendingPathComponent("slides.pdf"))
        let png = try ExportService.export(deck: deck, format: .png, to: root.appendingPathComponent("slides.png"))
        let pptx = try ExportService.export(deck: deck, format: .pptx, to: root.appendingPathComponent("slides.pptx"))

        #expect(FileManager.default.fileExists(atPath: html.path))
        #expect(FileManager.default.fileExists(atPath: pdf.path))
        #expect(FileManager.default.fileExists(atPath: pptx.path))
        #expect(FileManager.default.fileExists(atPath: png.path))

        #expect((try Data(contentsOf: html)).count > 100)
        #expect((try Data(contentsOf: pdf)).count > 100)
        #expect((try Data(contentsOf: pptx)).count > 100)
    }

    private static let fixtureMarkdown = """
    ---
    marp: true
    paginate: true
    ---

    # Export Test

    PDF, PNG, PPTX, HTML
    """
}
