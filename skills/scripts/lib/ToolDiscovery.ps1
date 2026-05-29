<#
.SYNOPSIS
    本机安全工具发现 — 扫描 PATH 和常见安装目录
.DESCRIPTION
    扫描本机已安装的逆向/渗透工具，生成 tool-index.md
#>

param(
    [string]$OutputPath = (Join-Path (Split-Path -Parent $PSScriptRoot) ".." "tool-index.md")
)

$Tools = @(
    @{ Name = "jadx"; Cmd = "jadx"; Args = "--version" },
    @{ Name = "apktool"; Cmd = "apktool"; Args = "--version" },
    @{ Name = "frida"; Cmd = "frida"; Args = "--version" },
    @{ Name = "radare2"; Cmd = "r2"; Args = "-v" },
    @{ Name = "ida"; Cmd = "ida64"; Args = "" },
    @{ Name = "ghidra"; Cmd = "ghidra"; Args = "" },
    @{ Name = "gdb"; Cmd = "gdb"; Args = "--version" },
    @{ Name = "python"; Cmd = "python"; Args = "--version" },
    @{ Name = "node"; Cmd = "node"; Args = "--version" },
    @{ Name = "java"; Cmd = "java"; Args = "-version" },
    @{ Name = "adb"; Cmd = "adb"; Args = "version" },
    @{ Name = "nmap"; Cmd = "nmap"; Args = "--version" },
    @{ Name = "sqlmap"; Cmd = "sqlmap"; Args = "--version" },
    @{ Name = "nuclei"; Cmd = "nuclei"; Args = "-version" },
    @{ Name = "ffuf"; Cmd = "ffuf"; Args = "-V" },
    @{ Name = "hashcat"; Cmd = "hashcat"; Args = "--version" },
    @{ Name = "metasploit"; Cmd = "msfconsole"; Args = "--version" },
    @{ Name = "pwntools"; Cmd = "python"; Args = "-c 'import pwn'" },
    @{ Name = "binwalk"; Cmd = "binwalk"; Args = "--help" },
    @{ Name = "yara"; Cmd = "yara"; Args = "--version" },
    @{ Name = "playwright"; Cmd = "npx"; Args = "playwright --version" },
    @{ Name = "pip"; Cmd = "pip"; Args = "--version" },
    @{ Name = "npm"; Cmd = "npm"; Args = "--version" },
    @{ Name = "git"; Cmd = "git"; Args = "--version" },
    @{ Name = "curl"; Cmd = "curl"; Args = "--version" }
)

$Results = @()

foreach ($tool in $Tools) {
    $entry = @{
        Name = $tool.Name
        Status = "missing"
        Path = ""
        Version = ""
    }

    try {
        $cmdPath = Get-Command $tool.Cmd -ErrorAction SilentlyContinue
        if ($cmdPath) {
            $entry.Status = "available"
            $entry.Path = $cmdPath.Source
            if ($tool.Args) {
                $verOutput = & $tool.Cmd $tool.Args.Split(' ') 2>&1 | Select-Object -First 1
                $entry.Version = $verOutput.ToString().Trim()
            }
        }
    } catch {}

    $Results += $entry
}

# 生成 tool-index.md
$md = "# Tool Index - 本机工具状态`n`n"
$md += "> 自动生成于 $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n`n"
$md += "| 工具 | 状态 | 版本 | 路径 |`n"
$md += "|------|------|------|------|`n"

foreach ($r in $Results) {
    $statusIcon = if ($r.Status -eq "available") { "✅" } else { "❌" }
    $md += "| $($r.Name) | $statusIcon $($r.Status) | $($r.Version) | $($r.Path) |`n"
}

$md | Out-File -FilePath $OutputPath -Encoding utf8
Write-Host "Tool index written to: $OutputPath" -ForegroundColor Green
Write-Host "Available: $(($Results | Where-Object Status -eq 'available').Count) / $($Results.Count)" -ForegroundColor Cyan
