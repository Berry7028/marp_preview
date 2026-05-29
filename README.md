# Marp Preview

SwiftUI + WKWebView based macOS app for previewing, editing, presenting, and exporting Marp Markdown.

## Run

```bash
./script/build_and_run.sh
```

Codex also has a `Run` action wired through `.codex/environments/environment.toml`.

## Current Implementation

- Edit mode with Markdown editor, syntax coloring, snippets, and debounced preview updates.
- Preview mode with slide navigation, zoom, thumbnails, notes, and theme switching.
- Presentation window with borderless black chrome and slide controls.
- File open/save, folder scan, drag and drop, recent files, and Markdown document type metadata.
- Export service for HTML, PDF, PNG, and PPTX.
- Official `@marp-team/marp-core` rendering bundled into `Resources/marp-renderer.js`.
- Swift tests for official renderer bridging and all export formats.

## Notes

Run `npm run build:marp-renderer` after changing `script/marp-renderer-entry.js` or updating `@marp-team/marp-core`. The app build script runs that bundle step before staging the macOS app.
