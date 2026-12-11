# CELEBORN-1421: reads the game log of the scenario wall_gate_camps (play.ps1 wall_gate_camps -Hidden -Root <worktree>, journal Saved\Logs\HeroesOfLiberty.log)
# and checks the EFFECT of the palisade gate per camp (rule HOLWallLine::GatePassesUnit): the scenario logs four `Units report` lines (the last four of the journal) :
#   1 : owner Peasant spawned at the west (x -19000)      2 : 10 s after its move east : the owner's Peasant is past the wall (x > -18000)
#   3 : 4 s after the teammate's move                      4 : 4 s after the enemy's move
# Each camp's Peasant is the one of the highest unit id of its slot in its line. Wall at x -18000: the teammate (report 3) and the enemy (report 4)
# are still west of it (x < -18000) after 4 s: they walk round the north end (~7400 cm at 800 cm/s, ~9 s), they do not cut through the gate or its middle.
# Usage: powershell -ExecutionPolicy Bypass -File wall_gate_camps_check.ps1 -Log <HeroesOfLiberty.log>   (exit 0 PASS, 1 FAIL, 2 not enough reports)
param([Parameter(Mandatory = $true)] [string] $Log)
$WallX = -18000
$Reports = @(Select-String -Path $Log -Pattern 'Units report: \d+ units:' | ForEach-Object { $_.Line } | Select-Object -Last 4)
if ($Reports.Count -lt 4) { "FAIL: $($Reports.Count) Units report line(s) in $Log, expected 4 (did the scenario finish?)"; exit 2 }
function Get-CampUnit([string] $Line, [int] $Slot) {
	$Best = $null
	foreach ($M in [regex]::Matches($Line, '#(\d+) Peasant slot (\d+) at \((-?\d+), (-?\d+)')) {
		if ([int]$M.Groups[2].Value -ne $Slot) { continue }
		# the AI players' own peasants work at their bases (slot 1 x > 11000, slot 2 y < -9000): the scenario's three live in the west arena
		if ([int]$M.Groups[3].Value -ge -10000 -or [math]::Abs([int]$M.Groups[4].Value) -ge 6000) { continue }
		if ($null -eq $Best -or [int]$M.Groups[1].Value -gt $Best.Id) { $Best = [pscustomobject]@{ Id = [int]$M.Groups[1].Value; X = [int]$M.Groups[3].Value; Y = [int]$M.Groups[4].Value } }
	}
	return $Best
}
$Owner = Get-CampUnit $Reports[1] 0
$Ally = Get-CampUnit $Reports[2] 2
$Enemy = Get-CampUnit $Reports[3] 1
$Fails = 0
foreach ($Row in @(@('owner (slot 0), 10 s', $Owner, $true), @('teammate (slot 2), 4 s', $Ally, $false), @('enemy (slot 1), 4 s', $Enemy, $false))) {
	$Unit = $Row[1]
	if ($null -eq $Unit) { "FAIL: $($Row[0]): no Peasant in the line"; $Fails++; continue }
	$East = $Unit.X -gt $WallX
	$Ok = ($East -eq $Row[2])
	"$(if ($Ok) { 'ok  ' } else { 'FAIL' }) $($Row[0]): Peasant #$($Unit.Id) at ($($Unit.X), $($Unit.Y)) : $(if ($East) { 'east' } else { 'west' }) of the wall (expected $(if ($Row[2]) { 'east' } else { 'west' }))"
	if (-not $Ok) { $Fails++ }
}
if ($Fails -eq 0) { "PASS: wall_gate_camps (the owner passes, the teammate and the enemy do not)"; exit 0 }
"FAIL: wall_gate_camps ($Fails camp(s) wrong)"; exit 1
