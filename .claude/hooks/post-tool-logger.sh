#!/bin/bash
# LOG hook — records every terraform apply to the deploy log

INPUT=$(cat)
CMD=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

if echo "$CMD" | grep -q "terraform apply"; then
  echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] terraform apply executed" >> .claude/deploy.log
elif echo "$CMD" | grep -q "terraform plan"; then
  echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] terraform plan executed" >> .claude/deploy.log
fi