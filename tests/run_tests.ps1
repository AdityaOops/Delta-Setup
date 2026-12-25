# PowerShell self-test for the Windows installer and tools script. Uses only a temp folder.
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Kit = Join-Path $Root 'kit'
$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("kit-test-" + [guid]::NewGuid())
function Pass($m) { Write-Host "PASS: $m" }
try {
  foreach ($f in @((Join-Path $Kit 'install.ps1'), (Join-Path $Root 'setup-tools.ps1'))) {
    $errs = $null
    [System.Management.Automation.Language.Parser]::ParseFile($f, [ref]$null, [ref]$errs) | Out-Null
    if ($errs) { throw "parse errors in ${f}: $errs" }
  }
  Pass 'parse install.ps1 and setup-tools.ps1'

  $p = Join-Path $Tmp 'proj'
  & (Join-Path $Kit 'install.ps1') -Target $p -WithMcpTemplate | Out-Null
  $skill = Join-Path $p '.agents/skills/decision-scorer/SKILL.md'
  $viaLink = Join-Path $p '.claude/skills/decision-scorer/SKILL.md'
  if (-not (Test-Path $skill)) { throw 'skills not installed' }
  if (-not (Test-Path $viaLink)) { throw '.claude/skills link does not resolve' }
  if (-not (Test-Path (Join-Path $p '.agents/mcp_config.json'))) { throw 'mcp template missing' }
  Pass 'install (skills, .claude/skills link, mcp template)'

  $out = & (Join-Path $Kit 'install.ps1') -Target $p 6>&1 | Out-String
  if ($out -notmatch 'skip \(exists\)') { throw 'second install overwrote files' }
  Pass 'install is idempotent'

  Set-Content -Path (Join-Path $p 'AGENTS.md') -Value 'custom'
  & (Join-Path $Kit 'install.ps1') -Target $p -Force | Out-Null
  if ((Get-Content (Join-Path $p 'AGENTS.md.bak')) -ne 'custom') { throw '-Force did not keep a .bak' }
  Pass '-Force keeps a .bak'

  $p2 = Join-Path $Tmp 'proj2'
  & (Join-Path $Kit 'install.ps1') -Target $p2 -CopySkills | Out-Null
  if (-not (Test-Path (Join-Path $p2 '.claude/skills/session-audit/SKILL.md'))) { throw '-CopySkills failed' }
  Pass '-CopySkills'

  $list = & (Join-Path $Root 'setup-tools.ps1') 6>&1 | Out-String
  if ($list -notmatch 't3code' -or $list -notmatch 'antigravity') { throw 'tool list incomplete' }
  Pass 'setup-tools.ps1 lists tools (installs nothing)'
  Write-Host 'ALL POWERSHELL TESTS PASSED'
}
finally { if (Test-Path $Tmp) { Remove-Item -LiteralPath $Tmp -Recurse -Force } }
