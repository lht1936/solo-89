#!/usr/bin/env xcrun --sdk macosx swift

// WorkspaceRestore 语法检查脚本
// 使用: swiftlint.swift

import Foundation

let fileManager = FileManager.default
let sourceDir = URL(fileURLWithPath: #file).deletingLastPathComponent().appendingPathComponent("Sources/WorkspaceRestore")

func checkSwiftFile(at url: URL) -> [String] {
    var errors: [String] = []
    do {
        let content = try String(contentsOf: url, encoding: .utf8)
        let lines = content.components(separatedBy: .newlines)
        
        var braceCount = 0
        var parenCount = 0
        var inString = false
        
        for (index, line) in lines.enumerated() {
            let lineNum = index + 1
            
            var i = line.startIndex
            while i < line.endIndex {
                let char = line[i]
                
                if char == "\"" && (i == line.startIndex || line[line.index(before: i)] != "\\") {
                    inString.toggle()
                }
                
                if !inString {
                    if char == "{" { braceCount += 1 }
                    if char == "}" { braceCount -= 1 }
                    if char == "(" { parenCount += 1 }
                    if char == ")" { parenCount -= 1 }
                }
                
                i = line.index(after: i)
            }
            
            if line.trimmingCharacters(in: .whitespaces).hasPrefix("//") {
                errors.append("⚠️  \(url.lastPathComponent):\(lineNum) - 检测到注释（已按要求移除所有注释）")
            }
        }
        
        if braceCount != 0 {
            errors.append("❌  \(url.lastPathComponent) - 括号不匹配: 差值 \(braceCount)")
        }
        
    } catch {
        errors.append("❌  无法读取 \(url.lastPathComponent): \(error)")
    }
    return errors
}

print("🔍 开始语法检查...\n")

var allErrors: [String] = []
do {
    let files = try fileManager.contentsOfDirectory(at: sourceDir, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
    let swiftFiles = files.filter { $0.pathExtension == "swift" }
    
    for file in swiftFiles.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
        let subDirErrors = checkSwiftFile(at: file)
        allErrors.append(contentsOf: subDirErrors)
    }
    
    let subdirs = ["Models", "Services", "Views", "Managers"]
    for subdir in subdirs {
        let subdirURL = sourceDir.appendingPathComponent(subdir)
        if fileManager.fileExists(atPath: subdirURL.path) {
            let files = try fileManager.contentsOfDirectory(at: subdirURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
            let swiftFiles = files.filter { $0.pathExtension == "swift" }
            
            for file in swiftFiles.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
                let fileErrors = checkSwiftFile(at: file)
                allErrors.append(contentsOf: fileErrors)
            }
        }
    }
    
} catch {
    print("❌  扫描失败: \(error)")
    exit(1)
}

if allErrors.isEmpty {
    print("✅ 语法检查通过！")
    print("\n📋 项目文件结构:")
    print("Sources/WorkspaceRestore/")
    do {
        let files = try fileManager.contentsOfDirectory(at: sourceDir, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
        for file in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            if file.pathExtension == "swift" || file.lastPathComponent == "Resources" {
                print("  ├── \(file.lastPathComponent)")
            }
        }
        let subdirs = ["Models", "Services", "Views", "Managers", "Resources"]
        for subdir in subdirs {
            let subdirURL = sourceDir.appendingPathComponent(subdir)
            if fileManager.fileExists(atPath: subdirURL.path) {
                let files = try fileManager.contentsOfDirectory(at: subdirURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
                for file in files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
                    print("  │   └── \(file.lastPathComponent)")
                }
            }
        }
    } catch {
        print("  └── (无法列出文件)")
    }
} else {
    print("❌  发现 \(allErrors.count) 个问题:\n")
    for error in allErrors {
        print(error)
    }
    exit(1)
}

print("\n📱 下一步操作:")
print("   1. 双击 WorkspaceRestore.xcodeproj 用 Xcode 打开项目")
print("   2. 按 Cmd + R 运行应用")
print("   3. 在系统设置中授予辅助功能和自动化权限")
