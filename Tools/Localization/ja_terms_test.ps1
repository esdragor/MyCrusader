# Japanese term consistency of Content/Localization/Game/ja/Game.po and of the table Tools/Localization/fill_po.py.
# Rule (FARAMIR-1106): the French "recharge" is "saishiyo" everywhere in the Japanese text (12 entries), never the loan word "$cool".
# Usage: powershell -ExecutionPolicy Bypass -File Tools\Localization\ja_terms_test.ps1 [-Root <worktree>] ; exit 0 = green, 1 = red.
param([string]$Root = (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)))

$cool = -join ([char[]](0x30AF,0x30FC,0x30EB,0x30C0,0x30A6,0x30F3))  # katakana "cooldown", written as code points (the file has no BOM)
$bad = @()
$po = Join-Path $Root "Content\Localization\Game\ja\Game.po"
$msgctxt = ""; $msgid = ""
foreach ($line in (Get-Content -LiteralPath $po -Encoding UTF8)) {
    if ($line -match '^msgctxt "(.*)"$') { $msgctxt = $Matches[1] }
    elseif ($line -match '^msgid "(.*)"$') { $msgid = $Matches[1] }
    elseif ($line -match '^msgstr "(.*)"$') {
        $str = $Matches[1]
        if ($msgid -match "recharge" -and $str -match $cool) { $bad += "Game.po $msgctxt : '$str'" }
    }
}

$py = Join-Path $Root "Tools\Localization\fill_po.py"
foreach ($line in (Get-Content -LiteralPath $py -Encoding UTF8)) {
    if ($line -match '^\s*"([^"]+)":\s*\("([^"]*)",\s*"([^"]*)"\)') {
        $key = $Matches[1]; $en = $Matches[2]; $ja = $Matches[3]
        if ($en -match "cooldown|recharge" -and $ja -match $cool) { $bad += "fill_po.py $key : '$ja'" }
    }
}

if ($bad.Count -gt 0) {
    Write-Host "ja_terms_test: RED ($($bad.Count))"
    $bad | ForEach-Object { Write-Host "  $_" }
    exit 1
}
Write-Host "ja_terms_test: GREEN"
exit 0
