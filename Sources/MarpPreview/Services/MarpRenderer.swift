import CoreGraphics
import Foundation

enum MarpRenderer {
    static func htmlDocument(for deck: MarpDeck, currentSlide: Int? = nil, scale: Double = 1, viewportSize: CGSize? = nil) -> String {
        let indexes: [Int]
        if let currentSlide {
            indexes = [deck.clamped(index: currentSlide)]
        } else {
            indexes = deck.slides.indices.map { $0 }
        }

        let body = indexes.map { index in
            let slide = deck.slide(at: index)
            return """
            <div class="slide-shell" data-slide-index="\(index)">
              <div class="marpit">
                \(slide.html)
              </div>
            </div>
            """
        }.joined(separator: "\n")

        return """
        <!doctype html>
        <html>
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <style>
          \(deck.css)
          \(baseCSS(scale: scale, singleSlide: currentSlide != nil, viewportSize: viewportSize))
          </style>
        </head>
        <body>
          <main class="deck">
            \(body)
          </main>
        </body>
        </html>
        """
    }

    static func slideHTML(for deck: MarpDeck, index: Int, scale: Double, viewportSize: CGSize? = nil) -> String {
        htmlDocument(for: deck, currentSlide: index, scale: scale, viewportSize: viewportSize)
    }

    private static func baseCSS(scale: Double, singleSlide: Bool, viewportSize: CGSize?) -> String {
        let width = slideWidth(scale: scale, singleSlide: singleSlide, viewportSize: viewportSize)
        return """
        :root {
          color-scheme: light dark;
          --slide-width: \(width)px;
        }

        html, body {
          margin: 0;
          \(singleSlide ? "height: 100%;" : "min-height: 100%;")
          background: transparent;
          font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "Helvetica Neue", sans-serif;
        }

        body {
          display: grid;
          place-items: center;
          padding: \(singleSlide ? "20px" : "24px");
          box-sizing: border-box;
          \(singleSlide ? "overflow: hidden;" : "")
        }

        .deck {
          width: 100%;
          \(singleSlide ? "height: 100%;" : "")
          display: grid;
          gap: 28px;
          place-items: center;
        }

        .slide-shell {
          width: var(--slide-width);
          max-width: 100%;
          aspect-ratio: 16 / 9;
          display: grid;
          place-items: center;
        }

        .slide-shell > .marpit {
          width: 100%;
          height: 100%;
          display: block;
        }

        .slide-shell > .marpit > svg[data-marpit-svg],
        .slide-shell > .marpit > section {
          width: 100%;
          height: 100%;
          display: block;
          border-radius: 18px;
          box-shadow: 0 18px 70px rgba(0, 0, 0, 0.23);
        }

        .slide-shell > .marpit > section {
          box-sizing: border-box;
          padding: 64px;
          background: #f7f7f4;
          color: #232323;
          font-size: 30px;
          overflow: hidden;
        }

        .render-error h1 {
          color: #b42318;
          margin-top: 0;
        }

        @media print {
          html, body {
            background: white;
            padding: 0;
          }

          .deck {
            display: block;
          }

          .slide-shell {
            width: 1280px;
            page-break-after: always;
          }

          .slide-shell > .marpit > svg[data-marpit-svg],
          .slide-shell > .marpit > section {
            box-shadow: none;
            border-radius: 0;
          }
        }
        """
    }

    private static func slideWidth(scale: Double, singleSlide: Bool, viewportSize: CGSize?) -> Int {
        let baseWidth: Double
        if singleSlide, let viewportSize {
            let availableWidth = max(Double(viewportSize.width) - 72, 300)
            let availableHeight = max(Double(viewportSize.height) - 72, 220)
            baseWidth = min(availableWidth, availableHeight * 16 / 9)
        } else {
            baseWidth = 1280
        }

        return Int(max(280, min(baseWidth * scale, 1280)))
    }
}
