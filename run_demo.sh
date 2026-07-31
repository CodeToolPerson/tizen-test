#!/bin/bash

set -euo pipefail

APP_ID="com.example.tizentest"

echo "1. 检查 Flutter / flutter-tizen 环境..."
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter 未安装，请先安装 Flutter"
    exit 1
fi
if ! command -v flutter-tizen &> /dev/null; then
    echo "❌ flutter-tizen 未安装"
    exit 1
fi

echo "✅ Flutter: $(flutter --version 2>/dev/null | head -1)"

echo ""
echo "2. 获取依赖..."
flutter pub get
echo "✅ 依赖获取成功"

echo ""
echo "3. 检测 Tizen 设备..."
TIZEN_DEVICES=$(flutter-tizen devices --machine 2>/dev/null | jq -r '.[] | select(.sdk | contains("Tizen")) | "\(.name) (\(.id))"' 2>/dev/null || true)

if [ -z "$TIZEN_DEVICES" ]; then
    echo "❌ 未检测到 Tizen 设备"
    exit 1
fi

echo "✅ 检测到设备:"
echo "$TIZEN_DEVICES"

echo ""
echo "4. 卸载旧包（避免切换播放器后残留导致启动崩溃）..."
if command -v sdb &> /dev/null; then
  sdb uninstall "$APP_ID" 2>/dev/null || true
fi

echo ""
echo "5. 以 Profile 模式运行..."
DEVICE_ID=$(flutter-tizen devices --machine 2>/dev/null | jq -r '.[] | select(.sdk | contains("Tizen")) | .id' 2>/dev/null | head -1)
if [ -n "$DEVICE_ID" ]; then
  flutter-tizen run --profile -d "$DEVICE_ID"
else
  flutter-tizen run --profile
fi
