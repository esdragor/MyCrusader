# merge_build_gate.ps1 (SAURON-1108, prio:23 : "3 refus pour DLL perimee en vague 3") : enchaine, en UN appel, `git merge main` -> `Tools\build.ps1 -LiveCoding=0 -Wait` -> `session_gate -Phase Launch`.
# Le gate Launch refuse un binaire plus vieux que les sources ; ici le build tourne AVANT le gate, sur l'arbre deja fusionne avec main.
# Sortie : UNE ligne. `PASS merge <sha court> build <n> s gate PASS` (code 0) ou `FAIL <etape> : <detail>` (code 1 : merge, build ou gate ; code 2 : erreur d'appel).
#   - conflit de fusion : `git merge --abort`, ni build ni gate ; build en echec : pas de gate.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier> -Root <worktree> [-AgentName <ID>] [-Cpp] [-Integration] [-FeuVert <fichier>]
# Options de test : -MainBranch main, -BuildScript <ps1> (defaut <Root>\Tools\build.ps1), -GateScript <ps1> (defaut session_gate.ps1 a cote de ce fichier).
# Les arguments du gate sont ceux de launch_agent.ps1 (-NoCpp sans -Cpp, -Integration, -FeuVert, -AgentName) ; test : merge_build_gate_test.ps1.
param(
  [Parameter(Mandatory = $true)][string]$Root,
  [string]$MainBranch = 'main',
  [string]$BuildScript = '',
  [string]$GateScript = '',
  [string]$AgentName = '',
  [switch]$Integration,
  [string]$FeuVert = '',
  [switch]$Cpp
)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $BuildScript) { $BuildScript = Join-Path $Root 'Tools\build.ps1' }
if (-not $GateScript) { $GateScript = Join-Path $Here 'session_gate.ps1' }
function Stop-Run([string]$Message, [int]$Code) { Write-Output ('FAIL ' + $Message); exit $Code }
if (-not (Test-Path -LiteralPath $Root)) { Stop-Run "erreur : worktree introuvable : $Root" 2 }
if (-not (Test-Path -LiteralPath $BuildScript)) { Stop-Run "erreur : script de build introuvable : $BuildScript" 2 }

# 1) git merge main (un conflit = fusion annulee, rien d'autre ne tourne)
$mergeOut = (& git.exe -C $Root merge $MainBranch --no-edit 2>&1 | Out-String).Trim()
if ($LASTEXITCODE -ne 0) {
  & git.exe -C $Root merge --abort 2>&1 | Out-Null
  $why = (($mergeOut -split "`r?`n" | Where-Object { $_ -match 'CONFLICT|error|fatal' } | Select-Object -First 1) -as [string])
  if (-not $why) { $why = ($mergeOut -split "`r?`n" | Select-Object -First 1) }
  Stop-Run "merge $MainBranch : echec, fusion annulee ($why)" 1
}
$sha = (& git.exe -C $Root rev-parse --short HEAD 2>$null | Out-String).Trim()

# 2) build (un appel bloquant ; il vient avant le gate pour que la DLL ne soit pas perimee)
$t0 = Get-Date
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $BuildScript '-LiveCoding=0' '-Wait' *> $null
$buildCode = $LASTEXITCODE
$secs = [int]((Get-Date) - $t0).TotalSeconds
if ($buildCode -ne 0) { Stop-Run "build : code $buildCode apres $secs s (merge $sha fait, gate non lance)" 1 }

# 3) gate Launch, memes arguments que launch_agent.ps1
$gateArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $GateScript, '-Phase', 'Launch', '-Root', $Root)
if (-not $Cpp) { $gateArgs += '-NoCpp' }
if ($FeuVert) { $gateArgs += @('-FeuVert', $FeuVert) }
if ($Integration) { $gateArgs += '-Integration' }
if ($AgentName) { $gateArgs += @('-AgentName', $AgentName) }
$gateOut = & powershell.exe @gateArgs 2>&1 | Out-String
if ($LASTEXITCODE -ne 0) {
  $firstFail = @($gateOut -split "`r?`n" | Where-Object { $_ -match '^\s*FAIL' } | Select-Object -First 1)
  $msg = if ($firstFail.Count) { ([string]$firstFail[0]).Trim() -replace '^FAIL\s*:?\s*', '' } else { "session_gate -Phase Launch en echec (code $LASTEXITCODE)" }
  Stop-Run "gate : $msg" 1
}
Write-Output "PASS merge $sha build $secs s gate PASS"
exit 0
