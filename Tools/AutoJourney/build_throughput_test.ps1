# build_throughput_test.ps1 : test of build_throughput.ps1 (prio:284, HALDIR-1915). No real build: a synthetic BuildQueue.csv.
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\build_throughput_test.ps1
# Exit code 0 = green, 1 = red. Prints PASS / FAIL per check.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$tool = Join-Path $here 'build_throughput.ps1'
$tmp = Join-Path $env:TEMP ('build_throughput_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmp | Out-Null
$failures = 0
function Check($ok, $msg) { if ($ok) { Write-Output "  PASS $msg" } else { Write-Output "  FAIL $msg"; $script:failures++ } }
function Invoke-Tool([string[]]$ToolArgs) {
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $tool @ToolArgs 2>&1 | ForEach-Object { "$_" }
    [pscustomobject]@{ Code = $LASTEXITCODE; Out = ($out -join "`n") }
}

# Fixture (same columns as Docs\BuildQueue.csv). In flight = requested .. end.
#  A : asked 10:00:00, compiled 10:00:00 - 10:10:00 (600 s)
#  B : asked 10:05:00, waited behind A, compiled 10:10:00 - 10:20:00 (600 s, waited 300 s)
#  C : asked 11:00:00, compiled 11:00:00 - 11:05:00 (300 s), alone
#  X : an ORPHAN row 09:00 - 12:00 that must be ignored (it would cover everything)
#  D : another day (2026-01-02), a FAIL, alone: only counted without -Day
# Time at 1 in flight : 10:00-10:05 (300) + 10:10-10:20 (600) + 11:00-11:05 (300) = 1200 s ; at 2 : 10:05-10:10 = 300 s.
# Completions : A ends with 2 in flight, B and C end alone => level 1 : 2 builds in 1/3 h = 6.00 per hour ; level 2 : 1 build in 1/12 h = 12.00 per hour.
$csv = Join-Path $tmp 'BuildQueue.csv'
$lines = @(
    'worktree,requested,compile_start,end,wait_s,duration_s,result,waited_behind,priority,load',
    'wtA,2026-01-01 10:00:00,2026-01-01 10:00:00,2026-01-01 10:10:00,0,600,PASS,"",normal,"vm 40 GB; actions 20"',
    'wtB,2026-01-01 10:05:00,2026-01-01 10:10:00,2026-01-01 10:20:00,300,600,PASS,"wtA",normal,"vm 40 GB; actions 20"',
    'wtC,2026-01-01 11:00:00,2026-01-01 11:00:00,2026-01-01 11:05:00,0,300,PASS,"",normal,"vm 40 GB; actions 20"',
    'wtX,2026-01-01 09:00:00,2026-01-01 09:00:00,2026-01-01 12:00:00,0,10800,ORPHAN,"",normal,""',
    'wtD,2026-01-02 08:00:00,2026-01-02 08:00:00,2026-01-02 08:01:00,0,60,FAIL,"",normal,""'
)
Set-Content -Path $csv -Value $lines -Encoding ASCII

Write-Output '[1] -Day : per-level table from the synthetic queue'
$r = Invoke-Tool @('-Csv', $csv, '-Day', '2026-01-01')
Check ($r.Code -eq 0) "exit code 0 (got $($r.Code))"
$l1 = ($r.Out -split "`n" | Where-Object { $_ -match '^level=1\b' } | Select-Object -First 1)
$l2 = ($r.Out -split "`n" | Where-Object { $_ -match '^level=2\b' } | Select-Object -First 1)
Check ($l1 -match 'builds=2\b') "level 1 has 2 completions (got: $l1)"
Check ($l1 -match 'builds_per_hour=6\.00\b') "level 1 : 6.00 builds per hour (got: $l1)"
Check ($l1 -match 'mean_duration_s=450\b') "level 1 : mean duration 450 s (got: $l1)"
Check ($l1 -match 'mean_wait_s=150\b') "level 1 : mean wait 150 s (got: $l1)"
Check ($l2 -match 'builds=1\b' -and $l2 -match 'builds_per_hour=12\.00\b') "level 2 : 1 completion, 12.00 builds per hour (got: $l2)"
Check ($l2 -match 'mean_duration_s=600\b') "level 2 : mean duration 600 s (got: $l2)"
Check ($r.Out -notmatch 'level=3') 'no level 3 line when no time was spent with 3 in flight'

Write-Output '[2] the ORPHAN row and the other day are ignored'
Check ($r.Out -match 'builds_total=3\b') "3 PASS/FAIL builds counted for the day, ORPHAN and 2026-01-02 left out (got: $(($r.Out -split "`n" | Where-Object { $_ -match 'builds_total' }) -join ' | '))"
$r2 = Invoke-Tool @('-Csv', $csv)
Check ($r2.Out -match 'builds_total=4\b') "without -Day the FAIL of the other day counts too (4)"

Write-Output '[3] compile phases never overlap : said on a line of its own'
Check ($r.Out -match 'compile_overlap=0\b') "compile_overlap=0 (the queue runs one compile at a time) (got: $(($r.Out -split "`n" | Where-Object { $_ -match 'compile_overlap' }) -join ' | '))"

Write-Output '[4] the 2 against 3 comparison line'
$cmp = ($r.Out -split "`n" | Where-Object { $_ -match '^compare\b' } | Select-Object -First 1)
Check ($cmp -match '2 vs 3\+') "compare line names the two groups (got: $cmp)"
Check ($cmp -match '12\.00' -and $cmp -match 'n/a') "level 2 = 12.00 builds per hour, level 3+ = n/a (no data) (got: $cmp)"

Write-Output '[5] errors'
$r3 = Invoke-Tool @('-Csv', (Join-Path $tmp 'missing.csv'))
Check ($r3.Code -eq 2) "missing CSV : exit code 2 (got $($r3.Code))"
$r4 = Invoke-Tool @('-Csv', $csv, '-Day', '2030-01-01')
Check ($r4.Code -eq 2 -and $r4.Out -match 'no build') "no row for the day : exit code 2 and 'no build' (got $($r4.Code))"

Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
if ($failures -gt 0) { Write-Output "build_throughput_test : $failures FAIL"; exit 1 }
Write-Output 'build_throughput_test : all PASS'
exit 0
