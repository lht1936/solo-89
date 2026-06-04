import Foundation
import AppKit
import CoreGraphics

class WindowCaptureService {
    static let shared = WindowCaptureService()
    
    private init() {}
    
    func captureAllWindows() -> [WindowInfo] {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        let windowListInfo = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? []
        
        var windows: [WindowInfo] = []
        
        for windowDict in windowListInfo {
            guard let windowID = windowDict[kCGWindowNumber as String] as? Int,
                  let ownerName = windowDict[kCGWindowOwnerName as String] as? String,
                  let boundsDict = windowDict[kCGWindowBounds as String] as? [String: CGFloat],
                  let layer = windowDict[kCGWindowLayer as String] as? Int,
                  layer == 0 else {
                continue
            }
            
            let title = windowDict[kCGWindowName as String] as? String ?? ""
            let isOnScreen = windowDict[kCGWindowIsOnscreen as String] as? Bool ?? true
            let frame = CGRect(
                x: boundsDict["X"] ?? 0,
                y: boundsDict["Y"] ?? 0,
                width: boundsDict["Width"] ?? 0,
                height: boundsDict["Height"] ?? 0
            )
            
            let isMinimized = !isOnScreen
            let isFullScreen = frame.size.equalTo(NSScreen.main?.frame.size ?? .zero)
            
            let windowInfo = WindowInfo(
                windowID: windowID,
                title: title,
                frame: frame,
                isMinimized: isMinimized,
                isFullScreen: isFullScreen,
                screen: NSScreen.main?.localizedName,
                ownerName: ownerName
            )
            
            windows.append(windowInfo)
        }
        
        return windows
    }
    
    func captureRunningApps() -> [AppInfo] {
        let workspace = NSWorkspace.shared
        let runningApps = workspace.runningApplications
        
        var appInfos: [AppInfo] = []
        let allWindows = captureAllWindows()
        
        for app in runningApps {
            guard let bundleID = app.bundleIdentifier,
                  let appName = app.localizedName else {
                continue
            }
            
            let appWindows = allWindows.filter { $0.ownerName == appName }
            
            guard !appWindows.isEmpty else { continue }
            
            let iconPath = app.bundleURL?.appendingPathComponent("Contents/Resources/AppIcon.icns").path
            
            let appInfo = AppInfo(
                bundleIdentifier: bundleID,
                appName: appName,
                iconPath: iconPath,
                windows: appWindows,
                isHidden: app.isHidden
            )
            
            appInfos.append(appInfo)
        }
        
        return appInfos
    }
    
    func captureOpenFolders() -> [FolderItem] {
        let applescript = """
        tell application "Finder"
            set windowList to every Finder window
            set folderPaths to {}
            repeat with w in windowList
                try
                    set folderPath to (POSIX path of (target of w as alias))
                    set end of folderPaths to folderPath
                end try
            end repeat
            return folderPaths
        end tell
        """
        
        var folderItems: [FolderItem] = []
        
        if let script = NSAppleScript(source: applescript) {
            var error: NSDictionary?
            let result = script.executeAndReturnError(&error)
            
            if error == nil, let paths = result.toArray() as? [String] {
                for path in paths {
                    let url = URL(fileURLWithPath: path)
                    let displayName = FileManager.default.displayName(atPath: path)
                    let folderItem = FolderItem(
                        path: path,
                        displayName: displayName,
                        isOpenInFinder: true
                    )
                    folderItems.append(folderItem)
                }
            }
        }
        
        return folderItems
    }
    
    private func hasPermission() -> Bool {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
        return AXIsProcessTrustedWithOptions(options)
    }
    
    func requestPermission() {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options)
    }
}

extension NSAppleEventDescriptor {
    func toArray() -> [Any]? {
        guard descriptorType == typeAEList else { return nil }
        var result: [Any] = []
        for i in 1...numberOfItems {
            if let item = atIndex(i) {
                if let str = item.stringValue {
                    result.append(str)
                } else if let url = item.fileURLValue {
                    result.append(url.path)
                }
            }
        }
        return result
    }
}
