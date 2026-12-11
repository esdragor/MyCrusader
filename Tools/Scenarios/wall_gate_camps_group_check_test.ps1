# CELEBORN-1717: self-test of wall_gate_camps_group_check.ps1 on synthetic `Units report` lines (no game launched).
# Case A (real run of 2026-12-11 16:50): a Peasant of the teammate's group east of the wall but BELOW the south end of the wall (y -3275 < -3000)
#   went AROUND the wall (legitimate detour, not through the gate) : the check must PASS.
# Case B: a Peasant of the teammate's group east of the wall INSIDE the wall's y band (y 100) crossed the wall line : the check must FAIL.
# Usage: powershell -ExecutionPolicy Bypass -File wall_gate_camps_group_check_test.ps1   (exit 0 all cases as expected, 1 otherwise)
$Check = Join-Path $PSScriptRoot 'wall_gate_camps_group_check.ps1'
function New-Report([int] $Slot, [int] $FirstId, $Positions) {
	# the owner has 1 extra Peasant (#1) for the selection, as in the scenario; the group is the 10 last ids of the slot
	$Parts = @()
	$Id = $FirstId
	foreach ($P in $Positions) { $Parts += "#$Id Peasant slot $Slot at ($($P[0]), $($P[1]), 10) LOD 1 visibility 0, representation 2, Moving"; $Id++ }
	return "[2026.12.11-16.50.00:000][1]LogHOLSimulation: Display: Units report: $($Parts.Count) units: " + ($Parts -join '; ')
}
function Get-Group([int] $Slot, [int] $FirstId, $Last) {
	$G = @(); for ($i = 0; $i -lt 9; $i++) { $G += , @((-18700 + 40 * $i), (-300 + 60 * $i)) }
	return $G + , $Last
}
function Invoke-Case([string] $Name, $TeamLast, [int] $ExpectedExit) {
	$Owner = @(); for ($i = 0; $i -lt 10; $i++) { $Owner += , @((-17600 + 20 * $i), (-300 + 70 * $i)) }
	$Lines = @(
		(New-Report 0 22 $Owner),
		(New-Report 1 40 (Get-Group 1 40 @(-18500, 200))),
		(New-Report 2 50 (Get-Group 2 50 $TeamLast)))
	$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) "wall_gate_camps_group_check_test_$Name.log"
	Set-Content -Path $Tmp -Value $Lines -Encoding utf8
	$Out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Check -Log $Tmp
	$Code = $LASTEXITCODE
	Remove-Item $Tmp -ErrorAction SilentlyContinue
	$Ok = ($Code -eq $ExpectedExit)
	Write-Host "$(if ($Ok) { 'ok  ' } else { 'FAIL' }) case $Name : exit $Code (expected $ExpectedExit)"
	if (-not $Ok) { $Out | ForEach-Object { Write-Host "      $_" } }
	return [bool] $Ok
}
$A = Invoke-Case 'A_detour_around_the_south_end' @(-17910, -3275) 0
$B = Invoke-Case 'B_crossed_inside_the_wall_band' @(-17910, 100) 1
if ($A -and $B) { 'PASS: wall_gate_camps_group_check_test'; exit 0 }
'FAIL: wall_gate_camps_group_check_test'; exit 1
