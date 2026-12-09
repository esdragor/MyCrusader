# essay_pending_test.ps1 : test of essay_pending.ps1 and of its session_gate -Phase Launch WARN (SAURON-1304, prio:29 axe 9). ASCII only, no editor launched.
# Covers the ordinary path AND the -Integration path of the gate, both with -AgentName (brief_commun.md 3n).
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (one PASS/FAIL line per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'essay_pending.ps1'
$Gate = Join-Path $Here 'session_gate.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Put([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding $false)) }
function Commit([string]$Repo, [string]$Subject, [string]$When) {
  $env:GIT_AUTHOR_DATE = $When; $env:GIT_COMMITTER_DATE = $When
  git -C $Repo commit --allow-empty -q -m $Subject 2>&1 | Out-Null
  Remove-Item Env:GIT_AUTHOR_DATE, Env:GIT_COMMITTER_DATE -ErrorAction SilentlyContinue
}
function Run([string[]]$ToolArgs) { $o = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool @ToolArgs 2>&1 | ForEach-Object { "$_" }); $script:Code = $LASTEXITCODE; $o }
$A = [string][char]0xC0   # capital A grave of the essay title tag
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('essay-pending-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Ret = Join-Path $Tmp 'Retours'
$Repo = Join-Path $Tmp 'repo'
$Repo0 = Join-Path $Tmp 'repo0'
New-Item -ItemType Directory -Path $Ret, $Repo, $Repo0 -Force | Out-Null
foreach ($r in $Repo, $Repo0) { git -C $r init -q 2>&1 | Out-Null; git -C $r config user.email t@example.com; git -C $r config user.name T; git -C $r config commit.gpgsign false }
Commit $Repo0 'initial' '2026-12-09T09:00:00+01:00'
Commit $Repo "Merge branch 'a' into integ-6" '2026-12-08T10:00:00+01:00'
Commit $Repo "Merge branch 'b' into integ-7" '2026-12-09T12:00:00+01:00'
Commit $Repo 'Merge main (docs only, abc1234) into integ-7' '2026-12-09T12:30:00+01:00'
Commit $Repo 'Docs: tracking' '2026-12-09T12:45:00+01:00'
$Head = "# [${A} ESSAYER] E-"
Put (Join-Path $Ret 'E-old.md') ($Head + "old : x`r`n`r`nRECETTE (2026-12-09 11:30, agent X) : vu.`r`n")
Put (Join-Path $Ret 'E-new.md') ($Head + "new : x`r`n`r`nRECETTE (2026-12-09 12:40, agent X) : vu.`r`n")
Put (Join-Path $Ret 'E-none.md') ($Head + "none : x`r`n`r`nSTATUT : LOGIQUE SEULEMENT`r`n")
Put (Join-Path $Ret 'E-dateonly.md') ($Head + "dateonly : x`r`n`r`nRejeu du 2026-12-09 par X.`r`n")
Put (Join-Path $Ret 'E-nextday.md') ($Head + "nextday : x`r`n`r`nRejeu du 2026-12-10 par X.`r`n")
Put (Join-Path $Ret 'E-approx.md') ($Head + "approx : x`r`n`r`nRECETTE (2026-12-09 12:3x, agent X) : vu.`r`n")
Put (Join-Path $Ret 'E-closed.md') ("# [ESSAY$([char]0xC9)] E-closed : x`r`n`r`nRejeu du 2025-01-01 10:00.`r`n")
Check (Test-Path $Tool) 'essay_pending.ps1 exists' $Tool
$Out = Run @('-Retours', $Ret, '-Repo', $Repo)
$Txt = $Out -join "`n"
Check ($Code -eq 0) 'report mode : exit code 0' "code=$Code out=$Txt"
foreach ($n in 'old', 'none', 'dateonly') { Check (@($Out -match "^A_REJOUER .*E-$n\.md").Count -eq 1) "lists E-$n (not replayed since the last integration)" $Txt }
foreach ($n in 'new', 'nextday', 'approx', 'closed') { Check (-not ($Txt -match "A_REJOUER .*E-$n\.md")) "does not list E-$n (replayed since, or not [A ESSAYER])" $Txt }
Check (@($Out -match '^A_REJOUER .*E-none\.md.*aucun').Count -eq 1) 'an essay with no stamp says "aucun" rejeu' $Txt
$Sha = (git -C $Repo log -1 --format=%h --grep='into integ-7' --grep='Merge branch' --all-match).Trim()
Check (@($Out -match "^essay_pending : 3 a rejouer, 3 rejoues depuis $Sha ").Count -eq 1) 'summary names the 12:00 integ-7 merge, not the later docs-only merge' "sha=$Sha $Txt"
$Strict = Run @('-Retours', $Ret, '-Repo', $Repo, '-Fail')
Check ($Code -eq 1) '-Fail : exit code 1 when something is listed' "code=$Code"
$Early = Run @('-Retours', $Ret, '-Repo', $Repo, '-Since', '2026-12-08 00:00')
Check (@($Early -match '^A_REJOUER ').Count -eq 1 -and @($Early -match '^A_REJOUER .*E-none').Count -eq 1) '-Since overrides the integration date (only the stamp-less essay remains)' ($Early -join ' | ')
$NoInteg = @(Run @('-Retours', $Ret, '-Repo', $Repo0))
Check ($Code -eq 0 -and @($NoInteg -match '^A_REJOUER').Count -eq 0 -and @($NoInteg -match 'aucune integration').Count -eq 1) 'repo without any integ-N merge : says so, lists nothing, exit 0' ($NoInteg -join ' | ')
$Bad = Run @('-Retours', (Join-Path $Tmp 'absent'), '-Repo', $Repo)
Check ($Code -ne 0) 'missing -Retours folder : refusal' ($Bad -join ' | ')
# session_gate -Phase Launch : WARN essay_pending on BOTH paths (ordinary and -Integration), with -AgentName transmitted (3n, SAURON-1010)
$GJour = Join-Path $Tmp 'Auto_Journey_Jour.md'
$Day = Get-Date -Format 'yyyy-MM-dd'
Put $GJour "## Agents du $Day`r`n`r`n| Agent | Worktree | Branche | Commits | x | C++ |`r`n"
Put (Join-Path $Tmp 'Auto_Journey_Checklist.md') "L9-1 : exemple`r`n"
$Wts = Join-Path $Tmp 'wts'
New-Item -ItemType Directory -Path $Wts -Force | Out-Null
$env:HOL_GATE_SKIP_NW = '1'
foreach ($mode in @('', '-Integration')) {
  $lbl = if ($mode) { 'chemin -Integration' } else { 'chemin ordinaire' }
  foreach ($ag in 'WORK-1304', '0a-FILE-1304') {
    $ga = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Gate, '-Phase', 'Launch', '-Root', $Repo, '-NoCpp', '-End', '23:59', '-JourFile', $GJour, '-RetoursDir', $Ret, '-WorktreeRepo', $Repo, '-WorktreesDir', $Wts, '-AgentName', $ag)
    if ($mode) { $ga += $mode }
    $g = @(& powershell.exe $ga 2>&1 | ForEach-Object { "$_" })
    Check (@($g | Where-Object { $_ -match '^WARN .*essay_pending : 3 ' }).Count -eq 1) "session_gate Launch ($lbl, $ag) : WARN essay_pending names the 3 essays not replayed" ($g -join ' | ')
    Check (@($g | Where-Object { $_ -match '^FAIL .*essay_pending' }).Count -eq 0) "session_gate Launch ($lbl, $ag) : essay_pending is never a FAIL" ($g -join ' | ')
  }
}
# all replayed : PASS line instead of WARN
foreach ($n in 'old', 'none', 'dateonly') { Put (Join-Path $Ret "E-$n.md") ($Head + "$n : x`r`n`r`nRECETTE (2026-12-09 13:00, agent X) : vu.`r`n") }
foreach ($mode in @('', '-Integration')) {
  $lbl = if ($mode) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $ga = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Gate, '-Phase', 'Launch', '-Root', $Repo, '-NoCpp', '-End', '23:59', '-JourFile', $GJour, '-RetoursDir', $Ret, '-WorktreeRepo', $Repo, '-WorktreesDir', $Wts, '-AgentName', 'WORK-1304')
  if ($mode) { $ga += $mode }
  $g = @(& powershell.exe $ga 2>&1 | ForEach-Object { "$_" })
  Check (@($g | Where-Object { $_ -match '^PASS .*essay_pending' }).Count -eq 1 -and @($g | Where-Object { $_ -match 'essay_pending : \d+ a rejouer' -and $_ -match '^(WARN|FAIL)' }).Count -eq 0) "session_gate Launch ($lbl) : all replayed = PASS essay_pending" ($g -join ' | ')
}
Remove-Item Env:HOL_GATE_SKIP_NW -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
if ($Fails -gt 0) { Write-Output "essay_pending_test : $Fails FAIL"; exit 1 }
Write-Output 'essay_pending_test : all PASS'
exit 0
