#!/usr/bin/env bash
# ============================================================
# 本机安全工具发现（Kali Linux）
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT="${1:-$SCRIPT_DIR/../../skills/tool-index.md}"

TOOLS=(
    "jadx:jadx --version"
    "apktool:apktool --version"
    "frida:frida --version"
    "radare2:r2 -v"
    "ghidra:ghidra --version"
    "gdb:gdb --version"
    "python3:python3 --version"
    "node:node --version"
    "java:java -version"
    "adb:adb version"
    "nmap:nmap --version"
    "sqlmap:sqlmap --version"
    "nuclei:nuclei -version"
    "ffuf:ffuf -V"
    "hashcat:hashcat --version"
    "metasploit:msfconsole --version"
    "pwntools:python3 -c 'import pwn'"
    "binwalk:binwalk --help"
    "yara:yara --version"
    "hydra:hydra -h"
    "john:john --help"
    "wireshark:tshark --version"
    "burpsuite:which burpsuite"
    "pip3:pip3 --version"
    "npm:npm --version"
    "git:git --version"
    "curl:curl --version"
)

echo "# Tool Index - 本机工具状态" > "$OUTPUT"
echo "" >> "$OUTPUT"
echo "> 自动生成于 $(date '+%Y-%m-%d %H:%M:%S')" >> "$OUTPUT"
echo "" >> "$OUTPUT"
echo "| 工具 | 状态 | 版本 | 路径 |" >> "$OUTPUT"
echo "|------|------|------|------|" >> "$OUTPUT"

available=0
total=0

for entry in "${TOOLS[@]}"; do
    name="${entry%%:*}"
    cmd="${entry#*:}"
    total=$((total + 1))

    if path=$(which "$(echo "$cmd" | awk '{print $1}')" 2>/dev/null); then
        version=$(eval "$cmd" 2>&1 | head -1 | cut -c1-60 || echo "—")
        echo "| $name | ✅ available | $version | $path |" >> "$OUTPUT"
        available=$((available + 1))
    else
        echo "| $name | ❌ missing | — | — |" >> "$OUTPUT"
    fi
done

echo "" >> "$OUTPUT"
echo "可用: $available / $total" >> "$OUTPUT"

echo "Tool index written to: $OUTPUT"
echo "Available: $available / $total"
