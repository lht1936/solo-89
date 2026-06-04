import Foundation
import SwiftUI
import Combine

@MainActor
class WorkspaceManager: ObservableObject {
    @Published var workspaces: [Workspace] = []
    @Published var selectedWorkspace: Workspace?
    @Published var isRestoring = false
    @Published var isCapturing = false
    @Published var showSaveDialog = false
    @Published var progressMessage = ""
    @Published var restoreProgress: Double = 0
    
    @Published var captureOptions = CaptureOptions()
    
    private var autoSaveTimer: Timer?
    
    struct CaptureOptions {
        var includeApps = true
        var includeWindows = true
        var includeFolders = true
        var includeBrowserTabs = true
        var excludeBundleIDs: [String] = [
            "com.apple.dock",
            "com.apple.controlcenter",
            "com.apple.notificationcenterui",
            "com.apple.systemuiserver"
        ]
    }
    
    init() {
        loadWorkspaces()
        setupAutoSave()
        setupNotificationObservers()
    }
    
    private func loadWorkspaces() {
        do {
            workspaces = try StorageService.shared.loadWorkspaces()
        } catch {
            print("Error loading workspaces: \(error)")
            workspaces = createDefaultWorkspaces()
        }
    }
    
    private func createDefaultWorkspaces() -> [Workspace] {
        let now = Date()
        return [
            Workspace(
                name: "开发环境",
                icon: "chevron.left.forwardslash.chevron.right",
                category: .development,
                createdAt: now,
                updatedAt: now,
                notes: "包含 Xcode、终端、浏览器开发工具"
            ),
            Workspace(
                name: "写作模式",
                icon: "pencil.line",
                category: .writing,
                createdAt: now,
                updatedAt: now,
                notes: "专注写作，减少干扰"
            ),
            Workspace(
                name: "学习模式",
                icon: "book.fill",
                category: .learning,
                createdAt: now,
                updatedAt: now,
                notes: "文档、教程、笔记"
            )
        ]
    }
    
    private func setupAutoSave() {
        if SettingsService.shared.autoSaveEnabled {
            autoSaveTimer = Timer.scheduledTimer(withTimeInterval: SettingsService.shared.autoSaveInterval, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    self?.autoSaveCurrentWorkspace()
                }
            }
        }
    }
    
    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            forName: .saveWorkspaceRequested,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.showSaveDialog = true
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: .restoreWorkspaceRequested,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let workspaceId = notification.object as? UUID else { return }
            Task { @MainActor in
                if let workspace = self?.workspaces.first(where: { $0.id == workspaceId }) {
                    try? await self?.restoreWorkspace(workspace)
                }
            }
        }
    }
    
    func captureCurrentWorkspace(name: String, category: Workspace.WorkspaceCategory, icon: String, notes: String = "") async throws -> Workspace {
        isCapturing = true
        progressMessage = "正在捕获当前工作区..."
        
        var apps: [AppInfo] = []
        var folders: [FolderItem] = []
        var browserTabs: [BrowserTab] = []
        
        if captureOptions.includeApps {
            progressMessage = "正在捕获应用和窗口信息..."
            apps = WindowCaptureService.shared.captureRunningApps()
            apps = apps.filter { !captureOptions.excludeBundleIDs.contains($0.bundleIdentifier) }
            
            if !captureOptions.includeWindows {
                apps = apps.map { var app = $0; app.windows = []; return app }
            }
        }
        
        if captureOptions.includeFolders {
            progressMessage = "正在捕获打开的文件夹..."
            folders = WindowCaptureService.shared.captureOpenFolders()
        }
        
        if captureOptions.includeBrowserTabs {
            progressMessage = "正在捕获浏览器标签页..."
            browserTabs = BrowserCaptureService.shared.captureAllBrowserTabs()
        }
        
        let now = Date()
        let workspace = Workspace(
            name: name,
            icon: icon,
            category: category,
            createdAt: now,
            updatedAt: now,
            apps: apps,
            folders: folders,
            browserTabs: browserTabs,
            notes: notes
        )
        
        isCapturing = false
        progressMessage = ""
        
        return workspace
    }
    
    func saveWorkspace(_ workspace: Workspace) {
        if let index = workspaces.firstIndex(where: { $0.id == workspace.id }) {
            var updated = workspace
            updated.updatedAt = Date()
            workspaces[index] = updated
        } else {
            workspaces.append(workspace)
        }
        persistWorkspaces()
    }
    
    func updateWorkspace(_ workspace: Workspace) {
        if let index = workspaces.firstIndex(where: { $0.id == workspace.id }) {
            var updated = workspace
            updated.updatedAt = Date()
            workspaces[index] = updated
            persistWorkspaces()
        }
    }
    
    func deleteWorkspace(_ workspace: Workspace) {
        workspaces.removeAll { $0.id == workspace.id }
        if selectedWorkspace?.id == workspace.id {
            selectedWorkspace = nil
        }
        persistWorkspaces()
    }
    
    func duplicateWorkspace(_ workspace: Workspace) {
        var copy = workspace
        copy.id = UUID()
        copy.name = "\(workspace.name) 副本"
        copy.createdAt = Date()
        copy.updatedAt = Date()
        workspaces.append(copy)
        persistWorkspaces()
    }
    
    func restoreWorkspace(_ workspace: Workspace) async throws {
        isRestoring = true
        progressMessage = "准备恢复工作区..."
        restoreProgress = 0
        
        if SettingsService.shared.closeOtherAppsOnRestore {
            progressMessage = "关闭其他应用..."
            let excluded = workspace.apps.map { $0.bundleIdentifier }
            await WorkspaceRestoreService.shared.closeAllWindowsExcept(excludedApps: excluded)
            restoreProgress = 0.2
        }
        
        progressMessage = "正在恢复应用和窗口..."
        restoreProgress = 0.4
        
        try await WorkspaceRestoreService.shared.restoreWorkspace(workspace)
        
        restoreProgress = 1.0
        progressMessage = "恢复完成！"
        
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        isRestoring = false
        progressMessage = ""
        restoreProgress = 0
    }
    
    private func autoSaveCurrentWorkspace() {
        Task {
            do {
                let autoSaveName = "自动保存 - \(DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short))"
                let workspace = try await captureCurrentWorkspace(
                    name: autoSaveName,
                    category: .other,
                    icon: "clock.fill"
                )
                saveWorkspace(workspace)
            } catch {
                print("Auto save failed: \(error)")
            }
        }
    }
    
    private func persistWorkspaces() {
        do {
            try StorageService.shared.saveWorkspaces(workspaces)
            refreshStatusMenu()
        } catch {
            print("Error saving workspaces: \(error)")
        }
    }
    
    private func refreshStatusMenu() {
        DispatchQueue.main.async {
            if let appDelegate = NSApp.delegate as? AppDelegate {
                appDelegate.refreshStatusMenu()
            }
        }
    }
    
    func exportWorkspace(_ workspace: Workspace, to url: URL) throws {
        try StorageService.shared.exportWorkspace(workspace, to: url)
    }
    
    func importWorkspace(from url: URL) throws {
        var workspace = try StorageService.shared.importWorkspace(from: url)
        workspace.id = UUID()
        workspace.createdAt = Date()
        workspace.updatedAt = Date()
        workspaces.append(workspace)
        persistWorkspaces()
    }
    
    func workspacesInCategory(_ category: Workspace.WorkspaceCategory?) -> [Workspace] {
        guard let category = category else { return workspaces }
        return workspaces.filter { $0.category == category }
    }
}
