# GLORFINDEL-1330 (p219): reads the game log of the scenario patrol_gesture and checks the EFFECT of the real gesture (F, then a left click on the ground):
# the patrol started ("PatrolBridge: patrol started, 4 units") and, at the LAST "Units where" listing (about 26 s later, several legs done), no unit of the patrol
# stands Idle: a patrol never stops by itself. A unit idle short of the leg end (it stopped outside the arrive radius) was the bug seen at 13:32 (#1 idle 180 cm from B).
# Usage: powershell -ExecutionPolicy Bypass -File patrol_gesture_check.ps1 -Log <scenario_patrol_gesture.log>   (exit 0 PASS, 1 FAIL, 2 scenario not played)
param([Parameter(Mandatory = $true)] [string] $Log)
if (-not (Select-String -Path $Log -Pattern 'Grid: armed mode 104' -Quiet)) { 'FAIL: the key F did not arm mode 104'; exit 2 }
if (-not (Select-String -Path $Log -Pattern 'PatrolBridge: patrol started, 4 units' -Quiet)) { 'FAIL: the click did not start the patrol of the 4 units'; exit 2 }
$Where = @(Select-String -Path $Log -Pattern 'Units where' | ForEach-Object { $_.Line })
if ($Where.Count -lt 4) { "FAIL: expected 4 'Units where' listings, found $($Where.Count) (scenario not played to the end ?)"; exit 2 }
$Last = $Where[-1]
$Idle = @([regex]::Matches($Last, '#(\d+) slot 0 at \((-?\d+), (-?\d+)\) Idle') | ForEach-Object { "#$($_.Groups[1].Value) at ($($_.Groups[2].Value), $($_.Groups[3].Value))" })
if ($Idle.Count -gt 0) { "FAIL: patrol stopped for $($Idle.Count) unit(s) at the last listing: $($Idle -join '; ')"; exit 1 }
'PASS: the patrol started by the real gesture is still walking at the last listing (no unit idle)'
exit 0
