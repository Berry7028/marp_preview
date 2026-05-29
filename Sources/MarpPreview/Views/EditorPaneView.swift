import SwiftUI

struct EditorPaneView: View {
    @ObservedObject var workspace: MarpWorkspace

    var body: some View {
        VStack(spacing: 0) {
            editorToolbar
            MarkdownEditorView(text: $workspace.markdown) { slideIndex in
                workspace.setSlide(slideIndex)
            }
        }
        .background(.regularMaterial)
    }

    private var editorToolbar: some View {
        HStack(spacing: 8) {
            Button {
                workspace.insertSnippet("\nmarp: true\n")
            } label: {
                Label("Marp", systemImage: "checkmark.seal")
            }
            .help(workspace.text(.insertMarp))

            Button {
                workspace.insertSnippet("\ntheme: \(workspace.theme.rawValue)\n")
            } label: {
                Label(workspace.text(.theme), systemImage: "paintpalette")
            }
            .help(workspace.text(.insertTheme))

            Button {
                workspace.insertSnippet("\npaginate: true\n")
            } label: {
                Label(workspace.text(.paginate), systemImage: "number")
            }
            .help(workspace.text(.insertPaginate))

            Button {
                workspace.insertSlideBreak()
            } label: {
                Label(workspace.text(.slideBreak), systemImage: "rectangle.split.2x1")
            }
            .help(workspace.text(.insertSlideBreak))

            Menu {
                Button(workspace.text(.insertHeading)) { workspace.insertSnippet("\n## \(workspace.text(.heading))\n") }
                Button(workspace.text(.insertList)) { workspace.insertSnippet("\n- Item\n- Item\n") }
                Button(workspace.text(.insertTable)) { workspace.insertSnippet("\n| Column | Value |\n| --- | --- |\n| Item | Detail |\n") }
                Button(workspace.text(.insertCodeBlock)) { workspace.insertSnippet("\n```swift\nprint(\"Hello\")\n```\n") }
                Button(workspace.text(.insertPresenterNote)) { workspace.insertSnippet("\n<!-- Speaker note -->\n") }
            } label: {
                Label(workspace.text(.insert), systemImage: "plus.square")
            }
            .help(workspace.text(.markdownHelpers))

            Spacer()

            Text(workspace.hasUnsavedChanges ? workspace.text(.unsaved) : workspace.text(.saved))
                .font(.caption)
                .foregroundStyle(workspace.hasUnsavedChanges ? .orange : .secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .buttonStyle(.bordered)
        .controlSize(.small)
    }
}
