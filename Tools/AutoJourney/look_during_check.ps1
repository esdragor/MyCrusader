# look_during_check.ps1 : an action that LASTS needs a "during" capture (L19-5, Auto_Journey_Checklist.md ; D869b : the "instant"
# mounting of deploy went through a before/after pair, a .look cannot judge a duration from two still frames). Read-only, no editor.
# Usage : powershell -ExecutionPolicy Bypass -File <worktree>\Tools\AutoJourney\look_during_check.ps1 -Look <name>.look -Scenario <name>.txt
#   (model : look_template.look + look_template.txt in this folder). Exit 0 = PASS, 1 = at least one FAIL line, 2 = file not found.
# The scenario declares the duration of its action in a comment line `# DUREE: <seconds> s <what lasts>` or `# DUREE: aucune`.
# With a duration, FAIL lines :
#   NO_DUREE        the .txt has no DUREE line (say how long the action lasts, or aucune)
#   MISSING_DURING  the .look has no capture named <x>_during (or <x>_pendant)
#   NOT_TAKEN       the .look names it but the .txt never runs `capture <x>_during`
#   ORDER           it is captured after an <x>_after / <x>_apres capture
#   NOT_SAID        its .look line does not say "pendant" / "during" (the agent opening the PNG must know it is mid-action)
#   TOO_SOON        no `wait` / `frames` between the last command (the action's trigger) and the capture : nothing has started yet
#   TOO_LATE        `wait` + `frames` (counted at 30 images/s, the slowest) between the trigger and the capture reach the duration :
#                   the action is over ; a `wait X` is exact game time, `frames N` follows the frame rate (deploy_timing_test.ps1)
param([Parameter(Mandatory = $true)][string]$Look, [Parameter(Mandatory = $true)][string]$Scenario)
$ErrorActionPreference = 'Stop'
foreach ($f in $Look, $Scenario) {
  if (-not (Test-Path -LiteralPath $f -PathType Leaf)) { Write-Output "look_during_check : file not found: $f"; exit 2 }
}
$Utf8 = New-Object Text.UTF8Encoding $false
$LookLines = [IO.File]::ReadAllLines($Look, $Utf8)
$Lines = @([IO.File]::ReadAllLines($Scenario, $Utf8) | ForEach-Object { $_.Trim() })
$Fails = 0
function Fail([string]$Code, [string]$Text) { $script:Fails++; Write-Output "FAIL $Code $Text" }

$Dur = $null
foreach ($l in $Lines) {
  if ($l -match '^#\s*DUREE\s*:\s*(aucune|[0-9]+(?:[.,][0-9]+)?)') {
    $v = $Matches[1]
    if ($v -eq 'aucune') { $Dur = 0.0 } else { $Dur = [double]::Parse($v.Replace(',', '.'), [Globalization.CultureInfo]::InvariantCulture) }
    break
  }
}
if ($null -eq $Dur) {
  Fail 'NO_DUREE' "$Scenario : add a line '# DUREE: <seconds> s <what lasts>' or '# DUREE: aucune'"
  Write-Output 'look_during_check : 1 FAIL'
  exit 1
}
if ($Dur -le 0) { Write-Output 'PASS look_during_check : DUREE aucune, no during capture required'; exit 0 }

# captures named by the .look : "<name> | <what to see>"
$Named = [ordered]@{}
foreach ($l in $LookLines) {
  if ($l -match '^\s*#' -or $l -notmatch '^\s*(\S+)\s*\|\s*(.*)$') { continue }
  $Named[$Matches[1]] = $Matches[2]
}
$DuringNames = @($Named.Keys | Where-Object { $_ -match '_(during|pendant)$' })
if ($DuringNames.Count -eq 0) { Fail 'MISSING_DURING' "$Look : DUREE $Dur s but no capture named <x>_during / <x>_pendant" }

foreach ($name in $DuringNames) {
  $idx = -1; $afterIdx = -1
  for ($i = 0; $i -lt $Lines.Count; $i++) {
    if ($Lines[$i] -match '^capture\s+(\S+)\s*$') {
      $c = $Matches[1]
      if ($c -eq $name -and $idx -lt 0) { $idx = $i }
      if ($c -match '_(after|apres)$' -and $afterIdx -lt 0) { $afterIdx = $i }
    }
  }
  if ($idx -lt 0) { Fail 'NOT_TAKEN' "$name is in the .look but $Scenario never runs 'capture $name'"; continue }
  if ($afterIdx -ge 0 -and $afterIdx -lt $idx) { Fail 'ORDER' "$name is captured (line $($idx + 1)) after the after capture (line $($afterIdx + 1))"; continue }
  $said = $Named[$name]
  $plain = $said.Normalize([Text.NormalizationForm]::FormD) -replace '\p{Mn}', ''
  if ($plain -notmatch '(?i)\b(pendant|during)\b') { Fail 'NOT_SAID' "$name : its .look line must say PENDANT / DURING the action" }
  # time between the trigger (the last command that is not a wait / frames / note / comment / capture) and the capture
  $trigger = -1
  for ($i = $idx - 1; $i -ge 0; $i--) {
    $l = $Lines[$i]
    if ($l -eq '' -or $l -match '^(#|note\b|capture\b|wait\s|frames\s)') { continue }
    $trigger = $i; break
  }
  $min = 0.0; $max = 0.0
  for ($i = $trigger + 1; $i -lt $idx; $i++) {
    if ($Lines[$i] -match '^wait\s+([0-9]+(?:\.[0-9]+)?)') { $s = [double]::Parse($Matches[1], [Globalization.CultureInfo]::InvariantCulture); $min += $s; $max += $s }
    elseif ($Lines[$i] -match '^frames\s+([0-9]+)') { $n = [int]$Matches[1]; $min += $n / 150.0; $max += $n / 30.0 }
  }
  if ($min -le 0) { Fail 'TOO_SOON' "$name : no wait / frames between the trigger and the capture (line $($idx + 1)) : nothing has started" }
  elseif ($max -ge $Dur) { Fail 'TOO_LATE' ("{0} : up to {1:N2} s between the trigger and the capture, the action lasts {2:N2} s : it may be over" -f $name, $max, $Dur) }
  else { Write-Output ("OK {0} : {1:N2} to {2:N2} s into an action of {3:N2} s" -f $name, $min, $max, $Dur) }
}
if ($Fails -gt 0) { Write-Output "look_during_check : $Fails FAIL"; exit 1 }
Write-Output 'PASS look_during_check'
exit 0
