# garrison_levy_gathered_test.ps1 (HALDIR-0130): the Forum technology name HOLGameNames,TechGarrisonLevy (LOCTEXT added to HOLGameNames.cpp::GetTechnologyName by
# a2942b48e) must be GATHERED and COMPILED, not only present in the three Game.po: Game.manifest and the three Game.archive know the key, and each language's
# Game.locres holds the .po's text. Seen 2026-12-23 (replay of lay_brother_name, binary built after a2942b48e): the Forum cell X still read "Levee de la garnison"
# in en and ja because the .locres dated 2026-12-19 did not hold the key.
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$dir = Join-Path $Root 'Content\Localization\Game'
$ns = 'HOLGameNames'
$key = 'TechGarrisonLevy'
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

function Read-PoText([string]$Path, [string]$Ctx) {
    # msgstr of "Namespace,Key" (msgid when msgstr is empty, the native language), unescaped; $null when the entry is absent.
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    foreach ($m in [regex]::Matches($text, 'msgctxt "([^"]+)"\r?\nmsgid "((?:[^"\\]|\\.)*)"\r?\nmsgstr "((?:[^"\\]|\\.)*)"')) {
        if ($m.Groups[1].Value -ne $Ctx) { continue }
        $value = $m.Groups[3].Value
        if ($value -eq '') { $value = $m.Groups[2].Value }
        return [regex]::Unescape($value)
    }
    return $null
}

$manifest = [IO.File]::ReadAllText((Join-Path $dir 'Game.manifest'), [Text.Encoding]::UTF8)
Test-Case "manifest knows $ns,$key" ($manifest.Contains("`"Key`": `"$key`""))

foreach ($lang in 'fr', 'en', 'ja') {
    $archive = [IO.File]::ReadAllText((Join-Path $dir "$lang\Game.archive"), [Text.Encoding]::UTF8)
    $locres = [IO.File]::ReadAllBytes((Join-Path $dir "$lang\Game.locres"))
    $expected = Read-PoText (Join-Path $dir "$lang\Game.po") "$ns,$key"
    Test-Case "$lang archive knows $ns,$key" ($archive.Contains("`"Key`": `"$key`""))
    Test-Case "$lang .po has a text for $ns,$key" ($null -ne $expected -and $expected -ne '')
    Test-Case "$lang locres holds the .po text of $ns,$key" ($null -ne $expected -and (Test-Contains $locres $expected))
}

if ($fail -gt 0) { "garrison_levy_gathered_test: $fail FAIL"; exit 1 }
"garrison_levy_gathered_test: all PASS"
exit 0
