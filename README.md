# WorkspaceRestore - macOS 窗口工作区恢复工具

一款功能强大的 macOS 桌面应用，可以保存当前打开的应用、窗口位置、文件夹和网页链接，一键恢复开发、写作、学习等不同工作场景。

## ✨ 功能特性

### 核心功能
- **🔍 智能捕获**: 自动捕获当前运行的应用、窗口位置和大小
- **🌐 浏览器支持**: 支持 Safari、Chrome、Edge、Firefox、Arc 等主流浏览器的标签页保存和恢复
- **📁 文件夹恢复**: 保存并恢复 Finder 中打开的文件夹
- **🎯 一键恢复**: 点击即可恢复完整的工作环境
- **📊 分类管理**: 按开发、写作、学习、设计、会议等场景分类管理

### 高级功能
- **📱 菜单栏快捷操作**: 通过菜单栏图标快速访问常用功能
- **⏱️ 自动保存**: 可配置自动保存当前工作区状态
- **💾 导入导出**: 支持工作区配置的导入和导出，方便在多台设备间同步
- **🎨 自定义图标**: 为每个工作区选择个性化图标
- **🔍 搜索功能**: 快速搜索和定位工作区
- **📝 备注功能**: 为每个工作区添加详细备注说明

## 🚀 快速开始

### 系统要求
- macOS 13.0 (Ventura) 或更高版本
- Xcode 15.0 或更高版本（用于开发）

### 编译和运行

#### 使用 Swift Package Manager
```bash
cd /path/to/project
swift build -c release
swift run
```

#### 使用 Xcode
```bash
swift package generate-xcodeproj
open WorkspaceRestore.xcodeproj
```

然后在 Xcode 中按 `Cmd + R` 运行。

### 权限配置

首次运行时，应用会请求以下权限：

1. **辅助功能权限** (必需)
   - 用于控制其他应用的窗口位置和大小
   - 系统设置 → 隐私与安全性 → 辅助功能 → 添加并启用 WorkspaceRestore

2. **自动化权限** (必需)
   - 用于与 Finder、浏览器等应用交互
   - 系统设置 → 隐私与安全性 → 自动化 → 启用相应权限

3. **文件夹访问权限** (推荐)
   - 用于访问桌面、文稿、下载等文件夹
   - 首次访问时会弹出授权提示

## 📖 使用指南

### 保存工作区

1. 打开所有需要的应用、网页和文件夹，调整好窗口位置
2. 点击菜单栏的 `保存工作区` 按钮，或使用快捷键 `Cmd + S`
3. 在弹出的对话框中：
   - 输入工作区名称
   - 选择分类（开发、写作、学习等）
   - 选择图标
   - 选择要包含的内容（应用、窗口、文件夹、浏览器标签页）
   - 添加备注（可选）
4. 点击 `保存`

### 恢复工作区

1. 从左侧列表中选择要恢复的工作区
2. 点击 `恢复工作区` 按钮，或使用快捷键 `Cmd + R`
3. 等待应用自动恢复所有窗口和标签页

或者：
1. 点击菜单栏图标
2. 从 `快速恢复` 列表中选择工作区

### 管理工作区

- **查看详情**: 点击工作区卡片查看详细信息
- **复制**: 右键点击工作区 → `复制`
- **导出**: 打开工作区详情 → 点击导出按钮
- **导入**: 点击侧边栏的 `导入工作区` 按钮
- **删除**: 右键点击工作区 → `删除`

## 🛠️ 技术架构

### 技术栈
- **Swift 5.9** - 主编程语言
- **SwiftUI** - 用户界面框架
- **AppKit** - 系统集成和窗口管理
- **CoreGraphics** - 窗口信息捕获
- **AppleScript** - 与其他应用交互
- **Combine** - 响应式编程
- **UserDefaults** - 设置存储
- **JSON** - 工作区数据持久化

### 项目结构

```
WorkspaceRestore/
├── Package.swift                              # Swift 包配置
├── Sources/
│   └── WorkspaceRestore/
│       ├── WorkspaceRestoreApp.swift          # 应用入口和 AppDelegate
│       ├── Models/
│       │   └── Workspace.swift                # 核心数据模型
│       ├── Managers/
│       │   └── WorkspaceManager.swift         # 工作区管理核心类
│       ├── Services/
│       │   ├── WindowCaptureService.swift     # 窗口信息捕获
│       │   ├── WorkspaceRestoreService.swift  # 工作区恢复
│       │   ├── BrowserCaptureService.swift    # 浏览器标签页捕获
│       │   └── StorageService.swift           # 数据持久化
│       ├── Views/
│       │   ├── ContentView.swift              # 主界面
│       │   ├── WorkspaceListView.swift        # 工作区列表
│       │   ├── WorkspaceDetailView.swift      # 工作区详情
│       │   ├── SaveDialogView.swift           # 保存对话框
│       │   └── SettingsView.swift             # 设置界面
│       └── Resources/
│           ├── Info.plist                     # 应用配置和权限说明
│           └── WorkspaceRestore.entitlements  # 应用权限配置
└── Tests/
    └── WorkspaceRestoreTests/
        └── WorkspaceRestoreTests.swift        # 单元测试
```

### 核心模块说明

| 模块 | 职责 |
|------|------|
| [WorkspaceManager](file:///Users/linhongting/Documents/solo-89/Sources/WorkspaceRestore/Managers/WorkspaceManager.swift) | 核心管理类，协调各个服务，管理工作区状态 |
| [WindowCaptureService](file:///Users/linhongting/Documents/solo-89/Sources/WorkspaceRestore/Services/WindowCaptureService.swift) | 使用 CoreGraphics 和 NSWorkspace 捕获窗口信息 |
| [WorkspaceRestoreService](file:///Users/linhongting/Documents/solo-89/Sources/WorkspaceRestore/Services/WorkspaceRestoreService.swift) | 启动应用、设置窗口位置和大小 |
| [BrowserCaptureService](file:///Users/linhongting/Documents/solo-89/Sources/WorkspaceRestore/Services/BrowserCaptureService.swift) | 通过 AppleScript 捕获和恢复浏览器标签页 |
| [StorageService](file:///Users/linhongting/Documents/solo-89/Sources/WorkspaceRestore/Services/StorageService.swift) | 工作区数据的持久化存储、导入导出 |

## ⚙️ 配置选项

### 通用设置
- **自动保存**: 启用后按指定间隔自动保存工作区
- **自动保存间隔**: 1分钟、5分钟、15分钟、30分钟或1小时
- **恢复时关闭其他应用窗口**: 恢复前先关闭不属于当前工作区的窗口
- **菜单栏显示图标**: 控制是否在菜单栏显示快捷图标
- **登录时自动启动**: 设置为登录项自动启动

### 捕获选项
- 捕获应用和窗口
- 捕获窗口位置和大小
- 捕获打开的文件夹
- 捕获浏览器标签页
- 排除特定应用（系统应用默认排除）

## 🧪 测试

运行单元测试：

```bash
swift test
```

测试覆盖范围包括：
- 数据模型的编解码
- 工作区分类和浏览器类型枚举
- 存储服务的读写
- Hashable 协议实现

## 📝 数据存储

工作区数据存储在：
```
~/Library/Application Support/WorkspaceRestore/workspaces.json
```

数据格式示例：

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "name": "开发环境",
  "icon": "chevron.left.forwardslash.chevron.right",
  "category": "development",
  "createdAt": "2025-06-04T10:00:00Z",
  "updatedAt": "2025-06-04T10:00:00Z",
  "apps": [...],
  "folders": [...],
  "browserTabs": [...],
  "notes": "包含 Xcode、终端、浏览器开发工具"
}
```

## 🔒 隐私和安全

- 所有数据存储在本地，不上传任何服务器
- 仅请求必要的系统权限
- 支持导入导出，用户完全掌控自己的数据
- 不收集任何使用数据

## 🐛 常见问题

### Q: 为什么窗口位置恢复不准确？
A: 请确保已授予「辅助功能」权限。某些应用可能有特殊的窗口管理机制，可能无法完美恢复。

### Q: 为什么浏览器标签页无法恢复？
A: 首次使用时需要授予「自动化」权限。另外，某些浏览器可能需要在设置中允许 AppleScript 控制。

### Q: 如何迁移到新设备？
A: 使用导出功能将工作区保存为 JSON 文件，然后在新设备上导入即可。

### Q: 支持多显示器吗？
A: 支持，会记录窗口所在的显示器信息。

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

MIT License

---

**享受高效的工作区管理！** 🎉
