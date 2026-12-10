# ELROND-0943 (D836, one source per rule): the building shot lives in ONE place, UHOLCombatProcessor::ReleaseBuildingArrows (C++, D884).
# The script twin HOLBuildingFire (Script\Buildings\HOLBuildingFireRules.as, ELROND-1520) had no caller: it must not exist, unless the
# processor really calls into it (then a call from Source\ names it). Sourceless check, no editor, no build.
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\Tests\building_fire_single_source_test.ps1 ; exit code = number of FAIL.
$ErrorActionPreference = 'Continue'
$Root = Split-Path (Split-Path $PSScriptRoot)
$Fails = 0
function Check([bool]$Ok, [string]$What, [string]$Detail = '') {
    if ($Ok) { Write-Output "PASS $What" } else { $script:Fails++; Write-Output "FAIL $What  $Detail" }
}

$cpp = Join-Path $Root 'Source\HeroesOfLiberty\Simulation\HOLCombatProcessor.cpp'
$cppText = if (Test-Path $cpp) { [IO.File]::ReadAllText($cpp) } else { '' }
Check ($cppText -match 'void UHOLCombatProcessor::ReleaseBuildingArrows\(') 'the C++ processor defines ReleaseBuildingArrows (the one source of the building shot)'
Check ($cppText -match '\bReleaseBuildingArrows\(\*World,') 'Execute calls ReleaseBuildingArrows each step'

# Every script namespace HOLBuildingFire definition outside *_Test.as is a twin, unless Source\ calls it (the C++ cannot name a script
# namespace, so any definition counts as a twin).
$twins = @(Get-ChildItem (Join-Path $Root 'Script') -Recurse -Filter '*.as' -ErrorAction SilentlyContinue |
    Where-Object { [IO.File]::ReadAllText($_.FullName) -match '(?m)^\s*namespace\s+HOLBuildingFire\b' } |
    ForEach-Object { $_.FullName.Substring($Root.Length + 1) })
$twins | ForEach-Object { Write-Host "  > twin: $_" }
Check ($twins.Count -eq 0) 'no script file defines namespace HOLBuildingFire (twin of ReleaseBuildingArrows)' ($twins -join ', ')

# The twin's tests must go with it: no script test may call HOLBuildingFire::.
$users = @(Get-ChildItem (Join-Path $Root 'Script') -Recurse -Filter '*.as' -ErrorAction SilentlyContinue |
    Where-Object { [IO.File]::ReadAllText($_.FullName) -match 'HOLBuildingFire::' } |
    ForEach-Object { $_.FullName.Substring($Root.Length + 1) })
Check ($users.Count -eq 0) 'no script file calls HOLBuildingFire::' ($users -join ', ')

exit $Fails
