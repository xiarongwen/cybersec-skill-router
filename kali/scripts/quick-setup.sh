#!/usr/bin/env bash
# ============================================================
# Kali Linux 一键初始化
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=========================================="
echo "  Cybersecurity Skill Router - Kali Setup"
echo "=========================================="

# 1. 更新系统
echo "[1/5] Updating system packages..."
sudo apt-get update -qq

# 2. 安装常用缺失工具
echo "[2/5] Installing common missing tools..."
PACKAGES="apktool yara ghidra adb android-tools-adb"
for pkg in $PACKAGES; do
    if ! dpkg -l "$pkg" &>/dev/null 2>&1; then
        sudo apt-get install -y "$pkg" -qq 2>/dev/null || echo "  [SKIP] $pkg not in apt"
    fi
done

# 3. 安装 Python 工具
echo "[3/5] Installing Python tools..."
pip3 install --quiet --break-system-packages 2>/dev/null     frida-tools pwntools binwalk capstone keystone-engine unicorn ||     pip3 install --quiet frida-tools pwntools binwalk capstone keystone-engine unicorn

# 4. 安装 GEF (GDB Enhanced Features)
echo "[4/5] Installing GEF for GDB..."
if [[ ! -f ~/.gdbinit-gef.py ]]; then
    bash -c "$(curl -fsSL https://gef.blah.cat/sh)" 2>/dev/null || echo "  [SKIP] GEF install failed"
fi

# 5. 生成工具索引
echo "[5/5] Generating tool index..."
bash "$SCRIPT_DIR/tool-discovery.sh"

echo ""
echo "=========================================="
echo "  Setup complete!"
echo "=========================================="
