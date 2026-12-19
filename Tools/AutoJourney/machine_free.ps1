# machine_free.ps1 : says whether the build queue is free, so a C++ agent can build before its report (prio:286, HALDIR-1915).
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\machine_free.ps1 [-QueueDir <dir>] [-Max <n>]
# Reads the tickets of Tools\build.ps1 (<main copy>\Docs\BuildQueue.state\*.json) like session_gate.ps1 -Phase Launch does :
# a ticket is alive when its owner process (pid, and pidStart when given) is running ; dead owners, *.gone and unreadable
# tickets do not count ; several tickets of one worktree count once.
# Prints ONE line : "FREE (...)" exit 0, or "BUSY: N live worktree(s) in the build queue (names), max M" exit 1.
# -Max n : the queue is still FREE with up to n live worktrees (default 0 : any live ticket = BUSY). A missing folder = FREE.
# Test : Tools\AutoJourney\machine_free_test.ps1 (fake ticket folders, no build).
param([string]$QueueDir = 'C:\Users\baudo\Documents\MyCrusader\Docs\BuildQueue.state', [int]$Max = 0)
$ErrorActionPreference = 'Continue'
$live = @{}
foreach ($f in @(Get-ChildItem -LiteralPath $QueueDir -Filter '*.json' -ErrorAction SilentlyContinue)) {
    try {
        $t = Get-Content -LiteralPath $f.FullName -Raw | ConvertFrom-Json
        if (-not $t.worktree -or -not $t.pid) { continue }
        $ok = $false
        try {
            $p = Get-Process -Id ([int]$t.pid) -ErrorAction Stop
            $ok = (-not $t.pidStart) -or ([math]::Abs($p.StartTime.Ticks - [int64]$t.pidStart) -lt 20000000)
        } catch { }
        if ($ok) { $live[[string]$t.worktree] = $true }
    } catch { }
}
$names = @($live.Keys | Sort-Object)
if ($names.Count -gt $Max) {
    Write-Output ("BUSY: {0} live worktree(s) in the build queue ({1}), max {2}" -f $names.Count, ($names -join ', '), $Max)
    exit 1
}
Write-Output ("FREE ({0} live worktree(s) in the build queue, max {1})" -f $names.Count, $Max)
exit 0
