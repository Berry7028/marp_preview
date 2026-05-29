import SwiftUI

struct SettingsView: View {
    @ObservedObject var workspace: MarpWorkspace

    var body: some View {
        Form {
            Picker(workspace.text(.language), selection: $workspace.language) {
                ForEach(AppLanguage.allCases) { language in
                    Text(AppLocalizer.text(language == .english ? .english : .japanese, language: workspace.language))
                        .tag(language)
                }
            }
            .pickerStyle(.segmented)

            Text(workspace.text(.languageDescription))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(width: 420)
    }
}
