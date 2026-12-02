# GLORFINDEL-2230: reads the game logs of the scenarios necro_curse_walk, necro_curse_hit and necro_curse_hit_control and checks the REAL effects of the Necromancer's curse
# (key X -> ServerCastUnitAbility -> CastNecroCurseNow): the walk slow (D964, -30 %) and the damage malus (-20 %).
# Walk: the enemy Spearman is the last slot-1 unit of each "Units where" line (the lines are one game second apart); a step is IN when both its ends are inside the zone
# (centre -12430, radius 800 at y ~ 150: x -13216..-11644), OUT when both are outside. Ratio = mean IN step / median OUT step ; PASS when <= 0.80 (the rule gives 0.70).
# Hit: the Necromancer's hp in the six "HUD report" lines of necro_curse_hit (cursed) and necro_curse_hit_control (not): PASS when the cursed run lost <= 90 % of the control's loss (the rule gives 80 %).
# Usage: powershell -ExecutionPolicy Bypass -File necro_curse_check.ps1 -Mode walk -Log <log>
#        powershell -ExecutionPolicy Bypass -File necro_curse_check.ps1 -Mode hit -Log <cursed log> -ControlLog <control log>
param([Parameter(Mandatory = $true)] [ValidateSet('walk', 'hit')] [string] $Mode, [Parameter(Mandatory = $true)] [string] $Log, [string] $ControlLog = '')
function Get-Hp([string] $Path) {
	$Hp = @()
	foreach ($Line in (Select-String -Path $Path -Pattern 'HUD report' | ForEach-Object { $_.Line })) {
		$M = [regex]::Match($Line, 'selection Necromancer \(own\), hp ([0-9.]+)/')
		if ($M.Success) { $Hp += [double]$M.Groups[1].Value }
	}
	return $Hp
}
if ($Mode -eq 'walk') {
	$ZoneMinX = -13216; $ZoneMaxX = -11644
	$Xs = @()
	foreach ($Line in (Select-String -Path $Log -Pattern 'Units where' | ForEach-Object { $_.Line })) {
		$M = [regex]::Matches($Line, '#(\d+) slot 1 at \((-?\d+), (-?\d+)\) (\w+)')
		foreach ($U in $M) { $X = [int]$U.Groups[2].Value; if ($X -ge -14500 -and $X -le -8500) { $Xs += $X; break } }
	}
	$In = @(); $Out = @()
	for ($i = 1; $i -lt $Xs.Count; ++$i) {
		$A = $Xs[$i - 1]; $B = $Xs[$i]; $Step = $B - $A
		if ($Step -le 100) { continue }
		$AIn = ($A -ge $ZoneMinX -and $A -le $ZoneMaxX); $BIn = ($B -ge $ZoneMinX -and $B -le $ZoneMaxX)
		if ($AIn -and $BIn) { $In += $Step } elseif (-not $AIn -and -not $BIn -and ($A -lt $ZoneMinX -and $B -lt $ZoneMinX -or $A -gt $ZoneMaxX -and $B -gt $ZoneMaxX)) { $Out += $Step }
	}
	if ($In.Count -eq 0 -or $Out.Count -eq 0) { "FAIL: no full IN step ($($In.Count)) or OUT step ($($Out.Count)) in $($Xs.Count) readings"; exit 2 }
	$MeanIn = ($In | Measure-Object -Average).Average; $Sorted = @($Out | Sort-Object); $MeanOut = $Sorted[[int][math]::Floor($Sorted.Count / 2)] # median: the last OUT step (arrival at the goal) is short
	$Ratio = [math]::Round($MeanIn / $MeanOut, 2)
	"IN steps: $($In -join ', ') ; OUT steps: $($Out -join ', ') ; ratio $Ratio"
	if ($Ratio -le 0.80) { "PASS: the cursed enemy walks at $([int]($Ratio * 100)) % in the zone"; exit 0 } else { "FAIL: the cursed enemy walks at $([int]($Ratio * 100)) % in the zone (expected ~70 %)"; exit 1 }
}
$Cursed = Get-Hp $Log
$Control = Get-Hp $ControlLog
if ($Cursed.Count -lt 3 -or $Control.Count -lt 3) { "FAIL: hp readings $($Cursed.Count) / $($Control.Count)"; exit 2 }
$LossCursed = $Cursed[0] - $Cursed[$Cursed.Count - 1]; $LossControl = $Control[0] - $Control[$Control.Count - 1]
$Ratio = if ($LossControl -gt 0) { [math]::Round($LossCursed / $LossControl, 2) } else { 9 }
"hp cursed $($Cursed -join ', ') (lost $LossCursed) ; hp control $($Control -join ', ') (lost $LossControl) ; ratio $Ratio"
if ($Ratio -le 0.90) { "PASS: the cursed Spearman deals $([int]($Ratio * 100)) % of the control's damage"; exit 0 } else { "FAIL: the cursed Spearman deals $([int]($Ratio * 100)) % of the control's damage (expected ~80 %)"; exit 1 }
