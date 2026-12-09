# essay_pending.ps1 : the [A ESSAYER] essays (Retours\E-*.md) NOT replayed since the last integration (SAURON-1304, prio:29, axe 9 REPONSES-1640).
# Why : after each integration the essays still waiting must be replayed within minutes (a BUG fixed and replayed the same day) ; this makes the list mechanical.
# Read-only, no editor launched, no design decision. Output, one line per essay then one summary line :
#   A_REJOUER <file> : dernier rejeu <stamp | aucun> < integration <sha> <date>
#   essay_pending : N a rejouer, M rejoues depuis <sha> (<date>)
# Last integration = the newest commit of -Repo (HEAD) whose subject matches "into integ-N" and does not start with "Merge main" (a docs-only merge of main
# into the integration branch is not a code change). -Since '<yyyy-MM-dd HH:mm>' replaces it.
# Last replay of an essay = the newest date stamp found anywhere in its E-*.md (yyyy-MM-dd, optional " HH:mm", "12:3x" read as 12:30) ; a date without a time
# counts as 00:00 (so a same-day replay without a time is listed : conservative). Essays whose first line is not "# [A ESSAYER]" are ignored.
# Usage : essay_pending.ps1 -Retours <Retours folder> [-Repo <git repo, default the main copy>] [-Since <datetime>] [-Fail]   (-Fail : exit 1 if anything is listed)
# Exit : 0 ; 1 with -Fail and something listed ; 2 folder or repo unusable. Test : essay_pending_test.ps1.
param([Parameter(Mandatory = $true)][string]$Retours, [string]$Repo = 'C:\Users\baudo\Documents\MyCrusader', [string]$Since = '', [switch]$Fail)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Retours -PathType Container)) { Write-Output "essay_pending : folder not found: $Retours"; exit 2 }
$Inv = [Globalization.CultureInfo]::InvariantCulture
$Utf8 = New-Object Text.UTF8Encoding $false
$Cut = $null; $CutLabel = ''
if ($Since) {
  $t = [datetime]::MinValue
  if (-not [datetime]::TryParse($Since, $Inv, [Globalization.DateTimeStyles]::None, [ref]$t)) { Write-Output "essay_pending : unreadable -Since '$Since'"; exit 2 }
  $Cut = $t; $CutLabel = "-Since $($t.ToString('yyyy-MM-dd HH:mm'))"
}
else {
  if (-not (Test-Path -LiteralPath $Repo -PathType Container)) { Write-Output "essay_pending : repo not found: $Repo"; exit 2 }
  $ErrorActionPreference = 'Continue'
  $rows = @(git -C $Repo log '--format=%h|%cI|%s' -300 --grep='into integ-[0-9]' 2>$null)
  $ErrorActionPreference = 'Stop'
  foreach ($r in $rows) {
    $p = $r -split '\|', 3
    if ($p.Count -lt 3 -or $p[2] -match '^Merge main') { continue }
    $Cut = ([DateTimeOffset]::Parse($p[1], $Inv)).DateTime   # wall clock of the commit (local time of the E-*.md stamps)
    $CutLabel = "$($p[0]) ($($Cut.ToString('yyyy-MM-dd HH:mm')))"
    break
  }
  if (-not $Cut) { Write-Output "essay_pending : aucune integration (commit 'into integ-N') trouvee dans $Repo : rien a comparer"; exit 0 }
}
$Stamp = [regex]'(?<d>\d{4}-\d{2}-\d{2})(?:[ T]+(?<h>\d{1,2}):(?<m>\d{2}|\dx))?'
$Late = 0; $Done = 0
foreach ($f in Get-ChildItem -LiteralPath $Retours -Filter 'E-*.md' -File | Sort-Object Name) {
  $lines = [IO.File]::ReadAllLines($f.FullName, $Utf8)
  if ($lines.Count -eq 0 -or $lines[0] -notmatch '^#\s*\[.{1,3}\s*ESSAYER\]') { continue }
  $last = $null
  foreach ($m in $Stamp.Matches(($lines -join "`n"))) {
    $mm = $m.Groups['m'].Value -replace 'x$', '0'
    $txt = $m.Groups['d'].Value + $(if ($m.Groups['h'].Success) { ' {0:00}:{1}' -f [int]$m.Groups['h'].Value, $mm } else { ' 00:00' })
    $v = [datetime]::MinValue
    if ([datetime]::TryParseExact($txt, 'yyyy-MM-dd HH:mm', $Inv, [Globalization.DateTimeStyles]::None, [ref]$v)) { if (-not $last -or $v -gt $last) { $last = $v } }
  }
  if ($last -and $last -ge $Cut) { $Done++; continue }
  $Late++
  Write-Output ("A_REJOUER {0} : dernier rejeu {1} < integration {2}" -f $f.FullName, $(if ($last) { $last.ToString('yyyy-MM-dd HH:mm') } else { 'aucun' }), $CutLabel)
}
Write-Output "essay_pending : $Late a rejouer, $Done rejoues depuis $CutLabel"
if ($Fail -and $Late -gt 0) { exit 1 }
exit 0
