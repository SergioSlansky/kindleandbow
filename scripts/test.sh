#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
sdk="${SDKROOT:-$(xcrun --sdk macosx --show-sdk-path)}"
mkdir -p "$root/build/cache"
xcrun --sdk macosx swiftc \
  -sdk "$sdk" -module-cache-path "$root/build/cache" \
  "$root/Sources/Models.swift" "$root/Sources/Money.swift" "$root/Tests/ModelTests.swift" \
  -o "$root/build/model-tests"
"$root/build/model-tests"
