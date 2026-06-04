#!/bin/bash

# WorkspaceRestore 构建脚本

set -e

echo "🚀 开始构建 WorkspaceRestore..."

# 检查 Swift 版本
echo "📋 检查 Swift 版本..."
swift --version

# 清理构建目录
echo "🧹 清理构建目录..."
swift package clean

# 解析依赖
echo "📦 解析依赖..."
swift package resolve

# 运行测试
echo "🧪 运行单元测试..."
swift test

# Release 构建
echo "🔨 开始 Release 构建..."
swift build -c release

# 获取构建产物路径
BUILD_PATH=$(swift build -c release --show-bin-path)
APP_PATH="$BUILD_PATH/WorkspaceRestore"

echo "✅ 构建完成！"
echo "📦 构建产物位于: $APP_PATH"

# 创建 .app 包
echo "📱 创建 .app 应用包..."

APP_NAME="WorkspaceRestore"
APP_BUNDLE="build/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

rm -rf "build"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

# 复制可执行文件
cp "$APP_PATH" "$MACOS_DIR/$APP_NAME"

# 复制 Info.plist
cp "Sources/WorkspaceRestore/Resources/Info.plist" "$CONTENTS_DIR/"

# 复制 entitlements
cp "Sources/WorkspaceRestore/Resources/WorkspaceRestore.entitlements" "$CONTENTS_DIR/"

# 创建 PkgInfo
echo "APPL????" > "$CONTENTS_DIR/PkgInfo"

# 签名（如果有开发者证书）
if [ -n "$DEVELOPER_ID" ]; then
    echo "✍️  签名应用..."
    codesign --force --deep --sign "$DEVELOPER_ID" --entitlements "$CONTENTS_DIR/WorkspaceRestore.entitlements" "$APP_BUNDLE"
else
    echo "⚠️  未指定开发者证书，跳过签名。"
    echo "   如需签名，请设置 DEVELOPER_ID 环境变量："
    echo "   export DEVELOPER_ID=\"Developer ID Application: Your Name\""
fi

echo "🎉 应用包创建完成: $APP_BUNDLE"
echo ""
echo "📖 使用说明:"
echo "   直接双击 $APP_BUNDLE 打开"
echo "   或复制到应用程序文件夹: cp -R $APP_BUNDLE /Applications/"
echo ""
echo "🔒 首次运行时请在系统设置中授予以下权限："
echo "   1. 辅助功能权限"
echo "   2. 自动化权限"
echo ""
echo "🚀 运行愉快！"
