# Install the agent kit into a project folder.
# Works in Windows PowerShell 5.1 and PowerShell 7+ (Windows, macOS, Linux).
# Usage: .\install.ps1 -Target C:\path\to\repo [-Force] [-CopySkills] [-WithMcpTemplate]
# If scripts are blocked, run once in this window only:  Set-ExecutionPolicy -Scope Process Bypass
# Installs nothing system-wide and makes no network calls.
param(
  [Parameter(Mandatory = $true)][string]$Target,
  [switch]$Force,
  [switch]$CopySkills,
  [switch]$WithMcpTemplate
)
$ErrorActionPreference = 'Stop'
$Src = Split-Path -Parent $MyInvocation.MyCommand.Path
$OnWindows = ($PSVersionTable.PSEdition -eq 'Desktop') -or $IsWindows

New-Item -ItemType Directory -Force -Path $Target | Out-Null
$Target = (Resolve-Path $Target).Path
if ($Target -eq $Src) { throw 'Target must differ from the kit folder.' }

function Place([string]$Rel) {
  $from = Join-Path $Src $Rel
  $dst = Join-Path $Target $Rel
  if ((Test-Path -LiteralPath $dst) -and -not $Force) { Write-Host "skip (exists): $Rel"; return }
  if (Test-Path -LiteralPath $dst) { Copy-Item -LiteralPath $dst "$dst.bak" -Force; Write-Host "backup: $Rel.bak" }
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
  Copy-Item -LiteralPath $from $dst -Force
  Write-Host "placed: $Rel"
}

foreach ($f in @('AGENTS.md', 'CLAUDE.md', 'GEMINI.md', 'DELEGATION.md', 'REGISTRY.example.md',
                 (Join-Path '.agents' 'mcp_config.example.json'))) { Place $f }

$skillsRoot = Join-Path (Join-Path $Src '.agents') 'skills'
Get-ChildItem -LiteralPath $skillsRoot -Recurse -File -Force |
  Where-Object { $_.FullName -notmatch '__pycache__' } |
  ForEach-Object { Place ($_.FullName.Substring($Src.Length).TrimStart('\', '/')) }

if ($WithMcpTemplate) {
  $mcp = Join-Path (Join-Path $Target '.agents') 'mcp_config.json'
  if (Test-Path -LiteralPath $mcp) { Write-Host 'skip (exists): .agents/mcp_config.json' }
  else {
    Copy-Item -LiteralPath (Join-Path (Join-Path $Src '.agents') 'mcp_config.example.json') $mcp
    Write-Host 'placed: .agents/mcp_config.json (all servers disabled)'
  }
}

# Claude Code reads .claude/skills. Windows: a junction (no admin rights needed). Elsewhere: a symlink.
$claudeDir = Join-Path $Target '.claude'
New-Item -ItemType Directory -Force -Path $claudeDir | Out-Null
$link = Join-Path $claudeDir 'skills'
$skillsDst = Join-Path (Join-Path $Target '.agents') 'skills'
if (Test-Path -LiteralPath $link) { Write-Host 'skip: .claude/skills already exists' }
elseif ($CopySkills) { Copy-Item -LiteralPath $skillsDst $link -Recurse; Write-Host 'copied: .claude/skills' }
elseif ($OnWindows) { New-Item -ItemType Junction -Path $link -Target $skillsDst | Out-Null; Write-Host 'linked: .claude/skills -> .agents/skills (junction)' }
else { New-Item -ItemType SymbolicLink -Path $link -Target $skillsDst | Out-Null; Write-Host 'linked: .claude/skills -> .agents/skills (symlink)' }

$a = Get-Item -LiteralPath (Join-Path $Target 'AGENTS.md')
$lines = @(Get-Content -LiteralPath $a.FullName).Count
Write-Host "AGENTS.md: $lines lines, $($a.Length) bytes (keep under 60 lines and far under 24000 bytes)"
Write-Host 'Next: fill the <placeholders> in AGENTS.md, rename REGISTRY.example.md to REGISTRY.md.'
