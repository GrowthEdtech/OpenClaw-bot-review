#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "fix:mac-native skipped (non-macOS)"
  exit 0
fi

if ! command -v xattr >/dev/null 2>&1; then
  echo "fix:mac-native skipped (xattr not available)"
  exit 0
fi

if [[ ! -d node_modules ]]; then
  echo "fix:mac-native skipped (node_modules missing)"
  exit 0
fi

total=0
cleared=0

while IFS= read -r -d '' file; do
  total=$((total + 1))
  if xattr -d com.apple.quarantine "$file" 2>/dev/null; then
    cleared=$((cleared + 1))
  fi
done < <(find node_modules -type f -name '*.node' -print0)

echo "fix:mac-native scanned=$total cleared=$cleared"
