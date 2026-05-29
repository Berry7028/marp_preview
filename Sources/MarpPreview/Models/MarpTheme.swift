import Foundation

enum MarpTheme: String, CaseIterable, Identifiable {
    case `default`
    case gaia
    case uncover

    var id: String { rawValue }

    var title: String {
        switch self {
        case .default: "Default"
        case .gaia: "Gaia"
        case .uncover: "Uncover"
        }
    }

    var cssClass: String {
        switch self {
        case .default: "theme-default"
        case .gaia: "theme-gaia"
        case .uncover: "theme-uncover"
        }
    }

    var backgroundColor: String {
        switch self {
        case .default: "#f7f7f4"
        case .gaia: "#f3f7fb"
        case .uncover: "#111317"
        }
    }

    var foregroundColor: String {
        switch self {
        case .default: "#232323"
        case .gaia: "#123048"
        case .uncover: "#f4f5f7"
        }
    }

    var accentColor: String {
        switch self {
        case .default: "#2f6f73"
        case .gaia: "#2e78b7"
        case .uncover: "#f0c95c"
        }
    }
}
