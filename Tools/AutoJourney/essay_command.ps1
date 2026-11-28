# essay_command.ps1 : the ONE tool that writes the play.ps1 command of an essay (L29-5, HALDIR-1127m1). ASCII only.
# Why : deploy_far (2026-11-25) got a hand-typed command (play.ps1 of another worktree, other argument order) and "the scenario never started".
# Usage :
#   essay_command.ps1 -Name <scenario> -Root <worktree> [-TimeoutSec <s>] [-Hidden]
#       prints the single copyable line  powershell -ExecutionPolicy Bypass -File <Root>\Tools\Scenarios\play.ps1 <name> -Root <Root> [-Hidden] [-TimeoutSec <s>]
#       exit 1 (nothing printed on stdout but the reason) if the name is not a plain identifier, or <Root>\Tools\Scenarios\play.ps1 / <name>.txt is missing.
#   essay_command.ps1 -Name <scenario> -Root <worktree> -Check "<line of a fiche>"
#       exit 0 if the line (backticks and a leading "Lancer UNE commande :" ignored) is EXACTLY what the tool prints (case-insensitive path), else exit 1.
# session_gate.ps1 -Phase Essay calls -Check on the last "Lancer UNE commande :" line of each essay sheet.
param([string]$Name = '', [string]$Root = '', [int]$TimeoutSec = 0, [switch]$Hidden, [string]$Check = '')
$ErrorActionPreference = 'Stop'
function Fail([string]$Why) { [Console]::Error.WriteLine("essay_command : $Why"); exit 1 }
if ($Name -notmatch '^[A-Za-z0-9_]+$') { Fail "scenario name '$Name' is not a plain identifier (letters, digits, _)" }
if (-not $Root -or -not (Test-Path -LiteralPath $Root -PathType Container)) { Fail "worktree '$Root' not found" }
$R = (Resolve-Path -LiteralPath $Root).Path.TrimEnd('\', '/')
$Play = Join-Path $R 'Tools\Scenarios\play.ps1'
$Scn = Join-Path $R ('Tools\Scenarios\' + $Name + '.txt')
if (-not (Test-Path -LiteralPath $Play)) { Fail "$Play not found : this worktree cannot play a scenario" }
if (-not (Test-Path -LiteralPath $Scn)) { Fail "scenario $Name not found in $R\Tools\Scenarios : the command would start nothing" }
$Line = "powershell -ExecutionPolicy Bypass -File $Play $Name -Root $R"
if ($Hidden) { $Line += ' -Hidden' }
if ($TimeoutSec -gt 0) { $Line += " -TimeoutSec $TimeoutSec" }
if ($PSBoundParameters.ContainsKey('Check')) {
  $c = $Check.Trim() -replace '^(?i)\s*Lancer UNE commande\s*:\s*', ''
  $c = $c.Trim().Trim('`').Trim() -replace '/', '\' -replace '\s+', ' '
  if ($c -ieq ($Line -replace '/', '\')) { Write-Output 'essay_command : check OK'; exit 0 }
  [Console]::Error.WriteLine("essay_command : the line is not the generated one`n  given    : $c`n  expected : $Line")
  exit 1
}
Write-Output $Line
exit 0
