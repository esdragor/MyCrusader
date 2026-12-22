# garrison_levy_name_po_test.ps1 (HALDIR-1120, prio:334, RECETTE-1155 default 2): the Forum technology GarrisonLevy ("Levée de la garnison",
# Tools/Data/Technologies.csv) shows its French name in en and ja (lay_brother_name_tip_en/ja, forum_name_en/ja). Its name key HOLGameNames,TechGarrisonLevy must be
# in the en and ja Game.po files (msgid = the CSV French name, msgstr translated, never the French text) and in the table of Tools/Localization/fill_po.py.
# This test does NOT check the LOCTEXT in HOLGameNames.cpp::GetTechnologyName nor the gathered Game.manifest / Game.locres: those are the C++ lot
# (no GarrisonLevy line there yet, so the HUD falls back to the CSV DisplayName in every language until then). Same split as stone_building_names_po_test.ps1.
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output: PASS/FAIL per case, exit 1 on any FAIL)
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path)

$key = 'HOLGameNames,TechGarrisonLevy'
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

# The French source name comes from the table (column 2 of the GarrisonLevy row): the test computes it, it is not copied here.
$csv = [IO.File]::ReadAllLines((Join-Path $Root 'Tools\Data\Technologies.csv'), [Text.Encoding]::UTF8)
$row = $csv | Where-Object { $_.StartsWith('GarrisonLevy,') } | Select-Object -First 1
Test-Case "Technologies.csv has a GarrisonLevy row" ($null -ne $row)
$frName = if ($null -ne $row) { $row.Split(',')[1] } else { '' }

$dir = Join-Path $Root 'Content\Localization\Game'
foreach ($lang in 'en', 'ja') {
    $entry = (Read-PoEntries (Join-Path $dir "$lang\Game.po"))[$key]
    Test-Case "$lang Game.po has $key" ($null -ne $entry)
    if ($null -eq $entry) { continue }
    Test-Case "$lang $key msgid is the CSV French name" ($entry.Id -eq $frName)
    Test-Case "$lang $key is translated (non empty, not the French text)" ($entry.Str -ne '' -and $entry.Str -ne $entry.Id)
    if ($lang -eq 'ja') { Test-Case "ja $key holds Japanese characters" ($entry.Str -match '[^\x00-\x7F]') }
}

$py = [IO.File]::ReadAllText((Join-Path $Root 'Tools\Localization\fill_po.py'), [Text.Encoding]::UTF8)
Test-Case "fill_po.py table has $key" ($py -match ('"' + $key + '":\s*\("[^"]+",\s*"[^"]+"\)'))

if ($fail -gt 0) { "garrison_levy_name_po_test: $fail FAIL"; exit 1 }
"garrison_levy_name_po_test: all PASS"
exit 0
