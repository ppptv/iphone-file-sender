#!/bin/zsh
# 在 Mac 上构建 iPhone文件发送器 v2.3.6（无 Xcode，只有 Command Line Tools）
# 用法：在 Mac 上 cd 到本目录后 ./build.sh
# v2.3.6：横屏对齐布局 + 文件夹发送（新增 afcputdir）+ 查看目录改 afcls 显示在卡片内；其余同 v2.3.5
set -e
export PATH=/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin
cd "$(dirname "$0")"
SDK=/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk
APP="build/iPhone文件发送器.app"
rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "== helpers (C 源码现编，支持 --network) =="
for helper in applist afcput afcls afcget afcrm afcgetdir afcputdir afcmv afcmkdir; do
  clang -O2 -arch arm64 -I/opt/homebrew/include src/$helper.c -o "$APP/Contents/MacOS/$helper" \
    -L/opt/homebrew/opt/libimobiledevice/lib -L/opt/homebrew/opt/libplist/lib \
    -limobiledevice-1.0 -lplist-2.0
done
chmod +x "$APP/Contents/MacOS/"*

echo "== swiftc =="
swiftc -parse-as-library -swift-version 5 -O -target arm64-apple-macos12.0 -sdk "$SDK" \
  -o "$APP/Contents/MacOS/AFCFileSender" src/App.swift \
  -framework SwiftUI -framework AppKit

echo "== icon =="
iconutil -c icns icon.iconset -o "$APP/Contents/Resources/AppIcon.icns"

echo "== Info.plist =="
cp src/Info.plist "$APP/Contents/Info.plist"

echo "== codesign (ad-hoc) =="
codesign --force --sign - --timestamp=none "$APP/Contents/MacOS/AFCFileSender"
for helper in afcput applist afcls afcget afcrm afcgetdir afcputdir afcmv afcmkdir; do
  codesign --force --sign - --timestamp=none "$APP/Contents/MacOS/$helper"
done
codesign --force --sign - --timestamp=none "$APP"

echo "== verify =="
file "$APP/Contents/MacOS/AFCFileSender"
codesign --verify --verbose=2 "$APP"
codesign -dv "$APP" 2>&1 | head -n 12
plutil -p "$APP/Contents/Info.plist" | grep -E 'CFBundle(ShortVersionString|Version|Identifier|DisplayName)'
ls -lhR "$APP" | head -n 30
echo "BUILD_OK"
