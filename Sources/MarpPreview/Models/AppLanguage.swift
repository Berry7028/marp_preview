import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case japanese = "ja"

    var id: String { rawValue }
}

enum AppString: String {
    case cancel
    case choose
    case commandPalette
    case editMode
    case english
    case export
    case exportComplete
    case exportFailed
    case exportHelp
    case exportLocalOnly
    case exportMultiplePNG
    case files
    case firstSlide
    case fit
    case format
    case gaiaTheme
    case heading
    case insert
    case insertCodeBlock
    case insertHeading
    case insertList
    case insertMarp
    case insertPaginate
    case insertPresenterNote
    case insertSlideBreak
    case insertTable
    case insertTheme
    case japanese
    case language
    case languageDescription
    case lastSlide
    case markdownHelpers
    case mode
    case newSlideTitle
    case nextSlide
    case noDestinationSelected
    case noNotes
    case openFailed
    case openFolder
    case openMarkdown
    case openProjectFolder
    case openRecentMissing
    case paginate
    case present
    case presenterNotes
    case previewMenu
    case previewMode
    case previousSlide
    case project
    case recent
    case resetZoom
    case save
    case saveAs
    case saveFailed
    case saved
    case searchCommands
    case settings
    case slideBreak
    case slides
    case startPresentation
    case startPresentationSubtitle
    case theme
    case themeDefault
    case themeGaia
    case themeUncover
    case toggleMode
    case toggleModeSubtitle
    case toggleNotes
    case toggleSidebar
    case uncoverTheme
    case unsaved
    case unsavedChanges
    case unsavedChangesQuestion
    case discard
}

enum AppLocalizer {
    static func text(_ key: AppString, language: AppLanguage) -> String {
        switch language {
        case .english:
            english[key] ?? key.rawValue
        case .japanese:
            japanese[key] ?? english[key] ?? key.rawValue
        }
    }

    private static let english: [AppString: String] = [
        .cancel: "Cancel",
        .choose: "Choose",
        .commandPalette: "Command Palette",
        .editMode: "Edit Mode",
        .english: "English",
        .export: "Export",
        .exportComplete: "Export Complete",
        .exportFailed: "Export Failed",
        .exportHelp: "Choose PDF, PNG, PPTX, or HTML",
        .exportLocalOnly: "Export runs locally and does not send document data outside this Mac.",
        .exportMultiplePNG: "Multiple slides export as a folder of numbered PNG files.",
        .files: "Files",
        .firstSlide: "First Slide",
        .fit: "Fit",
        .format: "Format",
        .gaiaTheme: "Theme: Gaia",
        .heading: "Heading",
        .insert: "Insert",
        .insertCodeBlock: "Code Block",
        .insertHeading: "Heading",
        .insertList: "List",
        .insertMarp: "Insert marp: true",
        .insertPaginate: "Insert paginate directive",
        .insertPresenterNote: "Presenter Note",
        .insertSlideBreak: "Insert Slide Break",
        .insertTable: "Table",
        .insertTheme: "Insert theme directive",
        .japanese: "Japanese",
        .language: "Language",
        .languageDescription: "Choose the display language used by Marp Preview.",
        .lastSlide: "Last Slide",
        .markdownHelpers: "Markdown helpers",
        .mode: "Mode",
        .newSlideTitle: "New Slide",
        .nextSlide: "Next Slide",
        .noDestinationSelected: "No destination selected",
        .noNotes: "No notes for this slide.",
        .openFailed: "Open Failed",
        .openFolder: "Open Folder...",
        .openMarkdown: "Open Markdown...",
        .openProjectFolder: "Open Project Folder",
        .openRecentMissing: "File Missing",
        .paginate: "Paginate",
        .present: "Present",
        .presenterNotes: "Presenter Notes",
        .previewMenu: "Preview",
        .previewMode: "Preview Mode",
        .previousSlide: "Previous Slide",
        .project: "Project",
        .recent: "Recent",
        .resetZoom: "Reset zoom",
        .save: "Save",
        .saveAs: "Save As...",
        .saveFailed: "Save Failed",
        .saved: "Saved",
        .searchCommands: "Search commands",
        .settings: "Settings",
        .slideBreak: "Slide Break",
        .slides: "Slides",
        .startPresentation: "Start Presentation",
        .startPresentationSubtitle: "Show slides without editor chrome",
        .theme: "Theme",
        .themeDefault: "Theme: Default",
        .themeGaia: "Theme: Gaia",
        .themeUncover: "Theme: Uncover",
        .toggleMode: "Toggle Mode",
        .toggleModeSubtitle: "Switch preview and edit",
        .toggleNotes: "Toggle Presenter Notes",
        .toggleSidebar: "Toggle sidebar",
        .uncoverTheme: "Theme: Uncover",
        .unsaved: "Unsaved",
        .unsavedChanges: "Unsaved Changes",
        .unsavedChangesQuestion: "Save changes before continuing?",
        .discard: "Discard"
    ]

    private static let japanese: [AppString: String] = [
        .cancel: "キャンセル",
        .choose: "選択",
        .commandPalette: "コマンドパレット",
        .editMode: "編集モード",
        .english: "英語",
        .export: "エクスポート",
        .exportComplete: "エクスポート完了",
        .exportFailed: "エクスポート失敗",
        .exportHelp: "PDF / PNG / PPTX / HTML を選択",
        .exportLocalOnly: "エクスポートはローカルで実行され、文書データは外部送信されません。",
        .exportMultiplePNG: "複数スライドは番号付き PNG のフォルダとして書き出します。",
        .files: "ファイル",
        .firstSlide: "先頭スライド",
        .fit: "フィット",
        .format: "形式",
        .gaiaTheme: "テーマ: Gaia",
        .heading: "見出し",
        .insert: "挿入",
        .insertCodeBlock: "コードブロック",
        .insertHeading: "見出し",
        .insertList: "リスト",
        .insertMarp: "marp: true を挿入",
        .insertPaginate: "paginate ディレクティブを挿入",
        .insertPresenterNote: "発表者ノート",
        .insertSlideBreak: "スライド区切りを挿入",
        .insertTable: "表",
        .insertTheme: "theme ディレクティブを挿入",
        .japanese: "日本語",
        .language: "言語",
        .languageDescription: "Marp Preview の表示言語を選択します。",
        .lastSlide: "最後のスライド",
        .markdownHelpers: "Markdown 補助",
        .mode: "モード",
        .newSlideTitle: "新しいスライド",
        .nextSlide: "次のスライド",
        .noDestinationSelected: "保存先が選択されていません",
        .noNotes: "このスライドにノートはありません。",
        .openFailed: "開けませんでした",
        .openFolder: "フォルダを開く...",
        .openMarkdown: "Markdown を開く...",
        .openProjectFolder: "プロジェクトフォルダを開く",
        .openRecentMissing: "ファイルが見つかりません",
        .paginate: "ページ番号",
        .present: "発表",
        .presenterNotes: "発表者ノート",
        .previewMenu: "プレビュー",
        .previewMode: "プレビューモード",
        .previousSlide: "前のスライド",
        .project: "プロジェクト",
        .recent: "最近使った項目",
        .resetZoom: "倍率をリセット",
        .save: "保存",
        .saveAs: "名前を付けて保存...",
        .saveFailed: "保存失敗",
        .saved: "保存済み",
        .searchCommands: "コマンドを検索",
        .settings: "設定",
        .slideBreak: "区切り",
        .slides: "スライド",
        .startPresentation: "発表を開始",
        .startPresentationSubtitle: "編集 UI を隠してスライドを表示",
        .theme: "テーマ",
        .themeDefault: "テーマ: Default",
        .themeGaia: "テーマ: Gaia",
        .themeUncover: "テーマ: Uncover",
        .toggleMode: "モード切替",
        .toggleModeSubtitle: "プレビューと編集を切り替え",
        .toggleNotes: "発表者ノートを切替",
        .toggleSidebar: "サイドバーを切替",
        .uncoverTheme: "テーマ: Uncover",
        .unsaved: "未保存",
        .unsavedChanges: "未保存の変更",
        .unsavedChangesQuestion: "続行する前に変更を保存しますか？",
        .discard: "破棄"
    ]
}
