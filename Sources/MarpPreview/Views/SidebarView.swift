import SwiftUI

struct SidebarView: View {
    @ObservedObject var workspace: MarpWorkspace

    var body: some View {
        VStack(spacing: 0) {
            Picker("Sidebar", selection: $workspace.sidebarTab) {
                ForEach(SidebarTab.allCases) { tab in
                    Label(tab.title(language: workspace.language), systemImage: tab.systemImage)
                        .tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(10)

            Divider()

            switch workspace.sidebarTab {
            case .slides:
                slideList
            case .files:
                fileList
            }
        }
        .navigationSplitViewColumnWidth(min: 200, ideal: 250, max: 320)
    }

    private var slideList: some View {
        List {
            ForEach(workspace.deck.slides) { slide in
                Button {
                    workspace.setSlide(slide.index)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 5)
                                .fill(workspace.currentSlideIndex == slide.index ? Color.accentColor : Color.secondary.opacity(0.18))
                            Text("\(slide.index + 1)")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(workspace.currentSlideIndex == slide.index ? .white : .secondary)
                        }
                        .frame(width: 32, height: 24)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(slide.title)
                                .font(.subheadline)
                                .lineLimit(1)
                            Text(slide.summary)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
        }
        .listStyle(.sidebar)
    }

    private var fileList: some View {
        List {
            Section {
                Button {
                    workspace.openFilePanel()
                } label: {
                    Label(workspace.text(.openMarkdown), systemImage: "doc")
                }

                Button {
                    workspace.openFolderPanel()
                } label: {
                    Label(workspace.text(.openFolder), systemImage: "folder")
                }
            }

            if !workspace.projectFiles.isEmpty {
                Section(workspace.text(.project)) {
                    ForEach(workspace.projectFiles, id: \.self) { url in
                        Button {
                            workspace.openFile(url)
                        } label: {
                            fileRow(url, isCurrent: url == workspace.currentFileURL)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if !workspace.recentFiles.isEmpty {
                Section(workspace.text(.recent)) {
                    ForEach(workspace.recentFiles, id: \.self) { url in
                        Button {
                            workspace.openRecentFile(url)
                        } label: {
                            fileRow(url, isCurrent: url == workspace.currentFileURL)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .listStyle(.sidebar)
    }

    private func fileRow(_ url: URL, isCurrent: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: isCurrent ? "doc.text.fill" : "doc.text")
                .foregroundStyle(isCurrent ? Color.accentColor : Color.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(url.displayName)
                    .lineLimit(1)
                if let folder = workspace.projectFolderURL {
                    Text(relativePath(for: url, in: folder))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 3)
    }

    private func relativePath(for url: URL, in folder: URL) -> String {
        let base = folder.path
        let path = url.path
        guard path.hasPrefix(base) else { return url.deletingLastPathComponent().path }
        return String(path.dropFirst(base.count)).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }
}
