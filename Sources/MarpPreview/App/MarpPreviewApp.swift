import SwiftUI

@main
struct MarpPreviewApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var workspace = MarpWorkspace()

    var body: some Scene {
        WindowGroup("Marp Preview") {
            ContentView(workspace: workspace)
                .frame(minWidth: 1120, minHeight: 720)
        }
        .defaultSize(width: 1280, height: 820)
        .commands {
            WorkspaceCommands(workspace: workspace)
        }

        Settings {
            SettingsView(workspace: workspace)
        }
    }
}
