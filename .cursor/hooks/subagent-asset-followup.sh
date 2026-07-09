#!/usr/bin/env bash
# After subagent completes: remind about factory validation if asset work likely
input=$(cat)
status=$(echo "$input" | jq -r '.status // empty' 2>/dev/null || echo "")
output=$(echo "$input" | jq -r '.output // .result // empty' 2>/dev/null || echo "")

if echo "$output" | grep -qiE 'concept|sprite|aseprite|mudbelly|assets/sprites'; then
  echo '{"followup_message": "Run ./tools/zf validate and ./tools/zf viewer to confirm asset factory output. Update concepts/*/LOG.md if concepts changed."}'
  exit 0
fi

echo '{}'
exit 0
