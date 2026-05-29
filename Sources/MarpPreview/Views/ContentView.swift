import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @ObservedObject var workspace: MarpWorkspace
    @ObservedObject private var openFileRouter = OpenFileRouter.shared

    var body: some View {
        NavigationSplitView(columnVisibility: $workspace.columnVisibility) {
            SidebarView(workspace: workspace)
        } detail: {
            detail
        }
        .navigationTitle(workspace.documentTitle)
        .toolbar {
            toolbarItems
        }
        .sheet(isPresented: $workspace.showCommandPalette) {
            CommandPaletteView(workspace: workspace)
        }
        .sheet(isPresented: $workspace.showExportSheet) {
            ExportSheetView(workspace: workspace)
        }
        .alert(item: $workspace.exportStatus) { status in
            Alert(
                title: Text(status.title),
                message: Text(status.message),
                dismissButton: .default(Text("OK"))
            )
        }
        .dropDestination(for: URL.self) { urls, _ in
            _ = workspace.handleDroppedURLs(urls)
        }
        .onReceive(openFileRouter.$pendingURLs) { urls in
            guard !urls.isEmpty else { return }
            workspace.handlePendingOpenURLs(openFileRouter.consumePendingURLs())
        }
    }

    @ViewBuilder
    private var detail: some View {
        if workspace.mode == .edit {
            HSplitView {
                EditorPaneView(workspace: workspace)
                    .frame(minWidth: 320, idealWidth: 500)
                PreviewPaneView(workspace: workspace)
                    .frame(minWidth: 360)
            }
        } else {
            PreviewPaneView(workspace: workspace)
        }
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button {
                workspace.toggleSidebar()
            } label: {
                Image(systemName: "sidebar.left")
            }
            .help(workspace.text(.toggleSidebar))
        }

        ToolbarItemGroup {
            Picker(workspace.text(.mode), selection: $workspace.mode) {
                ForEach(AppMode.allCases) { mode in
                    Label(mode.title(language: workspace.language), systemImage: mode.systemImage)
                        .tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 170)

            Picker(workspace.text(.theme), selection: $workspace.theme) {
                ForEach(MarpTheme.allCases) { theme in
                    Text(theme.title).tag(theme)
                }
            }
            .frame(width: 120)

            Button {
                workspace.showCommandPalette = true
            } label: {
                Image(systemName: "command")
            }
            .help(workspace.text(.commandPalette))

            Button {
                workspace.save()
            } label: {
                Image(systemName: "square.and.arrow.down")
            }
            .help(workspace.text(.save))

            Button {
                workspace.showExportSheet = true
            } label: {
                Image(systemName: "square.and.arrow.up")
            }
            .help(workspace.text(.export))

            Button {
                workspace.startPresentation()
            } label: {
                Image(systemName: "play.fill")
            }
            .help(workspace.text(.startPresentation))
        }
    }
}
