# watch_launch.ps1 : instrumented launcher of the veilleur (SAURON-2245, prio:311, brief_commun.md 3g).
# Why : a veilleur run was reported with exit code 255 instead of 3 (15:11), never reproduced : watch_line.ps1 only exits 0, 2 or 3 (swept by SAURON-1813,
# FARAMIR-2045, SAURON-2245 : direct, rtk, bash -c, cmd /c, Monitor loop, closed stdin / stdout, killed child). The 255 therefore comes from OUTSIDE the script
# (the caller that starts it or loses its child). This launcher is the caller to use ; it records what the veilleur never could :
#   one log line per run in -Log (default : <TEMP>\hol_watch_launch.log) : time, own pid, parent pid and name, ancestors, child exit code, duration, line counts ;
#   a run whose child code is outside {0, 2, 3} (or whose child cannot start) also logs "HORS CONTRAT" with the full stdout and stderr, and the launcher
#   answers ONE line "VEILLEUR ERREUR : ..." with exit 2 : the caller never sees a code outside the contract.
# Usage : watch_launch.ps1 [-Watch <watch_line.ps1>] [-Log <file>] [<every other argument goes to the watch script, e.g. -Now 15:11 -StateFile x>]
# Exit : 0 and 3 = those of the watch script, its single line passed through ; 2 = error (one line). Test : watch_launch_test.ps1.
param(
  [string]$Watch = '',
  [string]$Log = '',
  [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rest
)
$ErrorActionPreference = 'Continue'
if (-not $Watch) { $Watch = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'watch_line.ps1' }
if (-not $Log) { $Log = Join-Path ([IO.Path]::GetTempPath()) 'hol_watch_launch.log' }

function Get-Ancestors {
  $chain = @()
  try {
    $id = $PID
    for ($i = 0; $i -lt 4; $i++) {
      $p = Get-CimInstance Win32_Process -Filter "ProcessId=$id" -ErrorAction Stop
      if (-not $p) { break }
      $par = $p.ParentProcessId
      $q = Get-CimInstance Win32_Process -Filter "ProcessId=$par" -ErrorAction SilentlyContinue
      if (-not $q) { $chain += "$par(gone)"; break }
      $chain += "$par($($q.Name))"
      $id = $par
    }
  } catch { $chain += "ancestors-unreadable" }
  return $chain
}
function Write-LaunchLog([string]$text) {
  try { [IO.File]::AppendAllText($Log, $text + "`r`n", (New-Object Text.UTF8Encoding $false)) } catch { }
}
function Flat([string]$s) { if ($null -eq $s) { return '' }; $t = ($s -replace '\r?\n', ' / ').Trim(); if ($t.Length -gt 2000) { $t = $t.Substring(0, 2000) + '...' }; return $t }

$stamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
$anc = @(Get-Ancestors)
$ppid = if ($anc.Count -gt 0) { ($anc[0] -replace '\(.*$', '') } else { '?' }
$head = "$stamp pid=$PID ppid=$ppid chain=" + ($anc -join '>') + " watch=$Watch"

if (-not (Test-Path -LiteralPath $Watch -PathType Leaf)) {
  Write-LaunchLog "$head code=none HORS CONTRAT watch script absent"
  Write-Output "VEILLEUR ERREUR : script du veilleur introuvable ($Watch), voir $Log"
  exit 2
}

function Quote([string]$a) { if ($a -match '[\s"]') { return '"' + ($a -replace '"', '\"') + '"' } else { return $a } }
$argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Watch) + @($Rest | Where-Object { $null -ne $_ })
$psi = New-Object Diagnostics.ProcessStartInfo
$psi.FileName = 'powershell.exe'
$psi.Arguments = (($argList | ForEach-Object { Quote $_ }) -join ' ')
$psi.UseShellExecute = $false
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true
$psi.RedirectStandardInput = $true
$psi.CreateNoWindow = $true
$sw = [Diagnostics.Stopwatch]::StartNew()
$code = $null; $out = ''; $err = ''; $startErr = ''
try {
  $proc = [Diagnostics.Process]::Start($psi)
  $proc.StandardInput.Close()
  $errTask = $proc.StandardError.ReadToEndAsync()
  $out = $proc.StandardOutput.ReadToEnd()
  $proc.WaitForExit()
  $err = $errTask.Result
  $code = $proc.ExitCode
} catch { $startErr = [string]$_.Exception.Message }
$sw.Stop()

$outLines = @(($out -split '\r?\n') | Where-Object { $_.Trim() -ne '' })
$errLines = @(($err -split '\r?\n') | Where-Object { $_.Trim() -ne '' })
$summary = "$head code=$code ms=$($sw.ElapsedMilliseconds) outlines=$($outLines.Count) errlines=$($errLines.Count)"

if ($startErr -or ($null -eq $code) -or (@(0, 2, 3) -notcontains $code)) {
  $why = if ($startErr) { "demarrage impossible ($startErr)" } else { "code $code hors contrat 0/2/3" }
  Write-LaunchLog ("$summary HORS CONTRAT $why stdout=[" + (Flat $out) + "] stderr=[" + (Flat $err) + "]")
  Write-Output "VEILLEUR ERREUR : $why, voir $Log"
  exit 2
}
Write-LaunchLog $summary
foreach ($l in $outLines) { Write-Output $l }
exit $code
