# launch_agent_test.ps1 : test de launch_agent.ps1 (L27-10, TOOLS-1125a). Aucun C++, aucun editeur, -NoGate (session_gate a son propre test) sauf le cas du faux gate.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier>   (PASS/FAIL par cas, code 1 s'il y a un FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'launch_agent.ps1'
# HALDIR-1100: -Root $Here is this repo; on an integ-N worktree launch_agent.ps1 (SAURON-1010) refuses it without -FeuVert, so every call passes a non-empty file.
$FvHere = Join-Path ([IO.Path]::GetTempPath()) 'launchagent-feuvert-here.txt'; [IO.File]::WriteAllText($FvHere, 'test accord')
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('launchagent-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null
$Jour = Join-Path $Tmp 'Auto_Journey_Jour.md'
$Ren = Join-Path $Tmp 'Rapports'
$d = Get-Date -Format 'yyyy-MM-dd'
$seed = "## Agents du $d`r`n`r`n### S$([char]0xE9)ance du soir (19:00 -> 23:00)`r`ntexte`r`n| Agent | Worktree | Branche | Commits | T$([char]0xE2)che | C++ |`r`n| OLD-1 | HeroesOfLiberty-Old | b | - | x | sans C++ |`r`n`r`n## Autre section`r`n| NOT-MINE | w | b | - | y | z |`r`n"
[IO.File]::WriteAllText($Jour, $seed)
$tache = "Ligne un de la tache`r`nLigne deux"
$outLines = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-1124x' -Root $Here -FeuVert $FvHere -Task 'tache de test' -Tache $tache -JourFile $Jour -EnonceDir $Ren -Now '21:30' -NoGate)
$code = $LASTEXITCODE
$out = $outLines -join "`n"
$file = Join-Path $Ren 'ENONCE-TEST-1124x.txt'
Check ($code -eq 0) 'code 0' "code=$code out=$out"
Check ($outLines.Count -eq 1) 'sortie : UNE seule ligne' "n=$($outLines.Count) out=$out"
Check ($out -match ('^' + [regex]::Escape("PASS TEST-1124x arret 22:00 enonce $file") + '( WARN [^\r\n]*)?$')) 'sortie : PASS <AGENT> arret HH:mm enonce <chemin> (22:00 = +30 min par defaut ; un WARN facultatif en queue, ELROND-1824)' $out
Check (Test-Path -LiteralPath $file) 'enonce : fichier ENONCE-<AGENT>.txt ecrit' $file
$e = if (Test-Path -LiteralPath $file) { [IO.File]::ReadAllText($file) } else { '' }
Check ($e -match 'ARR.T DUR . 22:00') 'enonce : ARRET DUR a +30 min (22:00)' $e
Check ($e -match '30 min ou 45 appels' -and $e -match 'deux t.ches de ta file . encha.ner') 'enonce : 30 min ou 45 appels, deux taches a enchainer' $e
Check ($e -match 'brief_commun\.md' -and $e -match 'agent_rules\.md') 'enonce : cite brief_commun.md et agent_rules.md' $e
Check ($e -match 'cha.ne d.appel' -and $e -match 'brief_commun\.md 3f') 'enonce sans C++ : prouve par la chaine d''appel (brief_commun 3f, L29-2)' $e
Check ($e -match 'Tu es TEST-1124x' -and $e -match 'tache de test' -and $e -match 'sans C\+\+') 'enonce : agent, tache, sans C++' $e
$n = @($e -split "`r?`n" | Where-Object { $_ -match '^(Tu es|ARR|Worktree|Lis ta ligne|T.CHE|Fichiers|Commits|Rapport)' }).Count
Check ($n -eq 8) 'enonce : 8 lignes' "n=$n"
Check ($e -match 'reponse finale de 3 lignes' -and $e -notmatch '6 lignes') 'enonce : reponse finale de 3 lignes (brief_commun : 3, pas 6)' $e
Check ($e -match "(?m)^Ligne un de la tache\r?\nLigne deux\r?\n") 'enonce : -Tache multi-ligne ajoute a la suite' $e
Check (-not $e.Contains([string][char]0xFEFF)) 'enonce : sans BOM'
$j = [IO.File]::ReadAllText($Jour)
$i1 = $j.IndexOf('| OLD-1 |'); $i2 = $j.IndexOf('| TEST-1124x |'); $i3 = $j.IndexOf('## Autre section')
Check ($i2 -gt $i1 -and $i2 -lt $i3) 'tableau : la ligne est apres OLD-1 et avant la section suivante' $j
Check ($j.Contains('| NOT-MINE |') -and $j -match "\r\n") 'tableau : le reste du fichier et les CRLF sont gardes'
$bcCpp = [IO.File]::ReadAllText((Join-Path $Here 'brief_commun.md'), [Text.Encoding]::UTF8)
$out2 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-2' -Root $Here -FeuVert $FvHere -Task 't2' -Cpp -JourFile $Jour -EnonceDir $Ren -Now '23:55' -NoGate) -join "`n"
$e2 = [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-2.txt'))
Check ($out2 -match '^PASS TEST-2 arret 00:40 enonce ' -and $e2 -match 'C\+\+ : raison') '-Cpp : mention C++ et arret apres minuit (23:55 + 45 min = 00:40)' "$out2 / $e2"
# CELEBORN-1025t (prio:3, bilan des branches non finies du 2026-12-24) : agent C++ = 45 min / 60 appels, agent script ou docs = 30 min / 45 appels ; -Minutes explicite gagne ; meme sur -Integration (75 min) et -Bug (60 min) les appels restent 60 avec -Cpp
Check ($e2 -match 'ARR.T DUR . 00:40' -and $e2 -match '45 min ou 60 appels' -and $e2 -notmatch '30 min ou 45 appels') '-Cpp : l''enonce dit 45 min ou 60 appels (pas 30 min ou 45 appels)' $e2
Check ($e2 -match '\(60 appels presque toujours' -and $e2 -notmatch '\(45 appels presque toujours') '-Cpp : l''etape VERIFIER cite 60 appels' $e2
Check (@($e2 -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8) '-Cpp : l''enonce reste a 8 lignes' $e2
$outC1 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-C1' -Root $Here -FeuVert $FvHere -Task 'tC1' -Cpp -Minutes 20 -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$eC1 = [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-C1.txt'))
# SAURON-1625t (prio:4 bis, bilan du test 12:03-13:03) : le chef de vague passait -Minutes 35 a tous et l'agent -Cpp perdait ses 45 min : un -Minutes plus court que le plancher -Cpp (45) ne le reduit plus (plancher + WARN), un -Minutes plus long reste
Check ($outC1 -match '^PASS TEST-C1 arret 10:45 ' -and $eC1 -match '45 min ou 60 appels' -and $eC1 -notmatch '20 min ou 60 appels') '-Cpp -Minutes 20 : le plancher -Cpp gagne (arret 10:45, 45 min, 60 appels)' "$outC1 / $eC1"
Check ($outC1 -match ' WARN -Minutes 20 plus court que le plancher -Cpp \(45 min\)') '-Cpp -Minutes 20 : WARN explicite sur la ligne PASS' $outC1
$outC5 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-C5' -Root $Here -FeuVert $FvHere -Task 'tC5' -Cpp -Minutes 35 -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
Check ($outC5 -match '^PASS TEST-C5 arret 10:45 ' -and $outC5 -match 'plancher -Cpp') '-Cpp -Minutes 35 (le cas du chef de vague) : arret 10:45' $outC5
$outC6 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-C6' -Root $Here -FeuVert $FvHere -Task 'tC6' -Cpp -Minutes 50 -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
Check ($outC6 -match '^PASS TEST-C6 arret 10:50 ' -and $outC6 -notmatch 'plancher') '-Cpp -Minutes 50 : un -Minutes plus long que le plancher gagne, sans WARN' $outC6
$outC7 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-C7' -Root $Here -FeuVert $FvHere -Task 'tC7' -Cpp -Integration -Minutes 20 -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
Check ($outC7 -match '^PASS TEST-C7 arret 10:45 ' -and $outC7 -match 'plancher -Cpp') '-Cpp -Integration -Minutes 20 : plancher 45 aussi sur le chemin -Integration (brief_commun 3n)' $outC7
$outC8 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-C8' -Root $Here -FeuVert $FvHere -Task 'tC8' -Minutes 20 -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
Check ($outC8 -match '^PASS TEST-C8 arret 10:20 ' -and $outC8 -notmatch 'plancher') 'sans -Cpp : -Minutes 20 reste a 20 min, sans WARN' $outC8
# le plancher -Cpp vaut aussi quand le gate est appele (chemin ordinaire et -Integration, -AgentName transmis) : un faux gate ne change rien a l'arret
$ArgGateC = Join-Path $Tmp 'argc_gate.ps1'; [IO.File]::WriteAllText($ArgGateC, "Write-Output 'PASS ok'`r`nexit 0`r`n")
foreach ($cIn in @($false, $true)) {
  $cn = if ($cIn) { 'TEST-C9I' } else { 'TEST-C9' }
  $cArgs = @('-Agent', $cn, '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tC9', '-Cpp', '-Minutes', '30', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-GateScript', $ArgGateC)
  if ($cIn) { $cArgs += '-Integration' }
  $oC9 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool @cArgs) -join "`n"
  Check ($oC9 -match ('^PASS ' + $cn + ' arret 10:45 ') -and $oC9 -match 'plancher -Cpp') ("-Cpp -Minutes 30 avec gate ($(if ($cIn) { 'chemin -Integration' } else { 'chemin ordinaire' })) : plancher 45") $oC9
}
$outC2 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-C2' -Root $Here -FeuVert $FvHere -Task 'tC2' -Cpp -Integration -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$eC2 = [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-C2.txt'))
Check ($outC2 -match '^PASS TEST-C2 arret 11:15 ' -and $eC2 -match '75 min ou 60 appels' -and $eC2 -match 'deux passes') '-Cpp -Integration : 75 min (Integration gagne sur -Cpp), 60 appels, deux passes (chemin -Integration, brief_commun 3n)' "$outC2 / $eC2"
$outC3 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-C3' -Root $Here -FeuVert $FvHere -Task 'tC3' -Cpp -Bug -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$eC3 = [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-C3.txt'))
Check ($outC3 -match '^PASS TEST-C3 arret 11:00 ' -and $eC3 -match '60 min ou 60 appels') '-Cpp -Bug : 60 min (Bug gagne sur -Cpp), 60 appels' "$outC3 / $eC3"
$outC4 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-C4' -Root $Here -FeuVert $FvHere -Task 'tC4' -Cpp -Recette -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
Check ($outC4 -match '^PASS TEST-C4 arret 10:45 ') '-Cpp -Recette : 45 min' $outC4
$outC5 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-C5' -Root $Here -FeuVert $FvHere -Task 'tC5' -Integration -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$eC5 = [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-C5.txt'))
Check ($outC5 -match '^PASS TEST-C5 arret 11:15 ' -and $eC5 -match '75 min ou 45 appels' -and $eC5 -notmatch '60 appels') 'sans -Cpp, sur -Integration : 75 min ou 45 appels (le plafond de 60 appels est pour le C++)' "$outC5 / $eC5"
Check ($bcCpp -match '(?m)^S.ance de FONCTIONS.*45 min ou 60 appels' -and $bcCpp -match '(?m)^S.ance de FONCTIONS.*30 min.*45 appels') 'brief_commun.md : agents C++ 45 min / 60 appels, agents script et docs 30 min / 45 appels (prio:3, 2026-12-24)'
Check ($e2 -notmatch 'cha.ne d.appel') '-Cpp : pas de mention de la chaine d''appel (raison C++ dite)' $e2
Check ($e2 -match 'build_wait\.ps1' -and $e2 -match 'binaire p.rim.' -and (Test-Path -LiteralPath (Join-Path $Here 'build_wait.ps1'))) '-Cpp : l''enonce dit binaire perime = build_wait.ps1 en premier (L15-6, FARAMIR-1145)' $e2
Check ($e -notmatch 'build_wait') 'sans -Cpp : pas de consigne de build dans l''enonce (FARAMIR-1145)' $e
Check ($e2 -notmatch 'Ligne un') 'sans -Tache : rien en plus'
$out3 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-3' -Root $Here -FeuVert $FvHere -Task 't3' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -Minutes 15 -NoGate) -join "`n"
Check ($out3 -match '^PASS TEST-3 arret 10:15 ' -and ([IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-3.txt')) -match '15 min ou 45 appels')) '-Minutes 15 reste possible' $out3
# -Bug (L29-3) : bug de cause inconnue -> l'enonce impose le run instrumente d'abord (brief_commun 3g) ; sans -Bug, rien
$out5 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-5' -Root $Here -FeuVert $FvHere -Task 't5' -Bug -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$e5 = if (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-5.txt')) { [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-5.txt')) } else { '' }
Check ($out5 -match '^PASS TEST-5 ' -and $e5 -match 'cause inconnue' -and $e5 -match 'run instrument' -and $e5 -match 'brief_commun\.md 3g') '-Bug : l''enonce impose le run instrumente d''abord (brief_commun 3g, L29-3)' "$out5 / $e5"
Check (@($e5 -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8) '-Bug : l''enonce reste a 8 lignes' $e5
Check ([IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-3.txt')) -notmatch 'cause inconnue') 'sans -Bug : pas de consigne de bug'
# SAURON-0937 (prio:27, REPONSES-1640 axe 7) : -Bug = agent de diagnostic dedie de 60 min (au lieu de tranches de 30 min) qui reprend le journal du bug ; -Minutes explicite gagne
Check ($out5 -match '^PASS TEST-5 arret 11:00 ' -and $e5 -match 'ARR.T DUR . 11:00') '-Bug : arret a +60 min (11:00)' "$out5 / $e5"
Check ($e5 -match '60 min ou 45 appels' -and $e5 -notmatch '30 min ou 45 appels') '-Bug : l''enonce dit 60 min' $e5
Check ($e5 -match 'diagnostic d.di.' -and $e5 -match 'journal') '-Bug : agent de diagnostic dedie qui reprend le journal du bug' $e5
$out5b = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-5B' -Root $Here -FeuVert $FvHere -Task 't5b' -Bug -Minutes 20 -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
Check ($out5b -match '^PASS TEST-5B arret 10:20 ') '-Bug -Minutes 20 : le -Minutes explicite gagne' $out5b
Check ([IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-3.txt')) -notmatch 'diagnostic d.di.') 'sans -Bug : pas de consigne de diagnostic dedie'
Check ($out3 -match '^PASS TEST-3 arret 10:15 ') 'sans -Bug : -Minutes 15 inchange'
# SAURON-0937 (prio:28, REPONSES-1640 axe 8) : -Recette = agent de recette de 45 min (30 min = 5 scenarios sans PNG regardes) ; -Minutes explicite gagne ; deux agents = deux lancements -Recette
$outR = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-R' -Root $Here -FeuVert $FvHere -Task 'tR' -Recette -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$eR = if (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-R.txt')) { [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-R.txt')) } else { '' }
Check ($outR -match '^PASS TEST-R arret 10:45 ' -and $eR -match 'ARR.T DUR . 10:45') '-Recette : arret a +45 min (10:45)' "$outR / $eR"
Check ($eR -match '45 min ou 45 appels' -and $eR -notmatch '30 min ou 45 appels') '-Recette : l''enonce dit 45 min' $eR
Check ($eR -match 'Recette' -and $eR -match 'PNG') '-Recette : l''enonce demande les PNG ouverts et vus' $eR
Check (@($eR -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8) '-Recette : l''enonce reste a 8 lignes' $eR
$outR2 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-R2' -Root $Here -FeuVert $FvHere -Task 'tR2' -Recette -Minutes 30 -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
Check ($outR2 -match '^PASS TEST-R2 arret 10:30 ') '-Recette -Minutes 30 : le -Minutes explicite gagne' $outR2
Check ([IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-3.txt')) -notmatch 'Recette') 'sans -Recette : pas de consigne de recette'
# -After (AXE 3, TOOLS-1128) : l'agent lance after_commit.ps1 apres son dernier commit vert et colle la ligne dans son rapport (brief_commun 3i) ; sans -After, rien
$out6 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-6' -Root $Here -FeuVert $FvHere -Task 't6' -After -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$e6 = if (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-6.txt')) { [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-6.txt')) } else { '' }
Check ($out6 -match '^PASS TEST-6 ' -and $e6 -match 'after_commit\.ps1' -and $e6.Contains($Here) -and $e6 -match 'AFTER_COMMIT' -and $e6 -match 'brief_commun\.md 3i') '-After : l''enonce demande after_commit.ps1 <worktree> et la ligne dans le rapport (brief_commun 3i)' "$out6 / $e6"
Check (@($e6 -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8) '-After : l''enonce reste a 8 lignes' $e6
Check ([IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-3.txt')) -notmatch 'after_commit') 'sans -After : pas de consigne after_commit'
# -Diag (AXE 6, TOOLS-1128) : diagnostic delegue, la principale ne lit jamais la sortie de gate_test / status.ps1 ; sans -Diag, rien
$out7 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-7' -Root $Here -FeuVert $FvHere -Task 't7' -Diag -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$e7 = if (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-7.txt')) { [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-7.txt')) } else { '' }
Check ($out7 -match '^PASS TEST-7 ' -and $e7 -match 'Diagnostic d.l.gu.' -and $e7 -match 'gate_test' -and $e7 -match 'status\.ps1' -and $e7 -match 'brief_commun\.md 3j') '-Diag : l''enonce delegue le diagnostic (gate_test, status.ps1) a l''agent (brief_commun 3j)' "$out7 / $e7"
Check (@($e7 -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8) '-Diag : l''enonce reste a 8 lignes' $e7
Check ([IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-3.txt')) -notmatch 'Diagnostic d') 'sans -Diag : pas de consigne de diagnostic'
# brief_commun.md porte les deux regles (3i : after_commit + champ AFTER_COMMIT ; 3j : diagnostic delegue)
$bc = [IO.File]::ReadAllText((Join-Path $Here 'brief_commun.md'))
Check ($bc -match '(?m)^3i\. .*after_commit\.ps1' -and $bc -match 'AFTER_COMMIT') 'brief_commun.md : regle 3i (after_commit.ps1, champ AFTER_COMMIT)'
Check ($bc -match '(?m)^3j\. .*gate_test' -and $bc -match '(?m)^3j\. .*status\.ps1') 'brief_commun.md : regle 3j (diagnostic delegue : gate_test, status.ps1)'
# -Integration (AXE 7, ELROND-0932b) : agent d'integration a 75 min qui enchaine fusion + passe suivante (brief_commun 3l) ; sans -Integration, 30 min et deux taches
$out8 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-8' -Root $Here -FeuVert $FvHere -Task 't8' -Integration -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$e8 = if (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-8.txt')) { [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-8.txt')) } else { '' }
Check ($out8 -match '^PASS TEST-8 arret 11:15 ' -and $e8 -match 'ARR.T DUR . 11:15') '-Integration : arret a +75 min (11:15)' "$out8 / $e8"
Check ($e8 -match '75 min ou 45 appels' -and $e8 -notmatch '30 min ou 45 appels') '-Integration : l''enonce dit 75 min' $e8
Check ($e8 -match 'deux passes' -and $e8 -match 'fusion' -and $e8 -match 'brief_commun\.md 3l') '-Integration : deux passes (fusion puis passe suivante), brief_commun 3l' $e8
Check (@($e8 -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8) '-Integration : l''enonce reste a 8 lignes' $e8
$out9 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-9' -Root $Here -FeuVert $FvHere -Task 't9' -Integration -Minutes 20 -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
Check ($out9 -match '^PASS TEST-9 arret 10:20 ') '-Integration -Minutes 20 : le -Minutes explicite gagne' $out9
Check ([IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-3.txt')) -notmatch 'deux passes') 'sans -Integration : pas de consigne de passes'
Check ($bc -match '(?m)^3l\. .*75 min' -and $bc -match '(?m)^3l\. .*fusion' ) 'brief_commun.md : regle 3l (integration : 75 min, fusion puis passe suivante)'
# SAURON-0950 : un '### Seance du soir' d'un ANCIEN jour (avant '## Agents du <date>') ne capte pas la ligne : elle va dans la section du jour
$sd = "S$([char]0xE9)ance du soir"; $tk = "T$([char]0xE2)che"
$hdr = "| Agent | Worktree | Branche | Commits | $tk | C++ |"
$JourOld = Join-Path $Tmp 'Jour_ancien.md'
[IO.File]::WriteAllText($JourOld, "## Agents du 2020-01-01`r`n`r`n### $sd (19:00 -> 23:00)`r`n$hdr`r`n| OLDDAY-1 | w | b | - | x | sans C++ |`r`n`r`n## Agents du $d`r`n`r`n### $sd (09:00 -> 13:00)`r`n$hdr`r`n| TODAY-1 | w | b | - | x | sans C++ |`r`n`r`n## Autre section`r`n| NOT-MINE | w | b | - | y | z |`r`n")
$outA = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-A' -Root $Here -FeuVert $FvHere -Task 'tA' -JourFile $JourOld -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$jA = [IO.File]::ReadAllText($JourOld)
$aOld = $jA.IndexOf('| OLDDAY-1 |'); $aToday = $jA.IndexOf("## Agents du $d"); $aNew = $jA.IndexOf('| TEST-A |'); $aTod1 = $jA.IndexOf('| TODAY-1 |'); $aOther = $jA.IndexOf('## Autre section')
Check ($outA -match '^PASS TEST-A ' -and $aNew -gt $aTod1 -and $aNew -lt $aOther) 'ancien jour + jour courant avec Seance du soir : la ligne va apres TODAY-1 (section du jour)' "$outA / $jA"
Check ($aNew -gt $aToday) 'ancien jour : la ligne n''est pas dans le tableau de l''ancien jour (avant ## Agents du <date>)' $jA
$JourOld2 = Join-Path $Tmp 'Jour_ancien2.md'
[IO.File]::WriteAllText($JourOld2, "## Agents du 2020-01-01`r`n`r`n### $sd (19:00 -> 23:00)`r`n$hdr`r`n| OLDDAY-1 | w | b | - | x | sans C++ |`r`n`r`n## Agents du $d`r`n`r`n$hdr`r`n| TODAY-1 | w | b | - | x | sans C++ |`r`n`r`n## Autre section`r`n")
$outB = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-B' -Root $Here -FeuVert $FvHere -Task 'tB' -JourFile $JourOld2 -EnonceDir $Ren -Now '10:00' -NoGate) -join "`n"
$jB = [IO.File]::ReadAllText($JourOld2)
Check ($outB -match '^PASS TEST-B ' -and $jB.IndexOf('| TEST-B |') -gt $jB.IndexOf('| TODAY-1 |') -and $jB.IndexOf('| TEST-B |') -gt $jB.IndexOf("## Agents du $d")) 'ancien jour + jour courant sans Seance du soir : la ligne va apres TODAY-1' "$outB / $jB"
# gate en echec : UNE ligne FAIL <premiere ligne FAIL du gate>, rien d'ecrit, code 1
$Gate =Join-Path $Tmp 'fake_gate.ps1'
[IO.File]::WriteAllText($Gate, "Write-Output 'PASS ok'`r`nWrite-Output 'FAIL launch : IN_USE.txt de Elrond occupe'`r`nWrite-Output 'FAIL autre'`r`nexit 1`r`n")
$jourBefore = [IO.File]::ReadAllText($Jour)
$out4 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-4' -Root $Here -FeuVert $FvHere -Task 't4' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -GateScript $Gate)
$code4 = $LASTEXITCODE
Check ($code4 -eq 1 -and $out4.Count -eq 1 -and $out4[0] -eq 'FAIL launch : IN_USE.txt de Elrond occupe') 'gate FAIL : code 1 et UNE ligne = premiere ligne FAIL du gate' "code=$code4 out=$($out4 -join '|')"
Check (-not (Test-Path (Join-Path $Ren 'ENONCE-TEST-4.txt')) -and [IO.File]::ReadAllText($Jour) -eq $jourBefore) 'gate FAIL : ni enonce ni ligne de tableau ecrits'
# SAURON-1010 : -Root <worktree d'integration> (branche integ-N) refuse sans feu vert ecrit (-FeuVert <fichier existant, non vide>) ; un autre worktree reste libre
$IntegRoot = Join-Path $Tmp 'HeroesOfLiberty-IntegTest'
New-Item -ItemType Directory -Path $IntegRoot -Force | Out-Null
& git.exe -C $IntegRoot init -q -b integ-999 2>&1 | Out-Null
$jourBeforeI = [IO.File]::ReadAllText($Jour)
$outI = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-I' -Root $IntegRoot -Task 'tI' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate)
$codeI = $LASTEXITCODE
Check ($codeI -eq 1 -and $outI.Count -eq 1 -and $outI[0] -match '^FAIL .*integ' -and $outI[0] -match 'feu vert') 'worktree d''integration (integ-N) sans feu vert : code 1 et UNE ligne FAIL qui cite integ et feu vert' "code=$codeI out=$($outI -join '|')"
Check (-not (Test-Path (Join-Path $Ren 'ENONCE-TEST-I.txt')) -and [IO.File]::ReadAllText($Jour) -eq $jourBeforeI) 'worktree d''integration refuse : ni enonce ni ligne de tableau ecrits'
$GreenFile = Join-Path $Tmp 'feu_vert.txt'
[IO.File]::WriteAllText($GreenFile, "Feu vert ecrit de l'utilisateur : lancer sur integ-999`r`n")
$outJ = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-J' -Root $IntegRoot -Task 'tJ' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate -FeuVert $GreenFile)
Check ($LASTEXITCODE -eq 0 -and $outJ.Count -eq 1 -and $outJ[0] -match '^PASS TEST-J ') 'worktree d''integration avec -FeuVert <fichier existant> : PASS' "code=$LASTEXITCODE out=$($outJ -join '|')"
$outK = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-K' -Root $IntegRoot -Task 'tK' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate -FeuVert (Join-Path $Tmp 'absent.txt'))
Check ($LASTEXITCODE -eq 1 -and $outK.Count -eq 1 -and $outK[0] -match '^FAIL ') 'worktree d''integration avec -FeuVert vers un fichier absent : FAIL' "code=$LASTEXITCODE out=$($outK -join '|')"
# SAURON-1105 : session_gate -Phase Launch refuse aussi -Root integ-N sans feu vert (meme regle que launch_agent.ps1, pour un lancement qui passerait par le gate seul)
$GateTool = Join-Path (Split-Path -Parent $PSCommandPath) 'session_gate.ps1'
$outG = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateTool -Phase Launch -Root $IntegRoot)
$codeG = $LASTEXITCODE
Check ($codeG -eq 1 -and @($outG | Where-Object { $_ -match '^FAIL .*integ' -and $_ -match 'feu vert' }).Count -eq 1) 'session_gate Launch -Root integ-N sans feu vert : code 1 et une ligne FAIL qui cite integ et feu vert' "code=$codeG out=$(($outG | Where-Object { $_ -match 'FAIL' }) -join '|')"
$outH = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateTool -Phase Launch -Root $IntegRoot -FeuVert $GreenFile)
Check (@($outH | Where-Object { $_ -match 'Heure PowerShell' }).Count -eq 1 -and @($outH | Where-Object { $_ -match '^FAIL .*feu vert' }).Count -eq 0) 'session_gate Launch -Root integ-N avec -FeuVert <fichier existant> : le gate tourne, pas de FAIL feu vert' "out=$(($outH | Select-Object -First 3) -join '|')"
# SAURON-1240 : -Integration est exempte du refus SAURON-1010 (le feu vert de la seance couvre les INTEG-*) ; le texte du refus cite le fichier du feu vert
$outM = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-M' -Root $IntegRoot -Task 'tM' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate -Integration)
Check ($LASTEXITCODE -eq 0 -and $outM.Count -eq 1 -and $outM[0] -match '^PASS TEST-M ') 'worktree d''integration avec -Integration (sans -FeuVert) : PASS' "code=$LASTEXITCODE out=$($outM -join '|')"
Check ($outI[0] -match 'FEUVERT-integ-2026-12-07\.txt') 'le refus integ-N sans feu vert cite Docs\Rapports\FEUVERT-integ-2026-12-07.txt' "out=$($outI -join '|')"
$outN = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateTool -Phase Launch -Root $IntegRoot -Integration)
Check (@($outN | Where-Object { $_ -match 'Heure PowerShell' }).Count -eq 1 -and @($outN | Where-Object { $_ -match '^FAIL .*feu vert' }).Count -eq 0) 'session_gate Launch -Root integ-N avec -Integration : pas de FAIL feu vert' "out=$(($outN | Select-Object -First 3) -join '|')"
# AXE 5 (GALADRIEL-1801, RECETTE-1355 / CLOTURE-1612): a worktree left on an integ-N branch ALREADY IN main (ff done) is no longer an integration in progress :
# launch_agent.ps1 and session_gate -Phase Launch accept it WITHOUT -FeuVert, on the ordinary path AND on -Integration, but only when the integration FINISHED
# (Docs\Integrate_<branch>.txt says PASS : a branch just created from main is also "in main" and must stay refused) and the branch has nothing main lacks.
$DoneRoot = Join-Path $Tmp 'HeroesOfLiberty-IntegDone'
New-Item -ItemType Directory -Path $DoneRoot -Force | Out-Null
& git.exe -C $DoneRoot init -q -b main 2>&1 | Out-Null
& git.exe -C $DoneRoot -c user.name=T -c user.email=t@e.x commit -q --allow-empty -m init 2>&1 | Out-Null
& git.exe -C $DoneRoot switch -q -c integ-998 2>&1 | Out-Null
$DoneSum = Join-Path $DoneRoot 'Docs\Integrate_integ-998.txt'
function Run-DoneLaunch([string]$Name, [switch]$Integ) {
  $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', $Name, '-Root', $DoneRoot, '-Task', 'tD', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-NoGate')
  if ($Integ) { $a += '-Integration' }
  return ,@(& powershell @a)
}
function Run-DoneGate([switch]$Integ) {
  $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $GateTool, '-Phase', 'Launch', '-Root', $DoneRoot)
  if ($Integ) { $a += '-Integration' }
  return ,@(& powershell @a)
}
function Refused-Launch($o) { return (@($o | Where-Object { $_ -match '^FAIL .*integ' -and $_ -match 'feu vert' }).Count -ge 1) }
function Refused-Gate($o) { return (@($o | Where-Object { $_ -match '^FAIL .*integ' -and $_ -match 'feu vert' }).Count -ge 1) }
# (a) in main but NO finished summary (a branch just created from main) : still refused
$o1 = Run-DoneLaunch 'TEST-D1'
Check (($LASTEXITCODE -eq 1) -and (Refused-Launch $o1)) 'AXE 5: integ-N at the tip of main with NO finished summary (just created) : launch_agent still refuses' "code=$LASTEXITCODE out=$($o1 -join '|')"
$g1 = Run-DoneGate
Check ($LASTEXITCODE -eq 1 -and (Refused-Gate $g1)) 'AXE 5: integ-N at the tip of main with NO finished summary : session_gate Launch still refuses' "code=$LASTEXITCODE out=$(($g1 | Where-Object { $_ -match 'FAIL' }) -join '|')"
# (b) in main + summary PASS : accepted on the ordinary path (launch_agent AND session_gate), without -FeuVert
New-Item -ItemType Directory -Path (Split-Path $DoneSum -Parent) -Force | Out-Null
[IO.File]::WriteAllText($DoneSum, "INTEGRATE integ-998 : PASS (12 s, 2026-12-19 10:00)`r`n")
$o2 = Run-DoneLaunch 'TEST-D2'
Check (($LASTEXITCODE -eq 0) -and ($o2.Count -eq 1) -and ($o2[0] -match '^PASS TEST-D2 ')) 'AXE 5: integ-N already in main with a PASS summary : launch_agent accepts without -FeuVert (ordinary path)' "code=$LASTEXITCODE out=$($o2 -join '|')"
$g2 = Run-DoneGate
Check (-not (Refused-Gate $g2) -and (@($g2 | Where-Object { $_ -match 'Heure PowerShell' }).Count -eq 1)) 'AXE 5: integ-N already in main with a PASS summary : session_gate Launch accepts without -FeuVert (ordinary path)' "out=$(($g2 | Select-Object -First 3) -join '|')"
# (c) -Integration path : same acceptance (and still accepted, SAURON-1240)
$o3 = Run-DoneLaunch 'TEST-D3' -Integ
Check (($LASTEXITCODE -eq 0) -and ($o3[0] -match '^PASS TEST-D3 ')) 'AXE 5: integ-N already in main : launch_agent -Integration passes' "code=$LASTEXITCODE out=$($o3 -join '|')"
$g3 = Run-DoneGate -Integ
Check (-not (Refused-Gate $g3)) 'AXE 5: integ-N already in main : session_gate Launch -Integration passes' "out=$(($g3 | Select-Object -First 3) -join '|')"
# (d) a summary that says FAIL : refused (the integration did not finish well)
[IO.File]::WriteAllText($DoneSum, "INTEGRATE integ-998 : FAIL (tests) (12 s, 2026-12-19 10:00)`r`n")
$o4 = Run-DoneLaunch 'TEST-D4'
Check (($LASTEXITCODE -eq 1) -and (Refused-Launch $o4)) 'AXE 5: integ-N with a FAIL summary : launch_agent refuses' "code=$LASTEXITCODE out=$($o4 -join '|')"
# (e) PASS summary but the branch holds a commit main lacks (not merged yet) : refused on both tools
[IO.File]::WriteAllText($DoneSum, "INTEGRATE integ-998 : PASS (12 s, 2026-12-19 10:00)`r`n")
& git.exe -C $DoneRoot -c user.name=T -c user.email=t@e.x commit -q --allow-empty -m 'not in main' 2>&1 | Out-Null
$o5 = Run-DoneLaunch 'TEST-D5'
Check (($LASTEXITCODE -eq 1) -and (Refused-Launch $o5)) 'AXE 5: integ-N with a PASS summary but a commit main lacks : launch_agent refuses' "code=$LASTEXITCODE out=$($o5 -join '|')"
$g5 = Run-DoneGate
Check ($LASTEXITCODE -eq 1 -and (Refused-Gate $g5)) 'AXE 5: integ-N with a PASS summary but a commit main lacks : session_gate Launch refuses' "code=$LASTEXITCODE out=$(($g5 | Where-Object { $_ -match 'FAIL' }) -join '|')"
# HALDIR-1100: an ordinary worktree = a throwaway repo on a non-integ branch (the real repo may itself be an integ-N worktree)
$OrdRoot = Join-Path $Tmp 'HeroesOfLiberty-OrdinaryTest'; New-Item -ItemType Directory -Path $OrdRoot -Force | Out-Null; & git.exe -C $OrdRoot init -q -b agent-ordinary 2>&1 | Out-Null
$outL = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $GateTool -Phase Launch -Root $OrdRoot)
Check (@($outL | Where-Object { $_ -match '^FAIL .*feu vert' }).Count -eq 0) 'session_gate Launch -Root d''un worktree ordinaire : pas de FAIL feu vert' "out=$(($outL | Where-Object { $_ -match 'FAIL' }) -join '|')"
# SAURON-1108 (prio:24) : launch_agent.ps1 transmet -AgentName au gate (les agents 0a-* sont exemptes de L19-1 un nouveau jour, plus de -NoGate)
# SAURON-1108 (prio:25) : meme chemin pour -Integration : le gate recoit -Integration ET -AgentName ; le vrai session_gate les exempte
$ArgGate = Join-Path $Tmp 'arg_gate.ps1'
$ArgLog = Join-Path $Tmp 'gate_args.txt'
[IO.File]::WriteAllText($ArgGate, "[IO.File]::WriteAllText('$ArgLog', (`$args -join ' '))`r`nWrite-Output 'PASS ok'`r`nexit 0`r`n")
$outP = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent '0a-FILE-TEST' -Root $Here -FeuVert $FvHere -Task 'tP' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -GateScript $ArgGate)
$argsP = if (Test-Path $ArgLog) { [IO.File]::ReadAllText($ArgLog) } else { '' }
Check ($outP -match '^PASS 0a-FILE-TEST ' -and $argsP -match '-AgentName 0a-FILE-TEST' -and $argsP -match '-Phase Launch') 'gate : launch_agent transmet -AgentName <agent> a session_gate (prio:24)' "out=$($outP -join '|') args=$argsP"
Remove-Item $ArgLog -Force -ErrorAction SilentlyContinue
$outQ = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent '0a-INTEG-TEST' -Root $IntegRoot -Task 'tQ' -Integration -JourFile $Jour -EnonceDir $Ren -Now '10:00' -GateScript $ArgGate)
$argsQ = if (Test-Path $ArgLog) { [IO.File]::ReadAllText($ArgLog) } else { '' }
Check ($outQ -match '^PASS 0a-INTEG-TEST ' -and $argsQ -match '-Integration' -and $argsQ -match '-AgentName 0a-INTEG-TEST') 'gate -Integration : le gate recoit -Integration ET -AgentName (prio:25)' "out=$($outQ -join '|') args=$argsQ"
# vrai session_gate -Phase Launch : check-list non lue -> FAIL L19-1 pour un agent ordinaire, WARN (exempte) pour 0a-* ; aussi sur le chemin -Integration
$GD = Join-Path $Tmp 'gatedir'
New-Item -ItemType Directory -Path $GD -Force | Out-Null
$GJour = Join-Path $GD 'Auto_Journey_Jour.md'
[IO.File]::WriteAllText($GJour, "## Agents du $d`r`n`r`n| Agent | Worktree | Branche | Commits | $tk | C++ |`r`n")
[IO.File]::WriteAllText((Join-Path $GD 'Auto_Journey_Checklist.md'), "L9-1 : exemple`r`n")
foreach ($mode in @('', '-Integration')) {
  $gaBase = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $GateTool, '-Phase', 'Launch', '-Root', $IntegRoot, '-NoCpp', '-JourFile', $GJour)
  if ($mode) { $gaBase += $mode }
  $gOrd = @(& powershell.exe @($gaBase + @('-AgentName', 'WORK-1108')) 2>&1)
  $gOa = @(& powershell.exe @($gaBase + @('-AgentName', '0a-FILE-1108')) 2>&1)
  $lbl = if ($mode) { 'chemin -Integration' } else { 'chemin ordinaire' }
  Check (@($gOrd | Where-Object { $_ -match 'FAIL.*L19-1' }).Count -eq 1) "session_gate Launch ($lbl) : agent ordinaire, check-list non lue = FAIL L19-1" "out=$(($gOrd | Where-Object { $_ -match 'L19-1' }) -join '|')"
  Check (@($gOa | Where-Object { $_ -match 'FAIL.*L19-1' }).Count -eq 0 -and @($gOa | Where-Object { $_ -match '^WARN.*L19-1' }).Count -eq 1) "session_gate Launch ($lbl) : agent 0a-* exempte de L19-1 (WARN, pas FAIL)" "out=$(($gOa | Where-Object { $_ -match 'L19-1' }) -join '|')"
  # SAURON-1353 (prio:33, demarrage) : ETAPE0-* part dans le MEME tour que sync_worktrees -Background et la question fin/mode, AVANT toute lecture de la check-list : meme exemption L19-1, sur les deux chemins (brief_commun 3n)
  $gEt = @(& powershell.exe @($gaBase + @('-AgentName', 'ETAPE0-1353')) 2>&1)
  Check (@($gEt | Where-Object { $_ -match 'FAIL.*L19-1' }).Count -eq 0 -and @($gEt | Where-Object { $_ -match '^WARN.*L19-1' }).Count -eq 1) "session_gate Launch ($lbl) : agent ETAPE0-* du demarrage exempte de L19-1 (WARN, pas FAIL)" "out=$(($gEt | Where-Object { $_ -match 'L19-1' }) -join '|')"
}
# TOOLS-1100 : -Root = worktree declare etranger (Docs\ForeignWorktrees.txt) : FAIL code 1 sur le chemin ordinaire ET -Integration, meme avec -NoGate (brief_commun 3n) ; un -Root non declare part
$ForeignRoot = Join-Path $Tmp 'HeroesOfLiberty-Etranger'
New-Item -ItemType Directory -Path $ForeignRoot -Force | Out-Null
$ForeignDecl = Join-Path $Tmp 'ForeignWorktrees.txt'
[IO.File]::WriteAllText($ForeignDecl, "# test`r`n$ForeignRoot | cree par une autre session | 2026-12-15`r`n")
foreach ($fi in @($false, $true)) {
  $fa = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', 'TEST-F1100', '-Root', $ForeignRoot, '-FeuVert', $FvHere, '-Task', 'tF', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-NoGate', '-ForeignFile', $ForeignDecl)
  if ($fi) { $fa += '-Integration' }
  $fo = @(& powershell @fa 2>&1) -join "`n"
  $flbl = if ($fi) { 'chemin -Integration' } else { 'chemin ordinaire' }
  Check ($LASTEXITCODE -eq 1 -and $fo -match 'FAIL .*ETRANGER declare.*cree par une autre session') "TOOLS-1100 ($flbl) : -Root declare etranger -> FAIL code 1 nomme" "code=$LASTEXITCODE out=$fo"
}
$fok = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-F1100b' -Root $Here -FeuVert $FvHere -Task 'tF' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -NoGate -ForeignFile $ForeignDecl 2>&1) -join "`n"
Check ($fok -match '^PASS TEST-F1100b') 'TOOLS-1100 : -Root non declare etranger -> le lancement passe' $fok
# prio:339 (GALADRIEL-1845, brief_commun 3n) : session_gate -Phase Launch saute un worktree d'une AUTRE session (IN_USE.txt nomme un agent sans ENONCE) dans son controle de retard L8-9, comme
# sync_worktrees.ps1 ; un worktree de la seance en retard garde son WARN ; sur le chemin ordinaire ET -Integration, -AgentName transmis. (Close : gate_test.ps1 -Only foreign.)
$FgnW = Join-Path $Tmp 'fgnwts'; $FwEn = Join-Path $Tmp 'fgnenonce'
New-Item -ItemType Directory -Path $FwEn -Force | Out-Null
Set-Content (Join-Path $FwEn 'ENONCE-FGNOWN-1800.txt') 'enonce'
foreach ($fwi in @(@('FgnOwn', 'libre : FGNOWN-1800 fini'), @('FgnOther', 'OCCUPE par FGNSTRANGER-0944 (2026-12-21 09:44) : autre session'))) {
  $fwd = Join-Path $FgnW ('HeroesOfLiberty-' + $fwi[0]); New-Item -ItemType Directory -Path $fwd -Force | Out-Null
  & git -C $fwd -c user.name=t -c user.email=t@t init -q -b main 2>&1 | Out-Null
  Set-Content (Join-Path $fwd 'f.txt') 'a'; & git -C $fwd add f.txt 2>&1 | Out-Null; & git -C $fwd -c user.name=t -c user.email=t@t commit -q -m base 2>&1 | Out-Null
  Set-Content (Join-Path $fwd 'f.txt') 'b'; & git -C $fwd add f.txt 2>&1 | Out-Null; & git -C $fwd -c user.name=t -c user.email=t@t commit -q -m 'main moved on' 2>&1 | Out-Null
  & git -C $fwd checkout -q -b ('b-' + $fwi[0]) 'HEAD~1' 2>&1 | Out-Null
  Set-Content (Join-Path $fwd 'IN_USE.txt') $fwi[1]
}
foreach ($fgi in @($false, $true)) {
  $fgl = if ($fgi) { 'chemin -Integration, AgentName INTEG-FGN' } else { 'chemin ordinaire, AgentName WORK-FGN' }
  $fga = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $GateTool, '-Phase', 'Launch', '-Root', $Here, '-NoCpp', '-JourFile', $GJour, '-WorktreesDir', $FgnW, '-EnonceDir', $FwEn, '-ForeignFile', $ForeignDecl, '-AgentName', $(if ($fgi) { 'INTEG-FGN' } else { 'WORK-FGN' }))
  if ($fgi) { $fga += '-Integration' }
  $fgo = @(& powershell.exe @fga 2>&1 | ForEach-Object { "$_" })
  Check (@($fgo | Where-Object { $_ -match '^WARN FgnOther|^WARN HeroesOfLiberty-FgnOther' -and $_ -match 'SAUTE \(ETRANGER : .*FGNSTRANGER-0944' }).Count -eq 1 -and @($fgo | Where-Object { $_ -match 'HeroesOfLiberty-FgnOther : retard de' }).Count -eq 0) "prio:339 session_gate Launch ($fgl) : worktree d'une autre session en retard -> WARN SAUTE (ETRANGER) nomme, pas de WARN retard L8-9" "out=$(($fgo | Where-Object { $_ -match 'FgnOther' }) -join '|')"
  Check (@($fgo | Where-Object { $_ -match 'HeroesOfLiberty-FgnOwn : retard de 1 commit' }).Count -eq 1) "prio:339 session_gate Launch ($fgl) : worktree de la seance en retard garde son WARN retard L8-9" "out=$(($fgo | Where-Object { $_ -match 'FgnOwn' }) -join '|')"
}
# ELROND-1801 (prio:3, axe 3) : un nom d'agent dont Docs\Rapports\<AGENT>.md existe est refuse (GALADRIEL-1145 avait ecrase le rapport du 2026-12-15) ; sur le chemin ordinaire ET -Integration, avec le vrai chemin du gate (-AgentName), rien d'ecrit
$RapDir = Join-Path $Tmp 'RapportsPris'
New-Item -ItemType Directory -Path $RapDir -Force | Out-Null
$RapOld = Join-Path $RapDir 'DUP-1801.md'
[IO.File]::WriteAllText($RapOld, "ancien rapport a ne pas ecraser`r`n")
foreach ($ri in @($false, $true)) {
  $rlbl = if ($ri) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $jourBeforeR = [IO.File]::ReadAllText($Jour)
  $ra = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', 'DUP-1801', '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tDup', '-JourFile', $Jour, '-EnonceDir', $RapDir, '-Now', '10:00', '-GateScript', $ArgGate)
  if ($ri) { $ra += '-Integration' }
  Remove-Item $ArgLog -Force -ErrorAction SilentlyContinue
  $ro = @(& powershell @ra 2>&1)
  $rcode = $LASTEXITCODE
  Check ($rcode -eq 1 -and $ro.Count -eq 1 -and $ro[0] -match '^FAIL ' -and $ro[0] -match 'DUP-1801' -and $ro[0] -match 'Rapports') "ELROND-1801 ($rlbl) : rapport <AGENT>.md existant -> code 1 et UNE ligne FAIL qui nomme l'agent et Rapports" "code=$rcode out=$($ro -join '|')"
  Check (-not (Test-Path (Join-Path $RapDir 'ENONCE-DUP-1801.txt')) -and [IO.File]::ReadAllText($Jour) -eq $jourBeforeR -and [IO.File]::ReadAllText($RapOld) -eq "ancien rapport a ne pas ecraser`r`n") "ELROND-1801 ($rlbl) : refus sans enonce, sans ligne de tableau, ancien rapport intact"
}
$rNew = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'DUP-1801-b' -Root $Here -FeuVert $FvHere -Task 'tDup2' -JourFile $Jour -EnonceDir $RapDir -Now '10:00' -NoGate)
Check ($LASTEXITCODE -eq 0 -and $rNew.Count -eq 1 -and $rNew[0] -match '^PASS DUP-1801-b ') 'ELROND-1801 : un nom sans rapport existant part (suffixe -b)' "code=$LASTEXITCODE out=$($rNew -join '|')"
$rEx = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'dup-1801' -Root $Here -FeuVert $FvHere -Task 'tDup3' -JourFile $Jour -EnonceDir $RapDir -Now '10:00' -NoGate)
Check ($LASTEXITCODE -eq 1 -and $rEx.Count -eq 1 -and $rEx[0] -match '^FAIL ') 'ELROND-1801 : refus aussi avec -NoGate et une casse differente (Windows : meme fichier)' "code=$LASTEXITCODE out=$($rEx -join '|')"
# ELROND-1801 (prio:10, axe 10) : les agents sans ligne de file (0a-*, ETAPE0-*, RECETTE-*, ESSAIS-*, INTEG-*, CLOTURE-*) recoivent Docs/Sujets/OutilsEtProcessus.md comme document de sujet par defaut ; les autres noms, rien ; l'enonce reste a 8 lignes ; chemin ordinaire ET -Integration (brief_commun 3n)
$defDoc = 'Docs/Sujets/OutilsEtProcessus.md'
foreach ($pre in @('0a-JOUR', 'ETAPE0', 'RECETTE', 'ESSAIS', 'INTEG', 'CLOTURE')) {
  foreach ($di in @($false, $true)) {
    $dn = "$pre-1801$(if ($di) { 'i' } else { 'o' })"
    $da = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', $dn, '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tDef', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-GateScript', $ArgGate)
    if ($di) { $da += '-Integration' }
    $dout = @(& powershell @da 2>&1) -join "`n"
    $df = Join-Path $Ren "ENONCE-$dn.txt"
    $de = if (Test-Path -LiteralPath $df) { [IO.File]::ReadAllText($df) } else { '' }
    $dl = if ($di) { 'chemin -Integration' } else { 'chemin ordinaire' }
    Check ($dout -match '^PASS ' -and $de.Contains($defDoc) -and $de -match 'sans ligne de file|pas de ligne de file|aucune ligne de file') "ELROND-1801 ($dl) : agent $pre-* sans ligne de file -> document de sujet par defaut $defDoc dans l'enonce" "out=$dout / $de"
    Check (@($de -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8) "ELROND-1801 ($dl) : l'enonce $pre-* reste a 8 lignes" $de
  }
}
$ordText = [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-3.txt'))
Check (-not $ordText.Contains($defDoc)) 'ELROND-1801 : un agent ordinaire (TEST-3) n''a pas de document par defaut (sa ligne de file nomme le sujet)'
# ELROND-1813 (prio:313, axe 13) : la regle "premier Edit avant le 6e appel" est enfreinte par les agents de lecture (0a, ETAPE0, recette, cloture, integration) ; l'enonce les en exempte (une phrase a la place, ligne 5, toujours 8 lignes) ;
# les agents de code (ordinaires, -Bug, -Cpp) la gardent ; sur le chemin ordinaire ET -Integration, avec le vrai chemin du gate (-AgentName)
$ruleRe = 'premier Edit avant le 6e appel'
foreach ($rpre in @('0a-JOUR', 'ETAPE0', 'RECETTE', 'ESSAIS', 'INTEG', 'CLOTURE')) {
  foreach ($ri2 in @($false, $true)) {
    $rn = "$rpre-1813$(if ($ri2) { 'i' } else { 'o' })"
    $rarg = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', $rn, '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tRead', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-GateScript', $ArgGate)
    if ($ri2) { $rarg += '-Integration' }
    $rout = @(& powershell @rarg 2>&1) -join "`n"
    $rf = Join-Path $Ren "ENONCE-$rn.txt"
    $re1 = if (Test-Path -LiteralPath $rf) { [IO.File]::ReadAllText($rf) } else { '' }
    $rl = if ($ri2) { 'chemin -Integration' } else { 'chemin ordinaire' }
    Check ($rout -match '^PASS ' -and $re1 -notmatch $ruleRe -and $re1 -match 'Agent de lecture') "ELROND-1813 ($rl) : agent $rpre-* exempte de '$ruleRe', l'enonce le dit (Agent de lecture)" "out=$rout / $re1"
    Check (@($re1 -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8 -and $re1 -match 'rouge VU puis correctif en deux commits') "ELROND-1813 ($rl) : l'enonce $rpre-* reste a 8 lignes et garde le rouge VU puis correctif en deux commits" $re1
  }
}
foreach ($sw in @('-Recette', '-Integration')) {
  $sn = "TEST-1813$($sw.Substring(1,1))"
  $sout = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent $sn -Root $Here -FeuVert $FvHere -Task 'tSw' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -GateScript $ArgGate $sw 2>&1) -join "`n"
  $se = if (Test-Path -LiteralPath (Join-Path $Ren "ENONCE-$sn.txt")) { [IO.File]::ReadAllText((Join-Path $Ren "ENONCE-$sn.txt")) } else { '' }
  Check ($sout -match '^PASS ' -and $se -notmatch $ruleRe -and $se -match 'Agent de lecture') "ELROND-1813 : un agent au nom ordinaire lance avec $sw est exempte aussi (agent de lecture)" "out=$sout / $se"
}
foreach ($cw in @('', '-Bug', '-Cpp')) {
  $cn = "TEST-1813c$($cw.Replace('-', ''))"
  $cargs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', $cn, '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tCode', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-GateScript', $ArgGate)
  if ($cw) { $cargs += $cw }
  $cout = @(& powershell @cargs 2>&1) -join "`n"
  $ce = if (Test-Path -LiteralPath (Join-Path $Ren "ENONCE-$cn.txt")) { [IO.File]::ReadAllText((Join-Path $Ren "ENONCE-$cn.txt")) } else { '' }
  Check ($cout -match '^PASS ' -and $ce -match $ruleRe -and $ce -notmatch 'Agent de lecture') "ELROND-1813 : un agent de code ($(if ($cw) { $cw } else { 'ordinaire' })) garde la regle '$ruleRe'" "out=$cout / $ce"
}
# ELROND-1824 (prio:277 + prio:281, brief_commun 3n) : (277) un agent de CODE dont la tache ne donne ni fichier:ligne ni test rouge recoit un WARN en queue de la ligne PASS (modele ELROND-1123pd : l'enonce donne fichiers, lignes et le test rouge) ;
# les agents de lecture (0a, ETAPE0, RECETTE, ESSAIS, INTEG, CLOTURE, -Recette, -Integration) et -Bug (cause inconnue : pas de test rouge avant la cause) n'ont pas ce WARN ;
# (281) toute ligne 5 porte l'etape VERIFIER avant la 2e tache et l'ordre d'ecrire NON VERIFIE ce que les appels n'ont pas permis de verifier ; chemin ordinaire ET -Integration, avec le vrai chemin du gate (-AgentName), toujours 8 lignes
$detailTask = 'corrige le garde-fou dans Tools\AutoJourney\launch_agent.ps1:140 ; test rouge : launch_agent_test.ps1 ligne 270'
$verifRe = 'tape VERIFIER avant toute 2e t.che'
$cases1824 = @(
  @{ P = 'TEST-1824ord'; Sw = @(); Warn = $true },
  @{ P = 'TEST-1824cpp'; Sw = @('-Cpp'); Warn = $true },
  @{ P = 'TEST-1824bug'; Sw = @('-Bug'); Warn = $false },
  @{ P = '0a-1824'; Sw = @(); Warn = $false },
  @{ P = 'INTEG-1824'; Sw = @(); Warn = $false }
)
foreach ($c in $cases1824) {
  foreach ($ci in @($false, $true)) {
    foreach ($cd in @($false, $true)) {
      $cn2 = "$($c.P)$(if ($ci) { 'i' } else { 'o' })$(if ($cd) { 'd' } else { 'n' })"
      $ca = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', $cn2, '-Root', $Here, '-FeuVert', $FvHere, '-Task', $(if ($cd) { $detailTask } else { 'tSansDetail' }), '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-GateScript', $ArgGate) + $c.Sw
      if ($ci) { $ca += '-Integration' }
      $cout2 = @(& powershell @ca 2>&1)
      $cl = "ELROND-1824 ($(if ($ci) { 'chemin -Integration' } else { 'chemin ordinaire' }), $cn2, detail=$cd)"
      $cef = Join-Path $Ren "ENONCE-$cn2.txt"
      $cee = if (Test-Path -LiteralPath $cef) { [IO.File]::ReadAllText($cef) } else { '' }
      $wantWarn = $c.Warn -and -not $ci -and -not $cd
      Check ($cout2.Count -eq 1 -and $cout2[0] -match '^PASS ') "$cl : une ligne PASS" ($cout2 -join '|')
      Check (($cout2 -join '|') -match 'WARN enonce sans fichier:ligne' -eq $wantWarn) "$cl : WARN enonce sans fichier:ligne = $wantWarn" ($cout2 -join '|')
      Check (($cout2 -join '|') -match 'WARN enonce sans test rouge' -eq $wantWarn) "$cl : WARN enonce sans test rouge = $wantWarn" ($cout2 -join '|')
      Check ($cee -match $verifRe -and $cee -match 'NON V.RIFI.') "$cl : l'enonce porte l'etape VERIFIER et NON VERIFIE (prio:281)" $cee
      Check (@($cee -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8 -and $cee -match 'rouge VU puis correctif en deux commits') "$cl : l'enonce reste a 8 lignes" $cee
    }
  }
}
$pf = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-1824pf' -Root $Here -FeuVert $FvHere -Task 'corrige Tools\AutoJourney\launch_agent.ps1:140' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -GateScript $ArgGate 2>&1) -join '|'
Check ($pf -match '^PASS ' -and $pf -match 'WARN enonce sans test rouge' -and $pf -notmatch 'sans fichier:ligne') 'ELROND-1824 : fichier:ligne donne, test rouge absent -> seul le WARN test rouge' $pf
$pr = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agent 'TEST-1824pr' -Root $Here -FeuVert $FvHere -Task 'ajoute un test rouge puis le correctif' -JourFile $Jour -EnonceDir $Ren -Now '10:00' -GateScript $ArgGate 2>&1) -join '|'
Check ($pr -match '^PASS ' -and $pr -match 'WARN enonce sans fichier:ligne' -and $pr -notmatch 'sans test rouge') 'ELROND-1824 : test rouge donne, fichier:ligne absent -> seul le WARN fichier:ligne' $pr
# GALADRIEL-1950 (prio:286) : -Cpp ecrit dans l'enonce la ligne machine_free.ps1 (HALDIR-1915) : FREE = build avant le rapport ; sur le chemin ordinaire ET -Integration ; rien sans -Cpp (brief_commun 3n)
foreach ($gi in @($false, $true)) {
  $gl = if ($gi) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $ga = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', 'TEST-G1950', '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tG', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-NoGate')
  $gb = $ga + @('-Cpp')
  if ($gi) { $ga += '-Integration'; $gb += '-Integration' }
  $null = @(& powershell @ga 2>&1)
  $gePlain = [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-G1950.txt'))
  $null = @(& powershell @gb 2>&1)
  $geCpp = [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-G1950.txt'))
  Check ($geCpp -match 'Tools.AutoJourney.machine_free\.ps1' -and $geCpp -match 'FREE' -and $geCpp -match 'avant le rapport' -and $geCpp -match 'HALDIR-1915') "GALADRIEL-1950 ($gl) : -Cpp -> l'enonce dit de lancer machine_free.ps1 et de builder avant le rapport si FREE" $geCpp
  Check ($geCpp -match 'BUSY' -and $geCpp -match 'brief_commun\.md 3o') "GALADRIEL-1950 ($gl) : -Cpp -> BUSY : pas de build, la commande va dans le rapport (3o)" $geCpp
  # prio:278 : un agent C++ ne livre qu'UN lot par build reserve ; un second lot = l'agent suivant, apres que la principale a compile le premier
  Check ($geCpp -match 'un seul lot' -and $geCpp -match 'build r.serv.' -and $geCpp -match 'agent suivant') "GALADRIEL-1950 prio:278 ($gl) : -Cpp -> un seul lot C++ par build reserve, le second lot a l'agent suivant" $geCpp
  Check ($gePlain -notmatch 'un seul lot' -and $gePlain -notmatch 'machine_free') "GALADRIEL-1950 ($gl) : sans -Cpp, ni machine_free ni regle du lot" $gePlain
  Check (@($geCpp -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8) "GALADRIEL-1950 ($gl) : -Cpp : l'enonce reste a 8 lignes" $geCpp
}
# GALADRIEL-2045 (CHEF-VAGUE2-1910 blocage 7) : le texte -Integration de l'enonce contenait $a2 LITTERAL (chaine entre apostrophes) au lieu de la lettre a-grave ; aucune variable PowerShell non evaluee ne doit rester dans l'enonce, sur le chemin ordinaire ET -Integration (brief_commun 3n)
foreach ($hi in @($false, $true)) {
  $hl = if ($hi) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $ha = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', 'TEST-H2045', '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tH', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-NoGate')
  if ($hi) { $ha += '-Integration' }
  $null = @(& powershell @ha 2>&1)
  $he = [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-H2045.txt'))
  Check ($he -notmatch '\$[A-Za-z_]\w*') "GALADRIEL-2045 ($hl) : l'enonce ne contient aucune variable PowerShell litterale (`$a2...)" $he
  Check ($he -match ('ARR.T DUR ' + [char]0xE0 + ' ')) "GALADRIEL-2045 ($hl) : 'ARRET DUR a HH:MM' porte la lettre a-grave" $he
  if ($hi) {
    Check ($he -match ('passes d.int.gration ' + [char]0xE0 + ' encha.ner d.une traite')) "GALADRIEL-2045 ($hl) : le texte d'integration dit 'a enchainer d'une traite' avec la lettre a-grave" $he
  }
}
# GALADRIEL-0955 (prio:331, axes 16 et 17 de AXES-2026-12-19) : -Prio N sans -Cpp lance file_vs_main.ps1 -SansCpp -Prio N ; ligne C++ ou editeur (code 3) = FAIL, rien n'est ecrit ;
# ligne script seul = PASS et l'enonce dit la commande ; -Cpp saute le controle ; prio absente = FAIL (code 2) ; sur le chemin ordinaire ET -Integration (brief_commun 3n), meme avec -NoGate
$Queue = Join-Path $Tmp 'Auto_Journey_File.md'
[IO.File]::WriteAllText($Queue, ((@(
  '# file de test',
  '- [ ] {prio:900 wt:X} (sans C++, outil) une ligne de script seul',
  '- [ ] {prio:901 wt:X} (C++, lot) une ligne C++',
  '- [ ] {prio:902 wt:X} (cartes, EDITEUR SEUL, sans C++) une ligne editeur',
  '- [ ] {prio:903 wt:X} (sans C++, utilisateur) attend la validation de l utilisateur',
  '- [ ] {prio:904 wt:X} (C++, utilisateur) lot C++ qui attend une decision',
  '- [ ] {prio:905 wt:X} (sans C++, outil) importer les icones .uasset dans la grille',
  '- [ ] {prio:906 wt:X} (sans C++, sans editeur, outil) verifier qu aucun .uasset n est touche'
) -join "`r`n") + "`r`n"))
foreach ($fi in @($false, $true)) {
  $fl = if ($fi) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $fb = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tF', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-NoGate', '-QueueFile', $Queue, '-QueueRepo', $Here)
  if ($fi) { $fb += '-Integration' }
  $fc = @(& powershell @fb -Agent 'TEST-F0955c' -Prio 901 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 1 -and $fc -match '^FAIL ' -and $fc -match 'file_vs_main' -and -not (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-F0955c.txt')) -and -not ([IO.File]::ReadAllText($Jour)).Contains('TEST-F0955c')) "GALADRIEL-0955 ($fl) : -Prio d'une ligne C++ sans -Cpp = FAIL code 1, ni enonce ni ligne du tableau" "code=$LASTEXITCODE $fc"
  $fe = @(& powershell @fb -Agent 'TEST-F0955e' -Prio 902 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 1 -and $fe -match '^FAIL ' -and -not (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-F0955e.txt'))) "GALADRIEL-0955 ($fl) : -Prio d'une ligne editeur sans -Cpp = FAIL code 1, rien d'ecrit" "code=$LASTEXITCODE $fe"
  $fs = @(& powershell @fb -Agent 'TEST-F0955s' -Prio 900 2>&1) -join '|'
  $fse = if (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-F0955s.txt')) { [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-F0955s.txt')) } else { '' }
  Check ($LASTEXITCODE -eq 0 -and $fs -match '^PASS TEST-F0955s ') "GALADRIEL-0955 ($fl) : -Prio d'une ligne script seul = PASS" "code=$LASTEXITCODE $fs"
  Check ($fse -match 'file_vs_main\.ps1' -and $fse -match '-SansCpp -Prio 900' -and (@($fse -split "`r?`n" | Where-Object { $_.Trim() }).Count -eq 8)) "GALADRIEL-0955 ($fl) : l'enonce dit la commande file_vs_main -SansCpp -Prio 900 et reste a 8 lignes" $fse
  $fx = @(& powershell @fb -Agent 'TEST-F0955x' -Prio 901 -Cpp 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 0 -and $fx -match '^PASS TEST-F0955x ') "GALADRIEL-0955 ($fl) : -Prio d'une ligne C++ avec -Cpp = PASS (le controle ne vise que les agents sans C++)" "code=$LASTEXITCODE $fx"
  # GALADRIEL-1025t (prio:6) : une ligne etiquetee (utilisateur) n'est lancee a personne en seance autonome, avec ou sans -Cpp ; le vrai chemin du gate (-GateScript, -AgentName) sur les deux chemins (brief_commun 3n)
  $fgb = @($fb | Where-Object { $_ -ne '-NoGate' }) + @('-GateScript', $ArgGate)
  foreach ($uc in @(@{ N = 'TEST-U1025s'; P = 903; S = @() ; L = 'sans -Cpp' }, @{ N = 'TEST-U1025c'; P = 904; S = @('-Cpp'); L = 'avec -Cpp' })) {
    Remove-Item $ArgLog -Force -ErrorAction SilentlyContinue
    $ur = @(& powershell @fgb -Agent $uc.N -Prio $uc.P @($uc.S) 2>&1) -join '|'
    $urc = $LASTEXITCODE
    Check ($urc -eq 1 -and $ur -match '^FAIL ' -and $ur -match 'utilisateur' -and -not (Test-Path -LiteralPath (Join-Path $Ren ('ENONCE-' + $uc.N + '.txt'))) -and -not ([IO.File]::ReadAllText($Jour)).Contains($uc.N) -and -not (Test-Path -LiteralPath $ArgLog)) "GALADRIEL-1025t ($fl, $($uc.L)) : -Prio d'une ligne (utilisateur) = FAIL code 1 avant le gate, ni enonce ni ligne du tableau" "code=$urc $ur"
  }
  Remove-Item $ArgLog -Force -ErrorAction SilentlyContinue
  $uok = @(& powershell @fgb -Agent 'TEST-U1025x' -Prio 901 -Cpp 2>&1) -join '|'
  $uargs = if (Test-Path -LiteralPath $ArgLog) { [IO.File]::ReadAllText($ArgLog) } else { '' }
  Check ($LASTEXITCODE -eq 0 -and $uok -match '^PASS TEST-U1025x ' -and $uargs -match '-AgentName TEST-U1025x' -and ((-not $fi) -or $uargs -match '-Integration')) "GALADRIEL-1025t ($fl) : ligne C++ sans utilisateur avec -Cpp = PASS, le gate recoit -AgentName (et -Integration sur ce chemin)" "code=$LASTEXITCODE $uok args=$uargs"
  $ugone = @(& powershell @fgb -Agent 'TEST-U1025g' -Prio 999 -Cpp 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 0 -and $ugone -match '^PASS TEST-U1025g ') "GALADRIEL-1025t ($fl) : -Cpp avec une prio absente de la file reste PASS (le controle -Cpp ne refuse que la classe utilisateur)" "code=$LASTEXITCODE $ugone"
  # ELROND-1625t (prio:6 bis) : une ligne qui cite un .uasset sans etiquette (editeur) est une ligne editeur d office : FAIL sans -Cpp (rien d'ecrit, ni avec -NoGate ni sur -Integration), PASS avec -Cpp ; (sans editeur) la laisse passer
  $ie = @(& powershell @fb -Agent 'TEST-I1625e' -Prio 905 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 1 -and $ie -match '^FAIL ' -and $ie -match 'editeur' -and -not (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-I1625e.txt')) -and -not ([IO.File]::ReadAllText($Jour)).Contains('TEST-I1625e')) "ELROND-1625t ($fl) : -Prio d'une ligne qui cite un .uasset sans etiquette, sans -Cpp = FAIL code 1, ni enonce ni ligne du tableau" "code=$LASTEXITCODE $ie"
  $ic = @(& powershell @fb -Agent 'TEST-I1625c' -Prio 905 -Cpp 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 0 -and $ic -match '^PASS TEST-I1625c ') "ELROND-1625t ($fl) : la meme ligne avec -Cpp = PASS (ligne editeur donnee a un agent C++)" "code=$LASTEXITCODE $ic"
  $is = @(& powershell @fb -Agent 'TEST-I1625s' -Prio 906 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 0 -and $is -match '^PASS TEST-I1625s ') "ELROND-1625t ($fl) : ligne qui cite un .uasset avec (sans editeur), sans -Cpp = PASS" "code=$LASTEXITCODE $is"
  $fn = @(& powershell @fb -Agent 'TEST-F0955n' -Prio 999 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 2 -and $fn -match '^FAIL ' -and $fn -match 'prio:999') "GALADRIEL-0955 ($fl) : -Prio absente de la file = FAIL code 2" "code=$LASTEXITCODE $fn"
  $fp = @(& powershell @fb -Agent 'TEST-F0955p' 2>&1) -join '|'
  $fpe = if (Test-Path -LiteralPath (Join-Path $Ren 'ENONCE-TEST-F0955p.txt')) { [IO.File]::ReadAllText((Join-Path $Ren 'ENONCE-TEST-F0955p.txt')) } else { '' }
  Check ($LASTEXITCODE -eq 0 -and $fp -match '^PASS ' -and $fpe -notmatch 'file_vs_main') "GALADRIEL-0955 ($fl) : sans -Prio, rien ne change (pas de controle, pas de phrase)" "code=$LASTEXITCODE $fp"
}
# HALDIR-1025 (prio:7, ETAPE0 verifie git log main) : une ligne dont la prio est citee par un commit de main (hors Docs/Retours/Merge) = WARN "DEJA dans main" sur la ligne PASS
# (jamais un FAIL : le suivi cite des prio sans les livrer), sur le chemin ordinaire ET -Integration (brief_commun 3n), meme avec -NoGate ; une ligne jamais citee = pas de WARN
$DmRepo = Join-Path $Tmp 'dm_repo'
New-Item -ItemType Directory -Path $DmRepo -Force | Out-Null
$dmg = @('-C', $DmRepo, '-c', 'user.name=t', '-c', 'user.email=t@t', '-c', 'commit.gpgsign=false')
& git @dmg init -q -b main 2>&1 | Out-Null
[IO.File]::WriteAllText((Join-Path $DmRepo 'x.txt'), "x`n")
& git @dmg add x.txt 2>&1 | Out-Null
& git @dmg commit -q -m 'Tool: livre la ligne prio:903 ; partiel prio:905 prio:906' 2>&1 | Out-Null
$DmQueue = Join-Path $Tmp 'Auto_Journey_File_dm.md'
[IO.File]::WriteAllText($DmQueue, ((@(
  '# file de test deja main',
  '- [ ] {prio:903 wt:X} (sans C++, outil) une ligne DANS main, livree en entier',
  '- [ ] {prio:904 wt:X} (sans C++, outil) une ligne jamais citee',
  '- [ ] {prio:905 wt:X} (sans C++, outil) cite par un commit de main, aucune preuve de livraison',
  '- [ ] {prio:906 wt:X} (sans C++, outil) DANS main le correctif, mais le test de liaison manque'
) -join "`r`n") + "`r`n"))
foreach ($di2 in @($false, $true)) {
  $dl2 = if ($di2) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $db = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tDM', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-NoGate', '-QueueFile', $DmQueue, '-QueueRepo', $DmRepo)
  if ($di2) { $db += '-Integration' }
  $dy = @(& powershell @db -Agent 'TEST-DM903' -Prio 903 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 0 -and $dy -match '^PASS TEST-DM903 ' -and $dy -match 'WARN ligne prio:903 DEJA dans main') "HALDIR-1025 ($dl2) : prio citee par un commit de main = PASS avec WARN DEJA dans main" "code=$LASTEXITCODE $dy"
  $dn = @(& powershell @db -Agent 'TEST-DM904' -Prio 904 2>&1) -join '|'
  Check ($LASTEXITCODE -eq 0 -and $dn -match '^PASS TEST-DM904 ' -and $dn -notmatch 'DEJA dans main') "HALDIR-1025 ($dl2) : prio jamais citee par main = PASS sans WARN" "code=$LASTEXITCODE $dn"
  # FARAMIR-1625t (prio:7 bis) : un commit de main qui cite prio:N ne suffit pas = WARN A_VERIFIER (jamais "DEJA dans main") : aucune preuve (905) ou sous-point ouvert (906) ; meme garde sur les deux chemins
  Check ($dn -notmatch 'A_VERIFIER') "FARAMIR-1625t ($dl2) : prio jamais citee = pas de WARN A_VERIFIER" $dn
  foreach ($av in @(905, 906)) {
    $ay = @(& powershell @db -Agent ('TEST-DM' + $av) -Prio $av 2>&1) -join '|'
    Check ($LASTEXITCODE -eq 0 -and $ay -match ('^PASS TEST-DM' + $av + ' ') -and $ay -match ('WARN ligne prio:' + $av + ' A_VERIFIER') -and $ay -notmatch ('WARN ligne prio:' + $av + ' DEJA dans main')) ("FARAMIR-1625t ($dl2) : prio:$av citee par main sans preuve complete = PASS avec WARN A_VERIFIER, pas DEJA dans main") ("code=$LASTEXITCODE $ay")
  }}
# GLORFINDEL-0130 (cause du code 255 / -196608 du gate NON vue, CHEF-VAGUE4-2350 00:5x) : un gate qui rend un code HORS 0 et 1 est hors contrat (le gate ne sort que par exit 0 / exit 1).
#    launch_agent.ps1 ecrit alors UNE ligne de journal (-GateLog, defaut TEMP\hol_gate_launch.log) avec le code, sa forme hexa, l'agent, la chaine des parents et la fin de la sortie du gate,
#    et son FAIL d'une ligne dit « code hors contrat » + la derniere ligne vue + le chemin du journal (au lieu de « en echec (code N) » sans rien d'autre). Chemin ordinaire ET -Integration (brief_commun 3n).
#    Le vrai session_gate -Phase Launch ecrit une ligne START puis, a sa sortie normale, une ligne END code=N dans le meme journal (-GateLog de launch_agent -> $env:HOL_GATE_LOG) :
#    un START sans END = processus tue ou plante AVANT sa fin, pas un code de sortie.
$GLog = Join-Path $Tmp 'gate_hors_contrat.log'
foreach ($gi in @($false, $true)) {
  $glbl = if ($gi) { 'chemin -Integration' } else { 'chemin ordinaire' }
  $gsuf = if ($gi) { 'i' } else { 'o' }
  foreach ($gc in @(255, -196608)) {
    $gname = "TEST-G0130$gsuf$([math]::Abs($gc))"
    $GG = Join-Path $Tmp "fake_gate_$($gsuf)_$([math]::Abs($gc)).ps1"
    [IO.File]::WriteAllText($GG, "Write-Output 'WARN un avertissement du gate'`r`nWrite-Output 'PASS derniere ligne vue du gate'`r`nexit $gc`r`n")
    Remove-Item $GLog -Force -ErrorAction SilentlyContinue
    $jourBeforeG = [IO.File]::ReadAllText($Jour)
    $gaa = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', $gname, '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tG', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-GateScript', $GG, '-GateLog', $GLog)
    if ($gi) { $gaa += '-Integration' }
    $go = @(& powershell @gaa 2>&1)
    $gcode = $LASTEXITCODE
    Check ($gcode -eq 1 -and $go.Count -eq 1 -and $go[0] -match '^FAIL ' -and $go[0] -match 'hors contrat' -and $go[0].Contains("$gc") -and $go[0] -match 'derniere ligne vue du gate' -and $go[0].Contains($GLog)) "GLORFINDEL-0130 ($glbl, gate code $gc) : FAIL code 1, UNE ligne qui dit hors contrat, le code, la derniere ligne du gate et le journal" "code=$gcode out=$($go -join '|')"
    $gjournal = if (Test-Path -LiteralPath $GLog) { [IO.File]::ReadAllText($GLog) } else { '' }
    Check ($gjournal -match 'HORS CONTRAT' -and $gjournal.Contains("code=$gc") -and $gjournal.Contains($gname) -and $gjournal -match 'WARN un avertissement du gate' -and $gjournal -match 'PASS derniere ligne vue du gate' -and $gjournal -match 'parents') "GLORFINDEL-0130 ($glbl, gate code $gc) : le journal garde le code, l'agent, la chaine des parents et la fin de la sortie du gate" $gjournal
    Check (-not (Test-Path (Join-Path $Ren "ENONCE-$gname.txt")) -and [IO.File]::ReadAllText($Jour) -eq $jourBeforeG) "GLORFINDEL-0130 ($glbl, gate code $gc) : refus sans enonce ni ligne de tableau"
  }
  # un gate qui sort dans le contrat (1 avec une ligne FAIL) : message d'origine, aucun journal
  $GF = Join-Path $Tmp "fake_gate_fail_$gsuf.ps1"
  [IO.File]::WriteAllText($GF, "Write-Output 'FAIL launch : refus normal du gate'`r`nexit 1`r`n")
  Remove-Item $GLog -Force -ErrorAction SilentlyContinue
  $gfa = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', "TEST-G0130f$gsuf", '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tGf', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-GateScript', $GF, '-GateLog', $GLog)
  if ($gi) { $gfa += '-Integration' }
  $gfo = @(& powershell @gfa 2>&1)
  Check ($LASTEXITCODE -eq 1 -and $gfo.Count -eq 1 -and $gfo[0] -eq 'FAIL launch : refus normal du gate' -and -not (Test-Path -LiteralPath $GLog)) "GLORFINDEL-0130 ($glbl) : gate code 1 avec FAIL = message d'origine, aucun journal hors contrat" "code=$LASTEXITCODE out=$($gfo -join '|') log=$(Test-Path -LiteralPath $GLog)"
  # le VRAI session_gate : START puis END code=N dans le journal donne par -GateLog (via HOL_GATE_LOG), le code d'END = le code reel
  $RG = Join-Path $Tmp "real_gate_$gsuf.log"
  Remove-Item $RG -Force -ErrorAction SilentlyContinue
  $rga = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Tool, '-Agent', "TEST-G0130r$gsuf", '-Root', $Here, '-FeuVert', $FvHere, '-Task', 'tGr', '-JourFile', $Jour, '-EnonceDir', $Ren, '-Now', '10:00', '-GateLog', $RG)
  if ($gi) { $rga += '-Integration' }
  $rgo = @(& powershell @rga 2>&1)
  $rglog = if (Test-Path -LiteralPath $RG) { [IO.File]::ReadAllText($RG) } else { '' }
  Check ($rglog -match 'GATE START' -and $rglog -match 'GATE END [^\r\n]*code=(0|1)\b' -and $rglog.Contains("TEST-G0130r$gsuf")) "GLORFINDEL-0130 ($glbl) : le vrai session_gate -Phase Launch ecrit GATE START puis GATE END code=0|1 avec -AgentName" "out=$($rgo -join '|') log=$rglog"
}
Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ("launch_agent_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
