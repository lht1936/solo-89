import Foundation
import AppKit

class BrowserCaptureService {
    static let shared = BrowserCaptureService()
    
    private init() {}
    
    func captureAllBrowserTabs() -> [BrowserTab] {
        var allTabs: [BrowserTab] = []
        
        for browser in BrowserType.allCases {
            if isBrowserRunning(browser) {
                let tabs = captureTabs(for: browser)
                allTabs.append(contentsOf: tabs)
            }
        }
        
        return allTabs
    }
    
    private func isBrowserRunning(_ browser: BrowserType) -> Bool {
        let workspace = NSWorkspace.shared
        return workspace.runningApplications.contains { $0.bundleIdentifier == browser.bundleIdentifier }
    }
    
    private func captureTabs(for browser: BrowserType) -> [BrowserTab] {
        var tabs: [BrowserTab] = []
        
        let scriptSource: String
        
        switch browser {
        case .safari:
            scriptSource = """
            tell application "Safari"
                set tabInfo to {}
                set windowIndex to 0
                repeat with w in windows
                    set windowIndex to windowIndex + 1
                    set tabIndex to 0
                    set currentTab to index of current tab of w
                    repeat with t in tabs of w
                        set tabIndex to tabIndex + 1
                        set tabURL to URL of t
                        set tabTitle to name of t
                        set isActive to (tabIndex = currentTab)
                        copy {tabURL, tabTitle, windowIndex, tabIndex, isActive} to end of tabInfo
                    end repeat
                end repeat
                return tabInfo
            end tell
            """
        case .chrome, .edge, .arc:
            scriptSource = """
            tell application "\(browser.displayName)"
                set tabInfo to {}
                set windowIndex to 0
                repeat with w in windows
                    set windowIndex to windowIndex + 1
                    set tabIndex to 0
                    set activeTabIndex to active tab index of w
                    repeat with t in tabs of w
                        set tabIndex to tabIndex + 1
                        set tabURL to URL of t
                        set tabTitle to title of t
                        set isActive to (tabIndex = activeTabIndex)
                        copy {tabURL, tabTitle, windowIndex, tabIndex, isActive} to end of tabInfo
                    end repeat
                end repeat
                return tabInfo
            end tell
            """
        case .firefox:
            scriptSource = """
            tell application "Firefox"
                set tabInfo to {}
                set windowIndex to 0
                repeat with w in windows
                    set windowIndex to windowIndex + 1
                    try
                        set currentTab to index of current tab of w
                        set tabIndex to 0
                        repeat with t in tabs of w
                            set tabIndex to tabIndex + 1
                            set tabURL to URL of t
                            set tabTitle to title of t
                            set isActive to (tabIndex = currentTab)
                            copy {tabURL, tabTitle, windowIndex, tabIndex, isActive} to end of tabInfo
                        end repeat
                    end try
                end repeat
                return tabInfo
            end tell
            """
        }
        
        if let script = NSAppleScript(source: scriptSource) {
            var error: NSDictionary?
            let result = script.executeAndReturnError(&error)
            
            if error == nil {
                tabs = parseBrowserTabResult(result, browser: browser)
            }
        }
        
        return tabs
    }
    
    private func parseBrowserTabResult(_ result: NSAppleEventDescriptor, browser: BrowserType) -> [BrowserTab] {
        var tabs: [BrowserTab] = []
        guard result.descriptorType == typeAEList else { return tabs }
        
        for i in 1...result.numberOfItems {
            guard let item = result.atIndex(i),
                  item.descriptorType == typeAEList,
                  item.numberOfItems >= 5 else {
                continue
            }
            
            if let url = item.atIndex(1)?.stringValue,
               let title = item.atIndex(2)?.stringValue,
               let windowIndex = item.atIndex(3)?.int32Value,
               let tabIndex = item.atIndex(4)?.int32Value,
               let isActive = item.atIndex(5)?.booleanValue {
                
                let tab = BrowserTab(
                    url: url,
                    title: title,
                    browser: browser,
                    windowIndex: Int(windowIndex),
                    tabIndex: Int(tabIndex),
                    isActive: isActive
                )
                tabs.append(tab)
            }
        }
        
        return tabs
    }
    
    func restoreBrowserTabs(_ tabs: [BrowserTab]) async {
        let groupedTabs = Dictionary(grouping: tabs) { $0.browser }
        
        for (browser, browserTabs) in groupedTabs {
            await restoreTabs(browserTabs, for: browser)
        }
    }
    
    private func restoreTabs(_ tabs: [BrowserTab], for browser: BrowserType) async {
        let groupedByWindow = Dictionary(grouping: tabs) { $0.windowIndex }
        
        for (windowIndex, windowTabs) in groupedByWindow.sorted(by: { $0.key < $1.key }) {
            let scriptSource: String
            
            let sortedTabs = windowTabs.sorted { $0.tabIndex < $1.tabIndex }
            let activeTabIndex = sortedTabs.firstIndex(where: { $0.isActive }) ?? 0
            
            var urlList: [String] = []
            for tab in sortedTabs {
                urlList.append("\"\(tab.url.replacingOccurrences(of: "\"", with: "\\\""))\"")
            }
            
            let urlsString = "{" + urlList.joined(separator: ", ") + "}"
            let activeIndex = activeTabIndex + 1
            
            switch browser {
            case .safari:
                scriptSource = """
                tell application "Safari"
                    if \(windowIndex) > (count of windows) then
                        make new document
                    end if
                    set targetWindow to window \(windowIndex)
                    set currentURLs to URL of tabs of targetWindow
                    repeat with u in \(urlsString)
                        if u is not in currentURLs then
                            tell targetWindow to make new tab with properties {URL:u}
                        end if
                    end repeat
                    set current tab of targetWindow to tab \(activeIndex) of targetWindow
                    activate
                end tell
                """
            case .chrome, .edge, .arc:
                scriptSource = """
                tell application "\(browser.displayName)"
                    if \(windowIndex) > (count of windows) then
                        make new window
                    end if
                    set targetWindow to window \(windowIndex)
                    set currentURLs to URL of tabs of targetWindow
                    repeat with u in \(urlsString)
                        if u is not in currentURLs then
                            tell targetWindow to make new tab with properties {URL:u}
                        end if
                    end repeat
                    set active tab index of targetWindow to \(activeIndex)
                    activate
                end tell
                """
            case .firefox:
                scriptSource = """
                tell application "Firefox"
                    activate
                    if \(windowIndex) > (count of windows) then
                        make new window
                    end if
                    repeat with u in \(urlsString)
                        open location u
                    end repeat
                end tell
                """
            }
            
            if let script = NSAppleScript(source: scriptSource) {
                var error: NSDictionary?
                script.executeAndReturnError(&error)
                if let error = error {
                    print("Error restoring \(browser.displayName) tabs: \(error)")
                }
            }
            
            try? await Task.sleep(nanoseconds: 500_000_000)
        }
    }
}
