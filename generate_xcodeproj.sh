#!/bin/bash

# 生成 Xcode 项目脚本
set -e

cd "$(dirname "$0")"

echo "🚀 生成 Xcode 项目..."

# 使用 Swift Package Manager 生成 Xcode 项目
if swift package generate-xcodeproj; then
    echo "✅ Xcode 项目生成成功"
    
    # 配置 Info.plist 路径
    PROJECT_FILE="WorkspaceRestore.xcodeproj"
    if [ -d "$PROJECT_FILE" ]; then
        echo "📱 配置项目设置..."
        
        # 打开项目让用户手动配置
        echo ""
        echo "📖 下一步操作:"
        echo "   1. 双击打开 $PROJECT_FILE"
        echo "   2. 在项目设置中配置 Info.plist:"
        echo "      - Info.plist File: Sources/WorkspaceRestore/Resources/Info.plist"
        echo "   3. 在 Signing & Capabilities 中:"
        echo "      - 勾选 App Sandbox (可选)"
        echo "      - 添加 Apple Events 权限"
        echo "   4. 按 Cmd + R 运行"
        echo ""
        echo "🔒 首次运行需要的权限:"
        echo "   - 辅助功能权限 (系统设置 -> 隐私与安全性 -> 辅助功能)"
        echo "   - 自动化权限 (系统设置 -> 隐私与安全性 -> 自动化)"
        
        # 尝试打开项目
        if command -v open > /dev/null; then
            echo ""
            read -p "是否现在打开 Xcode 项目? (y/n) " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                open "$PROJECT_FILE"
            fi
        fi
    fi
else
    echo "❌ 项目生成失败"
    echo ""
    echo "📖 替代方案:"
    echo "   1. 手动在 Xcode 中创建新项目 (macOS App)"
    echo "   2. 将 Sources/WorkspaceRestore/ 下的所有文件添加到项目"
    echo "   3. 配置 Info.plist 和权限"
    exit 1
fi
