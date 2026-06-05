import Foundation
import AppKit
import CoreGraphics

class WorkspaceRestoreService {
    static let shared = WorkspaceRestoreService()
    
    private init() {}
    
    func restoreWorkspace(_ workspace: Workspace) async throws {
        try await restoreApps(workspace.apps)
        try await restoreFolders(workspace.folders)
        await BrowserCaptureService.shared.restoreBrowserTabs(workspace.browserTabs)
    }
    
    private func restoreApps(_ apps: [AppInfo]) async throws {
        for app in apps {
            try await restoreApp(app)
        }
    }
    
    private func restoreApp(_ app: AppInfo) async throws {
        let workspace = NSWorkspace.shared
        
        if let appURL = workspace.urlForApplication(withBundleIdentifier: app.bundleIdentifier) {
            if !isAppRunning(bundleID: app.bundleIdentifier) {
                try await workspace.openApplication(at: appURL, configuration: .init())
                try await Task.sleep(nanoseconds: 1_000_000_000)
            }
            
            for window in app.windows {
                try? await Task.sleep(nanoseconds: 300_000_000)
                setWindowFrame(window, forApp: app)
            }
            
            if app.isHidden {
                if let runningApp = workspace.runningApplications.first(where: { $0.bundleIdentifier == app.bundleIdentifier }) {
                    runningApp.hide()
                }
            }
        }
    }
    
    private func isAppRunning(bundleID: String) -> Bool {
        return NSWorkspace.shared.runningApplications.contains { $0.bundleIdentifier == bundleID }
    }
    
    private func setWindowFrame(_ window: WindowInfo, forApp app: AppInfo) {
        let applescript = """
        tell application "System Events"
            tell process "\(app.appName)"
                try
                    set allWindows to windows
                    repeat with w in allWindows
                        try
                            set wName to name of w
                            if wName contains "\(window.title.replacingOccurrences(of: "\"", with: "\\\""))" or (count of allWindows) = 1 then
                                set position of w to {\(Int(window.frame.origin.x)), \(Int(window.frame.origin.y))}
                                set size of w to {\(Int(window.frame.width)), \(Int(window.frame.height))}
                                exit repeat
                            end if
                        end try
                    end repeat
                end try
            end tell
        end tell
        """
        
        if let script = NSAppleScript(source: applescript) {
            var error: NSDictionary?
            script.executeAndReturnError(&error)
            if let error = error {
                print("Error setting window frame: \(error)")
            }
        }
    }
    
    func restoreFolders(_ folders: [FolderItem]) async throws {
        for folder in folders {
            try await restoreFolder(folder)
        }
    }
    
    private func restoreFolder(_ folder: FolderItem) async throws {
        let fileURL = URL(fileURLWithPath: folder.path)
        
        if FileManager.default.fileExists(atPath: folder.path) {
            let applescript = """
            tell application "Finder"
                try
                    set targetFolder to POSIX file "\(folder.path)" as alias
                    open targetFolder
                    activate
                end try
            end tell
            """
            
            if let script = NSAppleScript(source: applescript) {
                var error: NSDictionary?
                script.executeAndReturnError(&error)
                if let error = error {
                    print("Error opening folder: \(error)")
                }
            }
            
            try? await Task.sleep(nanoseconds: 300_000_000)
        }
    }
    
    func closeAllWindowsExcept(excludedApps: [String] = []) async {
        let workspace = NSWorkspace.shared
        
        for app in workspace.runningApplications {
            guard let bundleID = app.bundleIdentifier,
                  !excludedApps.contains(bundleID),
                  bundleID != Bundle.main.bundleIdentifier else {
                continue
            }
            
            let applescript = """
            tell application "System Events"
                tell process "\(app.localizedName ?? "")"
                    try
                        close every window
                    end try
                end tell
            end tell
            """
            
            if let script = NSAppleScript(source: applescript) {
                var error: NSDictionary?
                script.executeAndReturnError(&error)
            }
            
            try? await Task.sleep(nanoseconds: 200_000_000)
        }
    }
}
