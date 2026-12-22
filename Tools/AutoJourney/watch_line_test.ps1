# watch_line_test.ps1 : test of watch_line.ps1 (SAURON-1304, prio:30 axe 10 : veilleur of ONE line when nothing changed). ASCII only, no editor launched.
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (one PASS/FAIL line per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'watch_line.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Put([string]$Path, [string]$Text) { [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding $false)) }
function NewRepo([string]$Dir) {
  New-Item -ItemType Directory -Path $Dir -Force | Out-Null
  git -C $Dir init -q 2>&1 | Out-Null; git -C $Dir config user.email t@example.com; git -C $Dir config user.name T; git -C $Dir config commit.gpgsign false
  Put (Join-Path $Dir 'f.txt') "one`n"; git -C $Dir add f.txt 2>&1 | Out-Null; git -C $Dir commit -q -m first 2>&1 | Out-Null
}
function Run([string[]]$ToolArgs) { $o = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Tool @ToolArgs 2>&1 | ForEach-Object { "$_" }); $script:Code = $LASTEXITCODE; , $o }
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('watch-line-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Main = Join-Path $Tmp 'main'; $Wts = Join-Path $Tmp 'wts'; $Rap = Join-Path $Tmp 'Rapports'; $State = Join-Path $Tmp 'watch.state'
NewRepo $Main; NewRepo (Join-Path $Wts 'HeroesOfLiberty-Alpha'); NewRepo (Join-Path $Wts 'HeroesOfLiberty-Beta')
New-Item -ItemType Directory -Path $Rap -Force | Out-Null
Put (Join-Path $Rap 'R1.md') "x`n"
$A = @('-Main', $Main, '-Docs', $Wts, '-ReportDir', $Rap, '-StateFile', $State)
Check (Test-Path $Tool) 'watch_line.ps1 exists' $Tool
$o = Run $A
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR ETAT-INITIAL ' -and (Test-Path $State)) 'first run : ONE line ETAT-INITIAL, state written, exit 0' "code=$Code out=$($o -join '|')"
$o = Run $A
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR RIEN ' -and $o[0].Length -lt 200) 'nothing changed : exactly ONE short line RIEN, exit 0' "code=$Code out=$($o -join '|')"
Put (Join-Path $Main 'f.txt') "two`n"; git -C $Main commit -q -am second 2>&1 | Out-Null
$o = Run $A
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR CHANGE .*main') 'new commit in main : ONE line CHANGE naming main, exit 3' "code=$Code out=$($o -join '|')"
$o = Run $A
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR RIEN ') 'after a CHANGE the state is updated : next run is RIEN' "code=$Code out=$($o -join '|')"
$wa = Join-Path $Wts 'HeroesOfLiberty-Alpha'
Put (Join-Path $wa 'f.txt') "two`n"; git -C $wa commit -q -am second 2>&1 | Out-Null
$o = Run $A
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match 'Alpha' -and $o[0] -notmatch 'Beta') 'new commit in one worktree : CHANGE names that worktree only' "code=$Code out=$($o -join '|')"
Put (Join-Path $Rap 'R2.md') "y`n"
$o = Run $A
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match 'rapports') 'new report file : CHANGE names rapports' "code=$Code out=$($o -join '|')"
$null = Run $A
$wb = Join-Path $Wts 'HeroesOfLiberty-Beta'
Put (Join-Path $wb 'f.txt') "dirty`n"
$o = Run $A
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match 'Beta') 'uncommitted tracked change in a worktree : CHANGE names it' "code=$Code out=$($o -join '|')"
$o = Run @('-Main', (Join-Path $Tmp 'absent'), '-Docs', $Wts, '-ReportDir', $Rap, '-StateFile', $State)
Check ($Code -eq 2) 'missing -Main repo : exit 2' "code=$Code out=$($o -join '|')"
# AXE 2 / prio:87 (SAURON-1424) : relance par LOT. With -Jour <Auto_Journey_Jour.md> -Lot <regex> the veilleur asks batch_report.ps1 for the lot (agents = Agent column of the
# table, filtered by -Lot) and stays quiet (exit 0) until EVERY agent of the lot has its 13 fields : ONE relance (exit 3) for N finished agents, never one per agent.
# The lot holds an ordinary agent AND an integration agent (INTEG-*), the two launch paths of brief_commun 3n (-Integration and ordinary).
$nv = 'NON V' + [char]0xC9 + 'RIFI' + [char]0xC9
$full = @('APPELS_DECLARES: 40', 'HEURE_DEBUT/HEURE_FIN: 10:00 / 10:20', 'PREMIER_BUILD: sans C++   BUILD: PASS', 'TEST_ROUGE: abc1234 + assertit l effet : oui   TEST_ROUGE_SEPARE: oui', 'COMMITS: 2, dernier a 10:15, merge_main_fait: oui', 'TESTS: 5/5 ; TESTS_TAUTOLOGIQUES: 0', 'ESSAIS: aucun', 'QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune', 'FAIT / RESTE:', "${nv}: rien", 'PROCESSUS_DETACHES: aucun', 'ANOMALIES_PROCESSUS: aucune', 'GIT_STATUS_PRINCIPALE: inchangee : oui', 'DIAGNOSTICS_AS: 0 erreur', 'EDITS_REFUSES: 0')
$Rap2 = Join-Path $Tmp 'Rapports2'; New-Item -ItemType Directory -Path $Rap2 -Force | Out-Null
$Jour = Join-Path $Tmp 'Jour.md'; $State2 = Join-Path $Tmp 'watch2.state'
Put $Jour ((@('## Agents du 2026-12-09', '', '| Agent | Worktree | Branche | Commits | Tache | C++ |', '| LOTA-1 | wt-a | br-a | - | ordinary | non |', '| INTEG-1 | wt-i | integ-1 | - | integration | non |', '| AUTRE-9 | wt-z | br-z | - | other lot | non |', '', '## Bilan') -join "`r`n") + "`r`n")
$L = @('-Main', $Main, '-Docs', $Wts, '-ReportDir', $Rap2, '-StateFile', $State2, '-Jour', $Jour, '-Lot', '^(LOTA|INTEG)-')
$o = Run $L
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR LOT-ATTEND .*0/2') 'lot : no report yet = ONE line LOT-ATTEND 0/2, exit 0 (AUTRE-9 filtered out)' "code=$Code out=$($o -join '|')"
Put (Join-Path $wb 'f.txt') "dirty again`n"; Put (Join-Path $Rap2 'LOTA-1.md') (($full -join "`r`n") + "`r`n")
$o = Run $L
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR LOT-ATTEND .*1/2') 'lot : ordinary agent finished, integration agent not : still waiting, NO relance (worktree and report changed meanwhile)' "code=$Code out=$($o -join '|')"
Put (Join-Path $Rap2 'INTEG-1.md') (($full -join "`r`n") + "`r`n")
$o = Run $L
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR LOT-FINI ' -and $o[0] -match 'BILAN LOT 2/2 finis' -and $o[0] -match 'INTEG-1 15/15' -and $o[0] -match 'LOTA-1 15/15') 'lot : both agents (ordinary + INTEG-*) finished = ONE line LOT-FINI with the BILAN LOT, exit 3' "code=$Code out=$($o -join '|')"
$o = Run $L
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR LOT-DEJA-FINI ') 'lot : already announced = ONE line LOT-DEJA-FINI, exit 0 (one relance only)' "code=$Code out=$($o -join '|')"
# WATCH-1625 : the veilleur also reads the agent reports Docs\Rapports\<NOM>-<HHmm>[suffix].md (NOM = worktree name in capitals). A worktree whose agent finished a check WITHOUT commit
# is not "idle" : activity = max(date of the last commit, LastWriteTime of its last agent report). Segment "sans activite 45 min : <Names>" at the end of CHANGE and of RIEN.
$Wts3 = Join-Path $Tmp 'wts3'; $Rap3 = Join-Path $Tmp 'Rapports3'; $State3 = Join-Path $Tmp 'watch3.state'
New-Item -ItemType Directory -Path $Rap3 -Force | Out-Null
$old2h = (Get-Date).AddHours(-2).ToString('yyyy-MM-ddTHH:mm:ss')
$env:GIT_AUTHOR_DATE = $old2h; $env:GIT_COMMITTER_DATE = $old2h
NewRepo (Join-Path $Wts3 'HeroesOfLiberty-Gamma'); NewRepo (Join-Path $Wts3 'HeroesOfLiberty-Delta')
Remove-Item Env:GIT_AUTHOR_DATE, Env:GIT_COMMITTER_DATE -ErrorAction SilentlyContinue
NewRepo (Join-Path $Wts3 'HeroesOfLiberty-Eps')
Put (Join-Path $Rap3 'DELTA-1400.md') "old report`n"; (Get-Item (Join-Path $Rap3 'DELTA-1400.md')).LastWriteTime = (Get-Date).AddHours(-2)
Put (Join-Path $Rap3 'ENONCE-GAMMA-1600.md') "not an agent report`n"
$W = @('-Main', $Main, '-Docs', $Wts3, '-ReportDir', $Rap3, '-StateFile', $State3)
$o = Run $W
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR ETAT-INITIAL ') 'reports : first run on 3 worktrees = ETAT-INITIAL' "code=$Code out=$($o -join '|')"
Put (Join-Path $Rap3 'GAMMA-1620.md') "fresh report`n"; (Get-Item (Join-Path $Rap3 'GAMMA-1620.md')).LastWriteTime = (Get-Date).AddMinutes(-10)
$o = Run $W
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match 'Gamma rapport GAMMA-1620' -and $o[0] -notmatch 'Delta [0-9a-f]' -and $o[0] -notmatch 'Eps') '(a) new report without commit : CHANGE names the report "Gamma rapport GAMMA-1620"' "code=$Code out=$($o -join '|')"
Check ($o[0] -match 'sans activite 45 min : Delta$') '(c) commit and report 2 h old : Delta is in "sans activite 45 min" (last segment)' "out=$($o -join '|')"
Check ($o[0] -notmatch 'sans activite[^;]*Gamma') '(b) commit 2 h old but report 10 min old : Gamma is NOT in "sans activite"' "out=$($o -join '|')"
Check ($o[0] -notmatch 'sans activite[^;]*Eps') 'fresh commit : Eps is NOT in "sans activite"' "out=$($o -join '|')"
$o = Run $W
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR RIEN .*sans activite 45 min : Delta$') 'reports : nothing changed = ONE line RIEN that still carries "sans activite 45 min : Delta", exit 0' "code=$Code out=$($o -join '|')"
$o = Run ($W + @('-Now', (Get-Date).AddHours(3).ToString('yyyy-MM-dd HH:mm')))
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match 'sans activite 45 min : Delta, Eps, Gamma$') '-Now 3 h later : every worktree is idle (Delta, Eps, Gamma)' "code=$Code out=$($o -join '|')"
# CELEBORN-1255 (prio:14) : a report is tied to its worktree by the "Worktree <path> (branche ...)" field of its ENONCE-<AGENT>.txt, not by the name prefix
# (the INTEG-* of the Haldir worktree did not count : false "sans activite" at 17:38 ; an agent named IRIS working in the Jade worktree).
$Wts4 = Join-Path $Tmp 'wts4'; $Rap4 = Join-Path $Tmp 'Rapports4'; $State4 = Join-Path $Tmp 'watch4.state'
New-Item -ItemType Directory -Path $Rap4 -Force | Out-Null
$env:GIT_AUTHOR_DATE = $old2h; $env:GIT_COMMITTER_DATE = $old2h
foreach ($n in 'Haldir', 'Iris', 'Jade') { NewRepo (Join-Path $Wts4 "HeroesOfLiberty-$n") }
Remove-Item Env:GIT_AUTHOR_DATE, Env:GIT_COMMITTER_DATE -ErrorAction SilentlyContinue
Put (Join-Path $Rap4 'ENONCE-INTEG-1700.txt') ("Tu es INTEG-1700 (x). Lis brief.`r`nARRET DUR a 18:00 (x).`r`nWorktree " + (Join-Path $Wts4 'HeroesOfLiberty-Haldir') + " (branche integ-9) ; sans C++.`r`nLis ta ligne.`r`n")
Put (Join-Path $Rap4 'ENONCE-IRIS-1710.txt') ("Tu es IRIS-1710 (x). Lis brief.`r`nARRET DUR a 18:00 (x).`r`nWorktree " + (Join-Path $Wts4 'HeroesOfLiberty-Jade') + " (branche b) ; sans C++.`r`nLis ta ligne.`r`n")
$V = @('-Main', $Main, '-Docs', $Wts4, '-ReportDir', $Rap4, '-StateFile', $State4)
$o = Run $V
Check ($Code -eq 0 -and $o[0] -match '^VEILLEUR ETAT-INITIAL ') 'enonce worktree : first run = ETAT-INITIAL' "code=$Code out=$($o -join '|')"
Put (Join-Path $Rap4 'INTEG-1700.md') "report`n"; (Get-Item (Join-Path $Rap4 'INTEG-1700.md')).LastWriteTime = (Get-Date).AddMinutes(-10)
Put (Join-Path $Rap4 'IRIS-1710.md') "report`n"; (Get-Item (Join-Path $Rap4 'IRIS-1710.md')).LastWriteTime = (Get-Date).AddMinutes(-10)
$o = Run $V
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match 'Haldir rapport INTEG-1700') 'enonce worktree : INTEG-1700 (prefix matches no worktree) is attributed to Haldir by the Worktree field of its ENONCE' "code=$Code out=$($o -join '|')"
Check ($o[0] -match 'Jade rapport IRIS-1710' -and $o[0] -notmatch 'Iris rapport') 'enonce worktree : IRIS-1710 working in Jade is attributed to Jade, not to Iris (the name prefix)' "out=$($o -join '|')"
Check ($o[0] -match 'sans activite 45 min : Iris$' -and $o[0] -notmatch 'sans activite[^;]*(Haldir|Jade)') 'enonce worktree : Haldir and Jade have a fresh report (not idle) ; Iris, with no report of its own, is the only idle one' "out=$($o -join '|')"
$o = Run $V
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR RIEN .*sans activite 45 min : Iris$') 'enonce worktree : nothing changed = ONE line RIEN, still only Iris idle' "code=$Code out=$($o -join '|')"
# SAURON-1813 (prio:311) : exit code 255 instead of 3 seen at 15:11. Two veilleur runs overlapping (monitor + manual run in the same minute) share ONE state file.
# (a) forced clock stepping across a line-hour change (15:10 -> 15:11 -> 15:12) : each run with a change = ONE line CHANGE carrying the forced HH:mm, exit 3 (never another code) ;
# (b) the state file held by another process (the overlapping run) : the contract is still ONE line and a code of the contract (2 = unusable), never raw .NET exception text,
#     never a false "everything changed" (code 3), and the state left untouched.
$Wts5 = Join-Path $Tmp 'wts5'; $Rap5 = Join-Path $Tmp 'Rapports5'; $State5 = Join-Path $Tmp 'watch5.state'
New-Item -ItemType Directory -Path $Rap5 -Force | Out-Null
NewRepo (Join-Path $Wts5 'HeroesOfLiberty-Kappa')
$wk = Join-Path $Wts5 'HeroesOfLiberty-Kappa'
$K = @('-Main', $Main, '-Docs', $Wts5, '-ReportDir', $Rap5, '-StateFile', $State5)
$null = Run ($K + @('-Now', '15:09'))
foreach ($hm in '15:10', '15:11', '15:12') {
  Put (Join-Path $wk 'f.txt') "dirty $hm`n"; git -C $wk commit -q -am "c $hm" 2>&1 | Out-Null
  $o = Run ($K + @('-Now', $hm))
  Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match "^VEILLEUR CHANGE $hm : .*Kappa") "forced clock $hm : a change = ONE line CHANGE with that HH:mm, exit 3 (not 255)" "code=$Code out=$($o -join '|')"
  $o = Run ($K + @('-Now', $hm))
  Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match "^VEILLEUR RIEN $hm ") "forced clock $hm : same state again = ONE line RIEN, exit 0" "code=$Code out=$($o -join '|')"
}
$before = [IO.File]::ReadAllText($State5)
Put (Join-Path $wk 'f.txt') "dirty overlap`n"; git -C $wk commit -q -am 'c overlap' 2>&1 | Out-Null
$lock = [IO.File]::Open($State5, [IO.FileMode]::Open, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
try { $o = Run ($K + @('-Now', '15:11')) } finally { $lock.Close() }
Check ($Code -eq 2 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR ERREUR ' -and $o[0] -notmatch 'Exception') 'state held by an overlapping run : ONE line ERREUR (no .NET exception text), exit 2, not a false CHANGE' "code=$Code out=$($o -join '|')"
Check ([IO.File]::ReadAllText($State5) -eq $before) 'state held by an overlapping run : the state file is left untouched' ''
$o = Run ($K + @('-Now', '15:12'))
Check ($Code -eq 3 -and $o.Count -eq 1 -and $o[0] -match 'Kappa') 'after the overlap : the change that was not consumed is still reported (exit 3)' "code=$Code out=$($o -join '|')"
# FARAMIR-2045 (prio:311, second pass) : the contract also holds when the state file cannot exist at all (missing folder, a folder in place of the file) : ONE line ERREUR, exit 2,
# never raw .NET exception text with code 0 (a missing folder used to answer exit 0 + 9 lines and never persist anything : every run then looked like a first run).
$o = Run @('-Main', $Main, '-Docs', $Wts5, '-ReportDir', $Rap5, '-StateFile', (Join-Path $Tmp 'nodir\watch6.state'))
Check ($Code -eq 2 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR ERREUR ' -and $o[0] -notmatch 'Exception') 'state file in a missing folder : ONE line ERREUR, exit 2 (not exit 0 + exception text)' "code=$Code lines=$($o.Count) out=$($o[0])"
$o = Run @('-Main', $Main, '-Docs', $Wts5, '-ReportDir', $Rap5, '-StateFile', $Rap5)
Check ($Code -eq 2 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR ERREUR ' -and $o[0] -notmatch 'Exception') 'state path is a folder : ONE line ERREUR, exit 2' "code=$Code lines=$($o.Count) out=$($o[0])"
# forced clock crossing the idle limit (45 min after the last activity) : the idle segment appears at the crossing, the code stays 0 (nothing changed) and the output ONE line
$State7 = Join-Path $Tmp 'watch7.state'; $I = @('-Main', $Main, '-Docs', $Wts5, '-ReportDir', $Rap5, '-StateFile', $State7)
$t0 = Get-Date
$null = Run ($I + @('-Now', $t0.AddMinutes(1).ToString('s')))
$o = Run ($I + @('-Now', $t0.AddMinutes(44).ToString('s')))
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR RIEN ' -and $o[0] -notmatch 'sans activite') 'forced clock 44 min after the last commit : RIEN without idle segment, exit 0' "code=$Code out=$($o -join '|')"
$o = Run ($I + @('-Now', $t0.AddMinutes(47).ToString('s')))
Check ($Code -eq 0 -and $o.Count -eq 1 -and $o[0] -match '^VEILLEUR RIEN .*sans activite 45 min : .*Kappa') 'forced clock crossing the idle limit : ONE line RIEN with the idle segment, exit 0' "code=$Code out=$($o -join '|')"
Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
if ($Fails -gt 0) { Write-Output "watch_line_test : $Fails FAIL"; exit 1 }
Write-Output 'watch_line_test : all PASS'
exit 0
