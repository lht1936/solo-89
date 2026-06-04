import Foundation
import SwiftUI

struct Workspace: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var icon: String
    var category: WorkspaceCategory
    var createdAt: Date
    var updatedAt: Date
    var apps: [AppInfo] = []
    var folders: [FolderItem] = []
    var browserTabs: [BrowserTab] = []
    var notes: String = ""
    
    enum WorkspaceCategory: String, Codable, CaseIterable, Identifiable {
        case development
        case writing
        case learning
        case design
        case meeting
        case other
        
        var id: String { rawValue }
        
        var displayName: String {
            switch self {
            case .development: return "开发"
            case .writing: return "写作"
            case .learning: return "学习"
            case .design: return "设计"
            case .meeting: return "会议"
            case .other: return "其他"
            }
        }
        
        var iconName: String {
            switch self {
            case .development: return "chevron.left.forwardslash.chevron.right"
            case .writing: return "pencil.line"
            case .learning: return "book.fill"
            case .design: return "paintpalette.fill"
            case .meeting: return "video.fill"
            case .other: return "square.grid.2x2.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .development: return .blue
            case .writing: return .green
            case .learning: return .orange
            case .design: return .pink
            case .meeting: return .purple
            case .other: return .gray
            }
        }
    }
}

struct AppInfo: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var bundleIdentifier: String
    var appName: String
    var iconPath: String?
    var windows: [WindowInfo] = []
    var isHidden: Bool = false
}

struct WindowInfo: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var windowID: Int
    var title: String
    var frame: CGRect
    var isMinimized: Bool
    var isFullScreen: Bool
    var screen: String?
    var ownerName: String
}

struct FolderItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var path: String
    var displayName: String
    var isOpenInFinder: Bool = true
}

struct BrowserTab: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var url: String
    var title: String
    var browser: BrowserType
    var windowIndex: Int
    var tabIndex: Int
    var isActive: Bool = false
}

enum BrowserType: String, Codable, CaseIterable, Identifiable {
    case safari
    case chrome
    case edge
    case firefox
    case arc
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .safari: return "Safari"
        case .chrome: return "Google Chrome"
        case .edge: return "Microsoft Edge"
        case .firefox: return "Firefox"
        case .arc: return "Arc"
        }
    }
    
    var bundleIdentifier: String {
        switch self {
        case .safari: return "com.apple.Safari"
        case .chrome: return "com.google.Chrome"
        case .edge: return "com.microsoft.edgemac"
        case .firefox: return "org.mozilla.firefox"
        case .arc: return "company.thebrowser.Browser"
        }
    }
}
