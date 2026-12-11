# stone_building_names_po_test.ps1 : the three stone buildings of Fortifications (StoneGate, StoneTower, ReinforcedTower; ARWEN-1030 rows of
# Tools/Data/BuildingTypes.csv) must have a name key HOLGameNames,<Type> in the three Game.po files (fr msgid = the CSV's French name, en and ja
# translated, never left as the French text) and a line in the table of Tools/Localization/fill_po.py (the table that fills en / ja).
# This test does NOT check the LOCTEXT in HOLGameNames.cpp nor the gathered Game.manifest / Game.locres: those are the C++ lot
# (GetBuildingName has no line for these types yet; until then the grid shows the CSV's French name in every language).
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$types = 'StoneGate', 'StoneTower', 'ReinforcedTower'
$fail = 0

function Test-Case([string]$Name, [bool]$Ok) {
    if ($Ok) { "PASS $Name" } else { "FAIL $Name"; $script:fail++ }
}

function Read-PoEntries([string]$Path) {
    # "Namespace,Key" -> @{ Id = msgid; Str = msgstr }
    $result = @{}
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    foreach ($m in [regex]::Matches($text, 'msgctxt "([^"]+)"\r?\nmsgid "((?:[^"\\]|\\.)*)"\r?\nmsgstr "((?:[^"\\]|\\.)*)"')) {
        $result[$m.Groups[1].Value] = @{ Id = [regex]::Unescape($m.Groups[2].Value); Str = [regex]::Unescape($m.Groups[3].Value) }
    }
    return $result
}

# French source names, read from the table (column 2 of the row whose first column is the type).
$csv = [IO.File]::ReadAllLines((Join-Path $Root 'Tools\Data\BuildingTypes.csv'), [Text.Encoding]::UTF8)
$frName = @{}
foreach ($t in $types) {
    $row = $csv | Where-Object { $_.StartsWith("$t,") } | Select-Object -First 1
    Test-Case "BuildingTypes.csv has a row $t" ($null -ne $row)
    if ($null -ne $row) { $frName[$t] = $row.Split(',')[1] }
}

$dir = Join-Path $Root 'Content\Localization\Game'
foreach ($lang in 'fr', 'en', 'ja') {
    $po = Read-PoEntries (Join-Path $dir "$lang\Game.po")
    foreach ($t in $types) {
        $entry = $po["HOLGameNames,$t"]
        Test-Case "$lang Game.po has HOLGameNames,$t" ($null -ne $entry)
        if ($null -eq $entry -or -not $frName.ContainsKey($t)) { continue }
        Test-Case "$lang HOLGameNames,$t msgid is the CSV French name" ($entry.Id -eq $frName[$t])
        if ($lang -ne 'fr') {
            Test-Case "$lang HOLGameNames,$t is translated (non empty, not the French text)" ($entry.Str -ne '' -and $entry.Str -ne $entry.Id)
        }
        if ($lang -eq 'ja') {
            Test-Case "ja HOLGameNames,$t holds Japanese characters" ($entry.Str -match '[^\x00-\x7F]')
        }
    }
}

$py = [IO.File]::ReadAllText((Join-Path $Root 'Tools\Localization\fill_po.py'), [Text.Encoding]::UTF8)
foreach ($t in $types) {
    Test-Case "fill_po.py table has HOLGameNames,$t" ($py -match ('"HOLGameNames,' + $t + '":\s*\("[^"]+",\s*"[^"]+"\)'))
}

if ($fail -gt 0) { "stone_building_names_po_test: $fail FAIL"; exit 1 }
"stone_building_names_po_test: all PASS"
exit 0
