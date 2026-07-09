#!/usr/bin/env bash
# Post-edit hook: validate assets when sprites or concepts change
input=$(cat)
file_path=$(echo "$input" | jq -r '.file_path // .path // empty' 2>/dev/null || echo "")

# Only run for asset-related paths
if [[ "$file_path" == *"assets/sprites"* ]] || [[ "$file_path" == *"concepts/"* ]] || [[ "$file_path" == *"source/aseprite"* ]]; then
  root="$(cd "$(dirname "$0")/../.." && pwd)"
  if [[ -f "$root/tools/validate_assets.py" ]]; then
    result=$(python3 "$root/tools/validate_assets.py" 2>&1 | tail -3)
    echo "{\"additional_context\": \"[asset-factory] Post-edit validation:\\n$result\"}"
    exit 0
  fi
fi

echo '{}'
exit 0
