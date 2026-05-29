import SwiftUI

struct PreviewPaneView: View {
    @ObservedObject var workspace: MarpWorkspace

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                GeometryReader { proxy in
                    WebSlideView(
                        html: MarpRenderer.slideHTML(
                            for: workspace.deck,
                            index: workspace.currentSlideIndex,
                            scale: workspace.zoom,
                            viewportSize: proxy.size
                        )
                    )
                    .background(.thinMaterial)
                }
                .frame(minWidth: 360, minHeight: 260)

                if let warning = workspace.deck.warning {
                    Text(warning)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(8)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                        .padding(12)
                }
            }

            previewFooter

            if workspace.showNotes {
                NotesView(workspace: workspace, slide: workspace.currentSlide)
            }
        }
    }

    private var previewFooter: some View {
        HStack(spacing: 10) {
            Button {
                workspace.previousSlide()
            } label: {
                Image(systemName: "chevron.left")
            }
            .disabled(workspace.currentSlideIndex == 0)
            .help(workspace.text(.previousSlide))

            Text("\(workspace.currentSlideIndex + 1) / \(workspace.deck.slideCount)")
                .font(.caption)
                .monospacedDigit()
                .frame(width: 64)

            Button {
                workspace.nextSlide()
            } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(workspace.currentSlideIndex >= workspace.deck.slideCount - 1)
            .help(workspace.text(.nextSlide))

            Divider()
                .frame(height: 18)

            Image(systemName: "minus.magnifyingglass")
                .foregroundStyle(.secondary)
            Slider(value: Binding(
                get: { workspace.zoom },
                set: { workspace.setZoom($0) }
            ), in: 0.5...2.0, step: 0.1)
            .frame(width: 150)
            Image(systemName: "plus.magnifyingglass")
                .foregroundStyle(.secondary)

            Button(workspace.text(.fit)) {
                workspace.setZoom(1)
            }
            .help(workspace.text(.resetZoom))

            Button {
                workspace.startPresentation()
            } label: {
                Label(workspace.text(.present), systemImage: "play.fill")
            }
            .help(workspace.text(.startPresentation))

            Spacer()

            Button {
                workspace.showNotes.toggle()
            } label: {
                Image(systemName: workspace.showNotes ? "note.text" : "note.text.badge.plus")
            }
            .help(workspace.text(.toggleNotes))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.regularMaterial)
        .buttonStyle(.bordered)
        .controlSize(.small)
    }
}

private struct NotesView: View {
    @ObservedObject var workspace: MarpWorkspace
    var slide: MarpSlide

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(workspace.text(.presenterNotes), systemImage: "note.text")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(slide.speakerNotes.isEmpty ? workspace.text(.noNotes) : slide.speakerNotes)
                .font(.callout)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 70, alignment: .topLeading)
        .background(.regularMaterial)
    }
}
