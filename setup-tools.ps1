# Optional tools the video uses, from their official sources, only when you ask (Windows).
#   .\setup-tools.ps1                 list tools (installs nothing)
#   .\setup-tools.ps1 t3code codex    install named tools; asks y/N before each command
param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Tools)
$ErrorActionPreference = 'Stop'
$catalog = [ordered]@{
  't3code'      = @{ Source = 'https://github.com/pingdotgg/t3code'; Cmd = 'irm https://t3.codes/install.ps1 | iex' }
  'claude-code' = @{ Source = 'https://docs.anthropic.com/en/docs/claude-code'; Cmd = 'npm install -g @anthropic-ai/claude-code' }
  'codex'       = @{ Source = 'https://github.com/openai/codex'; Cmd = 'npm install -g @openai/codex' }
  'genai-sdk'   = @{ Source = 'https://ai.google.dev/gemini-api/docs'; Cmd = 'python -m pip install --user google-genai' }
  'apify-mcp'   = @{ Source = 'https://github.com/apify/apify-mcp-server'; Cmd = '' ; Note = 'runs via npx or https://mcp.apify.com; disabled entry in .agents/mcp_config.example.json' }
  'antigravity' = @{ Source = 'https://antigravity.google/docs/install'; Cmd = ''; Note = 'download from the official page' }
  'ardia'       = @{ Source = 'not verified'; Cmd = ''; Note = 'no official source confirmed; not installed' }
}
if (-not $Tools) {
  foreach ($k in $catalog.Keys) { $c = $catalog[$k]; Write-Host ("{0,-12} {1}  {2}{3}" -f $k, $c.Source, $c.Cmd, $c.Note) }
  Write-Host "`nInstall with: .\setup-tools.ps1 <tool> [tool...]"; return
}
foreach ($t in $Tools) {
  if (-not $catalog.Contains($t)) { throw "unknown tool: $t" }
  $c = $catalog[$t]
  if (-not $c.Cmd) { Write-Host "${t}: $($c.Note) ($($c.Source))"; continue }
  Write-Host "$t will run: $($c.Cmd)"
  if ((Read-Host 'Run it? [y/N]') -match '^(y|yes)$') { Invoke-Expression $c.Cmd } else { Write-Host "skipped $t" }
}
