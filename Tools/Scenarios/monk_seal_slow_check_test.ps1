# FARAMIR-1146: monk_seal_slow_check.ps1 on the REAL "Units where" lines of a monk_seal_slow replay (LuminousMonk, 2026-12-09) and of its
# control (no Seal). The enemy walks to x -9000 and stops: the last step is cut short by the arrival, and the lines are not exactly
# one second apart (a capture sits in the walk); a step must be a SPEED (x distance / log time), the arrival step must not count as "out".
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
