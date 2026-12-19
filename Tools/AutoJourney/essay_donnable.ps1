# essay_donnable.ps1 : lists the DONNABLE essay fiches of Retours\ (GALADRIEL-1915, prio:325, axe 25 de AXES-2026-12-19.md). ASCII only. Read-only.
# DONNABLE = a Retours\E-*.md fiche that (1) opens with "# [A ESSAYER]" (not LOGIQUE SEULEMENT, PREPAREE...), (2) has no answer line ("Reponse : <text>" at the
# start of a line, the same test as session_gate -Phase Essay ; "Reponse attendue" is the instruction, not an answer), (3) says "STATUT : VU ..." (seen on screen),
# (4) carries its "Lancer UNE commande : ... play.ps1 <scenario> ..." line. integrate.ps1 replays session_gate -Phase Essay for each one after a binary change.
# Output : one "DONNABLE <scenario>" line per fiche (the scenario name of its play.ps1 command, what session_gate -Essay takes), then "essay_donnable : N donnable(s)".
# Usage : essay_donnable.ps1 -Retours <Retours folder>   Exit : 0 ; 2 folder not found. Test : essay_donnable_test.ps1.
param([Parameter(Mandatory = $true)][string]$Retours)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Retours -PathType Container)) { Write-Output "essay_donnable : folder not found: $Retours"; exit 2 }
$Utf8 = New-Object Text.UTF8Encoding $false
$N = 0
foreach ($f in Get-ChildItem -LiteralPath $Retours -Filter 'E-*.md' -File | Sort-Object Name) {
  $text = [IO.File]::ReadAllText($f.FullName, $Utf8)
  $lines = $text -split "`r?`n"
  if ($lines.Count -eq 0 -or $lines[0] -notmatch '^#\s*\[.{1,3}\s*ESSAYER\]') { continue }
  if ($text -match '(?mi)^\s*\**R[^\s:]*ponse(?!\s+attendue)[^:\r\n]*:\**\s*\S') { continue }
  if ($text -notmatch '(?mi)^\s*\**STATUT\s*:\**\s*VU\b') { continue }
  $cmd = @($lines | Where-Object { $_ -match '^\s*Lancer UNE commande\s*:' })
  if ($cmd.Count -eq 0) { continue }
  $scn = [regex]::Match($cmd[-1], '(?i)play\.ps1["'']?\s+(?:-Name\s+)?["'']?([A-Za-z0-9_]+)')
  if (-not $scn.Success) { continue }
  $N++
  Write-Output "DONNABLE $($scn.Groups[1].Value)"
}
Write-Output "essay_donnable : $N donnable(s)"
exit 0
