import SwiftUI

struct WorkspaceDetailView: View {
    @EnvironmentObject var manager: WorkspaceManager
    
    var body: some View {
        if let workspace = manager.selectedWorkspace {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    WorkspaceDetailHeader(workspace: workspace)
                    
                    if !workspace.apps.isEmpty {
                        WorkspaceAppsSection(apps: workspace.apps)
                    }
                    
                    if !workspace.browserTabs.isEmpty {
                        WorkspaceBrowserTabsSection(tabs: workspace.browserTabs)
                    }
                    
                    if !workspace.folders.isEmpty {
                        WorkspaceFoldersSection(folders: workspace.folders)
                    }
                    
                    if !workspace.notes.isEmpty {
                        WorkspaceNotesSection(notes: workspace.notes)
                    }
                }
                .padding(20)
            }
            .navigationTitle(workspace.name)
        } else {
            ContentUnavailableView(
                "选择工作区",
                systemImage: "square.stack.3d.up",
                description: Text("从左侧列表选择一个工作区查看详情")
            )
        }
    }
}

struct WorkspaceDetailHeader: View {
    @EnvironmentObject var manager: WorkspaceManager
    let workspace: Workspace
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 16) {
                Image(systemName: workspace.icon)
                    .font(.system(size: 48))
                    .foregroundStyle(workspace.category.color)
                    .frame(width: 80, height: 80)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(workspace.category.color.opacity(0.1))
                    )
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(workspace.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack(spacing: 8) {
                        Label(workspace.category.displayName, systemImage: workspace.category.iconName)
                            .font(.subheadline)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(workspace.category.color.opacity(0.15))
                            )
                            .foregroundStyle(workspace.category.color)
                    }
                    
                    Text("创建于 \(workspace.createdAt.formatted(date: .long, time: .shortened))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text("更新于 \(workspace.updatedAt.formatted(date: .long, time: .shortened))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                VStack(spacing: 8) {
                    Button(action: {
                        Task {
                            try? await manager.restoreWorkspace(workspace)
                        }
                    }) {
                        Label("恢复工作区", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .disabled(manager.isRestoring)
                    
                    HStack(spacing: 8) {
                        Button(action: {
                            manager.duplicateWorkspace(workspace)
                        }) {
                            Image(systemName: "doc.on.doc.fill")
                        }
                        .buttonStyle(.bordered)
                        
                        Button(action: {
                            let savePanel = NSSavePanel()
                            savePanel.allowedContentTypes = [.json]
                            savePanel.nameFieldStringValue = "\(workspace.name).json"
                            
                            if savePanel.runModal() == .OK, let url = savePanel.url {
                                try? manager.exportWorkspace(workspace, to: url)
                            }
                        }) {
                            Image(systemName: "square.and.arrow.up.fill")
                        }
                        .buttonStyle(.bordered)
                        
                        Button(role: .destructive, action: {
                            manager.deleteWorkspace(workspace)
                        }) {
                            Image(systemName: "trash.fill")
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .frame(width: 200)
            }
            
            HStack(spacing: 20) {
                StatCard(title: "应用", value: "\(workspace.apps.count)", icon: "app.fill", color: .blue)
                StatCard(title: "窗口", value: "\(workspace.apps.reduce(0) { $0 + $1.windows.count })", icon: "macwindow", color: .purple)
                StatCard(title: "标签页", value: "\(workspace.browserTabs.count)", icon: "globe", color: .orange)
                StatCard(title: "文件夹", value: "\(workspace.folders.count)", icon: "folder.fill", color: .green)
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.1))
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.secondary.opacity(0.05))
        )
    }
}

struct WorkspaceAppsSection: View {
    let apps: [AppInfo]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("应用与窗口")
                .font(.headline)
            
            ForEach(apps) { app in
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "app.fill")
                            .foregroundStyle(.blue)
                        Text(app.appName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Spacer()
                        Text("\(app.windows.count) 个窗口")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    if !app.windows.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(app.windows.prefix(5)) { window in
                                HStack(spacing: 8) {
                                    Image(systemName: "macwindow")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text(window.title)
                                        .font(.caption)
                                        .lineLimit(1)
                                    Spacer()
                                    Text("\(Int(window.frame.width))×\(Int(window.frame.height))")
                                        .font(.caption2)
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.leading, 24)
                            }
                            
                            if app.windows.count > 5 {
                                Text("还有 \(app.windows.count - 5) 个窗口...")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                                    .padding(.leading, 24)
                            }
                        }
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.secondary.opacity(0.05))
                )
            }
        }
    }
}

struct WorkspaceBrowserTabsSection: View {
    let tabs: [BrowserTab]
    
    var groupedTabs: [BrowserType: [BrowserTab]] {
        Dictionary(grouping: tabs) { $0.browser }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("浏览器标签页")
                .font(.headline)
            
            ForEach(Array(groupedTabs.keys), id: \.self) { browser in
                if let browserTabs = groupedTabs[browser] {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "globe")
                                .foregroundStyle(.orange)
                            Text(browser.displayName)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                            Text("\(browserTabs.count) 个标签")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(browserTabs.prefix(10)) { tab in
                                HStack(spacing: 8) {
                                    Image(systemName: tab.isActive ? "circle.fill" : "circle")
                                        .font(.system(size: 8))
                                        .foregroundStyle(tab.isActive ? .green : .tertiary)
                                    Text(tab.title)
                                        .font(.caption)
                                        .lineLimit(1)
                                    Spacer()
                                    Text(tab.url)
                                        .font(.caption2)
                                        .foregroundStyle(.tertiary)
                                        .lineLimit(1)
                                        .frame(maxWidth: 200)
                                }
                                .padding(.leading, 24)
                            }
                            
                            if browserTabs.count > 10 {
                                Text("还有 \(browserTabs.count - 10) 个标签页...")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                                    .padding(.leading, 24)
                            }
                        }
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.secondary.opacity(0.05))
                    )
                }
            }
        }
    }
}

struct WorkspaceFoldersSection: View {
    let folders: [FolderItem]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("打开的文件夹")
                .font(.headline)
            
            ForEach(folders) { folder in
                HStack(spacing: 8) {
                    Image(systemName: "folder.fill")
                        .foregroundStyle(.green)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(folder.displayName)
                            .font(.subheadline)
                        Text(folder.path)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer()
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.secondary.opacity(0.05))
                )
            }
        }
    }
}

struct WorkspaceNotesSection: View {
    let notes: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("备注")
                .font(.headline)
            
            Text(notes)
                .font(.body)
                .foregroundStyle(.secondary)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.secondary.opacity(0.05))
                )
        }
    }
}
