# editor_cap_test.ps1 : test of the session_gate Launch guard "a 4th UnrealEditor open = FAIL" (CELEBORN-1320, prio:11, axe 1 du 2026-12-11).
# No C++, no editor : the editor count is injected with -EditorCount (the real count is a Get-CimInstance on UnrealEditor.exe).
# The guard is tested on the ordinary path AND on the -Integration path, with -AgentName passed (brief_commun.md 3n).
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (PASS/FAIL per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$GateTool = Join-Path $Here 'session_gate.ps1'
$Repo = (& git.exe -C $Here rev-parse --show-toplevel 2>$null | Out-String).Trim()
$Fv = Join-Path ([IO.Path]::GetTempPath()) 'editorcap-feuvert.txt'; [IO.File]::WriteAllText($Fv, 'test accord')
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') { if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" } }
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('editorcap-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$GD = Join-Path $Tmp 'gatedir'
$GRen = Join-Path $GD 'Rapports'
New-Item -ItemType Directory -Path $GRen -Force | Out-Null
$d = Get-Date -Format 'yyyy-MM-dd'
$GJour = Join-Path $GD 'Auto_Journey_Jour.md'
[IO.File]::WriteAllText($GJour, "## Agents du $d`r`n`r`n| Agent | Worktree | Branche | Commits | Tache | C++ |`r`n")
[IO.File]::WriteAllText((Join-Path $GD 'Auto_Journey_Checklist.md'), "L9-1 : exemple`r`n")

foreach ($mode in @('', '-Integration')) {
  $lbl = if ($mode) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $agent = if ($mode) { 'INTEG-EDT' } else { 'NEW-1' }
  $base = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $GateTool, '-Phase', 'Launch', '-Root', $Repo, '-NoCpp', '-JourFile', $GJour, '-WorktreesDir', $GD, '-EnonceDir', $GRen, '-FeuVert', $Fv, '-AgentName', $agent)
  if ($mode) { $base += $mode }
  foreach ($case in @(@{ N = 3; Level = 'PASS' }, @{ N = 4; Level = 'FAIL' }, @{ N = 6; Level = 'FAIL' })) {
    $g = @(& powershell.exe @base '-EditorCount' $case.N 2>&1)
    $ed = @($g | Where-Object { $_ -match 'EDITEURS' })
    Check ($ed.Count -eq 1 -and $ed[0] -match ('^' + $case.Level + '\b')) "session_gate Launch ($lbl, -AgentName $agent) : $($case.N) UnrealEditor ouverts = $($case.Level) EDITEURS" "out=$($ed -join '|')"
  }
  $g = @(& powershell.exe @base '-EditorCount' 4 '-MaxEditors' 4 2>&1)
  $ed = @($g | Where-Object { $_ -match 'EDITEURS' })
  Check ($ed.Count -eq 1 -and $ed[0] -match '^PASS\b') "session_gate Launch ($lbl) : -MaxEditors 4 accepte 4 editeurs" "out=$($ed -join '|')"
}
Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ("editor_cap_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
