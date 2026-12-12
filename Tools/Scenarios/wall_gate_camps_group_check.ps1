# CELEBORN-1447: reads the game log of the scenario wall_gate_camps_group (play.ps1 wall_gate_camps_group -Hidden -Root <worktree>, journal Saved\Logs\HeroesOfLiberty.log)
# and checks the EFFECT of the palisade gate on GROUPS (block march) per camp (rule HOLWallLine::GatePassesUnit): the scenario logs three last `Units report` lines :
#   1 : 10 s after the owner group's move east (its Peasants are past the wall, x > -18000)
#   2 : 4 s after the enemy group's move       3 : 4 s after the teammate group's move
# Every Peasant of the camp in the west arena counts (10 of them, spawned at x -19000 +- 600): the enemy's and the teammate's must all still be west of the wall (x < -18000).
# Usage: powershell -ExecutionPolicy Bypass -File wall_gate_camps_group_check.ps1 -Log <HeroesOfLiberty.log>   (exit 0 PASS, 1 FAIL, 2 not enough reports)
param([Parameter(Mandatory = $true)] [string] $Log)
$WallX = -18000
$WallHalfLength = 3000   # the wall runs from y -3000 to y 3000 (hol.Wall.PlaceLine Palisade -18000 -3000 -18000 3000)
$Reports = @(Select-String -Path $Log -Pattern 'Units report: \d+ units:' | ForEach-Object { $_.Line } | Select-Object -Last 3)
if ($Reports.Count -lt 3) { "FAIL: $($Reports.Count) Units report line(s) in $Log, expected 3 (did the scenario finish?)"; exit 2 }
function Get-CampUnits([string] $Line, [int] $Slot) {
	$Found = @()
	foreach ($M in [regex]::Matches($Line, '#(\d+) Peasant slot (\d+) at \((-?\d+), (-?\d+)')) {
		if ([int]$M.Groups[2].Value -ne $Slot) { continue }
		# the AI players' own peasants work at their bases (slot 1 x > 11000, slot 2 y < -9000): the scenario's groups live in the west arena
		if ([int]$M.Groups[3].Value -ge -10000 -or [math]::Abs([int]$M.Groups[4].Value) -ge 6000) { continue }
		$Found += [pscustomobject]@{ Id = [int]$M.Groups[1].Value; X = [int]$M.Groups[3].Value; Y = [int]$M.Groups[4].Value }
	}
	return $Found
}
$Fails = 0
foreach ($Row in @(@('owner group (slot 0), 10 s', $Reports[0], 0, $true), @('enemy group (slot 1), 4 s', $Reports[1], 1, $false), @('teammate group (slot 2), 4 s', $Reports[2], 2, $false))) {
	$Units = @(Get-CampUnits $Row[1] $Row[2])
	if ($Units.Count -lt 10) { "FAIL: $($Row[0]): only $($Units.Count) Peasant(s) in the arena, expected the group of 10 (the owner has 1 more for the selection)"; $Fails++; continue }
	$Group = @($Units | Sort-Object Id | Select-Object -Last 10)
	# CELEBORN-1717: only a Peasant east of the wall INSIDE its y band crossed the wall line (through the gate = the rule); one east of the wall's end (|y| >= $WallHalfLength) went AROUND the 60 m wall, which is legitimate
	$East = @($Group | Where-Object { $_.X -gt $WallX -and [math]::Abs($_.Y) -lt $WallHalfLength })
	$Around = @($Group | Where-Object { $_.X -gt $WallX -and [math]::Abs($_.Y) -ge $WallHalfLength })
	# owner: the group passes (most of it east); enemy and teammate: nobody east
	$Ok = if ($Row[3]) { $East.Count -ge 8 } else { $East.Count -eq 0 }
	"$(if ($Ok) { 'ok  ' } else { 'FAIL' }) $($Row[0]): $($East.Count) of $($Group.Count) Peasants east of the wall inside its y band (expected $(if ($Row[3]) { '>= 8' } else { '0' })); east: $(($East | ForEach-Object { "#$($_.Id)($($_.X),$($_.Y))" }) -join ' ')$(if ($Around.Count -gt 0) { "; around the wall's end (not counted): $(($Around | ForEach-Object { "#$($_.Id)($($_.X),$($_.Y))" }) -join ' ')" })"
	if (-not $Ok) { $Fails++ }
}
if ($Fails -eq 0) { "PASS: wall_gate_camps_group (the owner's group passes, the teammate's and the enemy's do not)"; exit 0 }
"FAIL: wall_gate_camps_group ($Fails camp(s) wrong)"; exit 1
