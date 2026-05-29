import SwiftUI

struct PresentationOverlayView: View {
    @ObservedObject var workspace: MarpWorkspace

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black
                .ignoresSafeArea()

            GeometryReader { proxy in
                WebSlideView(
                    html: MarpRenderer.slideHTML(
                        for: workspace.deck,
                        index: workspace.currentSlideIndex,
                        scale: 1.0,
                        viewportSize: proxy.size
                    )
                )
            }
            .padding(28)

            HStack(spacing: 8) {
                Button {
                    workspace.previousSlide()
                } label: {
                    Image(systemName: "chevron.left")
                }
                .disabled(workspace.currentSlideIndex == 0)

                Text("\(workspace.currentSlideIndex + 1) / \(workspace.deck.slideCount)")
                    .font(.caption)
                    .foregroundStyle(.white)
                    .monospacedDigit()
                    .frame(width: 64)

                Button {
                    workspace.nextSlide()
                } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(workspace.currentSlideIndex >= workspace.deck.slideCount - 1)

                Button {
                    workspace.stopPresentation()
                } label: {
                    Image(systemName: "xmark")
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .padding(14)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
            .padding(16)
        }
        .focusable()
        .onKeyPress(.escape) {
            workspace.stopPresentation()
            return .handled
        }
        .onKeyPress(.rightArrow) {
            workspace.nextSlide()
            return .handled
        }
        .onKeyPress(.leftArrow) {
            workspace.previousSlide()
            return .handled
        }
        .onKeyPress(.space) {
            workspace.nextSlide()
            return .handled
        }
    }
}
