<#
.SYNOPSIS
    刷新 tool-index.md — 调用 ToolDiscovery 扫描本机工具
#>

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$LibPath = Join-Path $ScriptDir "lib" "ToolDiscovery.ps1"

if (Test-Path $LibPath) {
    & $LibPath
} else {
    Write-Host "[ERROR] ToolDiscovery.ps1 not found at $LibPath" -ForegroundColor Red
    exit 1
}
