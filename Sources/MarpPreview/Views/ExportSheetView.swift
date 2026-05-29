import AppKit
import SwiftUI

struct ExportSheetView: View {
    @ObservedObject var workspace: MarpWorkspace
    @Environment(\.dismiss) private var dismiss
    @State private var format: ExportFormat = .pdf
    @State private var destination: URL?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(workspace.text(.export))
                .font(.title2)
                .fontWeight(.semibold)

            Picker(workspace.text(.format), selection: $format) {
                ForEach(ExportFormat.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)

            HStack(spacing: 8) {
                Text(destination?.path ?? workspace.text(.noDestinationSelected))
                    .font(.callout)
                    .foregroundStyle(destination == nil ? .secondary : .primary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button {
                    chooseDestination()
                } label: {
                    Label(workspace.text(.choose), systemImage: "folder")
                }
            }

            Text(format == .png && workspace.deck.slideCount > 1 ? workspace.text(.exportMultiplePNG) : workspace.text(.exportLocalOnly))
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Spacer()
                Button(workspace.text(.cancel)) {
                    dismiss()
                }
                Button(workspace.text(.export)) {
                    if let destination {
                        workspace.export(format: format, to: destination)
                        dismiss()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(destination == nil)
            }
        }
        .padding(22)
        .frame(width: 520)
        .onChange(of: format) { _, _ in
            destination = nil
        }
    }

    private func chooseDestination() {
        let panel = NSSavePanel()
        panel.title = "\(workspace.text(.export)) \(format.title)"
        panel.allowedContentTypes = [format.contentType]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = defaultFileName()

        if panel.runModal() == .OK {
            destination = panel.url
        }
    }

    private func defaultFileName() -> String {
        let base = workspace.currentFileURL?.deletingPathExtension().lastPathComponent ?? "slides"
        return "\(base).\(format.fileExtension)"
    }
}
