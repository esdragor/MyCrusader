# machine_free_test.ps1 : test of machine_free.ps1 (prio:286, HALDIR-1915). No real build: fake ticket folders.
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\machine_free_test.ps1
# Exit code 0 = green, 1 = red. Prints PASS / FAIL per check.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$tool = Join-Path $here 'machine_free.ps1'
$tmp = Join-Path $env:TEMP ('machine_free_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmp | Out-Null
$failures = 0
function Check($ok, $msg) { if ($ok) { Write-Output "  PASS $msg" } else { Write-Output "  FAIL $msg"; $script:failures++ } }
function Invoke-Tool([string[]]$ToolArgs) {
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $tool @ToolArgs 2>&1 | ForEach-Object { "$_" }
    [pscustomobject]@{ Code = $LASTEXITCODE; Out = ($out -join "`n") }
}
function New-Queue($name) { $d = Join-Path $tmp $name; New-Item -ItemType Directory -Force $d | Out-Null; $d }
function New-Ticket($dir, $file, $worktree, $procId) {
    $json = '{"worktree":"' + $worktree + '","pid":' + $procId + ',"requested":"2026-12-19 19:00:00"}'
    Set-Content -Path (Join-Path $dir $file) -Value $json -Encoding ASCII
}
$alive = (Start-Process -FilePath 'powershell.exe' -ArgumentList '-NoProfile', '-Command', 'Start-Sleep -Seconds 60' -WindowStyle Hidden -PassThru)
$deadId = 0
$p = Start-Process -FilePath 'powershell.exe' -ArgumentList '-NoProfile', '-Command', 'exit 0' -WindowStyle Hidden -PassThru
$p.WaitForExit(); $deadId = $p.Id
try {
    Write-Output '[1] empty queue : FREE, exit 0'
    $q1 = New-Queue 'q1'
    $r = Invoke-Tool @('-QueueDir', $q1)
    Check ($r.Code -eq 0) "exit code 0 (got $($r.Code))"
    Check ($r.Out -match '^FREE\b') "first word is FREE (got: $($r.Out))"

    Write-Output '[2] a live ticket : BUSY, exit 1, the worktree is named'
    $q2 = New-Queue 'q2'
    New-Ticket $q2 'a.json' 'HeroesOfLiberty-Elrond' $alive.Id
    $r = Invoke-Tool @('-QueueDir', $q2)
    Check ($r.Code -eq 1) "exit code 1 (got $($r.Code))"
    Check ($r.Out -match '^BUSY\b' -and $r.Out -match 'HeroesOfLiberty-Elrond') "BUSY and the worktree named (got: $($r.Out))"
    Check ($r.Out -match '\b1 live\b') "counts 1 live ticket (got: $($r.Out))"

    Write-Output '[3] a ticket whose owner died, and a .gone file : ignored'
    $q3 = New-Queue 'q3'
    New-Ticket $q3 'dead.json' 'HeroesOfLiberty-Faramir' $deadId
    Set-Content -Path (Join-Path $q3 'old.json.gone') -Value '{"worktree":"x","pid":1}' -Encoding ASCII
    Set-Content -Path (Join-Path $q3 'broken.json') -Value 'not json' -Encoding ASCII
    $r = Invoke-Tool @('-QueueDir', $q3)
    Check ($r.Code -eq 0 -and $r.Out -match '^FREE\b') "dead owner, .gone and broken ticket do not count (got $($r.Code): $($r.Out))"

    Write-Output '[4] two tickets of the same worktree count once, -Max sets the threshold'
    $q4 = New-Queue 'q4'
    New-Ticket $q4 'a.json' 'HeroesOfLiberty-Elrond' $alive.Id
    New-Ticket $q4 'b.json' 'HeroesOfLiberty-Elrond' $alive.Id
    New-Ticket $q4 'c.json' 'HeroesOfLiberty-Sauron' $alive.Id
    $r = Invoke-Tool @('-QueueDir', $q4)
    Check ($r.Code -eq 1 -and $r.Out -match '\b2 live\b') "2 worktrees in the queue = BUSY with the default -Max 0 (got $($r.Code): $($r.Out))"
    $r = Invoke-Tool @('-QueueDir', $q4, '-Max', '2')
    Check ($r.Code -eq 0 -and $r.Out -match '^FREE\b') "-Max 2 : 2 live worktrees still FREE (got $($r.Code): $($r.Out))"
    $r = Invoke-Tool @('-QueueDir', $q4, '-Max', '1')
    Check ($r.Code -eq 1) "-Max 1 : 2 live worktrees is BUSY (got $($r.Code))"

    Write-Output '[5] missing folder = FREE (no queue, nothing to wait for)'
    $r = Invoke-Tool @('-QueueDir', (Join-Path $tmp 'nowhere'))
    Check ($r.Code -eq 0 -and $r.Out -match '^FREE\b') "missing folder : FREE (got $($r.Code): $($r.Out))"
}
finally {
    Stop-Process -Id $alive.Id -Force -ErrorAction SilentlyContinue
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
if ($failures -gt 0) { Write-Output "machine_free_test : $failures FAIL"; exit 1 }
Write-Output 'machine_free_test : all PASS'
exit 0
