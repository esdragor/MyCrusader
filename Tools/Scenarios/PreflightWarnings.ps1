# The warning / error lines preflight.ps1 refuses in a scenario log (dot-sourced by preflight.ps1; test: preflight_warnings_test.ps1).
# Get-PreflightBadLines <lines of the log> <Placeholders.txt path> returns an object with
#   Bad    : the refused lines (any LogHOL warning or error, "Angelscript: Error", "]Cat: Error:"), minus the waitkey warning and the
#            engine's LogAutomationTest errors;
#   Exempt : the "Unit type 'X' has no mesh" warnings of HOLUnitSubsystem.cpp:562 for a type X that Placeholders.txt lists as
#            provisional ("(type X" in one of its lines: Abomination ...). The type is named in the output, one exemption.
# Cause (CELEBORN-1410, 2026-12-12): b30227353 (2026-12-10) created empty DA_Art for the provisional unit types, so every
# scenario logged "LogHOLSimulation: Warning: Unit type 'Abomination' has no mesh () : it stays invisible" and the rule "no LogHOL
# Warning" failed every pre-flight. Only this warning, only for a type of Placeholders.txt: a real type without mesh stays a FAIL.
function Get-PreflightBadLines([string[]] $Lines, [string] $PlaceholdersFile) {
    $All = @($Lines | Select-String -Pattern 'LogHOL\w*: (Warning|Error)|Angelscript: Error|\]\w+: Error:' | Where-Object { $_.Line -notmatch 'LogHOLTest: Warning: .*waitkey|LogAutomationTest: Error' })
    $Provisional = @()
    if ($PlaceholdersFile -and (Test-Path $PlaceholdersFile)) {
        foreach ($Row in (Get-Content $PlaceholdersFile -Encoding UTF8)) {
            foreach ($M in [regex]::Matches($Row, '\(type (\w+)')) { $Provisional += $M.Groups[1].Value }
        }
    }
    $Bad = @(); $Exempt = @(); $Types = @()
    foreach ($L in $All) {
        $M = [regex]::Match($L.Line, "LogHOLSimulation: Warning: Unit type '(\w+)' has no mesh \(")
        if ($M.Success -and ($Provisional -ccontains $M.Groups[1].Value)) {
            $Exempt += $L
            if ($Types -cnotcontains $M.Groups[1].Value) { $Types += $M.Groups[1].Value }
        } else { $Bad += $L }
    }
    [pscustomobject]@{ Bad = $Bad; Exempt = $Exempt; Types = $Types }
}
