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

if ($fail -gt 0) { "legions_names_gathered_test: $fail FAIL"; exit 1 }
"legions_names_gathered_test: all PASS"
exit 0
