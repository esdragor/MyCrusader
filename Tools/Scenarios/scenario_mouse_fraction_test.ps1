# scenario_mouse_fraction_test.ps1 (ARWEN-1128b) : no scenario may aim the real mouse at a fixed viewport PIXEL.
# hol.Mouse.Click / Hover take "<X> <Y>" either as pixels or as a FRACTION of the viewport when BOTH values hold a dot and
# lie in 0..1 (Source\HeroesOfLibertyUI\Dev\HOLUIMouse.cpp ResolveTarget, 1affd48). A pixel pair is only right at the size it was written
# for (faction_aim_free: 533,300 = centre of 1066x600, but the -Hidden viewport is not always that size); a fraction is the same point at any size.
# Effect test: reads every Tools\Scenarios\*.txt, applies the SAME numeric rule as ResolveTarget, FAILS on every pixel pair.
# Run : powershell -ExecutionPolicy Bypass -File Tools\Scenarios\scenario_mouse_fraction_test.ps1 [-Root <worktree>]   Code 0 = PASS.
param([string]$Root = (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent))
$ErrorActionPreference = 'Continue'
$Dir = Join-Path $Root 'Tools\Scenarios'
$Fails = 0
$Checked = 0
function Test-NumericToken([string]$Token) { $d = 0.0; return [double]::TryParse($Token, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$d) }
function Test-FractionPair([string]$A, [string]$B) {
    if (-not ((Test-NumericToken $A) -and (Test-NumericToken $B))) { return $null }  # a widget name, not a point
    $x = [double]::Parse($A, [Globalization.CultureInfo]::InvariantCulture)
    $y = [double]::Parse($B, [Globalization.CultureInfo]::InvariantCulture)
    return ($A.Contains('.') -and $B.Contains('.') -and $x -ge 0 -and $x -le 1 -and $y -ge 0 -and $y -le 1)
}
foreach ($File in Get-ChildItem $Dir -Filter '*.txt') {
    $Number = 0
    foreach ($Line in Get-Content $File.FullName) {
        $Number++
        # Click, Hover and Drag (ARWEN-1128c: Drag resolves BOTH of its "<X> <Y>" pairs with ResolveTarget, HOLUIMouse.cpp DragVerb).
        # wall_gate_replace.txt is skipped on purpose: ELROND is editing it (ARWEN-1128c brief); drop this skip once he is merged.
        if ($File.Name -eq 'wall_gate_replace.txt') { continue }
        if ($Line -notmatch '^\s*hol\.Mouse\.(Click|Hover|Drag)\s+(.*)$') { continue }
        $Verb = $Matches[1]
        $Tokens = @($Matches[2].Trim() -split '\s+')
        $Pairs = @(, @($Tokens[0], $Tokens[1]))
        if ($Verb -eq 'Drag') { $Pairs += , @($Tokens[2], $Tokens[3]) }
        foreach ($Pair in $Pairs) {
            if ($Pair.Count -lt 2 -or $null -eq $Pair[1]) { continue }
            $Fraction = Test-FractionPair $Pair[0] $Pair[1]
            if ($null -eq $Fraction) { continue }
            $Checked++
            if (-not $Fraction) { Write-Host "  FAIL $($File.Name):$Number hol.Mouse.$Verb $($Pair[0]) $($Pair[1]) is a fixed pixel point (use a viewport fraction like 0.5 0.5)"; $Fails++ }
        }
    }
}
Write-Host "scenario_mouse_fraction_test: $Checked numeric mouse points checked, $Fails pixel point(s)"
if ($Fails -eq 0 -and $Checked -gt 0) { Write-Host 'PASS'; exit 0 }
if ($Checked -eq 0) { Write-Host 'FAIL: no numeric mouse point found at all (test blind)' }
exit 1
