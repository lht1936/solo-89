import XCTest
@testable import WorkspaceRestore

final class WorkspaceRestoreTests: XCTestCase {
    func testWorkspaceEncodingDecoding() throws {
        let workspace = Workspace(
            name: "测试工作区",
            icon: "square.stack.3d.up.fill",
            category: .development,
            createdAt: Date(),
            updatedAt: Date(),
            apps: [
                AppInfo(
                    bundleIdentifier: "com.apple.Safari",
                    appName: "Safari",
                    iconPath: nil,
                    windows: [
                        WindowInfo(
                            windowID: 123,
                            title: "测试窗口",
                            frame: CGRect(x: 0, y: 0, width: 800, height: 600),
                            isMinimized: false,
                            isFullScreen: false,
                            screen: "主屏幕",
                            ownerName: "Safari"
                        )
                    ],
                    isHidden: false
                )
            ],
            folders: [
                FolderItem(
                    path: "/Users/test/Documents",
                    displayName: "文稿",
                    isOpenInFinder: true
                )
            ],
            browserTabs: [
                BrowserTab(
                    url: "https://example.com",
                    title: "Example",
                    browser: .safari,
                    windowIndex: 0,
                    tabIndex: 0,
                    isActive: true
                )
            ],
            notes: "这是测试备注"
        )
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(workspace)
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(Workspace.self, from: data)
        
        XCTAssertEqual(decoded.name, workspace.name)
        XCTAssertEqual(decoded.category, workspace.category)
        XCTAssertEqual(decoded.apps.count, 1)
        XCTAssertEqual(decoded.apps.first?.appName, "Safari")
        XCTAssertEqual(decoded.folders.count, 1)
        XCTAssertEqual(decoded.browserTabs.count, 1)
        XCTAssertEqual(decoded.notes, "这是测试备注")
    }
    
    func testWorkspaceCategory() {
        let categories = Workspace.WorkspaceCategory.allCases
        XCTAssertEqual(categories.count, 6)
        XCTAssertEqual(Workspace.WorkspaceCategory.development.displayName, "开发")
        XCTAssertEqual(Workspace.WorkspaceCategory.writing.iconName, "pencil.line")
    }
    
    func testBrowserType() {
        let browsers = BrowserType.allCases
        XCTAssertEqual(browsers.count, 5)
        XCTAssertEqual(BrowserType.safari.bundleIdentifier, "com.apple.Safari")
        XCTAssertEqual(BrowserType.chrome.displayName, "Google Chrome")
    }
    
    func testAppInfoHashable() {
        let app1 = AppInfo(
            id: UUID(),
            bundleIdentifier: "com.test.app",
            appName: "Test App",
            iconPath: nil,
            windows: [],
            isHidden: false
        )
        
        var app2 = app1
        app2.appName = "Modified"
        
        XCTAssertNotEqual(app1, app2)
    }
    
    func testStorageService() throws {
        let testWorkspaces = [
            Workspace(
                name: "工作区1",
                icon: "square.stack.3d.up.fill",
                category: .development,
                createdAt: Date(),
                updatedAt: Date()
            ),
            Workspace(
                name: "工作区2",
                icon: "pencil.line",
                category: .writing,
                createdAt: Date(),
                updatedAt: Date()
            )
        ]
        
        try StorageService.shared.saveWorkspaces(testWorkspaces)
        let loaded = try StorageService.shared.loadWorkspaces()
        
        XCTAssertEqual(loaded.count, 2)
        XCTAssertEqual(loaded.first?.name, "工作区1")
    }
}
