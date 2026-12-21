#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
build="$root/build"
app="$build/Silver + Pine.app"
sdk="${SDKROOT:-$(xcrun --sdk macosx --show-sdk-path)}"
arch="$(uname -m)"

mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$build/cache"
cp "$root/Info.plist" "$app/Contents/Info.plist"
cp "$root"/Resources/* "$app/Contents/Resources/"

xcrun --sdk macosx swiftc \
  -sdk "$sdk" \
  -target "${arch}-apple-macos14.0" \
  -module-cache-path "$build/cache" \
  -parse-as-library \
  "$root"/Sources/*.swift \
  -o "$app/Contents/MacOS/Silver + Pine"

codesign --force --sign - "$app"
codesign --verify --strict "$app"
printf 'Built %s\n' "$app"
