import Foundation
import UniformTypeIdentifiers

enum ExportFormat: String, CaseIterable, Identifiable {
    case pdf
    case png
    case pptx
    case html

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pdf: "PDF"
        case .png: "PNG"
        case .pptx: "PPTX"
        case .html: "HTML"
        }
    }

    var fileExtension: String {
        switch self {
        case .pdf: "pdf"
        case .png: "png"
        case .pptx: "pptx"
        case .html: "html"
        }
    }

    var contentType: UTType {
        switch self {
        case .pdf: .pdf
        case .png: .png
        case .pptx: UTType(filenameExtension: "pptx") ?? .data
        case .html: .html
        }
    }
}

struct ExportStatus: Identifiable, Equatable {
    let id = UUID()
    var title: String
    var message: String
    var isError: Bool
}
