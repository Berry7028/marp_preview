import SwiftUI

struct CommandPaletteView: View {
    @ObservedObject var workspace: MarpWorkspace
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "command")
                    .foregroundStyle(.secondary)
                TextField(workspace.text(.searchCommands), text: $query)
                    .textFieldStyle(.plain)
            }
            .padding(10)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))

            ScrollView {
                LazyVStack(spacing: 0) {
                    let commands = filteredCommands
                    ForEach(Array(commands.enumerated()), id: \.element.id) { index, command in
                        Button {
                            command.action()
                            dismiss()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: command.systemImage)
                                    .frame(width: 22)
                                    .foregroundStyle(.secondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(command.title)
                                    Text(command.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .contentShape(Rectangle())
                            .padding(.vertical, 9)
                            .padding(.horizontal, 8)
                        }
                        .buttonStyle(.plain)

                        if index < commands.count - 1 {
                            Divider()
                                .padding(.leading, 40)
                        }
                    }
                }
            }
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
        }
        .padding(16)
        .frame(width: 520, height: 420)
    }

    private var filteredCommands: [CommandItem] {
        let commands = makeCommands()
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !needle.isEmpty else { return commands }
        return commands.filter {
            $0.title.lowercased().contains(needle) || $0.subtitle.lowercased().contains(needle)
        }
    }

    private func makeCommands() -> [CommandItem] {
        [
            CommandItem(title: workspace.text(.toggleMode), subtitle: workspace.text(.toggleModeSubtitle), systemImage: "rectangle.split.2x1") {
                workspace.toggleMode()
            },
            CommandItem(title: workspace.text(.nextSlide), subtitle: workspace.text(.nextSlide), systemImage: "chevron.right") {
                workspace.nextSlide()
            },
            CommandItem(title: workspace.text(.previousSlide), subtitle: workspace.text(.previousSlide), systemImage: "chevron.left") {
                workspace.previousSlide()
            },
            CommandItem(title: workspace.text(.insertSlideBreak), subtitle: workspace.text(.slideBreak), systemImage: "rectangle.split.2x1") {
                workspace.insertSlideBreak()
                workspace.mode = .edit
            },
            CommandItem(title: workspace.text(.themeDefault), subtitle: workspace.text(.themeDefault), systemImage: "paintpalette") {
                workspace.theme = .default
            },
            CommandItem(title: workspace.text(.themeGaia), subtitle: workspace.text(.themeGaia), systemImage: "paintpalette") {
                workspace.theme = .gaia
            },
            CommandItem(title: workspace.text(.themeUncover), subtitle: workspace.text(.themeUncover), systemImage: "paintpalette") {
                workspace.theme = .uncover
            },
            CommandItem(title: workspace.text(.export), subtitle: workspace.text(.exportHelp), systemImage: "square.and.arrow.up") {
                workspace.showExportSheet = true
            },
            CommandItem(title: workspace.text(.openMarkdown), subtitle: "Markdown", systemImage: "doc") {
                workspace.openFilePanel()
            },
            CommandItem(title: workspace.text(.save), subtitle: "Markdown", systemImage: "square.and.arrow.down") {
                workspace.save()
            },
            CommandItem(title: workspace.text(.startPresentation), subtitle: workspace.text(.startPresentationSubtitle), systemImage: "play.fill") {
                workspace.startPresentation()
            }
        ]
    }
}

private struct CommandItem: Identifiable {
    let id = UUID()
    var title: String
    var subtitle: String
    var systemImage: String
    var action: () -> Void
}
