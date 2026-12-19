# watch_line.ps1 : the veilleur in ONE line when nothing changed (SAURON-1304, prio:30, axe 10 REPONSES-1640 : budget of the main session for 8 h sessions).
# Read-only (writes only its own state file), no editor launched, no design decision. The state = main HEAD, each HeroesOfLiberty-* worktree (HEAD + number of
# tracked files modified) and the number of Docs\Rapports\*.md ; it is compared with the state left by the previous run. Output = exactly ONE line :
#   VEILLEUR ETAT-INITIAL HH:mm : main <sha>, N worktrees, M rapports      (no previous state : written, exit 0)
#   VEILLEUR RIEN HH:mm (main <sha>, N worktrees, M rapports)               (nothing changed : the main session reads nothing else, exit 0)
#   VEILLEUR CHANGE HH:mm : main a->b ; <worktree> a/d->b/d ; rapports 5->6 (something changed : only the changes are named, exit 3)
# Agent reports (WATCH-1625) : the veilleur also reads Docs\Rapports\<NOM>-<HHmm>[suffix].md (NOM = worktree name in capitals ; ENONCE-, CHEF-, INTEG-, 0a-, 0-... are not
# matched). Per worktree it keeps the most recent report ; a worktree whose only change is a new report appears as "<Worktree> rapport SAURON-1546". Activity of a worktree =
# max(date of its last commit, LastWriteTime of its last agent report) ; the last segment of CHANGE and of RIEN is "sans activite 45 min : <Worktrees>" (omitted when none) :
# this is what the main session reports (a check finished WITHOUT commit is not an idle worktree). State written by an older version (no "rapport-suivi" marker) : no report change reported once (migration).
# Usage : watch_line.ps1 [-Main <git repo of the main copy>] [-Docs <folder holding the HeroesOfLiberty-* worktrees>] [-ReportDir <Docs\Rapports>] [-StateFile <file>]
#                        [-Now <HH:mm or date, for tests>] [-IdleMin <minutes, default 45>]
# Exit : 0 initial or nothing changed ; 3 something changed ; 2 main repo or folder unusable. Test : watch_line_test.ps1.
param(
  [string]$Docs = 'C:\Users\baudo\Documents',
  [string]$Main = '',
  [string]$ReportDir = '',
  [string]$StateFile = '',
  [string]$Jour = '',
  [string]$Lot = '',
  [string]$Now = '',
  [int]$IdleMin = 45
)
$ErrorActionPreference = 'Continue'
if (-not $Main) { $Main = Join-Path $Docs 'MyCrusader' }
if (-not $ReportDir) { $ReportDir = Join-Path $Main 'Docs\Rapports' }
if (-not $StateFile) { $StateFile = Join-Path ([IO.Path]::GetTempPath()) 'hol_watch_line.state' }
if (-not (Test-Path -LiteralPath $Main -PathType Container) -or -not (Test-Path -LiteralPath $Docs -PathType Container)) { Write-Output "VEILLEUR ERREUR : dossier introuvable ($Main ou $Docs)"; exit 2 }
$Utf8 = New-Object Text.UTF8Encoding $false
# SAURON-1813 (prio:311) : the contract is ONE line and an exit code in {0, 2, 3}. Two runs overlapping on the same state file (monitor + manual run in the same minute) used to
# print raw .NET exception text (several lines) and a false "everything changed" (code 3) ; a terminating error exited with a code outside the contract. Now : the state is read and
# written with a short retry, an unusable state = ONE line ERREUR + exit 2 (state untouched), and any other terminating error = ONE line ERREUR + exit 2.
trap { Write-Output ('VEILLEUR ERREUR : ' + (([string]$_.Exception.Message) -replace '\s+', ' ')); exit 2 }
function Read-StateLines([string]$Path) {
  for ($try = 0; $try -lt 5; $try++) { try { return , @([IO.File]::ReadAllLines($Path, $Utf8)) } catch { [Threading.Thread]::Sleep(150) } }
  return $null
}
function Write-StateLines([string]$Path, [string[]]$Lines) {
  for ($try = 0; $try -lt 5; $try++) { try { [IO.File]::WriteAllLines($Path, $Lines, $Utf8); return $true } catch { [Threading.Thread]::Sleep(150) } }
  return $false
}
$NowDt = Get-Date
if ($Now -match '^\s*(\d{1,2}):(\d{2})\s*$') { $NowDt = [datetime]::Today.AddHours([int]$Matches[1]).AddMinutes([int]$Matches[2]) }
elseif ($Now) { try { $NowDt = [datetime]::Parse($Now) } catch { } }
$Now = $NowDt.ToString('HH:mm')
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
  if (Test-Path -LiteralPath $StateFile) {
    $lotLines = Read-StateLines $StateFile
    if ($null -eq $lotLines) { Write-Output "VEILLEUR ERREUR : etat illisible ($StateFile), autre veilleur en cours ?"; exit 2 }
    foreach ($ln in $lotLines) { if ($ln -match '^lot=(.*)$') { $lotOld = $Matches[1] } }
  }
  if (-not (Write-StateLines $StateFile @("lot=$lotKey"))) { Write-Output "VEILLEUR ERREUR : etat non ecrit ($StateFile), autre veilleur en cours ?"; exit 2 }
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
$reps = [ordered]@{}
$idle = New-Object System.Collections.Generic.List[string]
$repFiles = if (Test-Path -LiteralPath $ReportDir -PathType Container) { @(Get-ChildItem -LiteralPath $ReportDir -Filter '*.md' -File -ErrorAction SilentlyContinue) } else { @() }
$repWt = @{}   # report file name -> worktree short name, read from the Worktree field of ENONCE-<AGENT>.txt (AGENT = report name, then without its trailing -segments)
foreach ($rf in $repFiles) {
  $ag = [IO.Path]::GetFileNameWithoutExtension($rf.Name)
  while ($ag) {
    $ef = Join-Path $ReportDir "ENONCE-$ag.txt"
    if (Test-Path -LiteralPath $ef -PathType Leaf) {
      $em = [regex]::Match([IO.File]::ReadAllText($ef), '(?m)^Worktree\s+(\S.*?)\s+\(branche')
      if ($em.Success) { $repWt[$rf.Name] = ((Split-Path $em.Groups[1].Value.Trim() -Leaf) -replace '^HeroesOfLiberty-', '') }
      break
    }
    $cut = $ag.LastIndexOf('-'); if ($cut -le 0) { break }; $ag = $ag.Substring(0, $cut)
  }
}
foreach ($d in Get-ChildItem -LiteralPath $Docs -Directory -Filter 'HeroesOfLiberty-*' -ErrorAction SilentlyContinue | Sort-Object Name) {
  if (-not (Test-Path -LiteralPath (Join-Path $d.FullName '.git'))) { continue }
  $sha = ([string](git -C $d.FullName rev-parse --short HEAD 2>$null)).Trim()
  $dirty = @(git -C $d.FullName status --porcelain -uno 2>$null).Count
  $nWt++
  $wn = $d.Name -replace '^HeroesOfLiberty-', ''
  $cur[$wn] = "$sha/$dirty"
  # CELEBORN-1255 (prio:14) : a report with an ENONCE-<AGENT>.txt belongs to the worktree named by ITS "Worktree <path> (branche ...)" field ; the name prefix only serves reports without enonce
  $last = $repFiles | Where-Object { $rw = $repWt[$_.Name]; if ($rw) { $rw -eq $wn } else { $_.Name -match ('^' + [regex]::Escape($wn.ToUpper()) + '-\d{4}') } } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  $act = [datetime]::MinValue
  $ct = ([string](git -C $d.FullName log -1 --format=%ct 2>$null)).Trim()
  if ($ct -match '^\d+$') { $act = [DateTimeOffset]::FromUnixTimeSeconds([long]$ct).LocalDateTime }
  if ($last) {
    $reps[$wn] = [IO.Path]::GetFileNameWithoutExtension($last.Name) + '@' + $last.LastWriteTime.ToString('yyyyMMddHHmmss')
    if ($last.LastWriteTime -gt $act) { $act = $last.LastWriteTime }
  }
  if (($NowDt - $act).TotalMinutes -gt $IdleMin) { $idle.Add($wn) }
}
$nRap = if (Test-Path -LiteralPath $ReportDir -PathType Container) { @(Get-ChildItem -LiteralPath $ReportDir -Filter '*.md' -File).Count } else { 0 }
$cur['rapports'] = "$nRap"
foreach ($k in $reps.Keys) { $cur["rapport:$k"] = $reps[$k] }
$cur['rapport-suivi'] = '1'   # marker : once present in the state, a worktree without "rapport:" key that gets its first report is a change
$idleSeg = if ($idle.Count -gt 0) { " ; sans activite $IdleMin min : " + ($idle -join ', ') } else { '' }
$old = $null
if (Test-Path -LiteralPath $StateFile) {
  $oldLines = Read-StateLines $StateFile
  if ($null -eq $oldLines) { Write-Output "VEILLEUR ERREUR : etat illisible ($StateFile), autre veilleur en cours ?"; exit 2 }
  $old = @{}
  foreach ($ln in $oldLines) { if ($ln -match '^([^=]+)=(.*)$') { $old[$Matches[1]] = $Matches[2] } }
}
if (-not (Write-StateLines $StateFile @($cur.Keys | ForEach-Object { "$_=$($cur[$_])" }))) { Write-Output "VEILLEUR ERREUR : etat non ecrit ($StateFile), autre veilleur en cours ?"; exit 2 }
$tail = "main $mainSha, $nWt worktrees, $nRap rapports"
if ($null -eq $old) { Write-Output "VEILLEUR ETAT-INITIAL ${Now} : $tail"; exit 0 }
$chg = New-Object System.Collections.Generic.List[string]
foreach ($k in $cur.Keys) {
  if ($k -eq 'rapport-suivi') { continue }
  if ($k -like 'rapport:*') {
    $wk = $k.Substring(8)
    $oldRap = if ($old.ContainsKey($k)) { $old[$k] } elseif ($old.ContainsKey('rapport-suivi')) { '-' } else { $cur[$k] }
    if ($oldRap -ne $cur[$k]) {
      $wasChanged = $chg | Where-Object { $_ -like "$wk *" }
      if (-not $wasChanged) { $chg.Add("$wk rapport " + ($cur[$k] -replace '@.*$', '')) }
    }
    continue
  }
  $o = if ($old.ContainsKey($k)) { $old[$k] } else { '-' }
  if ($o -ne $cur[$k]) { $chg.Add("$k $o->$($cur[$k])") }
}
foreach ($k in $old.Keys) { if (-not $cur.Contains($k) -and $k -notlike 'rapport:*' -and $k -ne 'rapport-suivi') { $chg.Add("$k $($old[$k])->-") } }
if ($chg.Count -eq 0) { Write-Output "VEILLEUR RIEN ${Now} ($tail)$idleSeg"; exit 0 }
Write-Output ("VEILLEUR CHANGE ${Now} : " + ($chg -join ' ; ') + $idleSeg)
exit 3
