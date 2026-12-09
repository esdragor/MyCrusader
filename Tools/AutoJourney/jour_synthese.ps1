# jour_synthese.ps1 (SAURON-1522, prio:30 RESTE, option A of Retours\Q-jour-groupe-integration-1304) : ONE synthesis line per integration in Auto_Journey_Jour.md.
# OPT-IN : nothing calls it by default (coded default of the question = C, the Jour stays as is). Per-agent table lines are never touched; the synthesis goes in its own section
# `## Syntheses d'integration` (NOT in the `| Agent |` table, so batch_report -FromJour does not take it for an agent). The main session reads `-List`, not the N agent lines.
# Usage : powershell -ExecutionPolicy Bypass -File <this file> -Jour <Auto_Journey_Jour.md> -Integ INTEG-1352 (-Agents "A,B" | -Match <regex on the table agents>) -Main <sha> -Tests <N/N> [-Write]
#         powershell -ExecutionPolicy Bypass -File <this file> -Jour <Auto_Journey_Jour.md> -List
# Output : `INTEG-N : <agents> -> <sha>, tests N/N` ; without -Write the Jour is not modified.
# Exit : 0 ok ; 2 unusable input (Jour absent with -Write/-List, no agent, missing -Integ/-Main/-Tests) ; 3 the INTEG-N already has its line (nothing written).
param(
  [string]$Jour = '',
  [string]$Integ = '',
  [string]$Agents = '',
  [string]$Match = '',
  [string]$Main = '',
  [string]$Tests = '',
  [switch]$Write,
  [switch]$List
)
$ErrorActionPreference = 'Continue'
$Section = "## Syntheses d'integration"
$SectionPat = '^##\s+Syntheses d.integration\s*$'
function Read-JourLines([string]$Path) {
  $raw = [IO.File]::ReadAllText($Path)
  $eol = if ($raw -match "`r`n") { "`r`n" } else { "`n" }
  $bom = ([IO.File]::ReadAllBytes($Path) | Select-Object -First 1) -eq 0xEF
  return @{ Lines = @($raw -split "`r?`n"); Eol = $eol; Bom = $bom }
}
if ($List) {
  if (-not $Jour -or -not (Test-Path -LiteralPath $Jour)) { Write-Output 'jour_synthese : Jour absent'; exit 2 }
  $j = Read-JourLines $Jour
  $in = $false
  foreach ($ln in $j.Lines) {
    if ($ln -match $SectionPat) { $in = $true; continue }
    if ($in -and $ln -match '^#') { $in = $false }
    if ($in -and $ln -match '^INTEG-\S+ :') { Write-Output $ln }
  }
  exit 0
}
if (-not $Integ -or -not $Main -or -not $Tests) { Write-Output 'jour_synthese : -Integ, -Main and -Tests are required'; exit 2 }
$ids = New-Object System.Collections.Generic.List[string]
foreach ($a in @($Agents -split '[,; ]+' | Where-Object { $_.Trim() })) { if ($a -notin $ids) { $ids.Add($a) } }
if ($Match) {
  if (-not $Jour -or -not (Test-Path -LiteralPath $Jour)) { Write-Output 'jour_synthese : Jour absent'; exit 2 }
  $inTable = $false
  foreach ($ln in @(Get-Content -LiteralPath $Jour -Encoding UTF8)) {
    if ($ln -match '^\s*\|\s*Agent\s*\|') { $inTable = $true; continue }
    if ($inTable -and $ln -notmatch '^\s*\|') { $inTable = $false; continue }
    if (-not $inTable -or $ln -match '^\s*\|\s*[-: ]+\|') { continue }
    $cell = (($ln.Trim().Trim('|') -split '\|')[0]).Trim()
    if ($cell -and $cell -match $Match -and $cell -notin $ids) { $ids.Add($cell) }
  }
}
if ($ids.Count -eq 0) { Write-Output 'jour_synthese : no agent (give -Agents or a -Match that hits the table)'; exit 2 }
$line = "$Integ : $($ids -join ', ') -> $Main, tests $Tests"
if (-not $Write) { Write-Output $line; exit 0 }
if (-not $Jour -or -not (Test-Path -LiteralPath $Jour)) { Write-Output 'jour_synthese : Jour absent'; exit 2 }
$j = Read-JourLines $Jour
$lines = New-Object System.Collections.Generic.List[string]
$lines.AddRange([string[]]$j.Lines)
while ($lines.Count -gt 0 -and $lines[$lines.Count - 1] -eq '') { $lines.RemoveAt($lines.Count - 1) }
$prefix = [regex]::Escape($Integ) + ' :'
if (@($lines | Where-Object { $_ -match ('^' + $prefix) }).Count) { Write-Output "jour_synthese : $Integ already has its synthesis line, nothing written"; exit 3 }
$start = -1
for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match $SectionPat) { $start = $i; break } }
if ($start -lt 0) {
  $lines.Add(''); $lines.Add($Section); $lines.Add(''); $lines.Add($line)
} else {
  # end of the section = line before the next heading, minus trailing blanks
  $end = $lines.Count
  for ($i = $start + 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^#') { $end = $i; break } }
  $at = $end
  while ($at -gt $start + 1 -and $lines[$at - 1] -eq '') { $at-- }
  $lines.Insert($at, $line)
}
$text = ($lines -join $j.Eol) + $j.Eol
[IO.File]::WriteAllText((Resolve-Path -LiteralPath $Jour).Path, $text, (New-Object Text.UTF8Encoding $j.Bom))
Write-Output $line
exit 0
