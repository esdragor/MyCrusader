# ELROND-1925 (L68, D1115, D641): numbers for the walk round the melee of the LAST soldier to arrive, read from the journal of the scenarios
# melee_crowd / melee_crowd_gap08 / melee_crowd_gap04 (9 men at arms attack-move on 1 Hero; hol.Sanity.DumpUnit -3 logs units 1 to 16 at every step).
#   powershell -NoProfile -ExecutionPolicy Bypass -File <worktree>\Tools\Tests\melee_crowd_measure.ps1 -Name melee_crowd [-MaxPathRatio 1.5 -MaxTurnDegrees 360 -MaxReversals 0]
#   or -Log <journal path>. Exit code 0 = green, 1 = red (the walk round the melee goes past the thresholds), 2 = no data.
# Per unit of the player (id 1 to 9, left of x = -10000 at the start): from its first moving step to its first attacking step (at1): path (sum of the steps),
# net (start to arrival), the turn (headings taken every time the unit moved CourseSegmentCm = 40 cm from the last anchor, the sum of |heading change|, the
# computation of HOLSanityRules.cpp:66-92) and the reversals (a heading change of more than 90 degrees between two such segments = a walk back on its steps).
# The LAST arrived = the unit with the latest first attacking step (never attacking = the log's last step).
param(
    [string]$Name = '',
    [string]$Log = '',
    [double]$MaxPathRatio = 1.25,
    [double]$MaxTurnDegrees = 180,
    [int]$MaxReversals = 0,
    [double]$SegmentCm = 40
)
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (-not $Log) {
    if (-not $Name) { 'MeleeCrowd: give -Name <scenario> or -Log <journal>'; exit 2 }
    $Log = Join-Path $root "Saved_Tests\Logs\scenario_$Name.log"
}
if (-not (Test-Path -LiteralPath $Log)) { "MeleeCrowd: no journal at $Log"; exit 2 }
$re = 'SanityDump3 #(\d+) step (\d+) at \((-?\d+), (-?\d+)\) vel \((-?\d+), (-?\d+)\) ph (-?\d+) slot \((-?\d+), (-?\d+)\) ap(\d) at(\d)'
$rows = @{}
foreach ($line in [IO.File]::ReadLines($Log)) {
    if ($line.IndexOf('SanityDump3 #') -lt 0) { continue }
    $m = [regex]::Match($line, $re)
    if (-not $m.Success) { continue }
    $g = $m.Groups
    $id = [int]$g[1].Value
    if (-not $rows.ContainsKey($id)) { $rows[$id] = New-Object System.Collections.Generic.List[object] }
    $rows[$id].Add([pscustomobject]@{ Step = [int64]$g[2].Value; X = [double]$g[3].Value; Y = [double]$g[4].Value; VX = [double]$g[5].Value; VY = [double]$g[6].Value; At = [int]$g[11].Value })
}
if ($rows.Count -eq 0) { 'MeleeCrowd: no SanityDump3 line (the scenario must call hol.Sanity.DumpUnit -3)'; exit 2 }

# Seconds per simulation step: median of |displacement| / |velocity| over moving rows of any unit.
$ratios = New-Object System.Collections.Generic.List[double]
foreach ($id in $rows.Keys) {
    $r = $rows[$id]
    for ($i = 1; $i -lt $r.Count; $i += 7) {
        $sp = [math]::Sqrt($r[$i].VX * $r[$i].VX + $r[$i].VY * $r[$i].VY)
        $dd = [math]::Sqrt([math]::Pow($r[$i].X - $r[$i - 1].X, 2) + [math]::Pow($r[$i].Y - $r[$i - 1].Y, 2))
        $ds = $r[$i].Step - $r[$i - 1].Step
        if ($sp -gt 300 -and $ds -gt 0 -and $dd -gt 0) { $ratios.Add($dd / $sp / $ds) }
    }
}
$stepSeconds = 0.0
if ($ratios.Count -gt 0) { $sorted = $ratios | Sort-Object; $stepSeconds = [double]$sorted[[int]($sorted.Count / 2)] }

$results = @()
foreach ($id in ($rows.Keys | Sort-Object)) {
    $r = $rows[$id]
    if ($r[0].X -gt -10000) { continue }   # the Hero (enemy) and anything that does not start on the left
    $start = -1
    for ($i = 0; $i -lt $r.Count; $i++) { if ([math]::Abs($r[$i].VX) + [math]::Abs($r[$i].VY) -gt 50) { $start = $i; break } }
    if ($start -lt 0) { continue }
    $end = $r.Count - 1; $arrived = $false
    for ($i = $start; $i -lt $r.Count; $i++) { if ($r[$i].At -eq 1) { $end = $i; $arrived = $true; break } }
    $path = 0.0; $turn = 0.0; $rev = 0
    $ax = $r[$start].X; $ay = $r[$start].Y; $have = $false; $head = 0.0
    for ($i = $start + 1; $i -le $end; $i++) {
        $path += [math]::Sqrt([math]::Pow($r[$i].X - $r[$i - 1].X, 2) + [math]::Pow($r[$i].Y - $r[$i - 1].Y, 2))
        $dx = $r[$i].X - $ax; $dy = $r[$i].Y - $ay
        if ([math]::Sqrt($dx * $dx + $dy * $dy) -ge $SegmentCm) {
            $nh = [math]::Atan2($dy, $dx) * 180 / [math]::PI
            if ($have) {
                $d = [math]::Abs($nh - $head); if ($d -gt 180) { $d = 360 - $d }
                $turn += $d
                if ($d -gt 90) { $rev++ }
            }
            $head = $nh; $have = $true; $ax = $r[$i].X; $ay = $r[$i].Y
        }
    }
    $net = [math]::Sqrt([math]::Pow($r[$end].X - $r[$start].X, 2) + [math]::Pow($r[$end].Y - $r[$start].Y, 2))
    $ratio = if ($net -gt 0) { $path / $net } else { 0 }
    $results += [pscustomobject]@{ Id = $id; StartStep = $r[$start].Step; ArriveStep = $r[$end].Step; Arrived = $arrived; PathCm = [math]::Round($path); NetCm = [math]::Round($net); Ratio = [math]::Round($ratio, 2); TurnDeg = [math]::Round($turn); Reversals = $rev; WalkSeconds = [math]::Round(($r[$end].Step - $r[$start].Step) * $stepSeconds, 1) }
}
if ($results.Count -eq 0) { 'MeleeCrowd: no moving unit of the player in the journal'; exit 2 }
foreach ($x in ($results | Sort-Object ArriveStep)) {
    "MeleeCrowd: unit #{0} walked steps {1}-{2} ({3} s) arrived {4}: path {5} cm, net {6} cm, path/net {7}, turn {8} deg, reversals {9}" -f $x.Id, $x.StartStep, $x.ArriveStep, $x.WalkSeconds, $x.Arrived, $x.PathCm, $x.NetCm, $x.Ratio, $x.TurnDeg, $x.Reversals
}
$last = $results | Sort-Object @{ Expression = { if ($_.Arrived) { $_.ArriveStep } else { [int64]::MaxValue } } } | Select-Object -Last 1
"MeleeCrowd: LAST unit #{0} (arrived {1}) path {2} cm net {3} cm path/net {4} turn {5} deg reversals {6} ; step {7} s ; thresholds path/net <= {8}, turn <= {9} deg, reversals <= {10}" -f $last.Id, $last.Arrived, $last.PathCm, $last.NetCm, $last.Ratio, $last.TurnDeg, $last.Reversals, $stepSeconds, $MaxPathRatio, $MaxTurnDegrees, $MaxReversals
$red = @()
if ($last.Ratio -gt $MaxPathRatio) { $red += "path/net $($last.Ratio) > $MaxPathRatio" }
if ($last.TurnDeg -gt $MaxTurnDegrees) { $red += "turn $($last.TurnDeg) deg > $MaxTurnDegrees" }
if ($last.Reversals -gt $MaxReversals) { $red += "reversals $($last.Reversals) > $MaxReversals" }
if ($red.Count -gt 0) { 'MeleeCrowd: FAIL the last arrived walks round the melee: ' + ($red -join ' ; '); exit 1 }
'MeleeCrowd: OK'
exit 0
