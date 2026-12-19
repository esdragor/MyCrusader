# biome_labels_gathered_test.ps1 : the lobby's biome list and its first choice "Defaut : <biome de la carte>" (Biomes B4, D660, SAURON-2250)
# must be LOCALIZED texts. Script/Biomes/HOLBiomeLabels.as (HOLBiomeLabel::Name, HOLBiomeLabel::MapDefault) reads NSLOCTEXT of the namespace
# HOLBiomes, one key per biome (Biome_<key of HOLBiome::At>) and Biome_MapDefault ("Défaut : {0}"); Game.po fr / en / ja must carry each of them
# (en and ja translated, not the French source). The compiled Game.locres / Game.manifest come from the gather (an editor run, Config\Localization\Game.ini),
# which this test does not run: it checks the chain up to the .po files.
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$dir = Join-Path $Root 'Content\Localization\Game'
$ns = 'HOLBiomes'
$fail = 0

function Test-Case([string]$Name, [bool]$Ok) {
    if ($Ok) { "PASS $Name" } else { "FAIL $Name"; $script:fail++ }
}

function Read-PoPair([string]$Path, [string]$Context) {
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    $m = [regex]::Match($text, 'msgctxt "' + [regex]::Escape($Context) + '"\r?\nmsgid "((?:[^"\\]|\\.)*)"\r?\nmsgstr "((?:[^"\\]|\\.)*)"')
    if (-not $m.Success) { return $null }
    return @([regex]::Unescape($m.Groups[1].Value), [regex]::Unescape($m.Groups[2].Value))
}

# 1. The five biome keys, as HOLBiome::At writes them.
$rules = [IO.File]::ReadAllText((Join-Path $Root 'Script\Biomes\HOLBiomeRules.as'), [Text.Encoding]::UTF8)
$biomeKeys = @([regex]::Matches($rules, 'B\.Key\s*=\s*"([a-z_]+)"') | ForEach-Object { $_.Groups[1].Value })
Test-Case 'HOLBiomeRules.as has five biome keys' ($biomeKeys.Count -eq 5)

# 2. The script: one NSLOCTEXT per biome and the default choice, in the namespace HOLBiomes.
$labelsPath = Join-Path $Root 'Script\Biomes\HOLBiomeLabels.as'
Test-Case 'Script\Biomes\HOLBiomeLabels.as exists' (Test-Path $labelsPath)
$labels = if (Test-Path $labelsPath) { [IO.File]::ReadAllText($labelsPath, [Text.Encoding]::UTF8) } else { '' }
$keys = @($biomeKeys | ForEach-Object { "Biome_$_" }) + @('Biome_MapDefault', 'Biome_Title')
$sources = @{}
foreach ($key in $keys) {
    $m = [regex]::Match($labels, 'NSLOCTEXT\(\s*"' + $ns + '"\s*,\s*"' + [regex]::Escape($key) + '"\s*,\s*"((?:[^"\\]|\\.)*)"\s*\)')
    Test-Case "the script reads NSLOCTEXT of $ns,$key" $m.Success
    if ($m.Success) { $sources[$key] = [regex]::Unescape($m.Groups[1].Value) }
}
Test-Case 'the default choice is a format with one argument ({0})' ($sources.ContainsKey('Biome_MapDefault') -and $sources['Biome_MapDefault'] -match '\{0\}')

# 3. The .po of each language carries each key, with the script's source text as msgid; en and ja translate it.
foreach ($lang in 'fr', 'en', 'ja') {
    foreach ($key in $keys) {
        $pair = Read-PoPair (Join-Path $dir "$lang\Game.po") "$ns,$key"
        Test-Case "$lang .po carries $ns,$key" ($null -ne $pair)
        if ($null -eq $pair) { continue }
        if ($sources.ContainsKey($key)) { Test-Case "$lang .po msgid of $key is the script's source text" ($pair[0] -eq $sources[$key]) }
        if ($key -eq 'Biome_MapDefault') { Test-Case "$lang .po text of $key keeps {0}" ($pair[1] -match '\{0\}') }
        # Biome_Title is the same word in French and English ("Biome"): only ja must differ.
        if ($lang -ne 'fr' -and -not ($lang -eq 'en' -and $key -eq 'Biome_Title')) { Test-Case "$lang .po translates $key (not the French source)" ($pair[1] -ne '' -and $pair[1] -ne $pair[0]) }
    }
}

# 4. The gather (SAURON-2330): Game.manifest and each language's Game.archive know each key, and each Game.locres holds the .po text
# (an editor run, Config\Localization\Game.ini: GatherText). Until it runs, en and ja show the French source.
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
$manifest = [IO.File]::ReadAllText((Join-Path $dir 'Game.manifest'), [Text.Encoding]::UTF8)
foreach ($key in $keys) { Test-Case "manifest knows $ns,$key" ($manifest.Contains("`"Key`": `"$key`"")) }
foreach ($lang in 'fr', 'en', 'ja') {
    $archive = [IO.File]::ReadAllText((Join-Path $dir "$lang\Game.archive"), [Text.Encoding]::UTF8)
    $locres = [IO.File]::ReadAllBytes((Join-Path $dir "$lang\Game.locres"))
    foreach ($key in $keys) {
        Test-Case "$lang archive knows $ns,$key" ($archive.Contains("`"Key`": `"$key`""))
        $pair = Read-PoPair (Join-Path $dir "$lang\Game.po") "$ns,$key"
        $text = if ($null -eq $pair) { $null } elseif ($pair[1] -ne '') { $pair[1] } else { $pair[0] }
        Test-Case "$lang locres holds the .po text of $ns,$key" ($null -ne $text -and (Test-Contains $locres $text))
    }
}

if ($fail -gt 0) { "biome_labels_gathered_test: $fail FAIL"; exit 1 }
"biome_labels_gathered_test: all PASS"
exit 0
