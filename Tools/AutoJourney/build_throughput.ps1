# build_throughput.ps1 : compares the global build throughput by number of builds in flight (prio:284, HALDIR-1915).
# Reads Docs\BuildQueue.csv (worktree,requested,compile_start,end,wait_s,duration_s,result,...). A build is "in flight" from
# `requested` to `end` (waiting in the queue + compiling) : that is the number of C++ agents that want the machine at once,
# which is what the ceiling of C++ agents (agent_rules.md rule 10) changes. Only PASS and FAIL rows count (ORPHAN and
# SUPERSEDED never finished a compile).
# Per level k (1, 2, ... Max, the last one meaning "Max or more") :
#   hours               = time spent with k builds in flight (idle time is left out)
#   builds              = builds that ended while k were in flight (themselves included)
#   builds_per_hour     = builds / hours      (the global throughput at that level)
#   mean_duration_s / mean_wait_s = means of the duration_s / wait_s columns for those builds
# `compile_overlap` = builds that started compiling before an earlier one had finished (0 = the queue runs one compile at a time).
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\build_throughput.ps1 [-Csv <file>] [-Day yyyy-MM-dd] [-Since yyyy-MM-dd] [-Max 3]
# Exit code : 0 = table printed, 2 = CSV missing or no build in the period.
param([string]$Csv, [string]$Day, [string]$Since, [int]$Max = 3)
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Csv) {
    $cands = @((Join-Path (Split-Path -Parent (Split-Path -Parent $here)) 'Docs\BuildQueue.csv'), 'C:\Users\baudo\Documents\MyCrusader\Docs\BuildQueue.csv')
    $Csv = $cands | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $Csv -or -not (Test-Path $Csv)) { Write-Output "build_throughput : CSV not found ($Csv)"; exit 2 }
if ($Max -lt 2) { $Max = 2 }

function ConvertTo-Time($s) {
    $t = [datetime]::MinValue
    if ([datetime]::TryParseExact("$s".Trim(), 'yyyy-MM-dd HH:mm:ss', $inv, [Globalization.DateTimeStyles]::None, [ref]$t)) { return $t }
    return $null
}

$builds = New-Object System.Collections.Generic.List[object]
foreach ($row in (Import-Csv -Path $Csv)) {
    if ($row.result -notin 'PASS', 'FAIL') { continue }
    $req = ConvertTo-Time $row.requested; $start = ConvertTo-Time $row.compile_start; $end = ConvertTo-Time $row.end
    if (-not $req -or -not $start -or -not $end -or $end -lt $req) { continue }
    if ($Day -and $end.ToString('yyyy-MM-dd') -ne $Day) { continue }
    if ($Since -and $end -lt [datetime]::Parse($Since, $inv)) { continue }
    $d = 0.0; $w = 0.0
    [void][double]::TryParse("$($row.duration_s)", [Globalization.NumberStyles]::Float, $inv, [ref]$d)
    [void][double]::TryParse("$($row.wait_s)", [Globalization.NumberStyles]::Float, $inv, [ref]$w)
    $builds.Add([pscustomobject]@{ Req = $req; Start = $start; End = $end; Dur = $d; Wait = $w })
}
if ($builds.Count -eq 0) { Write-Output "build_throughput : no build in the period (Day='$Day' Since='$Since', $Csv)"; exit 2 }

# Sweep over the instants where a build is asked (+1) or ends (-1) : time per level, and the level just before each end.
$ev = New-Object System.Collections.Generic.List[object]
foreach ($b in $builds) { $ev.Add([pscustomobject]@{ T = $b.Req; D = 1; B = $b }); $ev.Add([pscustomobject]@{ T = $b.End; D = -1; B = $b }) }
$sorted = $ev | Sort-Object T
$hours = @{}; $cnt = @{}; $sumDur = @{}; $sumWait = @{}
for ($k = 1; $k -le $Max; $k++) { $hours[$k] = 0.0; $cnt[$k] = 0; $sumDur[$k] = 0.0; $sumWait[$k] = 0.0 }
$cur = 0; $prev = $null; $i = 0; $n = $sorted.Count
while ($i -lt $n) {
    $t = $sorted[$i].T
    if ($prev -and $cur -gt 0) { $hours[[math]::Min($cur, $Max)] += ($t - $prev).TotalHours }
    $j = $i; $delta = 0; $levelBefore = $cur
    while ($j -lt $n -and $sorted[$j].T -eq $t) {
        $e = $sorted[$j]
        if ($e.D -lt 0) {
            $k = [math]::Min([math]::Max($levelBefore, 1), $Max)
            $cnt[$k]++; $sumDur[$k] += $e.B.Dur; $sumWait[$k] += $e.B.Wait
        }
        $delta += $e.D; $j++
    }
    $cur += $delta; $prev = $t; $i = $j
}

function Format-Num($x, $fmt) { if ($null -eq $x) { 'n/a' } else { $x.ToString($fmt, $inv) } }
function Get-LevelStat($k) {
    $h = $hours[$k]; $c = $cnt[$k]
    [pscustomobject]@{
        Hours = $h; Builds = $c
        Bph = $(if ($h -gt 0 -and $c -gt 0) { $c / $h } else { $null })
        Dur = $(if ($c -gt 0) { $sumDur[$k] / $c } else { $null })
        Wait = $(if ($c -gt 0) { $sumWait[$k] / $c } else { $null })
    }
}

# compile_overlap : builds whose compile started before the latest end seen so far
$ov = 0; $maxEnd = [datetime]::MinValue
foreach ($b in ($builds | Sort-Object Start)) { if ($b.Start -lt $maxEnd) { $ov++ }; if ($b.End -gt $maxEnd) { $maxEnd = $b.End } }

$first = ($builds | Sort-Object Req | Select-Object -First 1).Req.ToString('yyyy-MM-dd HH:mm')
$last = ($builds | Sort-Object End | Select-Object -Last 1).End.ToString('yyyy-MM-dd HH:mm')
Write-Output "source=$Csv period=$first..$last builds_total=$($builds.Count) compile_overlap=$ov"
$stats = @{}
for ($k = 1; $k -le $Max; $k++) {
    $s = Get-LevelStat $k; $stats[$k] = $s
    if ($s.Hours -le 0 -and $s.Builds -eq 0) { continue }
    $label = if ($k -eq $Max) { "$k+" } else { "$k" }
    Write-Output ("level=$label hours=$(Format-Num $s.Hours 'F2') builds=$($s.Builds) builds_per_hour=$(Format-Num $s.Bph 'F2') mean_duration_s=$(Format-Num $s.Dur 'F0') mean_wait_s=$(Format-Num $s.Wait 'F0')")
}
$a = $stats[2]; $c3 = $stats[$Max]
if ($Max -ne 3) { $c3 = $stats[3] }
$lab3 = if ($Max -eq 3) { '3+' } else { '3' }
Write-Output ("compare 2 vs ${lab3}: builds_per_hour $(Format-Num $a.Bph 'F2') vs $(Format-Num $c3.Bph 'F2') ; mean_duration_s $(Format-Num $a.Dur 'F0') vs $(Format-Num $c3.Dur 'F0') ; mean_wait_s $(Format-Num $a.Wait 'F0') vs $(Format-Num $c3.Wait 'F0')")
if ($ov -eq 0) { Write-Output 'note: compile phases never overlap (one compile at a time) : a higher ceiling of C++ agents lengthens the wait, it does not add compile throughput.' }
exit 0
