# auto_journey_archive_inventory_test.ps1 (0a-PROC-0925) : chaque copie avant nettoyage 0a
# (Docs\Archive\Auto_Journey_avant_<HHMM>.md et Auto_Journey_Checklist_avant_<HHMM>.md) doit etre
# citee par son suffixe _avant_<HHMM> dans le Sommaire de Auto_Journey.md (rubrique Archives).
# Code 0 = vert ; code 1 = au moins une copie archivee n'est pas citee. Lecture seule.
param([string]$Root = 'C:\Users\baudo\Documents\MyCrusader')

$procPath = Join-Path $Root 'Auto_Journey.md'
$text = [IO.File]::ReadAllText($procPath, [Text.Encoding]::UTF8)
$files = Get-ChildItem -LiteralPath (Join-Path $Root 'Docs\Archive') -File |
    Where-Object { $_.Name -match '^Auto_Journey(_Checklist)?_avant_\d{4}\.md$' }
$missing = @()
foreach ($f in $files) {
    $null = $f.Name -match '(_avant_\d{4})\.md$'
    $tag = $Matches[1]
    if (-not $text.Contains($tag)) { $missing += $f.Name }
}
$missing = $missing | Sort-Object -Unique
if ($missing.Count -gt 0) {
    "FAIL archive_inventory : $($missing.Count) copie(s) non citee(s) dans le Sommaire de Auto_Journey.md : $($missing -join ', ')"
    exit 1
}
"PASS archive_inventory : $($files.Count) copies, toutes citees dans Auto_Journey.md"
exit 0
