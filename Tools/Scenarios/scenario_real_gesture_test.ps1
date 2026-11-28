# scenario_real_gesture_test.ps1 (ARWEN-1329a) : the scenarios talents_heal and deploy must be driven by the player's REAL gesture.
# A selection / order / talent step done by an internal hol.Select.* or hol.Talent.* command proves the rule, not the click: the essay stays "LOGIQUE SEULEMENT"
# (brief_commun.md rule 8, agent_rules.md rule 18). Allowed: the real verbs hol.Mouse.Click / Drag / Hover, hol.UI.Key, hol.Select.RightClickGround / LeftClickGround,
# the read-only hol.Select.Report, and set-up cheats (hol.Cheat.*, hol.Units.Spawn, hol.Camera.*, hol.Hero.SetXP).
# Effect test: reads the .txt of each scenario and FAILS on every internal selection / order / talent verb, and on a scenario with no real mouse click at all (test blind).
# Run : powershell -ExecutionPolicy Bypass -File Tools\Scenarios\scenario_real_gesture_test.ps1 [-Root <worktree>]   Code 0 = PASS.
param([string]$Root = (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent))
$ErrorActionPreference = 'Continue'
$Dir = Join-Path $Root 'Tools\Scenarios'
$Names = @('talents_heal', 'deploy')
# Internal gesture verbs (HOLControllerCommandsC10a.as: the same Controller calls as the real click, but without the click).
$Internal = '^\s*hol\.(Select\.(Click|ClickUnit|Box|BoxGround|OrderGround|OrderLineGround|ClickGround|OrderNear|Own|Army|Grid)|Talent\.\w+|Hero\.(Pick|Spend)\w*)\b'
$Fails = 0
$RealClicks = 0
foreach ($Name in $Names) {
    $File = Join-Path $Dir ($Name + '.txt')
    if (-not (Test-Path -LiteralPath $File)) { Write-Host "  FAIL $Name.txt not found"; $Fails++; continue }
    $Number = 0
    foreach ($Line in Get-Content -LiteralPath $File) {
        $Number++
        if ($Line -match '^\s*#') { continue }
        if ($Line -match '^\s*hol\.(Mouse\.(Click|Drag)|UI\.Key|Select\.(RightClickGround|LeftClickGround))\b') { $RealClicks++; continue }
        if ($Line -match $Internal) { Write-Host "  FAIL $Name.txt:$Number internal gesture instead of a real click/key: $($Line.Trim())"; $Fails++ }
    }
}
# talents_heal: the talent tree opens with the player's key T (hol.UI.Key T = a Slate key event, UHOLScriptScreen::NativeTick reads it with WasInputKeyJustPressed(EKeys::T)),
# not only through the recall button; at least one T press must be in the scenario.
$TalentFile = Join-Path $Dir 'talents_heal.txt'
if ((Test-Path -LiteralPath $TalentFile) -and -not (@(Get-Content -LiteralPath $TalentFile) -match '^\s*hol\.UI\.Key\s+T\b')) {
    Write-Host '  FAIL talents_heal.txt: no hol.UI.Key T (the talent tree is opened by the recall button only, not by the real key T)'; $Fails++
}
Write-Host "scenario_real_gesture_test: $($Names.Count) scenarios, $RealClicks real gesture line(s), $Fails internal gesture line(s)"
if ($Fails -eq 0 -and $RealClicks -gt 0) { Write-Host 'PASS'; exit 0 }
if ($RealClicks -eq 0) { Write-Host 'FAIL: no real gesture line found at all (test blind)' }
exit 1
