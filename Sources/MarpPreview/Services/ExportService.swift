import AppKit
import Foundation

enum ExportError: LocalizedError {
    case missingDestination
    case zipToolFailed(String)
    case imageEncodingFailed
    case pdfContextFailed

    var errorDescription: String? {
        switch self {
        case .missingDestination: "A destination URL is required."
        case .zipToolFailed(let message): "PPTX packaging failed: \(message)"
        case .imageEncodingFailed: "PNG image encoding failed."
        case .pdfContextFailed: "PDF context could not be created."
        }
    }
}

enum ExportService {
    static func export(deck: MarpDeck, format: ExportFormat, to destination: URL) throws -> URL {
        switch format {
        case .html:
            try exportHTML(deck: deck, to: destination)
            return destination
        case .pdf:
            try exportPDF(deck: deck, to: destination)
            return destination
        case .png:
            return try exportPNG(deck: deck, to: destination)
        case .pptx:
            try exportPPTX(deck: deck, to: destination)
            return destination
        }
    }

    private static func exportHTML(deck: MarpDeck, to destination: URL) throws {
        let html = MarpRenderer.htmlDocument(for: deck)
        try html.write(to: destination, atomically: true, encoding: .utf8)
    }

    private static func exportPDF(deck: MarpDeck, to destination: URL) throws {
        var mediaBox = CGRect(x: 0, y: 0, width: 1280, height: 720)
        guard let consumer = CGDataConsumer(url: destination as CFURL),
              let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else {
            throw ExportError.pdfContextFailed
        }

        for slide in deck.slides {
            context.beginPDFPage(nil)
            draw(slide: slide, theme: deck.theme, in: mediaBox, context: context)
            context.endPDFPage()
        }

        context.closePDF()
    }

    private static func exportPNG(deck: MarpDeck, to destination: URL) throws -> URL {
        if deck.slides.count == 1 {
            try writePNG(slide: deck.slides[0], theme: deck.theme, to: destination)
            return destination
        }

        let baseName = destination.deletingPathExtension().lastPathComponent
        let outputDirectory = destination.deletingLastPathComponent().appendingPathComponent(baseName, isDirectory: true)
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)

        for slide in deck.slides {
            let file = outputDirectory.appendingPathComponent(String(format: "slide-%03d.png", slide.index + 1))
            try writePNG(slide: slide, theme: deck.theme, to: file)
        }

        return outputDirectory
    }

    private static func writePNG(slide: MarpSlide, theme: MarpTheme, to destination: URL) throws {
        guard let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: 1280,
            pixelsHigh: 720,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bitmapFormat: [.alphaFirst],
            bytesPerRow: 0,
            bitsPerPixel: 0
        ), let graphicsContext = NSGraphicsContext(bitmapImageRep: bitmap) else {
            throw ExportError.imageEncodingFailed
        }

        draw(slide: slide, theme: theme, in: CGRect(x: 0, y: 0, width: 1280, height: 720), context: graphicsContext.cgContext)

        guard let data = bitmap.representation(using: .png, properties: [:]) else {
            throw ExportError.imageEncodingFailed
        }

        try data.write(to: destination, options: .atomic)
    }

    private static func draw(slide: MarpSlide, theme: MarpTheme, in rect: CGRect, context: CGContext) {
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)

        let background = nsColor(hex: theme.backgroundColor)
        let foreground = nsColor(hex: theme.foregroundColor)
        let accent = nsColor(hex: theme.accentColor)

        background.setFill()
        NSBezierPath(rect: rect).fill()

        let inset = rect.insetBy(dx: 82, dy: 70)
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 54, weight: .semibold),
            .foregroundColor: accent
        ]
        let bodyAttributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 30, weight: .regular),
            .foregroundColor: foreground,
            .paragraphStyle: paragraphStyle(lineSpacing: 7)
        ]

        let title = slide.title
        let titleRect = CGRect(x: inset.minX, y: inset.maxY - 92, width: inset.width, height: 76)
        NSString(string: title).draw(with: titleRect, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: titleAttributes)

        let body = slide.plainText
            .components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .dropFirst(title == slide.title ? 1 : 0)
            .joined(separator: "\n")
        let bodyRect = CGRect(x: inset.minX, y: inset.minY, width: inset.width, height: inset.height - 120)
        NSString(string: body).draw(with: bodyRect, options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: bodyAttributes)

        NSGraphicsContext.restoreGraphicsState()
    }

    private static func paragraphStyle(lineSpacing: CGFloat) -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.lineSpacing = lineSpacing
        style.paragraphSpacing = 12
        return style
    }

    private static func nsColor(hex: String) -> NSColor {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard cleaned.count == 6, let value = Int(cleaned, radix: 16) else {
            return .textBackgroundColor
        }

        return NSColor(
            calibratedRed: CGFloat((value >> 16) & 0xff) / 255,
            green: CGFloat((value >> 8) & 0xff) / 255,
            blue: CGFloat(value & 0xff) / 255,
            alpha: 1
        )
    }

    private static func exportPPTX(deck: MarpDeck, to destination: URL) throws {
        let tempRoot = FileManager.default.temporaryDirectory
            .appendingPathComponent("MarpPreview-\(UUID().uuidString)", isDirectory: true)

        try FileManager.default.createDirectory(at: tempRoot, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempRoot) }

        try PPTXPackageWriter.write(deck: deck, to: tempRoot)

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/zip")
        process.currentDirectoryURL = tempRoot
        process.arguments = ["-qr", destination.path, "."]

        let pipe = Pipe()
        process.standardError = pipe
        try process.run()
        process.waitUntilExit()

        if process.terminationStatus != 0 {
            let message = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? "unknown error"
            throw ExportError.zipToolFailed(message)
        }
    }
}
