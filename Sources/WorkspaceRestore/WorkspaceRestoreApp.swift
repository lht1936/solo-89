import SwiftUI
import AppKit
import Combine

@main
struct WorkspaceRestoreApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var workspaceManager = WorkspaceManager()
    
    var body: some Scene {
        WindowGroup("工作区恢复工具") {
            ContentView()
                .environmentObject(workspaceManager)
                .frame(minWidth: 700, minHeight: 500)
                .onAppear {
                    NSApp.activate(ignoringOtherApps: true)
                    appDelegate.workspaceManager = workspaceManager
                }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("保存当前工作区") {
                    workspaceManager.showSaveDialog = true
                }
                .keyboardShortcut("s", modifiers: [.command])
            }
        }
        
        Settings {
            SettingsView()
                .environmentObject(workspaceManager)
                .frame(width: 500, height: 400)
        }
    }
}

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    weak var workspaceManager: WorkspaceManager?
    private var cancellables: Set<AnyCancellable> = []
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        requestPermissionsIfNeeded()
    }
    
    func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "square.stack.3d.up.fill", accessibilityDescription: "工作区恢复")
            button.image?.isTemplate = true
        }
        
        statusItem?.menu = NSMenu()
        refreshStatusMenu()
    }
    
    func refreshStatusMenu() {
        guard let menu = statusItem?.menu else { return }
        
        menu.removeAllItems()
        
        menu.addItem(NSMenuItem(title: "显示主窗口", action: #selector(showMainWindow), keyEquivalent: "0"))
        menu.addItem(NSMenuItem.separator())
        
        if let manager = workspaceManager, !manager.workspaces.isEmpty {
            let headerItem = NSMenuItem(title: "快速恢复", action: nil, keyEquivalent: "")
            headerItem.isEnabled = false
            menu.addItem(headerItem)
            
            for workspace in manager.workspaces {
                let item = NSMenuItem(
                    title: workspace.name,
                    action: #selector(restoreWorkspace(_:)),
                    keyEquivalent: ""
                )
                item.representedObject = workspace.id
                menu.addItem(item)
            }
            
            menu.addItem(NSMenuItem.separator())
        }
        
        menu.addItem(NSMenuItem(title: "保存当前工作区...", action: #selector(saveCurrentWorkspace), keyEquivalent: "s"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "偏好设置...", action: #selector(openPreferences), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "退出", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }
    
    @objc func showMainWindow() {
        NSApp.activate(ignoringOtherApps: true)
        for window in NSApp.windows where window.title == "工作区恢复工具" {
            window.makeKeyAndOrderFront(nil)
        }
    }
    
    @objc func saveCurrentWorkspace() {
        workspaceManager?.showSaveDialog = true
    }
    
    @objc func restoreWorkspace(_ sender: NSMenuItem) {
        guard let workspaceId = sender.representedObject as? UUID,
              let workspace = workspaceManager?.workspaces.first(where: { $0.id == workspaceId }) else { return }
        
        Task {
            try? await workspaceManager?.restoreWorkspace(workspace)
        }
    }
    
    @objc func openPreferences() {
        NSApp.activate(ignoringOtherApps: true)
        if let settingsURL = URL(string: "x-apple.systempreferences:") {
            NSWorkspace.shared.open(settingsURL)
        }
    }
    
    private func requestPermissionsIfNeeded() {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options)
    }
}

extension Notification.Name {
    static let saveWorkspaceRequested = Notification.Name("saveWorkspaceRequested")
    static let restoreWorkspaceRequested = Notification.Name("restoreWorkspaceRequested")
}
