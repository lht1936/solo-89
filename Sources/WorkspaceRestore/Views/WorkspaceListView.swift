import SwiftUI

struct WorkspaceListView: View {
    @EnvironmentObject var manager: WorkspaceManager
    let selectedCategory: Workspace.WorkspaceCategory?
    let searchText: String
    
    var filteredWorkspaces: [Workspace] {
        let categoryFiltered = manager.workspacesInCategory(selectedCategory)
        
        if searchText.isEmpty {
            return categoryFiltered
        } else {
            return categoryFiltered.filter { workspace in
                workspace.name.localizedCaseInsensitiveContains(searchText) ||
                workspace.notes.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        List(selection: $manager.selectedWorkspace) {
            ForEach(filteredWorkspaces) { workspace in
            WorkspaceCardView(workspace: workspace)
                    .tag(workspace)
                    .contextMenu {
                        Button(action: {
                            Task {
                                try? await manager.restoreWorkspace(workspace)
                            }
                        }) {
                            Label("恢复", systemImage: "play.fill")
                        }
                        
                        Button(action: {
                            manager.duplicateWorkspace(workspace)
                        }) {
                            Label("复制", systemImage: "doc.on.doc.fill")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive, action: {
                            manager.deleteWorkspace(workspace)
                        }) {
                            Label("删除", systemImage: "trash.fill")
                        }
                    }
            }
        }
        .listStyle(.inset)
        .navigationTitle(selectedCategory?.displayName ?? "全部工作区")
        .overlay {
            if filteredWorkspaces.isEmpty {
                ContentUnavailableView(
                    "暂无工作区",
                    systemImage: "square.stack.3d.up.slash",
                    description: Text("点击上方按钮保存当前工作区状态")
                )
            }
        }
    }
}

struct WorkspaceCardView: View {
    @EnvironmentObject var manager: WorkspaceManager
    let workspace: Workspace
    
    var isSelected: Bool {
        manager.selectedWorkspace?.id == workspace.id
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: workspace.icon)
                .font(.title2)
                .foregroundStyle(workspace.category.color)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(workspace.category.color.opacity(0.1))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(workspace.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(workspace.category.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 8) {
                    Label("\(workspace.apps.count)", systemImage: "app.fill")
                    Label("\(workspace.browserTabs.count)", systemImage: "globe")
                    Label("\(workspace.folders.count)", systemImage: "folder.fill")
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
                
                Text("更新于 \(workspace.updatedAt, style: .relative)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            
            Spacer()
            
            Button(action: {
                Task {
                    try? await manager.restoreWorkspace(workspace)
                }
            }) {
                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
            }
            .buttonStyle(.plain)
            .disabled(manager.isRestoring)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? workspace.category.color.opacity(0.08) : Color.clear)
        )
        .contentShape(Rectangle())
    }
}
