import Foundation

enum AppMode: String, CaseIterable, Identifiable {
    case preview
    case edit

    var id: String { rawValue }

    func title(language: AppLanguage) -> String {
        switch self {
        case .preview: AppLocalizer.text(.previewMode, language: language)
        case .edit: AppLocalizer.text(.editMode, language: language)
        }
    }

    var systemImage: String {
        switch self {
        case .preview: "play.rectangle"
        case .edit: "square.and.pencil"
        }
    }
}

enum SidebarTab: String, CaseIterable, Identifiable {
    case slides
    case files

    var id: String { rawValue }

    func title(language: AppLanguage) -> String {
        switch self {
        case .slides: AppLocalizer.text(.slides, language: language)
        case .files: AppLocalizer.text(.files, language: language)
        }
    }

    var systemImage: String {
        switch self {
        case .slides: "rectangle.grid.1x2"
        case .files: "folder"
        }
    }
}
