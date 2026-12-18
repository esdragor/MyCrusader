# duel_texts_gathered_test.ps1 : the duel's texts must be GATHERED and COMPILED, not only typed in the .po files (CELEBORN-2140):
# the challenge window (Script/UI/HOLDuelWindowTexts.as, namespace HOLDuelWindow) and the tutorial's duel instruction
# (HOLTutorialChapters,Instruction_Duel, which names the translated Accept button, CELEBORN-2005). Each language's Game.locres
# (what the game reads) must hold the .po's translation of each key, and the manifest / archive must know it.
# Without a GatherText run the .po says "Click Accept" while the game still shows the stale "Accepter" in en / ja.
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$dir = Join-Path $Root 'Content\Localization\Game'
$keys = 'HOLDuelWindow,Accept', 'HOLDuelWindow,Refuse', 'HOLDuelWindow,Timer', 'HOLDuelWindow,TitleIncoming', 'HOLDuelWindow,TitleSent', 'HOLTutorialChapters,Instruction_Duel'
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
    # "Namespace,Key" -> msgstr (msgid when msgstr is empty, the native language).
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
foreach ($k in $keys) {
    $short = ($k -split ',')[1]
    Test-Case "manifest knows $k" ($manifest.Contains("`"Key`": `"$short`""))
}

foreach ($lang in 'fr', 'en', 'ja') {
    $archive = [IO.File]::ReadAllText((Join-Path $dir "$lang\Game.archive"), [Text.Encoding]::UTF8)
    $locres = [IO.File]::ReadAllBytes((Join-Path $dir "$lang\Game.locres"))
    $po = Read-PoEntries (Join-Path $dir "$lang\Game.po")
    foreach ($k in $keys) {
        $short = ($k -split ',')[1]
        Test-Case "$lang archive knows $k" ($archive.Contains("`"Key`": `"$short`""))
        $expected = $po[$k]
        $expectedText = [regex]::Unescape($expected)
        Test-Case "$lang locres holds the .po text of $k" ($null -ne $expected -and (Test-Contains $locres $expectedText))
    }
}

if ($fail -gt 0) { "duel_texts_gathered_test: $fail FAIL"; exit 1 }
"duel_texts_gathered_test: all PASS"
exit 0
