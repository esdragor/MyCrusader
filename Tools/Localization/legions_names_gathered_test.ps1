# legions_names_gathered_test.ps1 (GALADRIEL-1044): the seven Legions names added to HOLGameNames.cpp by GALADRIEL-1007 (L10 technologies CarvedBones, PutridFlesh,
# FuneralRites, PoisonedBlades; L11 SuturePit, CursedCemetery, Abomination) must be GATHERED and COMPILED, not only typed in fill_po.py: Game.manifest and the three
# Game.archive know each key, each language's Game.locres holds the .po's translation, and the ja text is real Japanese (no stray traditional-Chinese character).
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$dir = Join-Path $Root 'Content\Localization\Game'
$keys = 'Abomination', 'CursedCemetery', 'TechSuturePit', 'TechCarvedBones', 'TechPutridFlesh', 'TechFuneralRites', 'TechPoisonedBlades'
$ns = 'HOLGameNames'
$fail = 0

function Test-Case([string]$Name, [bool]$Ok) {
    if ($Ok) { "PASS $Name" } else { "FAIL $Name"; $script:fail++ }
}

function Test-Contains([byte[]]$Haystack, [string]$Needle) {
    # locres stores a string as UTF-16LE when it has non-ASCII characters, as single bytes otherwise: try both.
    foreach ($enc in [Text.Encoding]::Unicode, [Text.Encoding]::ASCII) {
        $n = $enc.GetBytes($Needle)
        if ($enc -eq [Text.Encoding]::ASCII -and $Needle -match '[^\x00-\x7F]') { continue }
        for ($i = 0; $i -le $Haystack.Length - $n.Length; $i++) {
            if ($Haystack[$i] -ne $n[0]) { continue }
            $same = $true
            for ($j = 1; $j -lt $n.Length; $j++) { if ($Haystack[$i + $j] -ne $n[$j]) { $same = $false; break } }
            if ($same) { return $true }
        }
    }
    return $false
}

function Read-PoEntries([string]$Path) {
    # "Namespace,Key" -> msgstr (msgid when msgstr is empty, the native language), for the keys of this test.
    $result = @{}
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    foreach ($m in [regex]::Matches($text, 'msgctxt "([^"]+)"\r?\nmsgid "((?:[^"\\]|\\.)*)"\r?\nmsgstr "((?:[^"\\]|\\.)*)"')) {
        $value = $m.Groups[3].Value
        if ($value -eq '') { $value = $m.Groups[2].Value }
        $result[$m.Groups[1].Value] = $value
    }
    return $result
}

$manifest = [IO.File]::ReadAllText((Join-Path $dir 'Game.manifest'), [Text.Encoding]::UTF8)
foreach ($k in $keys) { Test-Case "manifest knows $ns,$k" ($manifest.Contains("`"Key`": `"$k`"")) }

foreach ($lang in 'fr', 'en', 'ja') {
    $archive = [IO.File]::ReadAllText((Join-Path $dir "$lang\Game.archive"), [Text.Encoding]::UTF8)
    $locres = [IO.File]::ReadAllBytes((Join-Path $dir "$lang\Game.locres"))
    $po = Read-PoEntries (Join-Path $dir "$lang\Game.po")
    foreach ($k in $keys) {
        Test-Case "$lang archive knows $ns,$k" ($archive.Contains("`"Key`": `"$k`""))
        $expected = $po["$ns,$k"]
        $expectedText = [regex]::Unescape($expected)
        Test-Case "$lang locres holds the .po text of $ns,$k" ($null -ne $expected -and (Test-Contains $locres $expectedText))
        if ($lang -eq 'ja') { Test-Case "ja text of $ns,$k has no traditional-Chinese character" ($null -ne $expected -and $expectedText -notmatch [regex]::Unescape('[\u58d3]')) }
    }
}

# D1051 (answer of 2026-12-10, accepted by the user): the English name of the Legions' light cavalry is Doom Rider, not Dread Rider.
$enPo = Read-PoEntries (Join-Path $dir 'en\Game.po')
Test-Case "en .po names HOLGameNames,Legions_LightCavalry Doom Rider" ($enPo["$ns,Legions_LightCavalry"] -eq 'Doom Rider')
Test-Case "en locres holds Doom Rider" (Test-Contains ([IO.File]::ReadAllBytes((Join-Path $dir 'en\Game.locres'))) 'Doom Rider')
Test-Case "fill_po.py says Doom Rider for Legions_LightCavalry" ([IO.File]::ReadAllText((Join-Path $Root 'Tools\Localization\fill_po.py'), [Text.Encoding]::UTF8) -match 'Legions_LightCavalry": \("Doom Rider"')

# GALADRIEL-1103: the names the legions_roster_gesture scenario waits for (waitlog "HUD cells: A: <name>; Z: <name>" and "HUD selection name: <name>$") must be
# real .po texts of the language the scenario switched to (hol.UI.Language en / ja): a mistyped character (U+5195 for U+51A5 in the ja Doom Rider, line 175, found
# 2026-12-11) makes the waitlog never match and the replay hang, while every .po-side test above stays green.
$scenario = [IO.File]::ReadAllLines((Join-Path $Root 'Tools\Scenarios\legions_roster_gesture.txt'), [Text.Encoding]::UTF8)
$poTexts = @{}
foreach ($poLang in 'en', 'ja') {
    $poTexts[$poLang] = @{}
    foreach ($v in (Read-PoEntries (Join-Path $dir "$poLang\Game.po")).Values) { $poTexts[$poLang][[regex]::Unescape($v)] = $true }
}
$scenarioLang = 'fr'
$checked = 0
for ($i = 0; $i -lt $scenario.Count; $i++) {
    $line = $scenario[$i]
    if ($line -match '^hol\.UI\.Language\s+(\w+)') { $scenarioLang = $Matches[1]; continue }
    if (-not $poTexts.ContainsKey($scenarioLang)) { continue }
    $names = @()
    if ($line -match '^waitlog HUD cells: (.+)$') { $names = @($Matches[1] -split '; ' | ForEach-Object { $_ -replace '^[A-Z]: ', '' }) }
    elseif ($line -match '^waitlog HUD selection name: (.+)\$$') { $names = @($Matches[1]) }
    foreach ($n in $names) {
        $checked++
        Test-Case "legions_roster_gesture.txt L$($i + 1) ($scenarioLang) '$n' is a $scenarioLang .po text" ($poTexts[$scenarioLang].ContainsKey($n))
    }
}
Test-Case "legions_roster_gesture.txt: en and ja names were checked" ($checked -ge 8)

# GALADRIEL-1135: play.ps1 -Hidden closes the game at the scenario's real end only when the last step is `quit` (play.ps1 $LastStep / $EndsWithQuit, HOLTestSequence.cpp);
# without it the replay of legions_roster_gesture ran 240 s (-TimeoutSec) for 30 s of play. Same last-step rule as play.ps1: blank and # lines do not count.
$lastStep = $scenario | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') } | Select-Object -Last 1
Test-Case "legions_roster_gesture.txt: last step is quit (hidden replay ends at its real end)" ($lastStep -eq 'quit')

if ($fail -gt 0) { "legions_names_gathered_test: $fail FAIL"; exit 1 }
"legions_names_gathered_test: all PASS"
exit 0
