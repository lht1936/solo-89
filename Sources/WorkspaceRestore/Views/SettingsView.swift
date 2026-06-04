import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var manager: WorkspaceManager
    @StateObject private var settings = SettingsService.shared
    
    var body: some View {
        TabView {
            GeneralSettingsView()
                .tabItem {
                    Label("通用", systemImage: "gear")
                }
            
            CaptureSettingsView()
                .tabItem {
                    Label("捕获", systemImage: "camera.viewfinder")
                }
            
            PermissionsView()
                .tabItem {
                    Label("权限", systemImage: "lock.shield")
                }
        }
        .padding(20)
    }
}

struct GeneralSettingsView: View {
    @StateObject private var settings = SettingsService.shared
    
    var body: some View {
        Form {
            Section("自动保存") {
                Toggle("启用自动保存", isOn: $settings.autoSaveEnabled)
                
                if settings.autoSaveEnabled {
                    Picker("自动保存间隔", selection: $settings.autoSaveInterval) {
                        Text("1 分钟").tag(60.0)
                        Text("5 分钟").tag(300.0)
                        Text("15 分钟").tag(900.0)
                        Text("30 分钟").tag(1800.0)
                        Text("1 小时").tag(3600.0)
                    }
                }
            }
            
            Section("恢复选项") {
                Toggle("恢复时关闭其他应用窗口", isOn: $settings.closeOtherAppsOnRestore)
            }
            
            Section("菜单栏") {
                Toggle("在菜单栏显示图标", isOn: $settings.showInMenuBar)
            }
            
            Section("启动") {
                Toggle("登录时自动启动", isOn: $settings.launchAtLogin)
            }
        }
        .formStyle(.grouped)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct CaptureSettingsView: View {
    @EnvironmentObject var manager: WorkspaceManager
    
    var body: some View {
        Form {
            Section("默认捕获选项") {
                Toggle("捕获应用和窗口", isOn: $manager.captureOptions.includeApps)
                Toggle("捕获窗口位置和大小", isOn: $manager.captureOptions.includeWindows)
                Toggle("捕获打开的文件夹", isOn: $manager.captureOptions.includeFolders)
                Toggle("捕获浏览器标签页", isOn: $manager.captureOptions.includeBrowserTabs)
            }
            
            Section("排除的应用") {
                Text("以下应用将不会被捕获:")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                ForEach(manager.captureOptions.excludeBundleIDs, id: \.self) { bundleID in
                    HStack {
                        Text(bundleID)
                            .font(.caption)
                        Spacer()
                        Button(role: .destructive) {
                            manager.captureOptions.excludeBundleIDs.removeAll { $0 == bundleID }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                HStack {
                    Button(action: {
                        let openPanel = NSOpenPanel()
                        openPanel.canChooseFiles = true
                        openPanel.canChooseDirectories = false
                        openPanel.allowedContentTypes = [.application]
                        openPanel.directoryURL = URL(fileURLWithPath: "/Applications")
                        
                        if openPanel.runModal() == .OK, let url = openPanel.url {
                            let bundle = Bundle(url: url)
                            if let bundleID = bundle?.bundleIdentifier {
                                if !manager.captureOptions.excludeBundleIDs.contains(bundleID) {
                                    manager.captureOptions.excludeBundleIDs.append(bundleID)
                                }
                            }
                        }
                    }) {
                        Label("添加应用", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(.borderless)
                }
            }
        }
        .formStyle(.grouped)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct PermissionsView: View {
    @State private var accessibilityGranted = false
    @State private var automationGranted = false
    
    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: accessibilityGranted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(accessibilityGranted ? .green : .orange)
                        Text("辅助功能权限")
                            .font(.headline)
                        Spacer()
                        Button("打开设置") {
                            openSystemPreferences(pane: "Privacy_Accessibility")
                        }
                    }
                    
                    Text("需要辅助功能权限来控制窗口位置和大小。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            } header: {
                Text("必需权限")
            }
            
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: automationGranted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(automationGranted ? .green : .orange)
                        Text("自动化权限")
                            .font(.headline)
                        Spacer()
                        Button("打开设置") {
                            openSystemPreferences(pane: "Privacy_Automation")
                        }
                    }
                    
                    Text("需要自动化权限来与 Finder、浏览器和其他应用交互。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }
            
            Section {
                Button("检查权限状态") {
                    checkPermissions()
                }
            } footer: {
                Text("如果权限状态显示不正确，请重新启动应用。")
            }
        }
        .formStyle(.grouped)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            checkPermissions()
        }
    }
    
    private func checkPermissions() {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false]
        accessibilityGranted = AXIsProcessTrustedWithOptions(options)
        automationGranted = accessibilityGranted
    }
    
    private func openSystemPreferences(pane: String) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(pane)") {
            NSWorkspace.shared.open(url)
        }
    }
}

struct ProgressOverlayView: View {
    @EnvironmentObject var manager: WorkspaceManager
    
    var body: some View {
        VStack(spacing: 20) {
            if manager.isCapturing {
                Image(systemName: "square.stack.3d.up.badge.plus")
                    .font(.system(size: 64))
                    .foregroundStyle(.blue)
            } else {
                Image(systemName: "square.stack.3d.up.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.green)
            }
            
            Text(manager.progressMessage)
                .font(.headline)
            
            ProgressView(value: manager.isRestoring ? manager.restoreProgress : nil)
                .progressViewStyle(.linear)
                .frame(width: 200)
        }
        .padding(40)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(.secondary.opacity(0.2), lineWidth: 1)
        )
    }
}
