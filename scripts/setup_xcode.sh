#!/usr/bin/env bash
set -e
if ! command -v xcodegen >/dev/null 2>&1; then
  echo "正在通过 Homebrew 安装 xcodegen..."
  brew install xcodegen
fi
xcodegen generate
echo "✅ 已生成 QingZhangUltra.xcodeproj，正在用 Xcode 打开..."
open QingZhangUltra.xcodeproj
