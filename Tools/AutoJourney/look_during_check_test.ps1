# look_during_check_test.ps1 : test of look_during_check.ps1 (L19-5, SAURON-V5-1515). ASCII only, no editor launched.
# An action that lasts (montage, march, build, cast) needs a "during" capture in the .look: a .look cannot judge a duration
# from a before/after pair (D869b : the "instant" mounting of deploy went through).
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (one PASS/FAIL line per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'look_during_check.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Put([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding $false)) }
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('look-during-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null

$GoodLook = "# <capture> | what to see`r`nx_before | idle`r`nx_during | 0.6 s after the key, DURING the mounting: a half bar`r`nx_after | done`r`n"
$GoodTxt = "# DUREE: 1.5 s mounting of the engine`r`nnote 1. before`r`ncapture x_before`r`nhol.UI.Key D`r`nwait 0.6`r`ncapture x_during`r`nwait 2`r`ncapture x_after`r`nquit`r`n"

# Run the tool on a (look, scenario) pair, return @{ Code; Out }
function Run([string]$Case, [string]$LookText, [string]$TxtText) {
  $L = Join-Path $Tmp "$Case.look"; $S = Join-Path $Tmp "$Case.txt"
  Put $L $LookText; Put $S $TxtText
  $Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Look $L -Scenario $S 2>&1 | ForEach-Object { "$_" })
  return @{ Code = $LASTEXITCODE; Out = ($Out -join "`n") }
}

Check (Test-Path $Tool) 'look_during_check.ps1 exists' $Tool
if (Test-Path $Tool) {
  $R = Run 'good' $GoodLook $GoodTxt
  Check ($R.Code -eq 0) 'good pair: exit 0' "code $($R.Code) : $($R.Out)"
  Check ($R.Out -match 'PASS') 'good pair: prints PASS' $R.Out

  $R = Run 'nodur' $GoodLook ($GoodTxt -replace '# DUREE: 1.5 s mounting of the engine', '# nothing declared')
  Check ($R.Code -eq 1 -and $R.Out -match 'NO_DUREE') 'no DUREE line: FAIL NO_DUREE' "code $($R.Code) : $($R.Out)"

  $R = Run 'none' ($GoodLook -replace "x_during[^\r]*\r\n", '') ($GoodTxt -replace '# DUREE: 1.5 s mounting of the engine', '# DUREE: aucune' -replace "wait 0.6\r\ncapture x_during\r\n", '')
  Check ($R.Code -eq 0) 'DUREE aucune and no during capture: exit 0' "code $($R.Code) : $($R.Out)"

  $R = Run 'noduringlook' ($GoodLook -replace "x_during[^\r]*\r\n", '') $GoodTxt
  Check ($R.Code -eq 1 -and $R.Out -match 'MISSING_DURING') 'lasting action, no during line in the .look: FAIL MISSING_DURING' "code $($R.Code) : $($R.Out)"

  $R = Run 'notaken' $GoodLook ($GoodTxt -replace "capture x_during\r\n", '')
  Check ($R.Code -eq 1 -and $R.Out -match 'NOT_TAKEN') 'during line in the .look, never captured by the .txt: FAIL NOT_TAKEN' "code $($R.Code) : $($R.Out)"

  $R = Run 'order' $GoodLook ($GoodTxt -replace "capture x_during\r\nwait 2\r\ncapture x_after\r\n", "capture x_after`r`nwait 2`r`ncapture x_during`r`n")
  Check ($R.Code -eq 1 -and $R.Out -match 'ORDER') 'during captured after the after capture: FAIL ORDER' "code $($R.Code) : $($R.Out)"

  $R = Run 'late' $GoodLook ($GoodTxt -replace 'wait 0.6', 'wait 2')
  Check ($R.Code -eq 1 -and $R.Out -match 'TOO_LATE') 'wait 2 s before a 1.5 s action ends: FAIL TOO_LATE' "code $($R.Code) : $($R.Out)"

  $R = Run 'frames' $GoodLook ($GoodTxt -replace 'wait 0.6', 'frames 60')
  Check ($R.Code -eq 1 -and $R.Out -match 'TOO_LATE') 'frames 60 (2 s at 30 fps) before a 1.5 s action ends: FAIL TOO_LATE' "code $($R.Code) : $($R.Out)"

  $R = Run 'soon' $GoodLook ($GoodTxt -replace 'wait 0.6\r\n', '')
  Check ($R.Code -eq 1 -and $R.Out -match 'TOO_SOON') 'no wait at all before the during capture: FAIL TOO_SOON' "code $($R.Code) : $($R.Out)"

  $R = Run 'unsaid' ($GoodLook -creplace 'DURING', 'at') $GoodTxt
  Check ($R.Code -eq 1 -and $R.Out -match 'NOT_SAID') '.look line of the during capture never says it is during: FAIL NOT_SAID' "code $($R.Code) : $($R.Out)"

  # The shipped model must pass its own check, and be named like the rule says.
  $ModL = Join-Path $Here 'look_template.look'; $ModS = Join-Path $Here 'look_template.txt'
  Check ((Test-Path $ModL) -and (Test-Path $ModS)) 'model look_template.look + look_template.txt exist' "$ModL / $ModS"
  if ((Test-Path $ModL) -and (Test-Path $ModS)) {
    $Out = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool -Look $ModL -Scenario $ModS 2>&1 | ForEach-Object { "$_" })
    Check ($LASTEXITCODE -eq 0) 'the model passes its own check' ($Out -join "`n")
  }
}
Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($Fails -gt 0) { Write-Output "look_during_check_test : $Fails FAIL"; exit 1 }
Write-Output 'look_during_check_test : all PASS'
