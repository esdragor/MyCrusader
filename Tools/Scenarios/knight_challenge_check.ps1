# SAURON-2150 (prio:58, D1091): the check of the scenario knight_challenge, on its log. The scenario puts three Virtuous Knights on the ground and
# makes ONE of them cast the Defi; hol.Select.Report writes the "Aura rings:" line twice (before the cast, after the cast). Waits cannot say "only one",
# this script does:
#   1. before the cast: three "knight (x, y) r" parts and NO "defi (" part;
#   2. after the cast: exactly ONE "defi (x, y) r" part (the ring of the Knight that cast, HOLSelectionMarkers.cpp), and its point is the point of one
#      of the three Knights (a ring that drew elsewhere is a ring around nobody).
# Exit 0 = PASS, 1 = FAIL. Run after: powershell -ExecutionPolicy Bypass -File Tools\Scenarios\play.ps1 knight_challenge -Hidden -Root <worktree>
#   powershell -ExecutionPolicy Bypass -File Tools\Scenarios\knight_challenge_check.ps1 [-Log <path of scenario_knight_challenge.log>]
param(
    [string] $Log = ""
)
if (-not $Log) { $Log = Join-Path $PSScriptRoot "..\..\Saved_Tests\Logs\scenario_knight_challenge.log" }
if (-not (Test-Path -LiteralPath $Log)) { Write-Host "FAIL knight_challenge_check: no log at $Log"; exit 1 }
# Only the game's report lines (the scenario's own notes quote "Aura rings:" too).
$Lines = @(Select-String -LiteralPath $Log -SimpleMatch "LogHOLMatch: Display: Aura rings: " | ForEach-Object { $_.Line -replace '^.*Aura rings: ', '' })
if ($Lines.Count -lt 2) { Write-Host "FAIL knight_challenge_check: $($Lines.Count) 'Aura rings:' line(s), 2 expected (before and after the cast)"; exit 1 }
$Before = $Lines[0]
$After = $Lines[$Lines.Count - 1]
$Fail = 0
$KnightsBefore = @([regex]::Matches($Before, 'knight \((-?\d+), (-?\d+)\)')).Count
$DefiBefore = @([regex]::Matches($Before, 'defi \(')).Count
if ($KnightsBefore -ne 3) { Write-Host "FAIL before the cast: $KnightsBefore knight ring(s), 3 expected: $Before"; $Fail = 1 }
if ($DefiBefore -ne 0) { Write-Host "FAIL before the cast: $DefiBefore defi ring(s), 0 expected: $Before"; $Fail = 1 }
$Defi = @([regex]::Matches($After, 'defi \((-?\d+), (-?\d+)\) (\d+)'))
if ($Defi.Count -ne 1) { Write-Host "FAIL after the cast: $($Defi.Count) defi ring(s), exactly 1 expected (the Knight that cast): $After"; $Fail = 1 }
else {
    $Point = "$($Defi[0].Groups[1].Value), $($Defi[0].Groups[2].Value)"
    $OnAKnight = @([regex]::Matches($After, [regex]::Escape("knight ($Point)"))).Count
    if ($OnAKnight -ne 1) { Write-Host "FAIL after the cast: the defi ring at ($Point) is on no Knight: $After"; $Fail = 1 }
    if ($Defi[0].Groups[3].Value -ne "800") { Write-Host "FAIL after the cast: defi radius $($Defi[0].Groups[3].Value), 800 expected"; $Fail = 1 }
}
if ($Fail -eq 0) { Write-Host "PASS knight_challenge_check: 3 knights, 0 defi ring before, 1 defi ring after, on the caster's point ($Point)" }
exit $Fail
