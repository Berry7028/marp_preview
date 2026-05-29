import SwiftUI

struct WorkspaceCommands: Commands {
    @ObservedObject var workspace: MarpWorkspace

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button(workspace.text(.openMarkdown)) {
                workspace.openFilePanel()
            }
            .keyboardShortcut("o")

            Button(workspace.text(.openFolder)) {
                workspace.openFolderPanel()
            }
            .keyboardShortcut("o", modifiers: [.command, .shift])
        }

        CommandGroup(after: .saveItem) {
            Button(workspace.text(.save)) {
                workspace.save()
            }
            .keyboardShortcut("s")

            Button(workspace.text(.saveAs)) {
                workspace.saveAs()
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])
        }

        CommandMenu(workspace.text(.previewMenu)) {
            Button(workspace.mode == .edit ? workspace.text(.previewMode) : workspace.text(.editMode)) {
                workspace.toggleMode()
            }
            .keyboardShortcut("e")

            Divider()

            Button(workspace.text(.previousSlide)) {
                workspace.previousSlide()
            }
            .keyboardShortcut(.leftArrow, modifiers: [])

            Button(workspace.text(.nextSlide)) {
                workspace.nextSlide()
            }
            .keyboardShortcut(.rightArrow, modifiers: [])

            Button(workspace.text(.firstSlide)) {
                workspace.firstSlide()
            }
            .keyboardShortcut(.leftArrow, modifiers: [.command])

            Button(workspace.text(.lastSlide)) {
                workspace.lastSlide()
            }
            .keyboardShortcut(.rightArrow, modifiers: [.command])

            Divider()

            Button(workspace.text(.commandPalette)) {
                workspace.showCommandPalette = true
            }
            .keyboardShortcut("k")

            Button(workspace.text(.export)) {
                workspace.showExportSheet = true
            }
            .keyboardShortcut("e", modifiers: [.command, .shift])

            Button(workspace.text(.startPresentation)) {
                workspace.startPresentation()
            }
            .keyboardShortcut("f", modifiers: [.command, .shift])
        }

        CommandMenu("Marp") {
            Picker(workspace.text(.theme), selection: $workspace.theme) {
                ForEach(MarpTheme.allCases) { theme in
                    Text(theme.title).tag(theme)
                }
            }

            Divider()

            Button(workspace.text(.insertSlideBreak)) {
                workspace.insertSlideBreak()
            }
            .keyboardShortcut("-", modifiers: [.command])

            Button(workspace.text(.toggleNotes)) {
                workspace.showNotes.toggle()
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
        }
    }
}
