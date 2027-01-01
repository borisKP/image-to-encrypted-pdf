#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/macos/ImageToSecurePDF.app"
MACOS="$APP/Contents/MacOS"
RESOURCES="$APP/Contents/Resources"
GO="${GO:-go}"
SWIFT_MODULE_CACHE="${SWIFT_MODULE_CACHE:-$ROOT/.build/swift-module-cache}"

mkdir -p "$MACOS"
mkdir -p "$SWIFT_MODULE_CACHE"
mkdir -p "$RESOURCES"

# 版本号唯一来源：根目录 VERSION
VER="$(cat "$ROOT/VERSION" | tr -d '\r\n')"
plutil -replace CFBundleShortVersionString -string "$VER" "$APP/Contents/Info.plist"
plutil -replace CFBundleVersion -string "$VER" "$APP/Contents/Info.plist"

# Localized Finder name and the product icon.  Keep these in the bundle so
# Finder follows the user's language while the executable name stays stable.
cp "$ROOT/assets/AppIcon.icns" "$RESOURCES/AppIcon.icns"
rm -rf "$RESOURCES/zh-Hans.lproj" "$RESOURCES/en.lproj"
cp -R "$ROOT/macos/resources/zh-Hans.lproj" "$RESOURCES/zh-Hans.lproj"
cp -R "$ROOT/macos/resources/en.lproj" "$RESOURCES/en.lproj"

# 共享 Go 引擎
(cd "$ROOT/engine" && "$GO" build -trimpath -ldflags="-s -w" -o "$MACOS/imgtopdf-helper" .)

# SwiftUI 前端
swiftc -module-cache-path "$SWIFT_MODULE_CACHE" -parse-as-library -Osize \
  "$ROOT/macos/App.swift" -o "$MACOS/ImageToSecurePDF"

# Finder and download metadata can make ad-hoc signing reject the bundle.
if command -v xattr >/dev/null 2>&1; then
  xattr -cr "$APP" || true
fi

echo "Built $APP ($VER)"
