# Stealth network filter seen from TWO real clients on a DEDICATED SERVER (ARWEN-1400, plan: Retours\E-stealth_two_clients.md).
# Server (Forest Small, port 7993) + Alice (slot 0) + Bob (slot 1, enemy team), all hidden (-nullrhi -nosound -unattended). The server runs a
# staged sequence (hol.Test.Run via hol.Net.WhenClients 2) with hol.Net.Sample 1: every client logs "NetSample client ... <id>:<x>,<y>" for ALL
# the units it received (4 times a second). The verdict reads those lists, never a screenshot.
#   T0 an Alice lookout A0 stands 1000 cm from B1's place, outside the zone and beyond 800 cm: the fog sees B1, the stealth filter alone may hide it.
#   T1 Bob's B1 stands in stealth zone 0 near its west edge, Alice's units are far: B1 must be ABSENT from Alice's list and PRESENT in Bob's.
#   T3 an Alice unit A1 is spawned 600 cm from B1 but OUTSIDE the zone (hol.Stealth.RevealDistance = 800), with a Bob witness B2 in the open
#      next to it: B1 and B2 must be PRESENT in Alice's list (a client that receives nothing cannot pass).
#   T4 A1 is removed: B1 must be ABSENT again (no frozen ghost: a unit received then masked).
# GESTURE: INTERNAL (hol.Units.Spawn / hol.Units.Remove on the server place the units; no real click) : the essay stays LOGIQUE SEULEMENT.
# COMMAND (about 3 to 5 min, one call, 3 editor processes, killed at the end; exit 0 = PASS, 1 = FAIL):
#   powershell -ExecutionPolicy Bypass -File <worktree>\Tools\Scenarios\stealth_two_clients_run.ps1 -Root <worktree>
# RED WITNESS (-Witness): the server sets hol.Stealth.RevealDistance 100000 (everything is "very close"), so B1 reaches Alice at T1 and the
#   check b1-absent-before MUST FAIL: the green pass really comes from the filter.
# Lines: "stealth_two_clients : PASS|FAIL", then "CHECK <name> : ok|FAIL <why>" (b1-absent-before, b1-present-bob, b1-present-near,
#   b2-present-near, b1-absent-after, alice-list-nonempty, log-missing-<server|alice|bob>, b1-id-not-found).
param(
    [string]$Root = (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent),
    [string]$Out = (Join-Path $env:TEMP "stealth_two_clients"),
    [switch]$Witness,
    [ValidateSet('Disabled', 'Explored', 'Normal')][string]$Fog = 'Normal',   # Disabled shows B1 to Alice at once (2026-12-13 14:28: no fog, no filter effect) ; Normal needs A0 below (with only far-away Alice units the fog hid B1, the witness did not fail)
    [int]$Port = 7993,
    [int]$B1X = 4200, [int]$B1Y = 7700,      # in zone 0 (X 3960 to 9240, Y 5060 to 10340 of Forest_Small), 240 cm from its west edge
    [int]$A1X = 3600, [int]$A1Y = 7700,      # outside the zone (X < 3960), 600 cm from B1 (< 800)
    [int]$B2X = 3000, [int]$B2Y = 7000,      # in the open, next to A1
    [int]$A0X = 3200, [int]$A0Y = 7700       # Alice's lookout: outside the zone, 1000 cm from B1 (> 800), so the FOG does not hide B1 from Alice: only the stealth filter can
)
$ErrorActionPreference = 'Stop'
$w = $Root; New-Item -ItemType Directory -Force $Out | Out-Null
$up = (Get-ChildItem $w -Filter *.uproject).FullName
$ed = 'C:\UE\UE_5.8_HOL\Engine\Binaries\Win64\UnrealEditor.exe'
$cfg = Join-Path $Out "stealth_two.json"
$cfgJson = @{ version = 2; mode = "Diplomacy"; map = "/Game/Maps/Forest.Forest"; mapSize = "Small"; fogMode = $Fog; startingPeasants = 5; slots = @(
        @{ state = "Human"; colorIndex = 0; playerName = "Alice"; team = 1 }, @{ state = "Human"; colorIndex = 1; playerName = "Bob"; team = 2 },
        @{ state = "Closed"; colorIndex = 2 }, @{ state = "Closed"; colorIndex = 3 }, @{ state = "Closed"; colorIndex = 4 }, @{ state = "Closed"; colorIndex = 5 }, @{ state = "Closed"; colorIndex = 6 }, @{ state = "Closed"; colorIndex = 7 }) } | ConvertTo-Json -Depth 5
Set-Content -Encoding ascii $cfg $cfgJson
$seq = Join-Path $Out "stealth_two_server.seq"
@("wait 10", "hol.Units.Report 30", "hol.Units.Spawn 1 $A0X $A0Y 0 Peasant 0", "wait 5", "mark st2 t1 start",
    "hol.Units.Spawn 1 $B1X $B1Y 1 Peasant 0", "wait 9", "mark st2 t1 end",
    "hol.Units.Spawn 1 $A1X $A1Y 0 Peasant 0", "hol.Units.Spawn 1 $B2X $B2Y 1 Peasant 0", "mark st2 t3 start", "wait 9", "mark st2 t3 end",
    "hol.Units.Remove $A1X $A1Y 200 0 Peasant", "mark st2 t4 start", "wait 9", "mark st2 t4 end") | Set-Content -Encoding utf8 $seq
$sl = "$Out\stealth_two_server.log"; $c1 = "$Out\stealth_two_bob.log"; $c2 = "$Out\stealth_two_alice.log"
Remove-Item $sl, $c1, $c2 -ErrorAction SilentlyContinue
function WaitFor($f, $pat, $sec) { $t0 = Get-Date; while (((Get-Date) - $t0).TotalSeconds -lt $sec) { if ((Test-Path $f) -and (Select-String -Path $f -Pattern $pat -Quiet)) { return $true }; Start-Sleep 2 }; return $false }
function Read-LogLines([string]$LogPath) {
    if (-not (Test-Path $LogPath)) { return @() }
    $fs = $null; $sr = $null
    try {
        $fs = New-Object System.IO.FileStream($LogPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        $sr = New-Object System.IO.StreamReader($fs)
        return @($sr.ReadToEnd() -split "`r?`n")
    }
    finally { if ($sr) { $sr.Dispose() } elseif ($fs) { $fs.Dispose() } }
}
# "[2026.12.13-13.04.18:598]" -> DateTime (the journals of one machine share the clock).
function Get-LogTime([string]$Line) {
    $m = [regex]::Match($Line, '^\[(\d{4})\.(\d\d)\.(\d\d)-(\d\d)\.(\d\d)\.(\d\d):(\d{3})\]')
    if (-not $m.Success) { return $null }
    return (New-Object DateTime ([int]$m.Groups[1].Value), ([int]$m.Groups[2].Value), ([int]$m.Groups[3].Value), ([int]$m.Groups[4].Value), ([int]$m.Groups[5].Value), ([int]$m.Groups[6].Value), ([int]$m.Groups[7].Value))
}
# The NetSample lines of one journal as objects { T = time ; Ids = id -> "x,y" }.
function Get-Samples([string]$LogPath, [string]$Side) {
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($ln in (Read-LogLines $LogPath)) {
        if ($ln -notmatch "NetSample $Side ") { continue }
        $t = Get-LogTime $ln; if (-not $t) { continue }
        $ids = @{}
        foreach ($m in [regex]::Matches($ln, ' (\d+):(-?\d+),(-?\d+)(?=\s|$)')) { $ids[[int]$m.Groups[1].Value] = @([int]$m.Groups[2].Value, [int]$m.Groups[3].Value) }
        $out.Add([pscustomobject]@{ T = $t; Ids = $ids })
    }
    return $out.ToArray()
}
function Get-Mark([string]$LogPath, [string]$Name) {
    $ln = Read-LogLines $LogPath | Where-Object { $_ -match "Test mark: $Name\s*$" } | Select-Object -First 1
    if ($ln) { return (Get-LogTime $ln) } else { return $null }
}
$serverCmds = "hol.Net.Sample 1"
if ($Witness) { $serverCmds += ",hol.Stealth.RevealDistance 100000" }
$serverCmds += ",hol.Net.WhenClients 2 hol.Test.Run $seq"
"start $(Get-Date -Format HH:mm:ss) (Witness=$Witness)"
$sv = Start-Process $ed -ArgumentList "`"$up`" /Game/Maps/Forest_Small -server -nullrhi -nosound -Port=$Port -unattended -nosplash -Multiprocess -LiveCoding=0 -asdebugport=0 -as-exit-on-error -HOLCheats -MatchConfig=`"$cfg`" -ExecCmds=`"$serverCmds`" -saveddirsuffix=St2Srv -abslog=`"$sl`"" -PassThru -WindowStyle Hidden
"server up: $(WaitFor $sl 'Bringing World .* up for play|Angelscript: Error' 240) $(Get-Date -Format HH:mm:ss)"
$a = Start-Process $ed -ArgumentList "`"$up`" 127.0.0.1:${Port}?Name=Bob -game -nullrhi -nosound -unattended -nosplash -Multiprocess -LiveCoding=0 -asdebugport=0 -saveddirsuffix=St2Bob -ExecCmds=`"hol.Net.Sample 1`" -abslog=`"$c1`"" -PassThru -WindowStyle Hidden
"Bob joined: $(WaitFor $c1 'Welcomed by server' 150) $(Get-Date -Format HH:mm:ss)"
$b = Start-Process $ed -ArgumentList "`"$up`" 127.0.0.1:${Port}?Name=Alice -game -nullrhi -nosound -unattended -nosplash -Multiprocess -LiveCoding=0 -asdebugport=0 -saveddirsuffix=St2Alice -ExecCmds=`"hol.Net.Sample 1`" -abslog=`"$c2`"" -PassThru -WindowStyle Hidden
"Alice joined: $(WaitFor $c2 'Welcomed by server' 150) $(Get-Date -Format HH:mm:ss)"
"sequence ended: $(WaitFor $sl 'Test mark: st2 t4 end' 150) $(Get-Date -Format HH:mm:ss)"
Start-Sleep 2
foreach ($p in $a, $b, $sv) { if ($p -and -not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
Start-Sleep 2

$checks = New-Object System.Collections.Generic.List[string]
foreach ($pair in @(@('server', $sl), @('alice', $c2), @('bob', $c1))) { if (-not (Test-Path $pair[1])) { $checks.Add("log-missing-$($pair[0]) : FAIL no journal at $($pair[1])") } }
$m = @{}; foreach ($n in 't1 start', 't1 end', 't3 start', 't3 end', 't4 start', 't4 end') { $m[$n] = Get-Mark $sl "st2 $n" }
$missing = @($m.Keys | Where-Object { -not $m[$_] })
if ($missing.Count -gt 0) { $checks.Add("sequence : FAIL marks not found in the server journal: $($missing -join ', ')") }
if ($checks.Count -eq 0) {
    $srv = Get-Samples $sl 'server'; $alice = Get-Samples $c2 'client'; $bob = Get-Samples $c1 'client'
    # B1 = the server unit whose position is the spawn point of B1 (the spawn radius is 0).
    $b1 = $null
    foreach ($s in ($srv | Where-Object { $_.T -ge $m['t1 start'] -and $_.T -le $m['t1 end'] })) {
        foreach ($k in $s.Ids.Keys) { if ([Math]::Abs($s.Ids[$k][0] - $B1X) -le 200 -and [Math]::Abs($s.Ids[$k][1] - $B1Y) -le 200) { $b1 = $k } }
        if ($b1) { break }
    }
    $b2 = $null
    foreach ($s in ($srv | Where-Object { $_.T -ge $m['t3 start'] -and $_.T -le $m['t3 end'] })) {
        foreach ($k in $s.Ids.Keys) { if ($k -ne $b1 -and [Math]::Abs($s.Ids[$k][0] - $B2X) -le 200 -and [Math]::Abs($s.Ids[$k][1] - $B2Y) -le 200) { $b2 = $k } }
        if ($b2) { break }
    }
    "B1 id: $b1 ; B2 id: $b2 ; samples server $($srv.Count) alice $($alice.Count) bob $($bob.Count)"
    if (-not $b1) { $checks.Add("b1-id-not-found : FAIL no server NetSample unit near ($B1X,$B1Y) between the marks t1 start/end (spawn or replication did not happen)") }
    else {
        $grace = [TimeSpan]::FromSeconds(3)
        $win = { param($list, $from, $to) @($list | Where-Object { $_.T -ge $from -and $_.T -le $to }) }
        $a1w = & $win $alice ($m['t1 start'] + $grace) $m['t1 end']
        $b1w = & $win $bob ($m['t1 start'] + $grace) $m['t1 end']
        if ($a1w.Count -gt 0) { $checks.Add("alice-list-nonempty : ok ($($a1w.Count) samples in T1)") } else { $checks.Add("alice-list-nonempty : FAIL Alice logged no NetSample client line in T1 (a client that receives nothing proves nothing)") }
        $leak = @($a1w | Where-Object { $_.Ids.ContainsKey($b1) })
        if ($a1w.Count -gt 0) { if ($leak.Count -eq 0) { $checks.Add("b1-absent-before : ok (B1 #$b1 in none of $($a1w.Count) Alice samples)") } else { $checks.Add("b1-absent-before : FAIL B1 #$b1 is in $($leak.Count) of $($a1w.Count) Alice samples of T1 (first at $($leak[0].T.ToString('HH:mm:ss.fff')) UTC)") } }
        $seenBob = @($b1w | Where-Object { $_.Ids.ContainsKey($b1) })
        if ($seenBob.Count -gt 0) { $checks.Add("b1-present-bob : ok (his own unit, $($seenBob.Count)/$($b1w.Count) Bob samples)") } else { $checks.Add("b1-present-bob : FAIL B1 #$b1 is in none of $($b1w.Count) Bob samples of T1 (an ally must always see his camp)") }
        $a3 = & $win $alice ($m['t3 start'] + $grace) $m['t3 end']
        $near = @($a3 | Where-Object { $_.Ids.ContainsKey($b1) })
        if ($near.Count -gt 0) { $checks.Add("b1-present-near : ok (B1 #$b1 in $($near.Count)/$($a3.Count) Alice samples of T3)") } else { $checks.Add("b1-present-near : FAIL B1 #$b1 never reached Alice in T3 ($($a3.Count) samples) although her A1 stands 600 cm from it") }
        if ($b2) {
            $near2 = @($a3 | Where-Object { $_.Ids.ContainsKey($b2) })
            if ($near2.Count -gt 0) { $checks.Add("b2-present-near : ok (witness B2 #$b2 in $($near2.Count)/$($a3.Count) Alice samples of T3)") } else { $checks.Add("b2-present-near : FAIL witness B2 #$b2 (in the open next to A1) never reached Alice in T3: the fog or the replication hides it, T3 proves nothing") }
        }
        else { $checks.Add("b2-present-near : FAIL B2 not found in the server samples near ($B2X,$B2Y)") }
        $a4 = & $win $alice ($m['t4 start'] + $grace) $m['t4 end']
        $ghost = @($a4 | Where-Object { $_.Ids.ContainsKey($b1) })
        if ($a4.Count -eq 0) { $checks.Add("b1-absent-after : FAIL Alice logged no sample in T4") }
        elseif ($ghost.Count -eq 0) { $checks.Add("b1-absent-after : ok (B1 #$b1 in none of $($a4.Count) Alice samples of T4)") }
        else { $checks.Add("b1-absent-after : FAIL B1 #$b1 still in $($ghost.Count) of $($a4.Count) Alice samples of T4, 3 s after A1 left (ghost or retention bug in HOLUnitReceptionSubsystem)") }
    }
}
$bad = @($checks | Where-Object { $_ -match ' : FAIL ' })
$ok = ($bad.Count -eq 0)
"stealth_two_clients : $(if ($ok) { 'PASS' } else { 'FAIL' })$(if ($Witness) { ' (RED WITNESS run: FAIL of b1-absent-before is the expected result)' })"
foreach ($ck in $checks) { "CHECK $ck" }
exit $(if ($ok) { 0 } else { 1 })
