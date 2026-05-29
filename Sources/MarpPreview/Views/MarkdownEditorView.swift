import AppKit
import SwiftUI

struct MarkdownEditorView: NSViewRepresentable {
    @Binding var text: String
    var onSlideIndexChanged: (Int) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, onSlideIndexChanged: onSlideIndexChanged)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true

        let textView = NSTextView()
        textView.delegate = context.coordinator
        textView.string = text
        textView.isRichText = false
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.usesFindPanel = true
        textView.allowsUndo = true
        textView.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textColor = .labelColor
        textView.insertionPointColor = .controlAccentColor
        textView.backgroundColor = .clear
        textView.textContainerInset = NSSize(width: 18, height: 18)
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: scrollView.contentSize.width, height: CGFloat.greatestFiniteMagnitude)
        textView.minSize = NSSize(width: 0, height: scrollView.contentSize.height)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]

        scrollView.documentView = textView
        context.coordinator.highlight(textView)
        textView.setSelectedRange(NSRange(location: 0, length: 0))
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.text = $text
        context.coordinator.onSlideIndexChanged = onSlideIndexChanged

        guard let textView = scrollView.documentView as? NSTextView else { return }
        if textView.string != text {
            context.coordinator.isApplyingProgrammaticChange = true
            textView.string = text
            context.coordinator.highlight(textView)
            context.coordinator.isApplyingProgrammaticChange = false
        }
    }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        var text: Binding<String>
        var onSlideIndexChanged: (Int) -> Void
        var isApplyingProgrammaticChange = false

        init(text: Binding<String>, onSlideIndexChanged: @escaping (Int) -> Void) {
            self.text = text
            self.onSlideIndexChanged = onSlideIndexChanged
        }

        func textDidChange(_ notification: Notification) {
            guard !isApplyingProgrammaticChange,
                  let textView = notification.object as? NSTextView else { return }

            text.wrappedValue = textView.string
            highlight(textView)
            updateSlideIndex(textView)
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            updateSlideIndex(textView)
        }

        func highlight(_ textView: NSTextView) {
            let selectedRange = textView.selectedRange()
            let string = textView.string as NSString
            let fullRange = NSRange(location: 0, length: string.length)
            let storage = textView.textStorage
            let baseFont = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            let baseColor = NSColor.labelColor

            storage?.beginEditing()
            storage?.setAttributes([
                .font: baseFont,
                .foregroundColor: baseColor
            ], range: fullRange)

            string.enumerateSubstrings(in: fullRange, options: [.byLines, .substringNotRequired]) { _, range, _, _ in
                let line = string.substring(with: range)
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                let color: NSColor?
                let font: NSFont?

                if trimmed == "---" {
                    color = .controlAccentColor
                    font = .monospacedSystemFont(ofSize: 14, weight: .semibold)
                } else if trimmed.hasPrefix("#") {
                    color = .systemBlue
                    font = .monospacedSystemFont(ofSize: 14, weight: .semibold)
                } else if trimmed.hasPrefix("<!--") {
                    color = .secondaryLabelColor
                    font = .monospacedSystemFont(ofSize: 14, weight: .regular)
                } else if trimmed.hasPrefix("marp:") || trimmed.hasPrefix("theme:") || trimmed.hasPrefix("paginate:") {
                    color = .systemPurple
                    font = .monospacedSystemFont(ofSize: 14, weight: .medium)
                } else if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") {
                    color = .systemGreen
                    font = nil
                } else {
                    color = nil
                    font = nil
                }

                if let color {
                    storage?.addAttribute(.foregroundColor, value: color, range: range)
                }
                if let font {
                    storage?.addAttribute(.font, value: font, range: range)
                }
            }

            storage?.endEditing()
            textView.setSelectedRange(selectedRange)
        }

        private func updateSlideIndex(_ textView: NSTextView) {
            let nsString = textView.string as NSString
            let location = min(textView.selectedRange().location, nsString.length)
            let prefix = nsString.substring(to: location)
            onSlideIndexChanged(slideIndex(forPrefix: prefix, fullText: textView.string))
        }

        private func slideIndex(forPrefix prefix: String, fullText: String) -> Int {
            var lines = prefix.components(separatedBy: "\n")
            if hasFrontMatter(in: fullText), let secondFence = lines.dropFirst().firstIndex(where: { $0.trimmingCharacters(in: .whitespaces) == "---" }) {
                if lines.count <= secondFence + 1 {
                    return 0
                }
                lines = Array(lines[(secondFence + 1)...])
            }

            return lines
                .filter { $0.trimmingCharacters(in: .whitespaces) == "---" }
                .count
        }

        private func hasFrontMatter(in string: String) -> Bool {
            let lines = string.components(separatedBy: "\n")
            guard lines.first?.trimmingCharacters(in: .whitespaces) == "---" else { return false }
            return lines.dropFirst().contains(where: { $0.trimmingCharacters(in: .whitespaces) == "---" })
        }
    }
}
