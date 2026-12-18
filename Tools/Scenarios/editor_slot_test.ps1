# End-to-end test of the shared editor slots (Tools\Scenarios\EditorSlot.ps1, Auto_Journey_Checklist L7-3): three real processes ask for a
# slot at once with a cap of 2; at most 2 may hold one at the same time (and 2 do, so the cap is not 1), the third enters only after
# one left; a ticket whose owner is dead does not count. Uses a temporary folder (HOL_EDITOR_SLOT_DIR), no editor is started.
# Run: powershell -ExecutionPolicy Bypass -File Tools\Scenarios\editor_slot_test.ps1   (about 20 s). Exit 0 = PASS.
$ErrorActionPreference = "Stop"
$Lib = Join-Path $PSScriptRoot "EditorSlot.ps1"
$Fails = 0
function Check([bool]$Ok, [string]$Text) { if ($Ok) { Write-Host "  OK   $Text" } else { Write-Host "  FAIL $Text"; $script:Fails++ } }
if (-not (Test-Path $Lib)) { Write-Host "  FAIL EditorSlot.ps1 does not exist"; Write-Host "editor_slot_test: FAIL (1)"; exit 1 }

$Dir = Join-Path $env:TEMP ("hol_editor_slots_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $Dir | Out-Null
$env:HOL_EDITOR_SLOT_DIR = $Dir
$Events = Join-Path $Dir "events.log"
$Child = Join-Path $Dir "child.ps1"
@'
param([string]$Lib, [string]$Name, [string]$Events, [int]$Hold)
. $Lib
# Two processes may write at the same instant: retry (a lost line made the test flaky).
function Log([string]$Line) { for ($I = 0; $I -lt 100; $I++) { try { Add-Content $Events $Line -ErrorAction Stop; return } catch { Start-Sleep -Milliseconds 50 } } }
$Got = Enter-EditorSlot -Name $Name -Root "test" -Max 2 -WaitSeconds 60
Log ("enter {0} {1} {2}" -f $Name, [DateTime]::UtcNow.Ticks, $Got)
Start-Sleep -Seconds $Hold
Log ("exit {0} {1}" -f $Name, [DateTime]::UtcNow.Ticks)
Exit-EditorSlot
'@ | Set-Content $Child -Encoding UTF8

$Procs = foreach ($Name in "a", "b", "c") {
    Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$Child`" -Lib `"$Lib`" -Name $Name -Events `"$Events`" -Hold 6" -PassThru -WindowStyle Hidden -RedirectStandardOutput (Join-Path $Dir "out_$Name.txt")
    Start-Sleep -Milliseconds 700
}
$Procs | Wait-Process -Timeout 90
# The waiting message says that the editor is busy and how many are ahead in the queue (L7-3, 2026-11-07); the two that got a slot at once say nothing about waiting.
$OutC = [string]$(if (Test-Path (Join-Path $Dir "out_c.txt")) { Get-Content (Join-Path $Dir "out_c.txt") -Raw } else { "" })
Check ($OutC -match 'editeur occupe, \d+ en file') "the third prints 'editeur occupe, N en file' while it waits (output: $(($OutC -replace '\s+', ' ').Trim()))"
Check ($OutC -match 'en file \(c[;)]')"the message names the scenario (c)"
$OutA = [string]$(if (Test-Path (Join-Path $Dir "out_a.txt")) { Get-Content (Join-Path $Dir "out_a.txt") -Raw } else { "" })
Check ($OutA -notmatch 'occupe') "the first one does not wait and says nothing about a busy editor"
$Rows = @(Get-Content $Events | ForEach-Object { $F = $_ -split ' '; [pscustomobject]@{ Kind = $F[0]; Name = $F[1]; At = [int64]$F[2]; Got = $F[3] } })
$Enters = @($Rows | Where-Object Kind -eq "enter" | Sort-Object At)
$Exits = @($Rows | Where-Object Kind -eq "exit" | Sort-Object At)
Check ($Enters.Count -eq 3 -and $Exits.Count -eq 3) "the three processes entered and left (enters $($Enters.Count), exits $($Exits.Count))"
Check (@($Enters | Where-Object { $_.Got -notmatch 'True' }).Count -eq 0) "every wait ended with a slot (no timeout)"
$Max = 0
foreach ($E in $Enters) {
    $Open = @($Enters | Where-Object { $_.At -le $E.At }).Count - @($Exits | Where-Object { $_.At -le $E.At }).Count
    if ($Open -gt $Max) { $Max = $Open }
}
Check ($Max -eq 2) "at most 2 editors at once, and 2 did run together (peak $Max)"
if ($Enters.Count -eq 3 -and $Exits.Count -eq 3) {
    Check ($Enters[2].At -ge $Exits[0].At) "the third waited for a slot to be released (entered $([math]::Round(($Enters[2].At - $Exits[0].At) / 1e7, 1)) s after the first exit)"
}
Check (@(Get-ChildItem $Dir -Filter *.json -ErrorAction SilentlyContinue).Count -eq 0) "every ticket was removed at the end"

# A ticket whose owner is dead is dropped: write two for a process that is gone, then one entry must still succeed at once.
. $Lib
$Dead = Start-Process powershell -ArgumentList "-NoProfile -Command exit" -PassThru -WindowStyle Hidden
$Dead | Wait-Process
foreach ($I in 1, 2) {
    @{ id = "dead$I"; name = "dead$I"; root = "x"; state = "running"; requested = (Get-Date).ToString("o"); ownerPid = $Dead.Id; ownerStart = $Dead.StartTime.ToUniversalTime().Ticks } | ConvertTo-Json | Set-Content (Join-Path $Dir "20000101_dead$I.json") -Encoding UTF8
}
$T = Get-Date
$Got = Enter-EditorSlot -Name "after-dead" -Root "test" -Max 2 -WaitSeconds 20
Check ($Got -and ((Get-Date) - $T).TotalSeconds -lt 10) "two tickets of a dead owner do not hold the slots"
Exit-EditorSlot
Remove-Item $Dir -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item Env:\HOL_EDITOR_SLOT_DIR

# quick_check.ps1 takes a slot too (EtapeDefini: "reste : quick_check.ps1"). Real run of the script on a fake engine folder (no editor in it, so a run
# that goes on without a slot fails at its launch): with both slots held by two other processes it must wait ("editeur occupe, 2 en file (quick_check")
# and go on once one is freed ("editeur libre apres").
$QcDir = Join-Path $env:TEMP ("hol_qc_slots_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
$FakeEngine = Join-Path $QcDir "engine"
New-Item -ItemType Directory -Force $FakeEngine | Out-Null
$env:HOL_EDITOR_SLOT_DIR = Join-Path $QcDir "slots"
New-Item -ItemType Directory -Force $env:HOL_EDITOR_SLOT_DIR | Out-Null
$Holder = Join-Path $QcDir "holder.ps1"
@'
param([string]$Lib, [int]$Hold)
. $Lib
Enter-EditorSlot -Name "holder" -Root "test" -Max 2 -WaitSeconds 30 | Out-Null
Start-Sleep -Seconds $Hold
Exit-EditorSlot
'@ | Set-Content $Holder -Encoding UTF8
$Holders = foreach ($I in 1, 2) { Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$Holder`" -Lib `"$Lib`" -Hold 14" -PassThru -WindowStyle Hidden }
for ($I = 0; $I -lt 40; $I++) {
    if (@(Get-ChildItem $env:HOL_EDITOR_SLOT_DIR -Filter *.json -ErrorAction SilentlyContinue | Where-Object { (Get-Content $_.FullName -Raw) -match '"running"' }).Count -ge 2) { break }
    Start-Sleep -Milliseconds 500
}
$QcScript = Join-Path (Split-Path $PSScriptRoot -Parent) "Tests\quick_check.ps1"
$QcOut = Join-Path $QcDir "qc_out.txt"
$Qc = Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$QcScript`" -Parts tests -EngineDir `"$FakeEngine`"" -PassThru -WindowStyle Hidden -RedirectStandardOutput $QcOut -RedirectStandardError (Join-Path $QcDir "qc_err.txt")
function Read-QcOut { if (Test-Path $QcOut) { return [string](Get-Content $QcOut -Raw) } else { return "" } }
for ($I = 0; $I -lt 50 -and (Read-QcOut) -notmatch 'editeur occupe'; $I++) { Start-Sleep -Milliseconds 500 }
Check ((Read-QcOut) -match 'editeur occupe, 2 en file \(quick_check;') "quick_check.ps1 waits for an editor slot while the 2 slots are held (output: $(((Read-QcOut) -replace '\s+', ' ').Trim()))"
for ($I = 0; $I -lt 80 -and (Read-QcOut) -notmatch 'editeur libre apres'; $I++) { Start-Sleep -Milliseconds 500 }
Check ((Read-QcOut) -match 'editeur libre apres \d+ s \(quick_check\)') "quick_check.ps1 goes on once a slot is freed"
if (-not $Qc.HasExited) { Stop-Process -Id $Qc.Id -Force -ErrorAction SilentlyContinue }
$Holders | Where-Object { -not $_.HasExited } | ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }
Remove-Item $QcDir -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item Env:\HOL_EDITOR_SLOT_DIR

# Every tool that starts a real editor takes a slot around it (a slot taken before Start-Process, freed after the wait/kill), not only check.ps1.
$Tests = Join-Path (Split-Path $PSScriptRoot -Parent) "Tests"
foreach ($Script in "crossings", "hinterland_paths", "cols_paths", "crown_paths", "fords_paths") {
    $Text = Get-Content (Join-Path $Tests "$Script.ps1") -Raw
    $Enter = $Text.IndexOf("Enter-EditorSlot"); $Start = $Text.IndexOf("Start-Process"); $Exit = $Text.LastIndexOf("Exit-EditorSlot"); $Wait = $Text.IndexOf("WaitForExit")
    Check ($Text -match 'EditorSlot\.ps1' -and $Enter -ge 0 -and $Enter -lt $Start -and $Exit -gt $Wait) "$Script.ps1 takes an editor slot before its editor and frees it after the wait"
}
# ELROND-1155: play.ps1 -Hidden (an agent's replay, the script waits for the game) takes a slot around its editor; the user's visible game and -NoWait
# (the script returns at once, a ticket would die with it) take none. Real play.ps1 on a fake engine (a copy of powershell.exe running a script that returns).
$PlayDir = Join-Path $env:TEMP ("hol_play_slots_" + [guid]::NewGuid().ToString("N").Substring(0, 8))
$PlayEngine = Join-Path $PlayDir "engine"; $PlayRoot = Join-Path $PlayDir "root"
New-Item -ItemType Directory -Force $PlayEngine, (Join-Path $PlayRoot "Tools\Scenarios") | Out-Null
Copy-Item (Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe') (Join-Path $PlayEngine 'UnrealEditor.exe')
Set-Content (Join-Path $PlayRoot "Tools\Scenarios\slotplay.txt") "quit"
Set-Content (Join-Path $PlayDir "fake_editor.ps1") "exit 0"
$env:HOL_EDITOR_SLOT_DIR = Join-Path $PlayDir "slots"
New-Item -ItemType Directory -Force $env:HOL_EDITOR_SLOT_DIR | Out-Null
$PlayHolder = Join-Path $PlayDir "holder.ps1"
@'
param([string]$Lib, [int]$Hold)
. $Lib
Enter-EditorSlot -Name "holder" -Root "test" -Max 2 -WaitSeconds 30 | Out-Null
Start-Sleep -Seconds $Hold
Exit-EditorSlot
'@ | Set-Content $PlayHolder -Encoding UTF8
$PlayHolders = foreach ($I in 1, 2) { Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PlayHolder`" -Lib `"$Lib`" -Hold 14" -PassThru -WindowStyle Hidden }
for ($I = 0; $I -lt 40; $I++) {
    if (@(Get-ChildItem $env:HOL_EDITOR_SLOT_DIR -Filter *.json -ErrorAction SilentlyContinue | Where-Object { (Get-Content $_.FullName -Raw) -match '"running"' }).Count -ge 2) { break }
    Start-Sleep -Milliseconds 500
}
$env:HOL_PLAY_PREARGS = "-NoProfile -WindowStyle Hidden -File `"$(Join-Path $PlayDir 'fake_editor.ps1')`""
$PlayScript = Join-Path $PSScriptRoot "play.ps1"
$Visible = (& powershell -NoProfile -ExecutionPolicy Bypass -File $PlayScript slotplay -Root $PlayRoot -EngineDir $PlayEngine 2>&1 | Out-String)
Check ($Visible -notmatch 'editeur occupe') "play.ps1 (visible, the user's game) does not wait for an editor slot while the 2 slots are held"
$NoWaitOut = (& powershell -NoProfile -ExecutionPolicy Bypass -File $PlayScript slotplay -Root $PlayRoot -EngineDir $PlayEngine -Hidden -NoWait 2>&1 | Out-String)
Check ($NoWaitOut -notmatch 'editeur occupe') "play.ps1 -Hidden -NoWait does not wait for an editor slot while the 2 slots are held"
$PlayOut = Join-Path $PlayDir "play_out.txt"
$Play = Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PlayScript`" slotplay -Root `"$PlayRoot`" -EngineDir `"$PlayEngine`" -Hidden -TimeoutSec 60" -PassThru -WindowStyle Hidden -RedirectStandardOutput $PlayOut -RedirectStandardError (Join-Path $PlayDir "play_err.txt")
function Read-PlayOut { if (Test-Path $PlayOut) { return [string](Get-Content $PlayOut -Raw) } else { return "" } }
for ($I = 0; $I -lt 50 -and (Read-PlayOut) -notmatch 'editeur occupe'; $I++) { Start-Sleep -Milliseconds 500 }
Check ((Read-PlayOut) -match 'editeur occupe, 2 en file \(play slotplay;') "play.ps1 -Hidden waits for an editor slot while the 2 slots are held (output: $(((Read-PlayOut) -replace '\s+', ' ').Trim()))"
for ($I = 0; $I -lt 80 -and (Read-PlayOut) -notmatch 'hidden game ended'; $I++) { Start-Sleep -Milliseconds 500 }
Check ((Read-PlayOut) -match 'editeur libre apres \d+ s \(play slotplay\)' -and (Read-PlayOut) -match 'hidden game ended') "play.ps1 -Hidden goes on once a slot is freed"
$Play.WaitForExit(10000) | Out-Null
$Left = @(Get-ChildItem $env:HOL_EDITOR_SLOT_DIR -Filter *.json -ErrorAction SilentlyContinue | Where-Object { (Get-Content $_.FullName -Raw) -match 'play slotplay' })
Check ($Left.Count -eq 0) "play.ps1 -Hidden frees its slot when it ends ($($Left.Count) ticket left)"
if (-not $Play.HasExited) { Stop-Process -Id $Play.Id -Force -ErrorAction SilentlyContinue }
$PlayHolders | Where-Object { -not $_.HasExited } | ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }
$env:HOL_PLAY_PREARGS = $null
Remove-Item $PlayDir -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item Env:\HOL_EDITOR_SLOT_DIR

if ($Fails -eq 0) { Write-Host "editor_slot_test: PASS"; exit 0 }
Write-Host "editor_slot_test: FAIL ($Fails)"
exit 1
