# Cybersecurity Skill Router

> AI Auto-Routing + On-Demand Tool Bootstrap + Auto-Evolving Experience Library
>
> Supports Claude Code / Kiro / Cursor / Cline / Windsurf / Codex CLI

[English](README.md) | [中文](README_zh.md)

---

## What is this

A **cybersecurity skill routing pack** for code AI clients. Not a single tool, but a complete methodology + toolchain + experience evolution system.

Solves two problems:
1. **AI Routing**: When AI encounters APK / binary / JS reverse / packet capture / CTF / pentest tasks, it follows the correct methodology instead of guessing
2. **Tool Orchestration**: Converges local tools, MCP services, scripts, and workflows into a reusable directory structure

## Quick Start

### 1. Install

```bash
git clone https://github.com/YOUR_USERNAME/cybersec-skill-router.git
cd cybersec-skill-router
```

### 2. Inject rules into your AI client

| Client | Location | Method |
|--------|----------|--------|
| Claude Code | `~/.claude/CLAUDE.md` | Append: `Read /path/to/RULES.md and execute` |
| Kiro | `~/.kiro/steering/` | Copy `.kiro/steering/reverse-routing.md` |
| Cursor | Settings → Rules → Global Rules | Paste condensed rules |
| Cline | Settings → Custom Instructions | Paste condensed rules |
| Windsurf | Global Rules panel | Paste condensed rules |

### 3. Use it

Just ask your AI security questions:
- "Reverse this APK"
- "Analyze this binary"
- "What's the signing algorithm in this JS?"
- "Pentest this target"
- "Solve this CTF challenge"

AI will automatically: trigger keywords → read routing matrix → match skill → check tools → auto-install if missing → execute → save experience

## Architecture

```
User Task → Keyword Trigger → Route Matrix Match → Tool Check → Auto-Install → Execute → Experience Evolve
```

### Five Layers

| Layer | File | Responsibility |
|-------|------|----------------|
| Trigger | `RULES.md` | 200+ keyword triggers + global injection |
| Routing | `routing.md` | Target type × User intent × Toolchain matching |
| Execution | `skills/*/SKILL.md` | Self-contained skills (methodology + tools + scripts) |
| Bootstrap | `scripts/bootstrap-*` | On-demand tool installation |
| Evolution | `field-journal/` | Experience accumulation + reuse |

## Skills (20+)

| Module | Scope |
|--------|-------|
| reverse-engineering | GDB / Frida / angr / Unicorn / Qiling |
| apk-reverse | APK unpack / jadx / smali / Frida / repack |
| ida-reverse | IDA Pro MCP (72 tools) |
| js-reverse | JS signature / webpack / Node env patching |
| radare2 | CLI binary analysis |
| pwn-chain | RE→exploit (stack/heap/kernel) |
| pentest-tools | Nmap / Nuclei / SQLMap / FFUF / 20+ tools |
| attack-chain | Multi-stage attack orchestration |
| firmware-pentest | OWASP FSTM: extract→EMBA→QEMU→AFL++ |
| edr-bypass-re | EDR hook / direct syscall / Hell's Gate |
| binary-diff | Cross-version symbol migration |
| patch-diff-exploit | N-day patch diff→PoC |
| browser-automation | Playwright + Windows UIA |
| mobile-reverse | Android + iOS (Frida/Objection) |
| malware-analysis | YARA / CAPE sandbox / IOC |
| llm-security | OWASP LLM Top 10 |
| api-security | REST / GraphQL / JWT / OAuth |
| supply-chain-security | SBOM / SCA / CI-CD |
| docs-generator | Reports (RE/pentest/CTF writeup) |
| diagram-generator | Mermaid / Graphviz / PlantUML |

## CTF Module (40+)

`CTF-Sandbox-Orchestrator/` covers:
Web / Reverse / Pwn / Crypto / Forensics / Stego / Cloud / Container / AD / Mobile / Firmware / Prompt Injection / JWT / GraphQL / Race Condition / HTTP Smuggling / Supply Chain...

## Platform Support

| Platform | Rules | Scripts | Package Manager |
|----------|-------|---------|-----------------|
| Windows | `RULES.md` | `skills/scripts/*.ps1` | winget / GitHub ZIP |
| Kali Linux | `kali/RULES-kali.md` | `kali/scripts/*.sh` | apt / pip / npm |

## Tool Bootstrap

No need to pre-install all tools. Missing tools are auto-installed:

**Windows:**
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "skills/scripts/bootstrap-reverse.ps1" -Capability @('jadx')
```

**Kali:**
```bash
bash kali/scripts/bootstrap-reverse.sh --capability jadx
```

## MCP Integration

| MCP Service | Capability |
|-------------|------------|
| IDA Pro MCP | 72 tools: decompile / disassemble / data flow / xrefs |
| BurpSuite MCP | Web proxy / scan / Intruder / Repeater |
| jshookmcp | JS Hook + CDP debugging |

## Contributing

- New skills: [CONTRIBUTING.md](skills/CONTRIBUTING.md)
- Field experience: [CONTRIBUTE-BACK.md](skills/field-journal/CONTRIBUTE-BACK.md)

## License

[MIT License](LICENSE)
