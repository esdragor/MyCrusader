# garrison_label_localized_test.ps1 : the "Sortir tous" button of the garrison frame (F7 lot 4a, D813; Script/UI/HOLGarrisonFrameRules.as
# UngarrisonAllLabel, shown by Script/UI/HOLGarrisonFrame.as) must be a LOCALIZED text, not a French literal: an English or Japanese player
# otherwise reads "Sortir tous" on the button while the grid cell of the same order (HOLGameScreen.cpp:1272, key HOLGameScreen,UngarrisonAllName)
# reads "Unload all" / the Japanese name. The label reuses that key (its translations are already in Game.po and Game.locres), so no new gather is needed.
# Chain checked: the .as source (NSLOCTEXT of the existing key, passed to SetText as an FText) -> Game.po en / ja translation -> Game.locres of each language.
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$dir = Join-Path $Root 'Content\Localization\Game'
$ns = 'HOLGameScreen'
$key = 'UngarrisonAllName'
$fail = 0

function Test-Case([string]$Name, [bool]$Ok) {
    if ($Ok) { "PASS $Name" } else { "FAIL $Name"; $script:fail++ }
}

function Test-Contains([byte[]]$Haystack, [string]$Needle) {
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

function Read-PoText([string]$Path, [string]$Context) {
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    $m = [regex]::Match($text, 'msgctxt "' + [regex]::Escape($Context) + '"\r?\nmsgid "((?:[^"\\]|\\.)*)"\r?\nmsgstr "((?:[^"\\]|\\.)*)"')
    if (-not $m.Success) { return $null }
    $value = $m.Groups[2].Value
    if ($value -eq '') { $value = $m.Groups[1].Value }
    return [regex]::Unescape($value)
}

# 1. The script: the label is an FText of the existing key, and the frame hands it to SetText as it is (no FText::FromString of a French literal).
$rules = [IO.File]::ReadAllText((Join-Path $Root 'Script\UI\HOLGarrisonFrameRules.as'), [Text.Encoding]::UTF8)
$frame = [IO.File]::ReadAllText((Join-Path $Root 'Script\UI\HOLGarrisonFrame.as'), [Text.Encoding]::UTF8)
$body = [regex]::Match($rules, '(?s)UngarrisonAllLabel\(\)\s*\{(.*?)\}').Groups[1].Value
Test-Case 'UngarrisonAllLabel reads NSLOCTEXT of HOLGameScreen,UngarrisonAllName (source "Sortir tous")' ($body -match 'NSLOCTEXT\(\s*"HOLGameScreen"\s*,\s*"UngarrisonAllName"\s*,\s*"Sortir tous"\s*\)')
Test-Case 'UngarrisonAllLabel is not a French literal' ($body -notmatch 'return\s+"')
Test-Case 'the frame sets the FText as it is (no FText::FromString of the label)' ($frame -notmatch 'FromString\(\s*HOLGarrisonFrameRules::UngarrisonAllLabel')

# 2. The translations of that key exist in each language and reach the compiled Game.locres.
foreach ($lang in 'en', 'ja') {
    $po = Read-PoText (Join-Path $dir "$lang\Game.po") "$ns,$key"
    Test-Case "$lang .po translates $ns,$key (not the French source)" ($null -ne $po -and $po -ne '' -and $po -ne 'Sortir tous')
    $locres = [IO.File]::ReadAllBytes((Join-Path $dir "$lang\Game.locres"))
    Test-Case "$lang locres holds the .po text of $ns,$key" ($null -ne $po -and (Test-Contains $locres $po))
}

if ($fail -gt 0) { "garrison_label_localized_test: $fail FAIL"; exit 1 }
"garrison_label_localized_test: all PASS"
exit 0
