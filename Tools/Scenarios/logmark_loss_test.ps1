# Test of Get-LogMarkLoss (LogMarkLoss.ps1) on the REAL tutorial scenarios and on fixtures. Run from Windows PowerShell:
#   powershell -ExecutionPolicy Bypass -File Tools\Scenarios\logmark_loss_test.ps1 [-Root <worktree>] [-Names a,b,...]
# BUG-DUEL-1620 (2026-12-21): celeborn_duel_en did `wait 60 / hol.Camera.Focus / waitlog "...wave ... is repelled"`; the user's hero fought, the wave was
# repelled DURING the wait (51 s), the Focus moved the log mark after it, the waitlog never came (his run stayed "en preparation", notes over the duel window).
# Exit 1 on any offender.
param([string] $Root = "", [string[]] $Names = @("celeborn_duel_en", "celeborn_duel_fr", "celeborn_duel_ja", "tutoriel_lot2", "ai_normal", "art_try"))
if (-not $Root) { $Root = Resolve-Path "$PSScriptRoot\..\.." }
. (Join-Path $PSScriptRoot "LogMarkLoss.ps1")
$Bad = 0
foreach ($Name in @($Names | ForEach-Object { $_ -split ',' } | Where-Object { $_ })) {
    $File = Join-Path $Root "Tools\Scenarios\$Name.txt"
    if (-not (Test-Path $File)) { $Bad++; Write-Host "FAIL $Name : no such scenario file $File"; continue }
    $Offenders = @(Get-LogMarkLoss (Get-Content -Encoding UTF8 $File))
    if ($Offenders.Count -gt 0) { $Bad++; Write-Host "FAIL $Name : $($Offenders.Count) waitlog(s) after a wait and a camera command"; $Offenders | ForEach-Object { Write-Host "     $_" } }
    else { Write-Host "OK   $Name : no waitlog behind a wait and a camera command" }
}
$Fix = Join-Path $PSScriptRoot "logmark_fixtures"
$Far = @(Get-LogMarkLoss (Get-Content -Encoding UTF8 (Join-Path $Fix "camera_after_wait.txt")))
if ($Far.Count -eq 1) { Write-Host "OK   control camera_after_wait : flagged (1)" } else { $Bad++; Write-Host "FAIL control camera_after_wait : $($Far.Count) flagged, 1 expected" }
foreach ($Clean in "camera_quiet", "command_then_event") {
    $N = @(Get-LogMarkLoss (Get-Content -Encoding UTF8 (Join-Path $Fix "$Clean.txt"))).Count
    if ($N -eq 0) { Write-Host "OK   control $Clean : not flagged" } else { $Bad++; Write-Host "FAIL control $Clean : $N flagged, 0 expected" }
}
Write-Host "logmark_loss_test : $(if ($Bad -eq 0) { 'PASS' } else { "FAIL ($Bad)" })"
if ($Bad -eq 0) { exit 0 } else { exit 1 }
