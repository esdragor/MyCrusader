# watch_line.ps1 : the veilleur in ONE line when nothing changed (SAURON-1304, prio:30, axe 10 REPONSES-1640 : budget of the main session for 8 h sessions).
# Read-only (writes only its own state file), no editor launched, no design decision. The state = main HEAD, each HeroesOfLiberty-* worktree (HEAD + number of
# tracked files modified) and the number of Docs\Rapports\*.md ; it is compared with the state left by the previous run. Output = exactly ONE line :
#   VEILLEUR ETAT-INITIAL HH:mm : main <sha>, N worktrees, M rapports      (no previous state : written, exit 0)
#   VEILLEUR RIEN HH:mm (main <sha>, N worktrees, M rapports)               (nothing changed : the main session reads nothing else, exit 0)
#   VEILLEUR CHANGE HH:mm : main a->b ; <worktree> a/d->b/d ; rapports 5->6 (something changed : only the changes are named, exit 3)
# Usage : watch_line.ps1 [-Main <git repo of the main copy>] [-Docs <folder holding the HeroesOfLiberty-* worktrees>] [-ReportDir <Docs\Rapports>] [-StateFile <file>]
# Exit : 0 initial or nothing changed ; 3 something changed ; 2 main repo or folder unusable. Test : watch_line_test.ps1.
param(
  [string]$Docs = 'C:\Users\baudo\Documents',
  [string]$Main = '',
  [string]$ReportDir = '',
  [string]$StateFile = '',
  [string]$Jour = '',
  [string]$Lot = ''
)
$ErrorActionPreference = 'Continue'
if (-not $Main) { $Main = Join-Path $Docs 'MyCrusader' }
if (-not $ReportDir) { $ReportDir = Join-Path $Main 'Docs\Rapports' }
if (-not $StateFile) { $StateFile = Join-Path ([IO.Path]::GetTempPath()) 'hol_watch_line.state' }
if (-not (Test-Path -LiteralPath $Main -PathType Container) -or -not (Test-Path -LiteralPath $Docs -PathType Container)) { Write-Output "VEILLEUR ERREUR : dossier introuvable ($Main ou $Docs)"; exit 2 }
$Utf8 = New-Object Text.UTF8Encoding $false
$Now = (Get-Date).ToString('HH:mm')
# Relance par LOT (AXE 2 / prio:87, SAURON-1424) : with -Jour <Auto_Journey_Jour.md> [-Lot <regex>] the veilleur watches ONE lot instead of the repo state : batch_report.ps1 -FromJour lists the
# agents of the table (Agent column, filtered by -Lot) and counts those whose report holds the 13 fields. The state file then holds only `lot=<finis>/<N>`.
#   VEILLEUR LOT-ATTEND HH:mm : lot 1/2 finis                (not every agent finished : nothing to read, exit 0, worktree or report changes are ignored)
#   VEILLEUR LOT-FINI HH:mm : BILAN LOT 2/2 finis (...)      (the lot just completed : ONE relance for N agents, exit 3)
#   VEILLEUR LOT-DEJA-FINI HH:mm : lot 2/2 finis             (already announced by a previous run : exit 0)
if ($Jour) {
  $batch = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'batch_report.ps1'
  $bArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $batch, '-FromJour', $Jour, '-ReportDir', $ReportDir)
  if ($Lot) { $bArgs += @('-Match', $Lot) }
  $bLine = (@(& powershell.exe @bArgs 2>&1 | ForEach-Object { "$_" }) -join ' ').Trim()
  if (-not ($bLine -match 'BILAN LOT (\d+)/(\d+) finis')) { Write-Output "VEILLEUR ERREUR : batch_report sans bilan de lot ($bLine)"; exit 2 }
  $lotDone = [int]$Matches[1]; $lotN = [int]$Matches[2]
  $lotKey = "$lotDone/$lotN"
  $lotFull = ($lotN -gt 0 -and $lotDone -eq $lotN)
  $lotOld = ''
  if (Test-Path -LiteralPath $StateFile) { foreach ($ln in [IO.File]::ReadAllLines($StateFile, $Utf8)) { if ($ln -match '^lot=(.*)$') { $lotOld = $Matches[1] } } }
  [IO.File]::WriteAllLines($StateFile, @("lot=$lotKey"), $Utf8)
  if (-not $lotFull) { Write-Output "VEILLEUR LOT-ATTEND ${Now} : lot $lotKey finis"; exit 0 }
  if ($lotOld -eq $lotKey) { Write-Output "VEILLEUR LOT-DEJA-FINI ${Now} : lot $lotKey finis"; exit 0 }
  Write-Output "VEILLEUR LOT-FINI ${Now} : $bLine"
  exit 3
}
$cur = [ordered]@{}
$mainSha = ([string](git -C $Main rev-parse --short HEAD 2>$null)).Trim()
if (-not $mainSha) { Write-Output "VEILLEUR ERREUR : $Main n'est pas un depot git"; exit 2 }
$cur['main'] = $mainSha
$nWt = 0
foreach ($d in Get-ChildItem -LiteralPath $Docs -Directory -Filter 'HeroesOfLiberty-*' -ErrorAction SilentlyContinue | Sort-Object Name) {
  if (-not (Test-Path -LiteralPath (Join-Path $d.FullName '.git'))) { continue }
  $sha = ([string](git -C $d.FullName rev-parse --short HEAD 2>$null)).Trim()
  $dirty = @(git -C $d.FullName status --porcelain -uno 2>$null).Count
  $nWt++
  $cur[($d.Name -replace '^HeroesOfLiberty-', '')] = "$sha/$dirty"
}
$nRap = if (Test-Path -LiteralPath $ReportDir -PathType Container) { @(Get-ChildItem -LiteralPath $ReportDir -Filter '*.md' -File).Count } else { 0 }
$cur['rapports'] = "$nRap"
$old = $null
if (Test-Path -LiteralPath $StateFile) {
  $old = @{}
  foreach ($ln in [IO.File]::ReadAllLines($StateFile, $Utf8)) { if ($ln -match '^([^=]+)=(.*)$') { $old[$Matches[1]] = $Matches[2] } }
}
[IO.File]::WriteAllLines($StateFile, @($cur.Keys | ForEach-Object { "$_=$($cur[$_])" }), $Utf8)
$tail = "main $mainSha, $nWt worktrees, $nRap rapports"
if ($null -eq $old) { Write-Output "VEILLEUR ETAT-INITIAL ${Now} : $tail"; exit 0 }
$chg = New-Object System.Collections.Generic.List[string]
foreach ($k in $cur.Keys) {
  $o = if ($old.ContainsKey($k)) { $old[$k] } else { '-' }
  if ($o -ne $cur[$k]) { $chg.Add("$k $o->$($cur[$k])") }
}
foreach ($k in $old.Keys) { if (-not $cur.Contains($k)) { $chg.Add("$k $($old[$k])->-") } }
if ($chg.Count -eq 0) { Write-Output "VEILLEUR RIEN ${Now} ($tail)"; exit 0 }
Write-Output ("VEILLEUR CHANGE ${Now} : " + ($chg -join ' ; '))
exit 3
