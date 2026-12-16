# Test of the build queue of Tools\build.ps1 (one build at a time, one waiting build per copy, orphans, -Priority merge, CSV).
# Uses a private queue directory + CSV in %TEMP% and a fake build (-FakeBuild, a sleep) in place of UnrealBuildTool: it
# never touches the real queue and never starts UBT, so it can run while other copies compile.
# Run: powershell -ExecutionPolicy Bypass -File <copy>\Tools\Tests\build_queue_test.ps1 [-Only b|c|d|e|m|t|s]
# Prints PASS/FAIL per check, a final "build_queue_test : PASS|FAIL"; exit code 0 / 1 ; unknown -Only: exit 2.
# 2026-11-14 (FARAMIR-1114b, build_queue_output_test.ps1): every line goes through Write-Output (stdout), not Write-Host: a caller that
# captured the output (`$o = & build_queue_test.ps1`, `| Out-String`) got an EMPTY result; an unknown -Only ran nothing and printed PASS.
param([string] $Only = "", [string] $BuildScript = "")
$ErrorActionPreference = "Stop"
$Parts = @('b', 'c', 'd', 'e', 'm', 't', 's', 'p')
if ($Only -and $Parts -notcontains $Only) { Write-Output ("build_queue_test : unknown part -Only '{0}' (parts: {1})" -f $Only, ($Parts -join ' ')); exit 2 }
$Repo = (Resolve-Path "$PSScriptRoot\..\..").Path
$Build = if ($BuildScript) { $BuildScript } else { Join-Path $Repo "Tools\build.ps1" }
$Tmp = Join-Path $env:TEMP ("hol_bq_test_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $Tmp | Out-Null
$env:HOL_BUILD_POLL_SECONDS = "1"
$env:HOL_BUILD_MIN_FREE_VM_GB = "0"   # L12-1c: the queue cases never wait for memory (case [m] raises the floor itself)
$Failures = 0
function Check($Condition, $Message) {
    if ($Condition) { Write-Output "  PASS $Message" } else { Write-Output "  FAIL $Message"; $script:Failures++ }
}
# fake copies: a folder with the real .uproject
foreach ($N in 'A', 'B', 'C', 'D', 'E', 'G', 'W', 'X', 'Y', 'Z') {
    New-Item -ItemType Directory -Force (Join-Path $Tmp "wt_$N") | Out-Null
    Copy-Item (Join-Path $Repo "HeroesOfLiberty.uproject") (Join-Path $Tmp "wt_$N")
}
# HOL_FAKE_GATE (a file path): the fake build also waits until that file exists, so a scenario holds the slot as long as it
# needs instead of racing a fixed sleep against the slow start of each build.ps1 (Get-CimInstance ~2 s per start).
# HOL_FAKE_ACTIONS (a number N): the fake build prints UnrealBuildTool's action lines "[1/N] Compile ..." .. "[N/N] ..." (L91 B).
Remove-Item Env:HOL_FAKE_ACTIONS -ErrorAction SilentlyContinue
Set-Content (Join-Path $Tmp "fake.ps1") 'if ($env:HOL_FAKE_ACTIONS) { $N = [int]$env:HOL_FAKE_ACTIONS; 1..$N | ForEach-Object { "[$_/$N] Compile [x64] Fake$_.cpp" } }; Start-Sleep -Seconds ([int]$env:HOL_FAKE_SECONDS); if ($env:HOL_FAKE_GATE) { $G = $env:HOL_FAKE_GATE; $End = (Get-Date).AddSeconds(120); while (-not (Test-Path $G) -and (Get-Date) -lt $End) { Start-Sleep -Milliseconds 300 } }; "fake build done"; exit 0'
$Fake = Join-Path $Tmp "fake.ps1"

function New-Scenario($Name) {
    $S = @{ Dir = Join-Path $Tmp "state_$Name"; Csv = Join-Path $Tmp "q_$Name.csv"; Procs = @{} }
    $S
}
function Arguments($S, $Name, $Extra) {
    @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$Build`"", '-Root', "`"$(Join-Path $Tmp "wt_$Name")`"",
      '-QueueDir', "`"$($S.Dir)`"", '-CsvPath', "`"$($S.Csv)`"", '-FakeBuild', "`"$Fake`"") + $Extra
}
function Launch($S, $Name, $Seconds, $Extra = @(), $Key = $Name) {
    $env:HOL_FAKE_SECONDS = "$Seconds"
    $Out = Join-Path $Tmp "out_$($S.Dir | Split-Path -Leaf)_$Key.txt"
    $P = Start-Process powershell -ArgumentList (Arguments $S $Name $Extra) -PassThru -WindowStyle Hidden -RedirectStandardOutput $Out
    $P.Handle | Out-Null   # keeps the exit code readable
    $S.Procs[$Key] = @{ Proc = $P; Out = $Out }
}
function Tickets($S) {
    @(Get-ChildItem $S.Dir -Filter "*.json" -ErrorAction SilentlyContinue | ForEach-Object { Get-Content $_.FullName -Raw | ConvertFrom-Json })
}
function Wait-Until($Condition, $Seconds = 40) {
    $End = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $End) { if (& $Condition) { return $true }; Start-Sleep -Milliseconds 400 }
    $false
}
function Wait-Exit($S, $Key, $Seconds = 90) {
    $P = $S.Procs[$Key].Proc
    if (-not $P.WaitForExit($Seconds * 1000)) { return $null }
    $P.ExitCode
}
function Rows($S) { if (Test-Path $S.Csv) { @(Import-Csv $S.Csv) } else { @() } }
function Out-Text($S, $Key) { if (Test-Path $S.Procs[$Key].Out) { Get-Content $S.Procs[$Key].Out -Raw } else { "" } }

if (-not $Only -or $Only -eq 'b') {
    Write-Output "[b] one waiting build per copy"
    $S = New-Scenario b
    Launch $S 'A' 16
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq 'wt_A' -and $_.state -eq 'compiling' }).Count -eq 1 }) "A holds the slot (compiling)"
    Launch $S 'B' 3 @() 'B1'
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq 'wt_B' }).Count -eq 1 }) "B1 waits in the queue"
    Launch $S 'B' 3 @() 'B2'
    Launch $S 'C' 3
    Check ((Wait-Exit $S 'B1' 30) -eq 3) "B1 (replaced) exits with code 3"
    Check ((Out-Text $S 'B1') -match 'superseded by a newer build of the same copy') "B1 says superseded by a newer build of the same copy"
    Check (@(Tickets $S | Where-Object { $_.worktree -eq 'wt_B' }).Count -eq 1) "only one wt_B ticket left in the queue"
    $Codes = @('A', 'B2', 'C' | ForEach-Object { Wait-Exit $S $_ })
    Check (($Codes -join ',') -eq '0,0,0') "A, B2, C finish PASS (exit 0), got: $($Codes -join ',')"
    $R = Rows $S
    Check (@($R | Where-Object { $_.worktree -eq 'wt_B' -and $_.result -eq 'SUPERSEDED' }).Count -eq 1) "CSV: one SUPERSEDED row for wt_B"
    $Pass = @($R | Where-Object { $_.result -eq 'PASS' } | Sort-Object compile_start)
    Check (($Pass.worktree -join ',') -eq 'wt_A,wt_B,wt_C') "CSV: PASS order A, B (kept the place of B1), C, got: $($Pass.worktree -join ',')"
    Check (@($R | Where-Object { $_.result -eq 'PASS' -and $_.worktree -eq 'wt_C' -and $_.waited_behind -match 'wt_A' }).Count -eq 1) "CSV: C records it waited behind wt_A"
    Check (@(Tickets $S).Count -eq 0) "queue empty at the end"
}

if (-not $Only -or $Only -eq 'c') {
    Write-Output "[c] orphans"
    $S = New-Scenario c
    New-Item -ItemType Directory -Force $S.Dir | Out-Null
    $Gate = Join-Path $Tmp "gate_c"
    $env:HOL_FAKE_GATE = $Gate   # A holds the slot until the orphan checks are done
    Launch $S 'A' 1
    Remove-Item Env:HOL_FAKE_GATE
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.state -eq 'compiling' }).Count -eq 1 }) "A holds the slot"
    # a ticket whose owner process died (pid that does not exist)
    $Dead = @{ id = "deadbeef"; root = "x:\dead"; worktree = "wt_G"; pid = 999999; pidStart = 1; parentPid = 0; parentStart = 0
               priority = "normal"; requested = (Get-Date).AddMinutes(-1).ToString("o"); state = "waiting"; started = "" }
    $DeadFile = Join-Path $S.Dir "dead_deadbeef.json"
    [IO.File]::WriteAllText($DeadFile, ($Dead | ConvertTo-Json), (New-Object Text.UTF8Encoding($false)))
    # a build whose launcher exits right after starting it (parent gone while it waits)
    $Wrapper = Join-Path $Tmp "wrap.ps1"
    $WrapperText = @'
param($Build, $Root, $Q, $Csv, $Fake)
Start-Process powershell -WindowStyle Hidden -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$Build`"", '-Root', "`"$Root`"",
    '-QueueDir', "`"$Q`"", '-CsvPath', "`"$Csv`"", '-FakeBuild', "`"$Fake`"")
# D gets queued with a live parent (wait for ITS ticket, not a fixed delay: build.ps1 starts slowly), then this launcher exits
$End = (Get-Date).AddSeconds(60)
while ((Get-Date) -lt $End -and -not (Get-ChildItem $Q -Filter '*.json' -ErrorAction SilentlyContinue | Where-Object { (Get-Content $_.FullName -Raw) -match 'wt_D' })) { Start-Sleep -Milliseconds 300 }
'@
    Set-Content $Wrapper $WrapperText
    $env:HOL_FAKE_SECONDS = "3"
    Start-Process powershell -Wait -WindowStyle Hidden -ArgumentList @('-NoProfile', '-File', "`"$Wrapper`"", "`"$Build`"", "`"$(Join-Path $Tmp 'wt_D')`"", "`"$($S.Dir)`"", "`"$($S.Csv)`"", "`"$Fake`"")
    Launch $S 'E' 3   # a normal build with a live parent: must NOT be removed
    Check (Wait-Until { @(Rows $S | Where-Object { $_.worktree -eq 'wt_D' -and $_.result -eq 'ORPHAN' }).Count -eq 1 } 40) "CSV: orphan build wt_D left the queue (ORPHAN row)"
    Check (-not (Test-Path $DeadFile)) "ticket of the dead owner (wt_G) removed from the queue"
    Check (@(Rows $S | Where-Object { $_.worktree -eq 'wt_G' -and $_.result -eq 'ORPHAN' }).Count -eq 1) "CSV: wt_G logged as ORPHAN"
    Set-Content $Gate "go"
    $Codes = @('A', 'E' | ForEach-Object { Wait-Exit $S $_ })
    Check (($Codes -join ',') -eq '0,0') "A and E (live parent) still finish PASS, got: $($Codes -join ',')"
    Check (@(Rows $S | Where-Object { $_.worktree -eq 'wt_D' -and $_.result -eq 'PASS' }).Count -eq 0) "wt_D never compiled"
    Check (@(Tickets $S).Count -eq 0) "queue empty at the end"
}

if (-not $Only -or $Only -eq 'd') {
    Write-Output "[d] -Priority merge, then starved copies, then FIFO"
    $S = New-Scenario d
    # history: X and Y compiled 5 min ago (recent), W never (starved)
    $Stamp = (Get-Date).AddMinutes(-5).ToString("yyyy-MM-dd HH:mm:ss")
    Set-Content $S.Csv ("worktree,requested,compile_start,end,wait_s,duration_s,result,waited_behind,priority`r`nwt_X,$Stamp,$Stamp,$Stamp,0,1,PASS,`"`",normal`r`nwt_Y,$Stamp,$Stamp,$Stamp,0,1,PASS,`"`",normal") -Encoding ascii
    $Gate = Join-Path $Tmp "gate_d"
    $env:HOL_FAKE_GATE = $Gate   # A holds the slot until every other build is queued (no race against a fixed sleep)
    Launch $S 'A' 1
    Remove-Item Env:HOL_FAKE_GATE
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.state -eq 'compiling' }).Count -eq 1 }) "A holds the slot"
    foreach ($N in 'X', 'Y', 'W') {
        Launch $S $N 2
        Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq "wt_$N" }).Count -eq 1 }) "wt_$N queued"
    }
    Launch $S 'Z' 2 @('-Priority', 'merge')
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq "wt_Z" }).Count -eq 1 }) "wt_Z (merge) queued last"
    Set-Content $Gate "go"
    foreach ($K in 'A', 'X', 'Y', 'W', 'Z') { Wait-Exit $S $K | Out-Null }
    $Order = @(Rows $S | Where-Object { $_.duration_s -ne '1' -or $_.worktree -eq 'wt_A' } | Sort-Object compile_start | ForEach-Object { $_.worktree }) -join ','
    Check ($Order -eq 'wt_A,wt_Z,wt_W,wt_X,wt_Y') "start order A (compiling), Z (merge), W (starved), X, Y (FIFO); got: $Order"
    $Z = Rows $S | Where-Object { $_.worktree -eq 'wt_Z' }
    Check ($Z.priority -eq 'merge') "CSV records priority merge for wt_Z"
    # environment variable form
    Remove-Item Env:HOL_BUILD_PRIORITY -ErrorAction SilentlyContinue
    $env:HOL_BUILD_PRIORITY = "merge"
    $S2 = New-Scenario d2
    Launch $S2 'E' 1
    Wait-Exit $S2 'E' | Out-Null
    Remove-Item Env:HOL_BUILD_PRIORITY
    Check (@(Rows $S2 | Where-Object { $_.priority -eq 'merge' }).Count -eq 1) "HOL_BUILD_PRIORITY=merge gives priority merge"
}

if (-not $Only -or $Only -eq 'p') {
    Write-Output "[p] -Priority agent (CELEBORN-1320, prio:11): an agent C++ build goes before the integration (merge) builds, never before the build already compiling"
    $S = New-Scenario p
    $Stamp = (Get-Date).AddMinutes(-5).ToString("yyyy-MM-dd HH:mm:ss")
    Set-Content $S.Csv ("worktree,requested,compile_start,end,wait_s,duration_s,result,waited_behind,priority`r`nwt_X,$Stamp,$Stamp,$Stamp,0,1,PASS,`"`",normal`r`nwt_Y,$Stamp,$Stamp,$Stamp,0,1,PASS,`"`",normal") -Encoding ascii
    $Gate = Join-Path $Tmp "gate_p"
    $env:HOL_FAKE_GATE = $Gate
    Launch $S 'A' 1
    Remove-Item Env:HOL_FAKE_GATE
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.state -eq 'compiling' }).Count -eq 1 }) "A holds the slot"
    foreach ($N in 'X', 'Y', 'W') {
        Launch $S $N 2
        Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq "wt_$N" }).Count -eq 1 }) "wt_$N queued"
    }
    Launch $S 'Z' 2 @('-Priority', 'merge')
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq "wt_Z" }).Count -eq 1 }) "wt_Z (merge, integration) queued"
    Launch $S 'G' 2 @('-Priority', 'agent')
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq "wt_G" }).Count -eq 1 }) "wt_G (agent) queued LAST"
    Set-Content $Gate "go"
    foreach ($K in 'A', 'X', 'Y', 'W', 'Z', 'G') { Wait-Exit $S $K | Out-Null }
    $Order = @(Rows $S | Where-Object { $_.duration_s -ne '1' -or $_.worktree -eq 'wt_A' } | Sort-Object compile_start | ForEach-Object { $_.worktree }) -join ','
    Check ($Order -eq 'wt_A,wt_G,wt_Z,wt_W,wt_X,wt_Y') "start order A (compiling, never overtaken), G (agent), Z (merge), W (starved), X, Y (FIFO); got: $Order"
    $G = Rows $S | Where-Object { $_.worktree -eq 'wt_G' }
    Check ($G.priority -eq 'agent') "CSV records priority agent for wt_G"
    # a newer build of the same copy keeps the better of the two priorities (agent beats merge and normal)
    $S2 = New-Scenario p2
    $Gate2 = Join-Path $Tmp "gate_p2"
    $env:HOL_FAKE_GATE = $Gate2
    Launch $S2 'A' 1
    Remove-Item Env:HOL_FAKE_GATE
    Check (Wait-Until { @(Tickets $S2 | Where-Object { $_.state -eq 'compiling' }).Count -eq 1 }) "p2: A holds the slot"
    Launch $S2 'B' 2 @('-Priority', 'merge') 'B1'
    Check (Wait-Until { @(Tickets $S2 | Where-Object { $_.worktree -eq 'wt_B' }).Count -eq 1 }) "p2: B1 (merge) queued"
    Launch $S2 'B' 2 @('-Priority', 'agent') 'B2'
    Check (Wait-Until { @(Tickets $S2 | Where-Object { $_.worktree -eq 'wt_B' -and $_.priority -eq 'agent' }).Count -eq 1 }) "p2: B2 (agent) replaces B1 and keeps the agent priority"
    Set-Content $Gate2 "go"
    foreach ($K in 'A', 'B1', 'B2') { Wait-Exit $S2 $K | Out-Null }
}
if (-not $Only -or $Only -eq 'e') {
    Write-Output "[e] -Wait : a waiting build asked with -Wait is never replaced (no exit 3), the newer build queues behind it"
    $S = New-Scenario e
    Launch $S 'A' 12
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq 'wt_A' -and $_.state -eq 'compiling' }).Count -eq 1 }) "A holds the slot (compiling)"
    Launch $S 'B' 2 @('-Wait') 'B1'
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq 'wt_B' }).Count -eq 1 }) "B1 (-Wait) waits in the queue"
    Launch $S 'B' 2 @() 'B2'
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq 'wt_B' }).Count -eq 2 }) "B2 (newer, no -Wait) queues behind B1 instead of replacing it: 2 wt_B tickets"
    $Codes = @('A', 'B1', 'B2' | ForEach-Object { Wait-Exit $S $_ 60 })
    Check (($Codes -join ',') -eq '0,0,0') "A, B1, B2 all finish PASS (exit 0, none superseded), got: $($Codes -join ',')"
    $R = Rows $S
    Check (@($R | Where-Object { $_.worktree -eq 'wt_B' -and $_.result -eq 'PASS' }).Count -eq 2) "CSV: two PASS rows for wt_B"
    Check (@($R | Where-Object { $_.result -eq 'SUPERSEDED' }).Count -eq 0) "CSV: no SUPERSEDED row"
    $Pass = @($R | Where-Object { $_.result -eq 'PASS' } | Sort-Object compile_start)
    Check (($Pass.worktree -join ',') -eq 'wt_A,wt_B,wt_B') "CSV: PASS order A, B1, B2, got: $($Pass.worktree -join ',')"
    Check (@(Tickets $S).Count -eq 0) "queue empty at the end"
}

if (-not $Only -or $Only -eq 'm') {
    # L12-1c (2026-11-12): a build waits while the free virtual memory is under the floor (8 GB) and writes it (log + CSV 'load').
    # Real measure; the test only raises the floor (HOL_BUILD_MIN_FREE_VM_GB) and shortens the wait cap (HOL_BUILD_MEMORY_WAIT_MAX_SECONDS).
    Write-Output "[m] free virtual memory floor"
    $S = New-Scenario m
    $env:HOL_BUILD_MIN_FREE_VM_GB = "100000"; $env:HOL_BUILD_MEMORY_WAIT_MAX_SECONDS = "4"
    Launch $S 'A' 1
    $env:HOL_BUILD_MIN_FREE_VM_GB = "0"; $env:HOL_BUILD_MEMORY_WAIT_MAX_SECONDS = ""
    $CodeLow = Wait-Exit $S 'A' 60
    $OutLow = Out-Text $S 'A'
    Check ($OutLow -match 'free virtual memory') "low memory: build.ps1 says it waits for free virtual memory, got: $OutLow"
    $env:HOL_BUILD_MIN_FREE_VM_GB = "0"   # the machine may really be short: floor 0 = never waits
    Launch $S 'B' 1
    $env:HOL_BUILD_MIN_FREE_VM_GB = "0"
    $CodeOk = Wait-Exit $S 'B' 60
    $R = Rows $S
    $Low = @($R | Where-Object { $_.worktree -eq 'wt_A' })
    $Ok = @($R | Where-Object { $_.worktree -eq 'wt_B' })
    Check ($CodeLow -eq 0 -and $CodeOk -eq 0) "both builds end PASS after the capped wait, got: $CodeLow,$CodeOk"
    Check ((Get-Content $S.Csv -TotalCount 1) -match ',load$') "CSV header ends with the load column"
    Check ($Low.Count -eq 1 -and $Low[0].load -match 'vm [\d.]+ GB' -and $Low[0].load -match 'waited [1-9]\d* s') "CSV load of the low-memory build: vm GB + waited N s, got: $($Low.load)"
    Check ($Ok.Count -eq 1 -and $Ok[0].load -match 'vm [\d.]+ GB' -and $Ok[0].load -notmatch 'waited') "CSV load of the normal build: vm GB, no wait, got: $($Ok.load)"
}

if (-not $Only -or $Only -eq 't') {
    # L12-3 (2026-11-12): -MaxWaitMin N: past N minutes in the queue, the build gives up (never compiles), says so, leaves the
    # queue and ends with exit 5, so an agent works without a binary meanwhile instead of waiting for nothing.
    Write-Output "[t] -MaxWaitMin: wait exceeded"
    $S = New-Scenario t
    $Gate = Join-Path $Tmp "gate_t"
    $env:HOL_FAKE_GATE = $Gate
    Launch $S 'A' 1
    Check (Wait-Until { @(Tickets $S | Where-Object { $_.worktree -eq 'wt_A' -and $_.state -eq 'compiling' }).Count -eq 1 }) "A holds the slot (compiling)"
    Launch $S 'B' 1 @('-MaxWaitMin', '0.1')
    $CodeB = Wait-Exit $S 'B' 60
    $OutB = Out-Text $S 'B'
    Check ($CodeB -eq 5) "B (waited past -MaxWaitMin 0.1) exits with code 5, got: $CodeB"
    Check ($OutB -match 'wait exceeded' -and $OutB -match 'attente depassee') "B says wait exceeded / attente depassee, got: $OutB"
    Check (@(Tickets $S | Where-Object { $_.worktree -eq 'wt_B' }).Count -eq 0) "no wt_B ticket left in the queue"
    Set-Content $Gate "go"
    $CodeA = Wait-Exit $S 'A' 60
    $env:HOL_FAKE_GATE = ""
    $R = Rows $S
    $RowB = @($R | Where-Object { $_.worktree -eq 'wt_B' })
    Check ($CodeA -eq 0) "A still ends PASS, got: $CodeA"
    Check ($RowB.Count -eq 1 -and $RowB[0].result -eq 'TIMEOUT' -and -not $RowB[0].compile_start) "CSV row of B: result TIMEOUT, never compiled, got: $($RowB.result)"
}

if (-not $Only -or $Only -eq 's') {
    # L91 (bilan 2026-11-12, L12-7; option B answered 2026-11-13): build.ps1 reads the UnrealBuildTool action count N (the
    # "[n/N]" lines of build.log), writes "actions N" in the CSV column load, and compares the duration only with the earlier
    # PASS builds of the SAME type (priority normal / merge) whose action count is close (N/2 .. 2N): more than 3 x their
    # median => "BUILD LENT" (console + column load). Fake CSV: normal builds of 2 actions in 1-2 s, normal builds of 200
    # actions in 100 s, merge builds of 100 s (no count). A 6 s build of 2 actions is slow; a 6 s build of 200 actions is not
    # (the old type-only median, 51 s over the six normal rows, would see neither as slow).
    Write-Output "[s] BUILD LENT (3 x median of the same type and a close UBT action count)"
    $S = New-Scenario s
    $Old = @("worktree,requested,compile_start,end,wait_s,duration_s,result,waited_behind,priority,load")
    foreach ($D in 1, 1, 2) { $Old += "wt_Z,2026-11-01 10:00:00,2026-11-01 10:00:01,2026-11-01 10:00:0$($D + 1),1,$D,PASS,`"`",normal,`"vm 10 GB; actions 2`"" }
    foreach ($D in 100, 100, 100) { $Old += "wt_Z,2026-11-01 10:30:00,2026-11-01 10:30:01,2026-11-01 10:31:41,1,$D,PASS,`"`",normal,`"vm 10 GB; actions 200`"" }
    foreach ($D in 100, 100, 100) { $Old += "wt_Z,2026-11-01 11:00:00,2026-11-01 11:00:01,2026-11-01 11:01:41,1,$D,PASS,`"`",merge,`"`"" }
    $Old += "wt_Z,2026-11-01 12:00:00,,2026-11-01 12:00:05,5,0,SUPERSEDED,`"`",normal,`"`""
    Set-Content $S.Csv $Old -Encoding ASCII
    $env:HOL_FAKE_ACTIONS = "2"
    Launch $S 'W' 6 @('-Wait')
    Check ((Wait-Exit $S 'W' 90) -eq 0) "normal 6 s fake build of 2 actions ends PASS"
    Check ((Out-Text $S 'W') -match 'BUILD LENT') "normal 6 s build of 2 actions vs median 1 s of the 2-action builds: console says BUILD LENT"
    $RowW = @(Rows $S | Where-Object { $_.worktree -eq 'wt_W' })
    Check ($RowW.Count -eq 1 -and $RowW[0].load -match 'BUILD LENT' -and $RowW[0].load -match '(^|; )actions 2(;|$)') "CSV row of the 2-action build: 'actions 2' and BUILD LENT in load, got: $($RowW.load)"
    $env:HOL_FAKE_ACTIONS = "200"
    Launch $S 'A' 6 @('-Wait')
    Check ((Wait-Exit $S 'A' 90) -eq 0) "normal 6 s fake build of 200 actions ends PASS"
    Check ((Out-Text $S 'A') -notmatch 'BUILD LENT') "normal 6 s build of 200 actions vs median 100 s of the 200-action builds: no BUILD LENT"
    $RowA = @(Rows $S | Where-Object { $_.worktree -eq 'wt_A' })
    Check ($RowA.Count -eq 1 -and $RowA[0].load -match '(^|; )actions 200(;|$)' -and $RowA[0].load -notmatch 'BUILD LENT') "CSV row of the 200-action build: 'actions 200', not tagged, got: $($RowA.load)"
    Remove-Item Env:HOL_FAKE_ACTIONS -ErrorAction SilentlyContinue
    Launch $S 'X' 6 @('-Wait', '-Priority', 'merge')
    Check ((Wait-Exit $S 'X' 90) -eq 0) "merge 6 s fake build ends PASS"
    Check ((Out-Text $S 'X') -notmatch 'BUILD LENT') "merge 6 s build vs median 100 s of the merge builds: no BUILD LENT"
    $RowX = @(Rows $S | Where-Object { $_.worktree -eq 'wt_X' })
    Check ($RowX.Count -eq 1 -and $RowX[0].load -notmatch 'BUILD LENT') "CSV row of the merge build not tagged, got: $($RowX.load)"
    # fewer than 3 earlier builds of the type: no verdict (an empty CSV never says BUILD LENT)
    $S2 = New-Scenario s2
    Launch $S2 'Y' 3 @('-Wait')
    Check ((Wait-Exit $S2 'Y' 90) -eq 0 -and (Out-Text $S2 'Y') -notmatch 'BUILD LENT') "first build of an empty CSV: no BUILD LENT"
    # no action count in this build's log: fall back to the minimal version (median of every earlier PASS of the type).
    # An action count with no earlier PASS of a close count (old rows without 'actions'): no verdict.
    $S3 = New-Scenario s3
    $Old = @("worktree,requested,compile_start,end,wait_s,duration_s,result,waited_behind,priority,load")
    foreach ($D in 1, 1, 2) { $Old += "wt_Z,2026-11-01 10:00:00,2026-11-01 10:00:01,2026-11-01 10:00:0$($D + 1),1,$D,PASS,`"`",normal,`"`"" }
    Set-Content $S3.Csv $Old -Encoding ASCII
    Launch $S3 'B' 6 @('-Wait')
    Check ((Wait-Exit $S3 'B' 90) -eq 0 -and (Out-Text $S3 'B') -match 'BUILD LENT') "6 s build without action lines vs old rows of 1-2 s: BUILD LENT (fallback on the type median)"
    $RowB = @(Rows $S3 | Where-Object { $_.worktree -eq 'wt_B' })
    Check ($RowB.Count -eq 1 -and $RowB[0].load -notmatch 'actions') "CSV row of the build without action lines: no 'actions' in load, got: $($RowB.load)"
    $env:HOL_FAKE_ACTIONS = "2"
    Launch $S3 'C' 6 @('-Wait')
    Check ((Wait-Exit $S3 'C' 90) -eq 0 -and (Out-Text $S3 'C') -notmatch 'BUILD LENT') "6 s build of 2 actions, no earlier row with an action count: no BUILD LENT"
    Remove-Item Env:HOL_FAKE_ACTIONS -ErrorAction SilentlyContinue
}

Get-Process powershell -ErrorAction SilentlyContinue | Out-Null
Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
if ($Failures) { Write-Output "build_queue_test : FAIL ($Failures check(s))"; exit 1 }
Write-Output "build_queue_test : PASS"
exit 0
