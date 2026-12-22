# academy_name_po_test.ps1 (prio:129, GLORFINDEL-2015): the Academy row of Tools/Data/BuildingTypes.csv (the building that researches Masonry, Veterans,
# Logistics, Fortifications, Ballistics) must have its provisional data AND its texts in the three languages:
#   - the row exists, tier II (Age 2), Technological, with a cost > 0, health > 0 and a build grid cell not used by another row of the same page;
#   - a name key HOLGameNames,Academy in the three Game.po files (fr msgid = the CSV's French name, en and ja translated, never the French text);
#   - a line in the table of Tools/Localization/fill_po.py (the table that fills en / ja);
#   - it is listed as provisional: a row in Tools/Data/placeholders_map.csv (Tools/check_placeholders.ps1 then checks the line of Placeholders.txt).
# Like stone_building_names_po_test.ps1, this test does NOT check the LOCTEXT in HOLGameNames.cpp (C++ lot: GetBuildingName has no line for the Academy yet;
# until then the grid shows the CSV's French name in every language).
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$fail = 0
function Test-Case([string]$Name, [bool]$Ok) {
    if ($Ok) { "PASS $Name" } else { "FAIL $Name"; $script:fail++ }
}

function Read-PoEntries([string]$Path) {
    $result = @{}
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    foreach ($m in [regex]::Matches($text, 'msgctxt "([^"]+)"\r?\nmsgid "((?:[^"\\]|\\.)*)"\r?\nmsgstr "((?:[^"\\]|\\.)*)"')) {
        $result[$m.Groups[1].Value] = @{ Id = [regex]::Unescape($m.Groups[2].Value); Str = [regex]::Unescape($m.Groups[3].Value) }
    }
    return $result
}

# The row, read through the CSV parser (the real table, never a typed copy).
$rows = Import-Csv -Path (Join-Path $Root 'Tools\Data\BuildingTypes.csv') -Encoding UTF8
$row = $rows | Where-Object { $_.Name -eq 'Academy' } | Select-Object -First 1
Test-Case 'BuildingTypes.csv has a row Academy' ($null -ne $row)
$frName = ''
if ($null -ne $row) {
    $frName = $row.DisplayName
    Test-Case 'Academy is tier II (Age 2)' ($row.Age -eq '2')
    Test-Case 'Academy is Technological' ($row.Category -eq 'Technological')
    Test-Case 'Academy has health' ([int]$row.MaxHealth -gt 0)
    Test-Case 'Academy costs something (provisional cost)' ($row.Cost -match '=([1-9][0-9]*)')
    Test-Case 'Academy researches in a queue of 5 (T-Q6, D283)' ($row.MaxQueue -eq '5')
    $slot = [int]$row.BuildGridSlot
    Test-Case 'Academy has a build grid cell' ($slot -ge 0)
    $same = @($rows | Where-Object { $_.Name -ne 'Academy' -and $_.Age -eq $row.Age -and [int]$_.BuildGridSlot -eq $slot })
    Test-Case 'Academy cell is free on its page (no other row of Age 2 on the same cell)' ($same.Count -eq 0)
    Test-Case 'Academy has a French name' ($frName -ne '')
}

$dir = Join-Path $Root 'Content\Localization\Game'
foreach ($lang in 'fr', 'en', 'ja') {
    $po = Read-PoEntries (Join-Path $dir "$lang\Game.po")
    $entry = $po['HOLGameNames,Academy']
    Test-Case "$lang Game.po has HOLGameNames,Academy" ($null -ne $entry)
    if ($null -eq $entry -or $frName -eq '') { continue }
    Test-Case "$lang HOLGameNames,Academy msgid is the CSV French name" ($entry.Id -eq $frName)
    if ($lang -ne 'fr') {
        Test-Case "$lang HOLGameNames,Academy is translated (non empty, not the French text)" ($entry.Str -ne '' -and $entry.Str -ne $entry.Id)
    }
    if ($lang -eq 'ja') {
        Test-Case 'ja HOLGameNames,Academy holds Japanese characters' ($entry.Str -match '[^\x00-\x7F]')
    }
}

$py = [IO.File]::ReadAllText((Join-Path $Root 'Tools\Localization\fill_po.py'), [Text.Encoding]::UTF8)
Test-Case 'fill_po.py table has HOLGameNames,Academy' ($py -match '"HOLGameNames,Academy":\s*\("[^"]+",\s*"[^"]+"\)')

$map = [IO.File]::ReadAllText((Join-Path $Root 'Tools\Data\placeholders_map.csv'), [Text.Encoding]::UTF8)
Test-Case 'placeholders_map.csv lists Academy as provisional' ($map -match '(?m)^Academy,BuildingTypes,')

if ($fail -gt 0) { "academy_name_po_test: $fail FAIL"; exit 1 }
"academy_name_po_test: all PASS"
exit 0
