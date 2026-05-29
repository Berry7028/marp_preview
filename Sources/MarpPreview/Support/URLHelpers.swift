import Foundation
import UniformTypeIdentifiers

extension UTType {
    static var marpMarkdown: UTType {
        UTType(filenameExtension: "md") ?? .plainText
    }
}

extension URL {
    var displayName: String {
        lastPathComponent.isEmpty ? path : lastPathComponent
    }

    var isMarkdownFile: Bool {
        let type = (try? resourceValues(forKeys: [.contentTypeKey]).contentType)
        if type?.conforms(to: .text) == true && pathExtension.lowercased() == "md" {
            return true
        }
        return pathExtension.lowercased() == "md" || pathExtension.lowercased() == "markdown"
    }
}
