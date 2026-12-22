# watch_launch_test.ps1 : test of watch_launch.ps1 (SAURON-2245, prio:311, 3g instrumentation of the veilleur launcher).
# Real chain : the launcher starts a child powershell on a watch script, reads its exit code / stdout / stderr, logs one line per run.
# Fake watch scripts give the child exit codes 0, 3, 255, a crash ; the real watch_line.ps1 gives the end-to-end case.
# Usage : powershell -ExecutionPolicy Bypass -File watch_launch_test.ps1   (exit 0 = all PASS)
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$launch = Join-Path $here 'watch_launch.ps1'
$real = Join-Path $here 'watch_line.ps1'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('watch_launch_test_' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmp | Out-Null
$fail = 0; $pass = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') {
  if ($ok) { $script:pass++; Write-Output "PASS $name" } else { $script:fail++; Write-Output "FAIL $name : $detail" }
}
function New-Fake([string]$name, [string]$body) { $p = Join-Path $tmp $name; [IO.File]::WriteAllText($p, $body, (New-Object Text.UTF8Encoding $false)); return $p }
function Invoke-Launch([string]$watch, [string]$log, [string[]]$extra = @()) {
  $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $launch, '-Watch', $watch, '-Log', $log) + $extra
  $out = & powershell.exe @a 2>&1 | ForEach-Object { [string]$_ }
  return [pscustomobject]@{ Code = $LASTEXITCODE; Lines = @($out) }
}

# 1. child exits 3 with one line : the launcher passes line and code through, logs code=3
$f3 = New-Fake 'fake3.ps1' "Write-Output 'VEILLEUR CHANGE 15:11 : fake'; exit 3"
$log1 = Join-Path $tmp 'l1.log'
$r = Invoke-Launch $f3 $log1
Check 'code 3 passed through' ($r.Code -eq 3) "code=$($r.Code)"
Check 'line passed through unchanged' (($r.Lines.Count -eq 1) -and ($r.Lines[0] -eq 'VEILLEUR CHANGE 15:11 : fake')) ($r.Lines -join '|')
$t1 = if (Test-Path $log1) { [IO.File]::ReadAllText($log1) } else { '' }
Check 'log records code=3 and the parent' (($t1 -match 'code=3') -and ($t1 -match 'ppid=\d+')) $t1

# 2. child exits 0
$f0 = New-Fake 'fake0.ps1' "Write-Output 'VEILLEUR RIEN 15:11'; exit 0"
$r = Invoke-Launch $f0 (Join-Path $tmp 'l2.log')
Check 'code 0 passed through' ($r.Code -eq 0) "code=$($r.Code)"

# 3. child exits 255 with two lines and stderr : outside the contract -> ONE line ERREUR, exit 2, evidence in the log
$f255 = New-Fake 'fake255.ps1' "Write-Output 'line one'; Write-Output 'line two'; [Console]::Error.WriteLine('boom-on-stderr'); exit 255"
$log3 = Join-Path $tmp 'l3.log'
$r = Invoke-Launch $f255 $log3
Check 'code 255 becomes exit 2' ($r.Code -eq 2) "code=$($r.Code)"
Check 'code 255 gives ONE ERREUR line naming 255' (($r.Lines.Count -eq 1) -and ($r.Lines[0] -match '^VEILLEUR ERREUR') -and ($r.Lines[0] -match '255')) ($r.Lines -join '|')
$t3 = if (Test-Path $log3) { [IO.File]::ReadAllText($log3) } else { '' }
Check 'log keeps the evidence of the 255 (code, stdout, stderr)' (($t3 -match 'HORS CONTRAT') -and ($t3 -match 'code=255') -and ($t3 -match 'line two') -and ($t3 -match 'boom-on-stderr')) $t3

# 4. watch script absent : ONE ERREUR line, exit 2 (never a code outside 0, 2, 3)
$r = Invoke-Launch (Join-Path $tmp 'absent.ps1') (Join-Path $tmp 'l4.log')
Check 'absent watch script gives exit 2' ($r.Code -eq 2) "code=$($r.Code)"
Check 'absent watch script gives ONE ERREUR line' (($r.Lines.Count -eq 1) -and ($r.Lines[0] -match '^VEILLEUR ERREUR')) ($r.Lines -join '|')

# 5. end to end on the real watch_line.ps1 (junk state = everything changed = exit 3)
$st = Join-Path $tmp 'real.state'; [IO.File]::WriteAllText($st, 'junk')
$log5 = Join-Path $tmp 'l5.log'
$r = Invoke-Launch $real $log5 @('-Now', '15:11', '-StateFile', $st)
Check 'real watch_line through the launcher : exit 3' ($r.Code -eq 3) "code=$($r.Code) out=$($r.Lines -join '|')"
Check 'real watch_line through the launcher : one CHANGE line' (($r.Lines.Count -eq 1) -and ($r.Lines[0] -match '^VEILLEUR CHANGE 15:11')) ($r.Lines -join '|')

Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
Write-Output "watch_launch_test : $pass PASS, $fail FAIL"
if ($fail -gt 0) { exit 1 }
Write-Output 'all PASS'
exit 0
