# voie_labels_gathered_test.ps1 : the Templars' voie labels (Script/UI/HOLSpecializationSlot.as, namespace HOLSpecializationSlot: VoieFer, VoieFaith,
# VoieStone, OptionNamed, ChosenVoie; ARWEN-1423, D905 / D132) must be GATHERED and COMPILED, not only typed in the .po files:
# Game.manifest and the three Game.archive know each key, and each language's Game.locres (what the game reads) holds the .po's translation of it.
# Without a GatherText run the keys sit in the .po (fill_po.py) but the game shows the French source in en / ja.
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$dir = Join-Path $Root 'Content\Localization\Game'
$keys = 'VoieFer', 'VoieFaith', 'VoieStone', 'OptionNamed', 'ChosenVoie'
$ns = 'HOLSpecializationSlot'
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
    }
}

if ($fail -gt 0) { "voie_labels_gathered_test: $fail FAIL"; exit 1 }
"voie_labels_gathered_test: all PASS"
exit 0
