# verify_tip_test.ps1 (ARWEN-1255, prio:16) : teste verify_tip.ps1 sur un depot JETABLE avec un faux after_commit (aucun build). ASCII seulement.
# Cas : A tip vert -> UNE ligne PASS portant le sha du tip, le faux after_commit a vu HEAD = tip, la branche de depart est remise, code 0 ;
# B tip rouge -> UNE ligne FAIL, code 1, branche remise ; C worktree sale -> FAIL, aucun checkout ; D tip inconnu -> FAIL, code 1.
# Usage : powershell -NoProfile -ExecutionPolicy Bypass -File <ce fichier> ; code 0 = vert.
$ErrorActionPreference = 'Continue'
$Script = Join-Path $PSScriptRoot 'verify_tip.ps1'
$Base = Join-Path ([IO.Path]::GetTempPath()) ('verify_tip_test_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Base -Force | Out-Null
$fail = 0
function Check([bool] $Ok, [string] $Name) { if ($Ok) { Write-Output "PASS $Name" } else { Write-Output "FAIL $Name"; $script:fail++ } }
function G([string] $Dir, [string[]] $GitArgs) { $o = & git.exe -C $Dir -c user.name=t -c user.email=t@t -c core.autocrlf=false @GitArgs 2>&1 | Out-String; return $o.Trim() }
$Seen = "$Base\seen.txt"
Set-Content -Path "$Base\after_pass.ps1" -Value ('param([string]$w) ; (& git.exe -C $w rev-parse HEAD) | Set-Content -Path "' + $Seen + '" ; Write-Output "PASS build 12 s, tests 5/5" ; exit 0') -Encoding ASCII
Set-Content -Path "$Base\after_fail.ps1" -Value 'param([string]$w) ; Write-Output "FAIL tests 4/5 : red test x" ; exit 1' -Encoding ASCII

function New-Repo([string] $Name) {
  $r = "$Base\$Name"
  New-Item -ItemType Directory -Path $r -Force | Out-Null
  G $r @('init', '-q', '-b', 'main') | Out-Null
  Set-Content -Path "$r\a.txt" -Value 'a' -Encoding ASCII
  G $r @('add', '-A') | Out-Null; G $r @('commit', '-q', '-m', 'init') | Out-Null
  G $r @('checkout', '-q', '-b', 'tip-branch') | Out-Null
  Set-Content -Path "$r\b.txt" -Value 'b' -Encoding ASCII
  G $r @('add', '-A') | Out-Null; G $r @('commit', '-q', '-m', 'tip') | Out-Null
  G $r @('checkout', '-q', 'main') | Out-Null
  return $r
}
function Run-Tool([string] $Repo, [string] $TipName, [string] $After) {
  $lines = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Script -Tip $TipName -Root $Repo -AfterScript $After 2>&1 | ForEach-Object { "$_" } | Where-Object { $_.Trim() })
  return @{ Lines = $lines; Code = $LASTEXITCODE }
}

$r = New-Repo 'A'
$tipSha = G $r @('rev-parse', 'tip-branch')
$x = Run-Tool $r 'tip-branch' "$Base\after_pass.ps1"
Check ($x.Code -eq 0) "A code 0 (code vu : $($x.Code))"
Check ($x.Lines.Count -eq 1) "A une seule ligne (vues : $($x.Lines.Count) : $($x.Lines -join ' | '))"
Check (($x.Lines -join '') -match '^PASS' -and ($x.Lines -join '') -match $tipSha.Substring(0, 9)) 'A la ligne dit PASS et porte le sha du tip'
Check ((Test-Path $Seen) -and ((Get-Content $Seen -Raw).Trim() -eq $tipSha)) 'A le faux after_commit a tourne avec HEAD = tip'
Check ((G $r @('branch', '--show-current')) -eq 'main') 'A la branche de depart (main) est remise'

$r = New-Repo 'B'
$x = Run-Tool $r 'tip-branch' "$Base\after_fail.ps1"
Check ($x.Code -eq 1) "B code 1 (code vu : $($x.Code))"
Check ($x.Lines.Count -eq 1 -and ($x.Lines -join '') -match '^FAIL' -and ($x.Lines -join '') -match 'red test x') "B une ligne FAIL qui garde la cause ($($x.Lines -join ' | '))"
Check ((G $r @('branch', '--show-current')) -eq 'main') 'B la branche de depart est remise'

$r = New-Repo 'C'
Add-Content -Path "$r\a.txt" -Value 'sale' -Encoding ASCII
$x = Run-Tool $r 'tip-branch' "$Base\after_pass.ps1"
Check ($x.Code -eq 1 -and ($x.Lines -join '') -match '^FAIL') "C worktree sale : FAIL code 1 (code vu : $($x.Code))"
Check ((G $r @('branch', '--show-current')) -eq 'main') 'C aucun checkout'

$r = New-Repo 'D'
$x = Run-Tool $r 'nexiste-pas' "$Base\after_pass.ps1"
Check ($x.Code -eq 1 -and ($x.Lines -join '') -match '^FAIL') "D tip inconnu : FAIL code 1 (code vu : $($x.Code))"

try { Remove-Item -Recurse -Force $Base -ErrorAction SilentlyContinue } catch { }
if ($fail -gt 0) { Write-Output "=> $fail FAIL"; exit 1 } else { Write-Output '=> verify_tip_test : tout vert'; exit 0 }
