import Foundation
import Combine

class StorageService {
    static let shared = StorageService()
    
    private init() {}
    
    private var storageURL: URL {
        let fileManager = FileManager.default
        let appSupportDir = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDir = appSupportDir.appendingPathComponent("WorkspaceRestore", isDirectory: true)
        
        if !fileManager.fileExists(atPath: appDir.path) {
            try? fileManager.createDirectory(at: appDir, withIntermediateDirectories: true)
        }
        
        return appDir.appendingPathComponent("workspaces.json")
    }
    
    func saveWorkspaces(_ workspaces: [Workspace]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        encoder.dateEncodingStrategy = .iso8601
        
        let data = try encoder.encode(workspaces)
        try data.write(to: storageURL, options: .atomic)
    }
    
    func loadWorkspaces() throws -> [Workspace] {
        guard FileManager.default.fileExists(atPath: storageURL.path) else {
            return []
        }
        
        let data = try Data(contentsOf: storageURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try decoder.decode([Workspace].self, from: data)
    }
    
    func exportWorkspace(_ workspace: Workspace, to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        encoder.dateEncodingStrategy = .iso8601
        
        let data = try encoder.encode(workspace)
        try data.write(to: url, options: .atomic)
    }
    
    func importWorkspace(from url: URL) throws -> Workspace {
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        return try decoder.decode(Workspace.self, from: data)
    }
}

class SettingsService {
    static let shared = SettingsService()
    
    private init() {}
    
    @Published var autoSaveEnabled: Bool {
        didSet { UserDefaults.standard.set(autoSaveEnabled, forKey: "autoSaveEnabled") }
    }
    
    @Published var autoSaveInterval: TimeInterval {
        didSet { UserDefaults.standard.set(autoSaveInterval, forKey: "autoSaveInterval") }
    }
    
    @Published var closeOtherAppsOnRestore: Bool {
        didSet { UserDefaults.standard.set(closeOtherAppsOnRestore, forKey: "closeOtherAppsOnRestore") }
    }
    
    @Published var showInMenuBar: Bool {
        didSet { UserDefaults.standard.set(showInMenuBar, forKey: "showInMenuBar") }
    }
    
    @Published var launchAtLogin: Bool {
        didSet { UserDefaults.standard.set(launchAtLogin, forKey: "launchAtLogin") }
    }
    
    init() {
        let defaults = UserDefaults.standard
        self.autoSaveEnabled = defaults.object(forKey: "autoSaveEnabled") as? Bool ?? false
        self.autoSaveInterval = defaults.object(forKey: "autoSaveInterval") as? TimeInterval ?? 300
        self.closeOtherAppsOnRestore = defaults.object(forKey: "closeOtherAppsOnRestore") as? Bool ?? false
        self.showInMenuBar = defaults.object(forKey: "showInMenuBar") as? Bool ?? true
        self.launchAtLogin = defaults.object(forKey: "launchAtLogin") as? Bool ?? false
    }
}
