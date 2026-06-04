import SwiftUI

struct SaveDialogView: View {
    @EnvironmentObject var manager: WorkspaceManager
    @Binding var isPresented: Bool
    @State private var workspaceName: String = ""
    @State private var category: Workspace.WorkspaceCategory = .development
    @State private var icon: String = "square.stack.3d.up.fill"
    @State private var notes: String = ""
    @State private var isCapturing = false
    @State private var captureError: String?
    
    let icons = [
        "square.stack.3d.up.fill",
        "chevron.left.forwardslash.chevron.right",
        "pencil.line",
        "book.fill",
        "paintpalette.fill",
        "video.fill",
        "briefcase.fill",
        "house.fill",
        "graduationcap.fill",
        "music.note",
        "camera.fill",
        "chart.line.uptrend.xyaxis"
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("保存工作区")
                .font(.title)
                .fontWeight(.bold)
            
            Form {
                TextField("工作区名称", text: $workspaceName)
                    .textFieldStyle(.roundedBorder)
                
                Picker("分类", selection: $category) {
                    ForEach(Workspace.WorkspaceCategory.allCases) { cat in
                        Label(cat.displayName, systemImage: cat.iconName)
                            .tag(cat)
                    }
                }
                .pickerStyle(.segmented)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("选择图标")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 8)], spacing: 8) {
                        ForEach(icons, id: \.self) { iconName in
                            Button(action: {
                                icon = iconName
                            }) {
                                Image(systemName: iconName)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(icon == iconName ? category.color.opacity(0.2) : Color.secondary.opacity(0.1))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(icon == iconName ? category.color : Color.clear, lineWidth: 2)
                                    )
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(category.color)
                        }
                    }
                }
                
                Section("包含内容") {
                    Toggle("应用和窗口位置", isOn: $manager.captureOptions.includeApps)
                    Toggle("窗口大小和位置", isOn: $manager.captureOptions.includeWindows)
                        .disabled(!manager.captureOptions.includeApps)
                    Toggle("打开的文件夹", isOn: $manager.captureOptions.includeFolders)
                    Toggle("浏览器标签页", isOn: $manager.captureOptions.includeBrowserTabs)
                }
                
                Section("备注") {
                    TextEditor(text: $notes)
                        .frame(height: 80)
                        .font(.body)
                }
            }
            .formStyle(.grouped)
            
            if let error = captureError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
            
            HStack {
                Button("取消") {
                    isPresented = false
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                if isCapturing {
                    ProgressView()
                        .progressViewStyle(.circular)
                    Text("正在捕获...")
                        .foregroundStyle(.secondary)
                } else {
                    Button("保存") {
                        saveWorkspace()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(workspaceName.isEmpty)
                    .keyboardShortcut(.defaultAction)
                }
            }
        }
        .padding(20)
        .frame(width: 500)
        .onAppear {
            workspaceName = "工作区 \(DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .short))"
            icon = category.iconName
        }
        .onChange(of: category) { _, newValue in
            icon = newValue.iconName
        }
    }
    
    private func saveWorkspace() {
        isCapturing = true
        captureError = nil
        
        Task {
            do {
                var workspace = try await manager.captureCurrentWorkspace(
                    name: workspaceName,
                    category: category,
                    icon: icon,
                    notes: notes
                )
                
                if !manager.captureOptions.includeApps {
                    workspace.apps = []
                }
                if !manager.captureOptions.includeWindows {
                    workspace.apps = workspace.apps.map { var app = $0; app.windows = []; return app }
                }
                if !manager.captureOptions.includeFolders {
                    workspace.folders = []
                }
                if !manager.captureOptions.includeBrowserTabs {
                    workspace.browserTabs = []
                }
                
                manager.saveWorkspace(workspace)
                
                await MainActor.run {
                    isPresented = false
                    manager.selectedWorkspace = workspace
                }
            } catch {
                await MainActor.run {
                    captureError = "保存失败: \(error.localizedDescription)"
                    isCapturing = false
                }
            }
        }
    }
}
