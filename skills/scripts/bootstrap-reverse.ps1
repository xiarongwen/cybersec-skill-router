<#
.SYNOPSIS
    逆向/渗透工具按需自举脚本（Windows）
.DESCRIPTION
    根据 bootstrap-manifest.json 自动安装缺失的工具。
    支持：GitHub Release ZIP、pip、npm、winget 等安装方式。
.PARAMETER Capability
    需要安装的工具名列表，如 @('jadx','frida')
.PARAMETER StartServices
    安装后是否自动启动服务
.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File bootstrap-reverse.ps1 -Capability @('jadx','frida')
#>

param(
    [string[]]$Capability = @(),
    [switch]$StartServices,
    [switch]$ListCapabilities,
    [switch]$Force
)

$ErrorActionPreference = "Continue"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ManifestPath = Join-Path $ScriptDir "bootstrap-manifest.json"
$ToolsDir = Join-Path (Split-Path -Parent $ScriptDir) ".." ".tools"

# 读取清单
if (Test-Path $ManifestPath) {
    $Manifest = Get-Content $ManifestPath -Raw | ConvertFrom-Json
} else {
    Write-Host "[ERROR] bootstrap-manifest.json not found at $ManifestPath" -ForegroundColor Red
    exit 1
}

function Test-ToolInstalled {
    param([string]$ToolName)
    $tool = $Manifest.tools.$ToolName
    if (-not $tool) { return $false }
    try {
        $result = Invoke-Expression "$($tool.verify_cmd) 2>&1"
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

function Install-PipPackage {
    param([string]$Package)
    Write-Host "  Installing $Package via pip..." -ForegroundColor Cyan
    pip install $Package --quiet
}

function Install-GithubRelease {
    param([string]$Repo, [string]$ToolName)
    Write-Host "  Downloading $ToolName from GitHub ($Repo)..." -ForegroundColor Cyan
    $release = Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest"
    $asset = $release.assets | Where-Object { $_.name -match "windows.*zip" -or $_.name -match "win.*zip" } | Select-Object -First 1
    if (-not $asset) {
        $asset = $release.assets | Where-Object { $_.name -match "\.zip$" } | Select-Object -First 1
    }
    if ($asset) {
        $downloadPath = Join-Path $env:TEMP $asset.name
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $downloadPath
        $extractPath = Join-Path $ToolsDir $ToolName
        Expand-Archive -Path $downloadPath -DestinationPath $extractPath -Force
        Write-Host "  Extracted to $extractPath" -ForegroundColor Green
    } else {
        Write-Host "  [WARN] No suitable release asset found" -ForegroundColor Yellow
    }
}

# 列出所有能力
if ($ListCapabilities) {
    Write-Host "Available capabilities:" -ForegroundColor Green
    $Manifest.tools.PSObject.Properties | ForEach-Object {
        $installed = if (Test-ToolInstalled $_.Name) { "[OK]" } else { "[--]" }
        Write-Host "  $installed $($_.Name) - $($_.Value.description)"
    }
    exit 0
}

# 创建工具目录
if (-not (Test-Path $ToolsDir)) {
    New-Item -ItemType Directory -Path $ToolsDir -Force | Out-Null
}

# 安装指定工具
foreach ($cap in $Capability) {
    $tool = $Manifest.tools.$cap
    if (-not $tool) {
        Write-Host "[WARN] Unknown capability: $cap" -ForegroundColor Yellow
        continue
    }

    if ((Test-ToolInstalled $cap) -and -not $Force) {
        Write-Host "[OK] $cap is already installed" -ForegroundColor Green
        continue
    }

    Write-Host "[INSTALL] $cap - $($tool.description)" -ForegroundColor Yellow

    switch ($tool.install_type) {
        "pip-package" { Install-PipPackage -Package $tool.package }
        "github-release-zip" { Install-GithubRelease -Repo $tool.repo -ToolName $cap }
        "github-release" { Install-GithubRelease -Repo $tool.repo -ToolName $cap }
        "apt-package" { Write-Host "  [SKIP] apt not available on Windows, use winget or manual install" -ForegroundColor Yellow }
        "npm-global" {
            Write-Host "  Installing $($tool.package) via npm..." -ForegroundColor Cyan
            npm install -g $tool.package
        }
        default {
            Write-Host "  [SKIP] Unknown install type: $($tool.install_type). Manual install required." -ForegroundColor Yellow
        }
    }

    # 验证
    if (Test-ToolInstalled $cap) {
        Write-Host "[SUCCESS] $cap installed successfully" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $cap installation could not be verified" -ForegroundColor Red
    }
}

Write-Host "`nBootstrap complete." -ForegroundColor Green
