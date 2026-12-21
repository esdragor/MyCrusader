# notes_check_test.ps1 (NOTES-1045, prio:329) : the release notes of a version are published in three
# languages (CLAUDE.md, "Nouveautes publiees dans toutes les langues"). This test reads
# Docs\Notes\notes-<Version>{,.en,.ja}.txt and checks, on the real files and on the real
# Content\Localization\Game\{en,ja}\Game.po:
#   - the three files exist and are not empty, with the version header of their language;
#   - the three carry the same number of bullet lines, each one short;
#   - every game name found in the French notes appears in the English and Japanese notes with
#     the translation that Game.po gives for it (the expected value is READ from the .po);
#   - no technical detail (decision numbers, task numbers, file names).
# Usage: powershell -ExecutionPolicy Bypass -File Tools\Package\notes_check_test.ps1 [-Version 0.4.8] [-Root <worktree>]
param(
    [string]$Version = '0.4.8',
    [string]$Root = ''
)
$ErrorActionPreference = 'Stop'
if (-not $Root) { $Root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
$fail = 0
function Check([bool]$ok, [string]$what) {
    if ($ok) { Write-Host "ok   $what" } else { Write-Host "FAIL $what"; $script:fail++ }
}

# Game names the notes may cite (French msgid of Game.po). The English / Japanese text is read from the .po.
$terms = @("Aura de l'Aube", 'Serrez les rangs', 'Bannière', 'Cimetière maudit', 'Abomination', 'Sites sacrés',
    'La Couronne', 'El Dorado', 'Boucliers levés', 'Escarmouche guidée', 'Forge', 'Comment jouer',
    'Paladin-Commandant', 'Duel de héros', 'Croisade', 'Lancier squelette', 'Mur de pierre', 'Mangonneau',
    'Seigneur damné', 'Chevalier Vertueux', 'Apprendre', 'Tutoriel', 'Les Gués', 'Légions Noires', 'Forum')

function Read-Po([string]$path) {
    # msgid (French) -> list of msgstr
    $map = @{}
    $id = $null
    foreach ($line in [System.IO.File]::ReadAllLines($path, [System.Text.Encoding]::UTF8)) {
        if ($line -match '^msgid "(.*)"$') { $id = $Matches[1]; continue }
        if ($line -match '^msgstr "(.*)"$' -and $null -ne $id) {
            if ($id -ne '' -and $Matches[1] -ne '') {
                if (-not $map.ContainsKey($id)) { $map[$id] = New-Object System.Collections.Generic.List[string] }
                $map[$id].Add($Matches[1])
            }
            $id = $null
        }
    }
    return $map
}

$notesDir = Join-Path $Root 'Docs\Notes'
$files = [ordered]@{
    fr = Join-Path $notesDir "notes-$Version.txt"
    en = Join-Path $notesDir "notes-$Version.en.txt"
    ja = Join-Path $notesDir "notes-$Version.ja.txt"
}
$text = @{}
foreach ($lang in $files.Keys) {
    $p = $files[$lang]
    $exists = Test-Path -LiteralPath $p
    Check $exists "$lang : $p exists"
    $body = ''
    if ($exists) { $body = [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8) }
    Check ($body.Trim().Length -gt 0) "$lang : not empty"
    Check (-not $body.Contains([string][char]0xFFFD)) "$lang : valid UTF-8 (no replacement character)"
    $text[$lang] = $body
}

$prev = '0.4.7'   # last published version: the notes list what came after it
$headers = @{ fr = "Nouveautés depuis la V $prev"; en = "What's new since V $prev"; ja = "V $prev" }
foreach ($lang in $files.Keys) {
    $first = (($text[$lang] -split "`r?`n") | Where-Object { $_.Trim() -ne '' } | Select-Object -First 1)
    if ($null -eq $first) { $first = '' }
    Check ($first.StartsWith($headers[$lang])) "$lang : header starts with '$($headers[$lang])'"
}

$bullets = @{}
foreach ($lang in $files.Keys) {
    $bullets[$lang] = @(($text[$lang] -split "`r?`n") | Where-Object { $_.StartsWith('- ') })
    Check ($bullets[$lang].Count -ge 5) "$lang : at least 5 bullet lines (found $($bullets[$lang].Count))"
    $long = @($bullets[$lang] | Where-Object { $_.Length -gt 300 })
    Check ($long.Count -eq 0) "$lang : every bullet line is short (<= 300 characters; $($long.Count) longer)"
    $tech = @($bullets[$lang] | Where-Object { $_ -match '\bD\d{3,4}\b|prio:|\.as\b|\.cpp\b|\.ps1\b|Angelscript|HOL[A-Z]' })
    Check ($tech.Count -eq 0) "$lang : no technical detail (decision / task numbers, file names)"
}
Check (($bullets.en.Count -eq $bullets.fr.Count) -and ($bullets.ja.Count -eq $bullets.fr.Count)) `
    "same number of bullet lines in fr / en / ja ($($bullets.fr.Count) / $($bullets.en.Count) / $($bullets.ja.Count))"

$po = @{
    en = Read-Po (Join-Path $Root 'Content\Localization\Game\en\Game.po')
    ja = Read-Po (Join-Path $Root 'Content\Localization\Game\ja\Game.po')
}
$cited = 0
foreach ($t in $terms) {
    if (-not $text.fr.Contains($t)) { continue }
    $cited++
    foreach ($lang in @('en', 'ja')) {
        $known = @()
        if ($po[$lang].ContainsKey($t)) { $known = @($po[$lang][$t]) }
        $hit = @($known | Where-Object { $text[$lang].IndexOf($_, [System.StringComparison]::OrdinalIgnoreCase) -ge 0 })
        Check ($known.Count -gt 0 -and $hit.Count -gt 0) "$lang : '$t' appears as Game.po gives it ($($known -join ' / '))"
    }
}
Check ($cited -ge 3) "the French notes cite at least 3 game names from the list (found $cited)"

if ($fail -eq 0) { Write-Host "notes_check_test: PASS"; exit 0 }
Write-Host "notes_check_test: $fail FAIL"
exit 1
