#!/usr/bin/env bash
# ============================================================
# 逆向/渗透工具按需自举脚本（Kali Linux）
# ============================================================
# Usage: bash bootstrap-reverse.sh --capability jadx,frida [--start-services]
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$SCRIPT_DIR/bootstrap-manifest.json"
TOOLS_DIR="$SCRIPT_DIR/../../.tools"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# 解析参数
CAPABILITIES=""
START_SERVICES=false
LIST_CAPS=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --capability) CAPABILITIES="$2"; shift 2 ;;
        --start-services) START_SERVICES=true; shift ;;
        --list) LIST_CAPS=true; shift ;;
        --force) FORCE=true; shift ;;
        *) echo -e "${RED}Unknown option: $1${NC}"; exit 1 ;;
    esac
done

log_ok()   { echo -e "${GREEN}[OK] $1${NC}"; }
log_warn() { echo -e "${YELLOW}[WARN] $1${NC}"; }
log_info() { echo -e "${CYAN}[INSTALL] $1${NC}"; }
log_fail() { echo -e "${RED}[FAIL] $1${NC}"; }

check_tool() {
    local tool="$1"
    local verify_cmd
    verify_cmd=$(jq -r ".tools.${tool}.verify_cmd // empty" "$MANIFEST" 2>/dev/null)
    if [[ -z "$verify_cmd" ]]; then
        return 1
    fi
    eval "$verify_cmd" &>/dev/null
}

install_tool() {
    local tool="$1"
    local install_type
    install_type=$(jq -r ".tools.${tool}.install_type // "unknown"" "$MANIFEST")

    case "$install_type" in
        pre-installed)
            log_warn "$tool should be pre-installed in Kali but not found"
            log_info "Try: sudo apt install $tool"
            ;;
        apt-package)
            local pkg
            pkg=$(jq -r ".tools.${tool}.package // "$tool"" "$MANIFEST")
            log_info "Installing $pkg via apt..."
            sudo apt-get install -y "$pkg" -qq
            ;;
        pip-package)
            local pkg
            pkg=$(jq -r ".tools.${tool}.package // "$tool"" "$MANIFEST")
            log_info "Installing $pkg via pip..."
            pip3 install "$pkg" --quiet --break-system-packages 2>/dev/null || pip3 install "$pkg" --quiet
            ;;
        github-release)
            local repo
            repo=$(jq -r ".tools.${tool}.repo // empty" "$MANIFEST")
            if [[ -n "$repo" ]]; then
                log_info "Downloading $tool from GitHub ($repo)..."
                local asset_url
                asset_url=$(curl -s "https://api.github.com/repos/$repo/releases/latest" | jq -r '.assets[] | select(.name | test("linux.*amd64|linux.*x86_64|_linux_amd64")) | .browser_download_url' | head -1)
                if [[ -n "$asset_url" && "$asset_url" != "null" ]]; then
                    mkdir -p "$TOOLS_DIR/$tool"
                    curl -sL "$asset_url" -o "/tmp/${tool}.tar.gz"
                    tar -xzf "/tmp/${tool}.tar.gz" -C "$TOOLS_DIR/$tool"
                    # 尝试添加到 PATH
                    if [[ -f "$TOOLS_DIR/$tool/$tool" ]]; then
                        chmod +x "$TOOLS_DIR/$tool/$tool"
                        export PATH="$TOOLS_DIR/$tool:$PATH"
                    fi
                    log_ok "$tool downloaded to $TOOLS_DIR/$tool"
                else
                    log_fail "No suitable release asset found for $tool"
                fi
            fi
            ;;
        github-release-zip)
            local repo
            repo=$(jq -r ".tools.${tool}.repo // empty" "$MANIFEST")
            if [[ -n "$repo" ]]; then
                log_info "Downloading $tool from GitHub ($repo)..."
                local asset_url
                asset_url=$(curl -s "https://api.github.com/repos/$repo/releases/latest" | jq -r '.assets[] | select(.name | test("linux.*zip|no-jre.*zip")) | .browser_download_url' | head -1)
                if [[ -n "$asset_url" && "$asset_url" != "null" ]]; then
                    mkdir -p "$TOOLS_DIR/$tool"
                    curl -sL "$asset_url" -o "/tmp/${tool}.zip"
                    unzip -qo "/tmp/${tool}.zip" -d "$TOOLS_DIR/$tool"
                    log_ok "$tool extracted to $TOOLS_DIR/$tool"
                fi
            fi
            ;;
        *)
            log_fail "Unknown install type: $install_type for $tool"
            ;;
    esac
}

# 列出所有能力
if $LIST_CAPS; then
    echo -e "${GREEN}Available capabilities:${NC}"
    for tool in $(jq -r '.tools | keys[]' "$MANIFEST"); do
        if check_tool "$tool"; then
            echo -e "  ${GREEN}[OK]${NC} $tool"
        else
            echo -e "  ${RED}[--]${NC} $tool"
        fi
    done
    exit 0
fi

# 安装指定工具
if [[ -z "$CAPABILITIES" ]]; then
    echo "Usage: bash bootstrap-reverse.sh --capability tool1,tool2"
    echo "       bash bootstrap-reverse.sh --list"
    exit 1
fi

IFS=',' read -ra CAPS <<< "$CAPABILITIES"
mkdir -p "$TOOLS_DIR"

for cap in "${CAPS[@]}"; do
    cap=$(echo "$cap" | xargs)  # trim whitespace
    if check_tool "$cap"; then
        log_ok "$cap is already installed"
    else
        log_info "$cap"
        install_tool "$cap"
        if check_tool "$cap"; then
            log_ok "$cap installed successfully"
        else
            log_fail "$cap installation could not be verified"
        fi
    fi
done

echo ""
echo -e "${GREEN}Bootstrap complete.${NC}"
