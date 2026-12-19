# essay_donnable_test.ps1 : test of essay_donnable.ps1 (GALADRIEL-1915, prio:325, axe 25 de AXES-2026-12-19.md). ASCII only.
# Fixture Retours\ folder in %TEMP% : 2 DONNABLE essays, and one essay for each reason NOT to be donnable. The tool prints "DONNABLE <scenario>" lines then a summary.
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (one PASS/FAIL line per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'essay_donnable.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') { if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" } }
Check (Test-Path $Tool) 'essay_donnable.ps1 exists'
if (-not (Test-Path $Tool)) { Write-Output "essay_donnable_test : $Fails FAIL"; exit 1 }
$Dir = Join-Path ([IO.Path]::GetTempPath()) ('essaydon-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Dir -Force | Out-Null
function Fiche([string]$Name, [string]$Title, [string]$Status, [string]$Cmd, [string]$Extra = '') {
  $T = "$Title`r`n`r`nSTATUT : $Status`r`nGESTE: reel`r`nSON: non entendu`r`nbranches: aucune`r`n$Extra`r`n$Cmd`r`nDuree : 1 min. Reponse attendue : OK, BUG: ... ou REGLAGE: ...`r`n"
  [IO.File]::WriteAllText((Join-Path $Dir "E-$Name.md"), $T, (New-Object Text.UTF8Encoding $false))
}
$Play = 'Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\wt\Tools\Scenarios\play.ps1 {0} -Root C:\wt`'
Fiche 'good_one' '# [A ESSAYER] E-good_one : a donner' 'VU A L ECRAN' ($Play -f 'good_scn')
Fiche 'bad_one' '# [A ESSAYER] E-bad_one : a donner aussi' 'VU A L ECRAN' ($Play -f 'bad_scn')
Fiche 'logic' '# [LOGIQUE SEULEMENT] E-logic : rien a essayer' 'LOGIQUE SEULEMENT' ($Play -f 'logic_scn')
Fiche 'answered' '# [A ESSAYER] E-answered : deja repondu' 'VU A L ECRAN' ($Play -f 'answered_scn') 'Reponse : OK'
Fiche 'nostatus' '# [A ESSAYER] E-nostatus : jamais vu a l ecran' 'LOGIQUE SEULEMENT' ($Play -f 'nostatus_scn')
Fiche 'nocmd' '# [A ESSAYER] E-nocmd : pas de commande' 'VU A L ECRAN' ''
$Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Retours $Dir 2>&1 | ForEach-Object { "$_" })
$Code = $LASTEXITCODE
$Names = @($Out | Where-Object { $_ -match '^DONNABLE ' } | ForEach-Object { ($_ -split '\s+')[1] } | Sort-Object)
Check ($Code -eq 0) 'exit 0' "code=$Code"
Check ((($Names -join ',') -eq 'bad_scn,good_scn')) 'lists exactly the 2 donnable essays by scenario name (not logic, answered, nostatus, nocmd)' ($Out -join ' | ')
Check ((@($Out | Where-Object { $_ -match '^essay_donnable : 2 donnable' }).Count -eq 1)) 'summary line "essay_donnable : 2 donnable"' ($Out -join ' | ')
$Empty = Join-Path $Dir 'vide'
New-Item -ItemType Directory -Path $Empty -Force | Out-Null
$Out0 = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Retours $Empty 2>&1 | ForEach-Object { "$_" })
Check (($LASTEXITCODE -eq 0) -and (@($Out0 | Where-Object { $_ -match '^essay_donnable : 0 donnable' }).Count -eq 1)) 'empty folder : "0 donnable", exit 0' ($Out0 -join ' | ')
$Out2 = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Retours (Join-Path $Dir 'absent') 2>&1 | ForEach-Object { "$_" })
Check ($LASTEXITCODE -eq 2) 'missing folder : exit 2' "code=$LASTEXITCODE"
Remove-Item -Recurse -Force $Dir -ErrorAction SilentlyContinue
Write-Output "essay_donnable_test : $(if ($Fails) { "$Fails FAIL" } else { 'PASS' })"
if ($Fails) { exit 1 } else { exit 0 }
