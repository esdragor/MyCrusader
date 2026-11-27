# essay_command_test.ps1 : test of essay_command.ps1 (L29-5, HALDIR-1127m1). ASCII only, no editor launched.
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (one PASS/FAIL line per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'essay_command.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Run([string[]]$ToolArgs) {
  $o = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool @ToolArgs 2>&1 | ForEach-Object { "$_" })
  [pscustomobject]@{ Code = $LASTEXITCODE; Out = ($o -join "`n").Trim() }
}
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('essay-command-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Wt = Join-Path $Tmp 'wt'
$Other = Join-Path $Tmp 'other'
New-Item -ItemType Directory -Path (Join-Path $Wt 'Tools\Scenarios'), (Join-Path $Other 'Tools\Scenarios') -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $Wt 'Tools\Scenarios\okscn.txt'), "waitlog x`r`n")
[IO.File]::WriteAllText((Join-Path $Wt 'Tools\Scenarios\play.ps1'), "# play`r`n")
Check (Test-Path $Tool) 'essay_command.ps1 exists' $Tool
if (Test-Path $Tool) {
  $Exact = "powershell -ExecutionPolicy Bypass -File $Wt\Tools\Scenarios\play.ps1 okscn -Root $Wt"
  $g = Run @('-Name', 'okscn', '-Root', $Wt)
  Check ($g.Code -eq 0) 'generate : exit 0' "code=$($g.Code) $($g.Out)"
  Check ($g.Out -ceq $Exact) 'generate : the exact copyable line (play.ps1 of the SAME worktree as -Root)' $g.Out
  $t = Run @('-Name', 'okscn', '-Root', $Wt, '-TimeoutSec', '120')
  Check ($t.Out -ceq ($Exact + ' -TimeoutSec 120')) 'generate : -TimeoutSec appended last' $t.Out
  $h = Run @('-Name', 'okscn', '-Root', $Wt, '-Hidden')
  Check ($h.Out -ceq ($Exact + ' -Hidden')) 'generate : -Hidden appended' $h.Out
  $m = Run @('-Name', 'nosuchscn', '-Root', $Wt)
  Check ($m.Code -eq 1) 'generate : scenario absent from the worktree = exit 1 (nothing printed that could be pasted)' "code=$($m.Code) $($m.Out)"
  Check (-not ($m.Out -match 'play\.ps1\s+nosuchscn')) 'generate : no command line printed for a missing scenario' $m.Out
  $b = Run @('-Name', 'ok scn;calc', '-Root', $Wt)
  Check ($b.Code -eq 1) 'generate : a scenario name with a space or a ; is refused' "code=$($b.Code)"
  $n = Run @('-Name', 'okscn', '-Root', (Join-Path $Tmp 'nowt'))
  Check ($n.Code -eq 1) 'generate : worktree without Tools\Scenarios\play.ps1 = exit 1' "code=$($n.Code)"
  $o = Run @('-Name', 'okscn', '-Root', $Other)
  Check ($o.Code -eq 1) 'generate : worktree whose play.ps1 is missing = exit 1' "code=$($o.Code)"
  # -Check : a hand-typed line is accepted only if the tool would have printed it
  $c1 = Run @('-Name', 'okscn', '-Root', $Wt, '-Check', "``$Exact``")
  Check ($c1.Code -eq 0) 'check : the generated line (in backticks, as in a fiche) = exit 0' "code=$($c1.Code) $($c1.Out)"
  $c2 = Run @('-Name', 'okscn', '-Root', $Wt, '-Check', "powershell -ExecutionPolicy Bypass -File $Other\Tools\Scenarios\play.ps1 okscn -Root $Wt")
  Check ($c2.Code -eq 1) 'check : play.ps1 of another worktree = exit 1 (deploy_far)' "code=$($c2.Code)"
  $c3 = Run @('-Name', 'okscn', '-Root', $Wt, '-Check', "powershell -ExecutionPolicy Bypass -File $Wt\Tools\Scenarios\play.ps1 -Root $Wt okscn")
  Check ($c3.Code -eq 1) 'check : another argument order = exit 1' "code=$($c3.Code)"
  $c4 = Run @('-Name', 'okscn', '-Root', $Wt, '-Check', "powershell -File $Wt\Tools\Scenarios\play.ps1 okscn -Root $Wt")
  Check ($c4.Code -eq 1) 'check : missing -ExecutionPolicy Bypass = exit 1' "code=$($c4.Code)"
  $c5 = Run @('-Name', 'okscn', '-Root', $Wt, '-TimeoutSec', '90', '-Check', ($Exact + ' -TimeoutSec 90'))
  Check ($c5.Code -eq 0) 'check : a line with the same -TimeoutSec = exit 0' "code=$($c5.Code) $($c5.Out)"
}
Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
if ($Fails -gt 0) { Write-Output "essay_command_test : $Fails FAIL"; exit 1 }
Write-Output 'essay_command_test : all PASS'
exit 0
