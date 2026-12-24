# launch_wave_test.ps1 : test of launch_wave.ps1 (CELEBORN-1255, prio:12, axe 2 du 2026-12-11) and of the session_gate Launch guard "a Jour row without a started agent 2 min after its ENONCE = FAIL".
# No C++, no editor. The guard is tested on the ordinary path AND on the -Integration path, with -AgentName passed (brief_commun.md 3n).
# Usage : powershell -ExecutionPolicy Bypass -File <this file>   (PASS/FAIL per case, exit 1 on any FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'launch_wave.ps1'
$GateTool = Join-Path $Here 'session_gate.ps1'
$Repo = (& git.exe -C $Here rev-parse --show-toplevel 2>$null | Out-String).Trim()
$Fv = Join-Path ([IO.Path]::GetTempPath()) 'launchwave-feuvert.txt'; [IO.File]::WriteAllText($Fv, 'test accord')
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') { if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" } }
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('launchwave-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null
$tk = 'T' + [char]0xE2 + 'che'
$d = Get-Date -Format 'yyyy-MM-dd'

# ---- launch_wave.ps1 : one call prepares every enonce of a wave and returns the list ----
$Jour = Join-Path $Tmp 'Auto_Journey_Jour.md'
$Ren = Join-Path $Tmp 'Rapports'
[IO.File]::WriteAllText($Jour, "## Agents du $d`r`n`r`n| Agent | Worktree | Branche | Commits | $tk | C++ |`r`n| OLD-1 | HeroesOfLiberty-Old | b | - | x | sans C++ |`r`n")
$Spec = Join-Path $Tmp 'wave.txt'
[IO.File]::WriteAllText($Spec, "# one agent per line : AGENT | ROOT | TASK | FLAGS`r`nW-1 | $Repo | task one | `r`n`r`nW-2 | $Repo | task two | -Minutes 20`r`n")
$out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Spec $Spec -FeuVert $Fv -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate)
$code = $LASTEXITCODE
$o = $out -join "`n"
Check ($code -eq 0) 'wave : code 0 when every agent is prepared' "code=$code out=$o"
Check ((Test-Path (Join-Path $Ren 'ENONCE-W-1.txt')) -and (Test-Path (Join-Path $Ren 'ENONCE-W-2.txt'))) 'wave : one ENONCE-<AGENT>.txt per line of the spec' $o
Check ($o -match '(?m)^PASS W-1 arret 10:30 ' -and $o -match '(?m)^PASS W-2 arret 10:20 ') 'wave : launch_agent line per agent (flags -Minutes honoured)' $o
Check ($o -match '(?m)^LANCER W-1 : .*ENONCE-W-1\.txt' -and $o -match '(?m)^LANCER W-2 : .*ENONCE-W-2\.txt' -and $o -match 'aucune autre session Claude') 'wave : list of prompts the chief sends in ONE message of Agent calls' $o
Check ($o -match '(?m)^VAGUE 2/2 ') 'wave : last line VAGUE 2/2' $o
# CELEBORN-1025t (prio:3) : un agent -Cpp d'une vague a 45 min, un agent sans -Cpp 30 min ; la NOTE-CHEF le dit
$Spec3 = Join-Path $Tmp 'wave3.txt'
[IO.File]::WriteAllText($Spec3, "W-C | $Repo | task cpp | -Cpp`r`nW-S | $Repo | task script | `r`n")
$Ren3 = Join-Path $Tmp 'Rapports3'; $Jour3 = Join-Path $Tmp 'Jour3.md'; Copy-Item -LiteralPath $Jour -Destination $Jour3 -Force   # own dir + journal : WAVE-<HHmmss>.txt of the first wave (same -Now) must stay intact for the check below
$o3 = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Spec $Spec3 -FeuVert $Fv -JourFile $Jour3 -EnonceDir $Ren3 -Now '10:00' -NoGate)) -join "`n"
Check ($o3 -match '(?m)^PASS W-C arret 10:45 ' -and $o3 -match '(?m)^PASS W-S arret 10:30 ') 'wave : -Cpp = 45 min, sans -Cpp = 30 min' $o3
Check ($o3 -match '(?m)^NOTE-CHEF : .*45 min') 'wave : NOTE-CHEF dit que les agents -Cpp ont 45 min (arrets differents)' $o3
# SAURON-1625t (prio:4 bis, bilan du test 12:03-13:03) : le chef passait -Minutes 35 a tous et un agent -Cpp perdait ses 45 min ; le plancher -Cpp gagne, WARN sur la ligne PASS et NOTE-CHEF dit que les arrets different, chemin ordinaire ET -Integration (brief_commun 3n)
foreach ($wi in @('', '-Integration ')) {
  $wlbl = if ($wi) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $SpecF = Join-Path $Tmp 'waveF.txt'
  [IO.File]::WriteAllText($SpecF, "WF-C$($wi.Length) | $Repo | task cpp | $($wi)-Cpp -Minutes 35`r`nWF-S$($wi.Length) | $Repo | task script | $($wi)-Minutes 35`r`n")
  $RenF = Join-Path $Tmp ('RapportsF' + $wi.Length); $JourF = Join-Path $Tmp ('JourF' + $wi.Length + '.md'); Copy-Item -LiteralPath $Jour -Destination $JourF -Force
  $oF = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Spec $SpecF -FeuVert $Fv -JourFile $JourF -EnonceDir $RenF -Now '10:00' -NoGate)) -join "`n"
  Check ($oF -match "(?m)^PASS WF-C$($wi.Length) arret 10:45 .* WARN -Minutes 35 plus court que le plancher -Cpp" -and $oF -match "(?m)^PASS WF-S$($wi.Length) arret 10:35 " -and $oF -notmatch "(?m)^PASS WF-S$($wi.Length) [^\r\n]*plancher") "wave ($wlbl) : -Cpp -Minutes 35 = plancher 45 + WARN, sans -Cpp -Minutes 35 reste 35" $oF
  Check ($oF -match "(?m)^LANCER WF-C$($wi.Length) : " -and $oF -match '(?m)^NOTE-CHEF : .*plancher') "wave ($wlbl) : l'agent releve est lance et NOTE-CHEF dit que le plancher -Cpp a joue" $oF
}
# FARAMIR-1813 (prio:4 a) : ~20 chief reports (CHEF-V1-1205 ... CHEF-VAGUE2-2102) show the chief's Agent call blocks until the LAST agent of the message ends (run_in_background has no effect) ;
# the chief reads this output right before sending the Agent calls, so it must carry the rule (one message, same stop for all, relaunch by round only), between the LANCER lines and the VAGUE line.
Check ($o -match '(?m)^NOTE-CHEF : .*BLOQUE' -and $o -match '(?m)^NOTE-CHEF : .*UN message' -and $o -match '(?s)LANCER W-2 : .*NOTE-CHEF : .*VAGUE 2/2') 'wave : NOTE-CHEF line (Agent call blocks, one message, same stop) between the LANCER lines and VAGUE' $o
Check ($o -notmatch '(?m)^LANCER [^\r\n]*NOTE-CHEF') 'wave : NOTE-CHEF is not part of a LANCER prompt' $o
Check (@(Get-ChildItem -LiteralPath $Ren -Filter 'WAVE-*.txt' -File -ErrorAction SilentlyContinue | Where-Object { $m = [IO.File]::ReadAllText($_.FullName); $m -match '(?m)^W-1\s*$' -and $m -match '(?m)^W-2\s*$' }).Count -ge 1) 'wave : WAVE-<HHmmss>.txt lists the agents of the wave (W-1, W-2)' (@(Get-ChildItem -LiteralPath $Ren -File | ForEach-Object Name) -join ',')
$jt = [IO.File]::ReadAllText($Jour)
Check ($jt -match '\| W-1 \|' -and $jt -match '\| W-2 \|') 'wave : both rows added to the Jour table' $jt
# one bad line does not stop the others
$Spec2 = Join-Path $Tmp 'wave2.txt'
[IO.File]::WriteAllText($Spec2, "W-3 | $Repo | task three |`r`nW-4 | C:\no\such\worktree | task four |`r`n")
$out2 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Spec $Spec2 -FeuVert $Fv -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate)
$code2 = $LASTEXITCODE
$o2 = $out2 -join "`n"
Check ($code2 -eq 1 -and $o2 -match '(?m)^PASS W-3 ' -and $o2 -match '(?m)^FAIL W-4 ' -and $o2 -match '(?m)^VAGUE 1/2 ') 'wave : a failing line is reported, the others are still prepared, code 1' "code=$code2 out=$o2"
Check ($o2 -notmatch '(?m)^LANCER W-4') 'wave : no prompt for a failed agent' $o2
# GALADRIEL-0955 (prio:331) : FLAGS "-Prio N" reach launch_agent.ps1 : a C++ line given to an agent without C++ = FAIL for that agent only, on the ordinary AND -Integration path (brief_commun 3n)
$WQ = Join-Path $Tmp 'wave_queue.md'
[IO.File]::WriteAllText($WQ, "- [ ] {prio:900 wt:X} (sans C++, outil) script seul`r`n- [ ] {prio:901 wt:X} (C++, lot) une ligne C++`r`n")
foreach ($wfl in @('', '-Integration ')) {
  $wl = if ($wfl) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $SpecQ = Join-Path $Tmp 'waveq.txt'
  [IO.File]::WriteAllText($SpecQ, "WQ-ok | $Repo | task ok | $($wfl)-Prio 900 |`r`nWQ-cpp | $Repo | task cpp | $($wfl)-Prio 901 |`r`n")
  $outQ = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Spec $SpecQ -FeuVert $Fv -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate -QueueFile $WQ -QueueRepo $Repo)
  $oQ = $outQ -join "`n"
  Check ($LASTEXITCODE -eq 1 -and $oQ -match '(?m)^PASS WQ-ok ' -and $oQ -match '(?m)^FAIL WQ-cpp : .*file_vs_main' -and $oQ -notmatch '(?m)^LANCER WQ-cpp' -and $oQ -match '(?m)^LANCER WQ-ok ') "wave ($wl) : -Prio 901 (ligne C++) sans -Cpp = FAIL de cet agent seul, l'autre est prepare" "code=$LASTEXITCODE out=$oQ"
}
# the gate receives -AgentName on the ordinary path and -Integration + -AgentName on the integration path
$ArgGate = Join-Path $Tmp 'arg_gate.ps1'
$ArgLog = Join-Path $Tmp 'gate_args.txt'
[IO.File]::WriteAllText($ArgGate, "[IO.File]::AppendAllText('$ArgLog', (`$args -join ' ') + '|' + `$env:HOL_WAVE_PREPARING + [Environment]::NewLine)`r`nWrite-Output 'PASS ok'`r`nexit 0`r`n")
$Spec3 = Join-Path $Tmp 'wave3.txt'
[IO.File]::WriteAllText($Spec3, "W-5 | $Repo | task five |`r`nINTEG-W6 | $Repo | task six | -Integration`r`n")
$out3 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Spec $Spec3 -FeuVert $Fv -JourFile $Jour -EnonceDir $Ren -Now '10:00' -GateScript $ArgGate)
$al = if (Test-Path $ArgLog) { @([IO.File]::ReadAllLines($ArgLog)) } else { @() }
Check ($al.Count -eq 2 -and $al[0] -match '-AgentName W-5' -and $al[0] -notmatch '-Integration') 'wave gate (ordinary path) : session_gate receives -AgentName' ($al -join ' // ')
Check ($al.Count -eq 2 -and $al[1] -match '-Integration' -and $al[1] -match '-AgentName INTEG-W6') 'wave gate (-Integration path) : session_gate receives -Integration AND -AgentName' ($al -join ' // ')
Check ($al.Count -eq 2 -and $al[0] -match '\|1$' -and $al[1] -match '\|1$') 'wave gate : HOL_WAVE_PREPARING=1 is set while the wave is being prepared' ($al -join ' // ')

# ---- session_gate -Phase Launch : a Jour row whose ENONCE is older than 2 min and whose agent never started = FAIL ----
$GD = Join-Path $Tmp 'gatedir'
$GRen = Join-Path $GD 'Rapports'
foreach ($w in 'WtA', 'WtB', 'WtC') { New-Item -ItemType Directory -Path (Join-Path $GD "HeroesOfLiberty-$w") -Force | Out-Null }
New-Item -ItemType Directory -Path $GRen -Force | Out-Null
[IO.File]::WriteAllText((Join-Path $GD 'HeroesOfLiberty-WtB\IN_USE.txt'), "OCCUPE par OKIN-1 ($d 10:01) : tache`r`nCPP: non`r`n")
$GJour = Join-Path $GD 'Auto_Journey_Jour.md'
[IO.File]::WriteAllText($GJour, "## Agents du $d`r`n`r`n| Agent | Worktree | Branche | Commits | $tk | C++ |`r`n| STALE-1 | HeroesOfLiberty-WtA | b | - | x | sans C++ |`r`n| OKIN-1 | HeroesOfLiberty-WtB | b | - | x | sans C++ |`r`n| FRESH-1 | HeroesOfLiberty-WtC | b | - | x | sans C++ |`r`n| REPD-1 | HeroesOfLiberty-WtC | b | - | x | sans C++ |`r`n| NOENON-1 | HeroesOfLiberty-WtC | b | - | x | sans C++ |`r`n")
[IO.File]::WriteAllText((Join-Path $GD 'Auto_Journey_Checklist.md'), "L9-1 : exemple`r`n")
foreach ($a in 'STALE-1', 'OKIN-1', 'FRESH-1', 'REPD-1') { [IO.File]::WriteAllText((Join-Path $GRen "ENONCE-$a.txt"), "Tu es $a`r`n") }
foreach ($a in 'STALE-1', 'OKIN-1', 'REPD-1') { (Get-Item (Join-Path $GRen "ENONCE-$a.txt")).LastWriteTime = (Get-Date).AddMinutes(-10) }
[IO.File]::WriteAllText((Join-Path $GRen 'REPD-1.md'), "rapport`r`n")
foreach ($mode in @('', '-Integration')) {
  $lbl = if ($mode) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $base = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $GateTool, '-Phase', 'Launch', '-Root', $Repo, '-NoCpp', '-JourFile', $GJour, '-WorktreesDir', $GD, '-EnonceDir', $GRen, '-FeuVert', $Fv, '-AgentName', 'NEW-1')
  if ($mode) { $base += $mode }
  $env:HOL_WAVE_PREPARING = ''
  $g = @(& powershell.exe @base 2>&1)
  $vf = @($g | Where-Object { $_ -match '^FAIL.*VAGUE-DEMARRAGE' })
  Check ($vf.Count -eq 1 -and $vf[0] -match 'STALE-1') "session_gate Launch ($lbl, -AgentName) : agent prepare depuis 10 min sans demarrage = FAIL VAGUE-DEMARRAGE" "out=$(($g | Where-Object { $_ -match 'VAGUE' }) -join '|')"
  Check (@($vf | Where-Object { $_ -match 'OKIN-1|FRESH-1|REPD-1|NOENON-1' }).Count -eq 0) "session_gate Launch ($lbl) : IN_USE OCCUPE, enonce de moins de 2 min, rapport present, sans enonce = pas de FAIL" "out=$($vf -join '|')"
  $env:HOL_WAVE_PREPARING = '1'
  $gw = @(& powershell.exe @base 2>&1)
  $env:HOL_WAVE_PREPARING = ''
  Check (@($gw | Where-Object { $_ -match '^FAIL.*VAGUE-DEMARRAGE' }).Count -eq 0 -and @($gw | Where-Object { $_ -match '^WARN.*VAGUE-DEMARRAGE' }).Count -eq 1) "session_gate Launch ($lbl) : pendant la preparation d'une vague (HOL_WAVE_PREPARING) = WARN, pas FAIL" "out=$(($gw | Where-Object { $_ -match 'VAGUE' }) -join '|')"
}
# ---- FARAMIR-1801 (prio:4, axe 4 du 2026-12-19) : the gate only blocks the launcher that belongs to the wave of the unstarted agent ----
# launch_wave.ps1 writes WAVE-<HHmmss>.txt (the agent names of the wave) next to the ENONCE files ; a launcher outside that wave (the main session : integration, essay, close) gets a WARN.
$WD = Join-Path $Tmp 'wavegate'
$WRen = Join-Path $WD 'Rapports'
New-Item -ItemType Directory -Path (Join-Path $WD 'HeroesOfLiberty-WtA') -Force | Out-Null
New-Item -ItemType Directory -Path $WRen -Force | Out-Null
$WJour = Join-Path $WD 'Auto_Journey_Jour.md'
[IO.File]::WriteAllText($WJour, "## Agents du $d`r`n`r`n| Agent | Worktree | Branche | Commits | $tk | C++ |`r`n| WAVE-A1 | HeroesOfLiberty-WtA | b | - | x | sans C++ |`r`n| WAVE-A2 | HeroesOfLiberty-WtA | b | - | x | sans C++ |`r`n| LONE-1 | HeroesOfLiberty-WtA | b | - | x | sans C++ |`r`n")
[IO.File]::WriteAllText((Join-Path $WD 'Auto_Journey_Checklist.md'), "L9-1 : exemple`r`n")
foreach ($a in 'WAVE-A1', 'WAVE-A2', 'LONE-1') { [IO.File]::WriteAllText((Join-Path $WRen "ENONCE-$a.txt"), "Tu es $a`r`n"); (Get-Item (Join-Path $WRen "ENONCE-$a.txt")).LastWriteTime = (Get-Date).AddMinutes(-10) }
[IO.File]::WriteAllText((Join-Path $WRen 'WAVE-101010.txt'), "WAVE-A1`r`nWAVE-A2`r`n")
foreach ($mode in @('', '-Integration')) {
  $lbl = if ($mode) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $wb = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $GateTool, '-Phase', 'Launch', '-Root', $Repo, '-NoCpp', '-JourFile', $WJour, '-WorktreesDir', $WD, '-EnonceDir', $WRen, '-FeuVert', $Fv)
  if ($mode) { $wb += $mode }
  $env:HOL_WAVE_PREPARING = ''
  $go = @(& powershell.exe @($wb + @('-AgentName', 'MAIN-INTEG-1')) 2>&1)
  Check (@($go | Where-Object { $_ -match '^FAIL.*VAGUE-DEMARRAGE' }).Count -eq 1 -and @($go | Where-Object { $_ -match '^FAIL.*VAGUE-DEMARRAGE.*LONE-1' }).Count -eq 1 -and @($go | Where-Object { $_ -match '^WARN.*VAGUE-DEMARRAGE.*WAVE-A1' }).Count -eq 1 -and @($go | Where-Object { $_ -match '^WARN.*VAGUE-DEMARRAGE.*WAVE-A2' }).Count -eq 1) "session_gate Launch ($lbl) : lanceur hors vague (principale) = WARN pour les agents d'une vague, FAIL seulement pour une ligne sans vague" "out=$(($go | Where-Object { $_ -match 'VAGUE' }) -join '|')"
  $gi = @(& powershell.exe @($wb + @('-AgentName', 'WAVE-A1')) 2>&1)
  Check (@($gi | Where-Object { $_ -match '^FAIL.*VAGUE-DEMARRAGE.*WAVE-A2' }).Count -eq 1 -and @($gi | Where-Object { $_ -match 'VAGUE-DEMARRAGE.*WAVE-A1 ' }).Count -eq 0) "session_gate Launch ($lbl) : lanceur de la meme vague = FAIL pour l'agent non demarre de SA vague" "out=$(($gi | Where-Object { $_ -match 'VAGUE' }) -join '|')"
}
Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ("launch_wave_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
