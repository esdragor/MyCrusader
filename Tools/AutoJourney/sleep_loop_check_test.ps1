# sleep_loop_check_test.ps1 : test of sleep_loop_check.ps1 (prio:314, axe 14 : forbid Start-Sleep / Wait-Process loops used to wait).
# Usage : powershell -ExecutionPolicy Bypass -File <this file> [-Root <worktree>]   (output PASS/FAIL per case, exit 1 on any FAIL)
# Fixtures are written under %TEMP% ; nothing is launched but sleep_loop_check.ps1 itself.
param([string] $Root = '')
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $Root) { $Root = (Resolve-Path (Join-Path $Here '..\..')).Path }
$Check = Join-Path $Here 'sleep_loop_check.ps1'
$Fails = 0
function Check([bool] $Ok, [string] $Name, [string] $Detail = '') {
    if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('slc_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null
function New-Fixture([string] $Name, [string] $Body) {
    $P = Join-Path $Tmp $Name
    [IO.File]::WriteAllText($P, $Body, (New-Object Text.UTF8Encoding $false))
    return $P
}
# Runs the check on the fixture folder ; returns @{ Code = exit code ; Out = text }.
function Invoke-SleepCheck([string[]] $Extra = @()) {
    $Out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Check -Dir $Tmp @Extra 2>&1 | Out-String
    return @{ Code = $LASTEXITCODE; Out = $Out }
}
function Clear-Fixtures { Get-ChildItem $Tmp -File | Remove-Item -Force }

# 1. a while loop that sleeps = a wait loop
Clear-Fixtures
New-Fixture 'loop_while.ps1' "while (-not (Test-Path 'x.done')) { Start-Sleep -Seconds 2 }`r`n" | Out-Null
$R = Invoke-SleepCheck
Check ($R.Code -eq 1 -and $R.Out -match 'FLAG.*loop_while\.ps1:1') 'while + Start-Sleep is flagged' $R.Out

# 2. do/until, for, foreach and the `sleep` alias are loops too
Clear-Fixtures
New-Fixture 'loop_do.ps1' "do {`r`n  sleep 1`r`n} until (Test-Path 'x')`r`n" | Out-Null
New-Fixture 'loop_for.ps1' "for (`$i = 0; `$i -lt 9; `$i++) { Start-Sleep -Milliseconds 200 }`r`n" | Out-Null
New-Fixture 'loop_foreach.ps1' "foreach (`$a in 1..3) { Start-Sleep 1 }`r`n" | Out-Null
$R = Invoke-SleepCheck
Check ($R.Code -eq 1 -and $R.Out -match 'loop_do\.ps1:2' -and $R.Out -match 'loop_for\.ps1:1' -and $R.Out -match 'loop_foreach\.ps1:1') 'do/until, for, foreach and the sleep alias are flagged' $R.Out

# 3. a sleep outside any loop is not a wait loop
Clear-Fixtures
New-Fixture 'single.ps1' "Start-Sleep -Milliseconds 500`r`nWrite-Output 'done'`r`n" | Out-Null
$R = Invoke-SleepCheck
Check ($R.Code -eq 0 -and $R.Out -notmatch 'FLAG') 'single Start-Sleep outside a loop passes' $R.Out

# 4. Wait-Process is flagged even without a loop
Clear-Fixtures
New-Fixture 'waitproc.ps1' "Wait-Process -Id 4242`r`n" | Out-Null
$R = Invoke-SleepCheck
Check ($R.Code -eq 1 -and $R.Out -match 'FLAG.*waitproc\.ps1:1') 'Wait-Process is flagged' $R.Out

# 5. text in strings and comments is not code
Clear-Fixtures
New-Fixture 'text_only.ps1' "# while (1) { Start-Sleep 1 } is forbidden`r`n`$m = 'attendre (Start-Sleep 120) ou Wait-Process'`r`nWrite-Output `$m`r`n" | Out-Null
$R = Invoke-SleepCheck
Check ($R.Code -eq 0 -and $R.Out -notmatch 'FLAG') 'Start-Sleep inside a string or a comment passes' $R.Out

# 6. allow file : a listed script passes, a non-listed one is still flagged
Clear-Fixtures
New-Fixture 'old_poll.ps1' "while (`$true) { Start-Sleep 1 }`r`n" | Out-Null
New-Fixture 'new_poll.ps1' "while (`$true) { Start-Sleep 1 }`r`n" | Out-Null
$Allow = New-Fixture 'allow.txt' "# grandfathered`r`nold_poll.ps1 : polls a fake file in a test`r`n"
$R = Invoke-SleepCheck @('-AllowFile', $Allow)
Check ($R.Code -eq 1 -and $R.Out -match 'FLAG.*new_poll\.ps1:1' -and $R.Out -notmatch 'FLAG.*old_poll\.ps1') 'allow file spares the listed script only' $R.Out

# 7. every script of the tool folder passes with the committed allow file (no new wait loop)
$RR = & powershell -NoProfile -ExecutionPolicy Bypass -File $Check -Root $Root 2>&1 | Out-String
Check ($LASTEXITCODE -eq 0 -and $RR -match 'PASS') 'Tools\AutoJourney has no un-listed wait loop' $RR
Check (Test-Path (Join-Path $Here 'sleep_loop_allow.txt')) 'sleep_loop_allow.txt exists next to the check'

# 8. the rule is written in brief_commun.md 3d : build_wait.ps1 or a background command with notification
$Brief = @(@(Get-Content (Join-Path $Here 'brief_commun.md') -Encoding UTF8) | Where-Object { $_ -match '^3d\.' })
Check ($Brief.Count -eq 1 -and $Brief[0] -match 'build_wait\.ps1' -and $Brief[0] -match 'run_in_background' -and $Brief[0] -match 'notification') 'brief_commun.md 3d names build_wait.ps1 and run_in_background with notification' ($Brief -join ' ')

Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($Fails -gt 0) { Write-Output "sleep_loop_check_test : $Fails FAIL" ; exit 1 }
Write-Output 'sleep_loop_check_test : all PASS'
exit 0
