# Test of PreflightWarnings.ps1 (the log lines preflight.ps1 refuses), on fixtures of the real log lines.
#   powershell -ExecutionPolicy Bypass -File Tools\Scenarios\preflight_warnings_test.ps1
# CELEBORN-1410: "LogHOLSimulation: Warning: Unit type 'Abomination' has no mesh () : it stays invisible" (HOLUnitSubsystem.cpp:562)
# must NOT fail the pre-flight for a type listed provisional in Placeholders.txt, but every other warning must, including the same
# warning for a type that is not provisional (a real unit without mesh is a real bug).
. (Join-Path $PSScriptRoot "PreflightWarnings.ps1")

$Placeholders = Join-Path ([IO.Path]::GetTempPath()) "preflight_warnings_test_placeholders.txt"
Set-Content -Path $Placeholders -Encoding UTF8 -Value @(
    "- Abomination Legions (type Abomination, table row provisional, 600 HP) [shape]",
    "- Troll (type TrollBrute, mannequin) [shape]")

$Mesh   = "[2026.12.12-14.20.01:001][  0]LogHOLSimulation: Warning: Unit type '{0}' has no mesh () : it stays invisible"
$Other  = "[2026.12.12-14.20.02:001][  1]LogHOLSimulation: Warning: Unit type 'Abomination' has no weapon"
$Err    = "[2026.12.12-14.20.03:001][  2]LogHOLTest: Error: Test sequence: something broke"
$Script = "[2026.12.12-14.20.04:001][  3]LogScript: Angelscript: Error: bad"
$Waitkey = "[2026.12.12-14.20.05:001][  4]LogHOLTest: Warning: step waitkey skipped"
$Engine = "[2026.12.12-14.20.06:001][  5]LogAutomationTest: Error: Condition failed"

$Failed = 0
function Check([string] $Case, [bool] $Ok, [string] $Detail) {
    Write-Host ("{0,-62} {1} ({2})" -f $Case, $(if ($Ok) { "PASS" } else { "FAIL" }), $Detail)
    if (-not $Ok) { $script:Failed++ }
}

# 1. the placeholder type's warning is exempt (16 of them in a real log: counted, named once)
$R = Get-PreflightBadLines (@(1..16 | ForEach-Object { $Mesh -f "Abomination" })) $Placeholders
Check "provisional type Abomination: no bad line" ($R.Bad.Count -eq 0) "bad $($R.Bad.Count)"
Check "provisional type Abomination: 16 exempt lines" ($R.Exempt.Count -eq 16) "exempt $($R.Exempt.Count)"
Check "provisional type Abomination: type named" (($R.Types -join ",") -eq "Abomination") ("types '" + ($R.Types -join ",") + "'")

# 2. a type NOT in Placeholders.txt stays a FAIL (no wide exemption)
$R = Get-PreflightBadLines @($Mesh -f "Knight") $Placeholders
Check "real type Knight without mesh: still bad" ($R.Bad.Count -eq 1 -and $R.Exempt.Count -eq 0) "bad $($R.Bad.Count) exempt $($R.Exempt.Count)"

# 3. a type whose name only starts like a provisional one (Abomination2, Abom) is not exempt
$R = Get-PreflightBadLines @(($Mesh -f "Abomination2"), ($Mesh -f "Abom")) $Placeholders
Check "name that only starts like a provisional one: still bad" ($R.Bad.Count -eq 2) "bad $($R.Bad.Count)"

# 4. every other warning / error is kept, with the provisional mesh warning mixed in
$R = Get-PreflightBadLines @(($Mesh -f "Abomination"), $Other, $Err, $Script, $Waitkey, $Engine, ($Mesh -f "TrollBrute")) $Placeholders
Check "other warnings and errors kept (3), waitkey and engine dropped" ($R.Bad.Count -eq 3) "bad $($R.Bad.Count)"
Check "both provisional types exempt" ($R.Exempt.Count -eq 2 -and (($R.Types | Sort-Object) -join ",") -eq "Abomination,TrollBrute") ("exempt $($R.Exempt.Count) types '" + (($R.Types | Sort-Object) -join ",") + "'")

# 5. no Placeholders.txt: nothing is exempt
$R = Get-PreflightBadLines @($Mesh -f "Abomination") (Join-Path ([IO.Path]::GetTempPath()) "no_such_placeholders.txt")
Check "no Placeholders.txt: nothing exempt" ($R.Bad.Count -eq 1 -and $R.Exempt.Count -eq 0) "bad $($R.Bad.Count)"

# 6. the real Placeholders.txt of this worktree lists Abomination
$Real = Join-Path $PSScriptRoot "..\..\Placeholders.txt"
if (Test-Path $Real) {
    $R = Get-PreflightBadLines @($Mesh -f "Abomination") $Real
    Check "real Placeholders.txt: Abomination exempt" ($R.Bad.Count -eq 0 -and $R.Exempt.Count -eq 1) "bad $($R.Bad.Count) exempt $($R.Exempt.Count)"
}

Remove-Item $Placeholders -Force -ErrorAction SilentlyContinue
if ($Failed -eq 0) { Write-Host "preflight_warnings_test : PASS"; exit 0 }
Write-Host "preflight_warnings_test : FAIL ($Failed case(s))"
exit 1
