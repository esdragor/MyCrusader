# FARAMIR-1146: monk_seal_slow_check.ps1 on the REAL "Units where" lines of a monk_seal_slow replay (LuminousMonk, 2026-12-09) and of its
# control (no Seal) : fixtures monk_seal_slow_check_fixture_slow.log / _control.log.
# Cause of the red (found by printing the readings): in monk_seal_slow_check.ps1 the "out" test mixed -and / -or without parentheses
# (PowerShell evaluates them left to right), so every step WEST of the zone was dropped and only the steps east of it (plus the short
# arrival step at x -9000) made the "out" mean: ratio 0.77 instead of 0.69 for a Seal that slows to 0.60.
# Expect: the slow log reads PASS (exit 0, game slowdown 0.60), the control log reads FAIL (exit 1, ratio ~1.0).
# Usage: powershell -ExecutionPolicy Bypass -File monk_seal_slow_check_test.ps1   (exit 0 = green)
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Check = Join-Path $Here "monk_seal_slow_check.ps1"
$Failed = 0
function Run-Check([string] $Fixture) {
    $Out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Check -Log (Join-Path $Here $Fixture) | Out-String
    return [pscustomobject]@{ Code = $LASTEXITCODE; Text = $Out.Trim() }
}
$Slow = Run-Check "monk_seal_slow_check_fixture_slow.log"
$Control = Run-Check "monk_seal_slow_check_fixture_control.log"
if ($Slow.Code -eq 0) { "PASS slow log reads slowed: $($Slow.Text -replace '\s+', ' ')" } else { "FAIL slow log must read slowed (exit 0), got exit $($Slow.Code): $($Slow.Text -replace '\s+', ' ')"; $Failed++ }
if ($Control.Code -eq 1) { "PASS control log reads not slowed (exit 1): $($Control.Text -replace '\s+', ' ')" } else { "FAIL control log must read not slowed (exit 1), got exit $($Control.Code): $($Control.Text -replace '\s+', ' ')"; $Failed++ }
if ($Failed -eq 0) { "monk_seal_slow_check_test: 2/2 PASS" } else { "monk_seal_slow_check_test: $Failed FAIL" }
exit $Failed
