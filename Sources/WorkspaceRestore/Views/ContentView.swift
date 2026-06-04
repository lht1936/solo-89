import SwiftUI

struct ContentView: View {
    @EnvironmentObject var manager: WorkspaceManager
    @State private var selectedCategory: Workspace.WorkspaceCategory?
    @State private var showingSaveDialog = false
    @State private var searchText = ""
    
    var body: some View {
        ZStack {
            NavigationSplitView {
                SidebarView(selectedCategory: $selectedCategory)
                    .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 300)
            } content: {
                WorkspaceListView(
                    selectedCategory: selectedCategory,
                    searchText: searchText
                )
                .navigationSplitViewColumnWidth(min: 280, ideal: 300, max: 400)
            } detail: {
                WorkspaceDetailView()
            }
            .searchable(text: $searchText, prompt: "搜索工作区...")
            
            if manager.isRestoring || manager.isCapturing {
                ProgressOverlayView()
            }
        }
        .sheet(isPresented: $showingSaveDialog) {
            SaveDialogView(isPresented: $showingSaveDialog)
                .environmentObject(manager)
        }
        .sheet(isPresented: $manager.showSaveDialog) {
            SaveDialogView(isPresented: $manager.showSaveDialog)
                .environmentObject(manager)
        }
        .toolbar {
            ToolbarItemGroup {
                Button(action: {
                    showingSaveDialog = true
                }) {
                    Label("保存工作区", systemImage: "square.stack.3d.up.badge.plus")
                }
                .keyboardShortcut("s", modifiers: [.command])
                
                Spacer()
                
                if let workspace = manager.selectedWorkspace {
                    Button(action: {
                        Task {
                            try? await manager.restoreWorkspace(workspace)
                        }
                    }) {
                        Label("恢复", systemImage: "play.fill")
                    }
                    .keyboardShortcut("r", modifiers: [.command])
                    .disabled(manager.isRestoring)
                }
            }
        }
        .onAppear {
            manager.captureOptions.includeApps = true
            manager.captureOptions.includeWindows = true
            manager.captureOptions.includeFolders = true
            manager.captureOptions.includeBrowserTabs = true
        }
    }
}

struct SidebarView: View {
    @EnvironmentObject var manager: WorkspaceManager
    @Binding var selectedCategory: Workspace.WorkspaceCategory?
    
    var body: some View {
        List(selection: $selectedCategory) {
            Section("分类") {
                NavigationLink(value: nil) {
                    Label("全部", systemImage: "square.grid.2x2.fill")
                }
                
                ForEach(Workspace.WorkspaceCategory.allCases) { category in
                    NavigationLink(value: category) {
                        Label(category.displayName, systemImage: category.iconName)
                            .foregroundStyle(category.color)
                    }
                }
            }
            
            Section("快捷操作") {
                Button(action: {
                    manager.showSaveDialog = true
                }) {
                    Label("保存当前状态", systemImage: "plus.circle.fill")
                }
                .buttonStyle(.plain)
                .foregroundStyle(.blue)
                
                Button(action: {
                    let openPanel = NSOpenPanel()
                    openPanel.allowedContentTypes = [.json]
                    openPanel.canChooseFiles = true
                    openPanel.canChooseDirectories = false
                    
                    if openPanel.runModal() == .OK, let url = openPanel.url {
                        try? manager.importWorkspace(from: url)
                    }
                }) {
                    Label("导入工作区", systemImage: "square.and.arrow.down.fill")
                }
                .buttonStyle(.plain)
                .foregroundStyle(.green)
            }
            
            Section {
                HStack {
                    Text("共 \(manager.workspaces.count) 个工作区")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("工作区")
    }
}
