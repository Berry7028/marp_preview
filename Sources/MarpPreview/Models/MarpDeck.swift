import Foundation

struct MarpDeck: Equatable {
    var source: String
    var theme: MarpTheme
    var css: String
    var directives: [String: String]
    var slides: [MarpSlide]
    var warning: String?

    static let empty = MarpDeck(
        source: "",
        theme: .default,
        css: "",
        directives: [:],
        slides: [
            MarpSlide(index: 0, rawMarkdown: "", contentMarkdown: "# Empty", html: "<section><h1>Empty</h1></section>", speakerNotes: "", plainText: "Empty")
        ],
        warning: nil
    )

    static func renderingFailure(message: String, source: String, theme: MarpTheme) -> MarpDeck {
        MarpDeck(
            source: source,
            theme: theme,
            css: "",
            directives: [:],
            slides: [
                MarpSlide(
                    index: 0,
                    rawMarkdown: source,
                    contentMarkdown: "# Render Failed",
                    html: """
                    <section class="render-error">
                      <h1>Render Failed</h1>
                      <p>\(message.htmlEscaped)</p>
                    </section>
                    """,
                    speakerNotes: "",
                    plainText: message,
                    titleText: "Render Failed"
                )
            ],
            warning: message
        )
    }

    var slideCount: Int { slides.count }

    func slide(at index: Int) -> MarpSlide {
        slides[clamped(index: index)]
    }

    func clamped(index: Int) -> Int {
        guard !slides.isEmpty else { return 0 }
        return min(max(index, 0), slides.count - 1)
    }
}

struct MarpSlide: Identifiable, Equatable {
    var index: Int
    var rawMarkdown: String
    var contentMarkdown: String
    var html: String
    var speakerNotes: String
    var plainText: String
    var titleText: String? = nil

    var id: Int { index }

    var title: String {
        if let titleText, !titleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return titleText.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        let lines = contentMarkdown.components(separatedBy: .newlines)
        if let heading = lines.first(where: { $0.trimmingCharacters(in: .whitespaces).hasPrefix("#") }) {
            return heading.replacingOccurrences(of: "#", with: "").trimmingCharacters(in: .whitespaces)
        }

        if let first = plainText.components(separatedBy: .newlines).first(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) {
            return first.trimmingCharacters(in: .whitespaces)
        }

        return "Slide \(index + 1)"
    }

    var summary: String {
        let compact = plainText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && !$0.hasPrefix("#") }
            .joined(separator: " ")

        if compact.isEmpty {
            return "No body text"
        }

        return String(compact.prefix(90))
    }
}
