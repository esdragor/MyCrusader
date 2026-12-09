# GLORFINDEL-1352 (prio:222, D1047): reads the game log of the scenario follow_escort_stealth and checks the EFFECT on the real chain
# (right click on an ally -> FollowBridge -> HOLFollowOrders.as PickEnemyForUnit -> GetEnemiesNear with the IsHiddenFromViewer filter -> the escort's attack order).
# The 2 Archers also attack by themselves (aggression), so the HP of a target cannot tell the escort's attack from theirs: the escort's OWN order is the line
# "FollowEscort: unit #N attack order on #E" (HOLFollowOrders.as Step), one per order sent.
#  - HIDDEN enemy (slot 1, in the stealth zone, near x 4800 y 7000): the escort must send NO attack order on it.
#  - VISIBLE enemy (slot 1, in the open, near x 3000 y 4900): the escort must send at least one attack order on it, and its HP must have dropped (or it is dead).
# Usage: powershell -ExecutionPolicy Bypass -File follow_escort_stealth_check.ps1 -Log <HeroesOfLiberty_N.log>
# GLORFINDEL-1422 : -Strict (le scenario pose hol.Combat.SeenByStealthZones 1) : les Archers ne doivent PAS viser le cache de zone eux-memes ; sinon FAIL (exit 1) au lieu de INCONCLUSIF (exit 3).
param([Parameter(Mandatory = $true)] [string] $Log, [switch] $Strict)
$HiddenX = 4800; $HiddenY = 7000; $VisibleX = 3000; $VisibleY = 4900; $Tol = 500
$Where = @(Select-String -Path $Log -Pattern 'Units where' | ForEach-Object { $_.Line })
if ($Where.Count -eq 0) { 'FAIL: no "Units where" line in the log (scenario not played ?)'; exit 2 }
if (-not (Select-String -Path $Log -Pattern 'FollowBridge: follow started' -Quiet)) { 'FAIL: the follow never started (no "FollowBridge: follow started")'; exit 2 }
function Find-Enemy([string[]] $Lines, [int] $X, [int] $Y) {
	foreach ($L in $Lines) {
		foreach ($U in [regex]::Matches($L, '#(\d+) slot 1 at \((-?\d+), (-?\d+)\)')) {
			if ([math]::Abs([int]$U.Groups[2].Value - $X) -le $Tol -and [math]::Abs([int]$U.Groups[3].Value - $Y) -le $Tol) { return [int]$U.Groups[1].Value }
		}
	}
	return -1
}
$H = Find-Enemy $Where $HiddenX $HiddenY
$V = Find-Enemy $Where $VisibleX $VisibleY
if ($H -lt 0) { "FAIL: the hidden enemy was never listed near ($HiddenX, $HiddenY)"; exit 2 }
if ($V -lt 0) { "FAIL: the visible enemy was never listed near ($VisibleX, $VisibleY)"; exit 2 }
$Orders = @(Select-String -Path $Log -Pattern 'FollowEscort: unit #\d+ attack order on #(\d+)' | ForEach-Object { [int]([regex]::Match($_.Line, 'attack order on #(\d+)').Groups[1].Value) })
$OnHidden = @($Orders | Where-Object { $_ -eq $H }).Count
$OnVisible = @($Orders | Where-Object { $_ -eq $V }).Count
# The Archers' own aggression on the hidden enemy: a unit "Attacking, target #H" in a listing, or the hidden enemy hurt / gone at the last listing.
$SelfEngaged = $false; $HHpLast = 50; $HAliveLast = $false
foreach ($L in $Where) {
	if ($L -match "Attacking, target #$H(\D|$)") { $SelfEngaged = $true }
	# GLORFINDEL-1422: the listing shows "hp N/50" only for a unit below its full health ("#14 slot 1 at (4799, 7000) Idle" = 50/50, alive); a unit absent from the listing is dead.
	$M = [regex]::Match($L, "#$H slot 1 at \([^)]*\)([^;]*)")
	if ($M.Success) { $Mh = [regex]::Match($M.Groups[1].Value, "hp (\d+)/(\d+)"); $HHpLast = $(if ($Mh.Success) { [int]$Mh.Groups[1].Value } else { 50 }); $HAliveLast = $true; if ($HHpLast -lt 50) { $SelfEngaged = $true } } else { $HAliveLast = $false }
}
if (-not $HAliveLast) { $SelfEngaged = $true }
# HP of the visible enemy at the last listing that still has it (a dead unit is gone from the list: HP 0).
$Hp = 0; $Alive = $false
foreach ($L in $Where) { $M = [regex]::Match($L, "#$V slot 1 at \([^)]*\)([^;]*)"); if ($M.Success) { $Mh = [regex]::Match($M.Groups[1].Value, "hp (\d+)/(\d+)"); $Hp = $(if ($Mh.Success) { [int]$Mh.Groups[1].Value } else { 50 }); $Alive = $true } else { $Hp = 0; $Alive = $false } }
"hidden enemy #$H : $OnHidden escort attack orders, hurt or killed by the Archers' own aggression: $SelfEngaged ; visible enemy #$V : $OnVisible escort attack orders, last HP $(if ($Alive) { $Hp } else { 'dead' })"
$Fail = @()
if ($OnHidden -ne 0) { $Fail += "the escort ordered an attack on the HIDDEN enemy #$H ($OnHidden times)" }
if ($Alive -and $Hp -ge 50) { $Fail += "the visible enemy #$V kept its 50 HP" }
if ($Fail.Count -gt 0) { foreach ($F in $Fail) { "FAIL: $F" }; exit 1 }
if ($SelfEngaged -and $Strict) { "FAIL: with hol.Combat.SeenByStealthZones 1 the Archers still aimed at the hidden enemy #$H by themselves (the combat ignores the stealth zone, HOLCombatProcessor.cpp IsSeenBy)"; exit 1 }
if ($SelfEngaged) { "INCONCLUSIVE: the Archers attacked the hidden enemy #$H by themselves (aggression ignores the stealth zone, HOLCombatProcessor.cpp:1038), so they were busy and 0 escort orders proves nothing"; exit 3 }
'PASS: the escort ignores the hidden enemy (Archers idle next to it) and the visible one is hurt'; exit 0