#!/usr/bin/env bash
# 刷新 tool-index.md
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$SCRIPT_DIR/tool-discovery.sh"
