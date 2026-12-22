# batch_report_test.ps1 (AXE 2, ELROND-0932b) : batch_report.ps1 lit les rapports de N agents et rend UNE ligne de bilan de lot.
# Les rapports de test sont ecrits dans un dossier temporaire ; la valeur attendue vient du script (champs comptes, AFTER_COMMIT extrait).
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tool = Join-Path $Here 'batch_report.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output ("FAIL $Name " + $Detail) }
}
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('batchreport-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null
$all = @('APPELS_DECLARES: 40', 'HEURE_DEBUT/HEURE_FIN: 10:00 / 10:20', 'PREMIER_BUILD: sans C++   BUILD: PASS', 'TEST_ROUGE: abc1234 + assertit l effet : oui   TEST_ROUGE_SEPARE: oui',
  'COMMITS: 2, dernier a 10:15, merge_main_fait: oui', 'TESTS: 2516/2516 ; TESTS_TAUTOLOGIQUES: 0', 'ESSAIS: aucun', 'QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune',
  'FAIT / RESTE:', ('NON V' + [char]0xC9 + 'RIFI' + [char]0xC9 + ': le son'), 'PROCESSUS_DETACHES: aucun', 'ANOMALIES_PROCESSUS: aucune', 'GIT_STATUS_PRINCIPALE: inchangee : oui', 'DIAGNOSTICS_AS: 0 erreur', 'EDITS_REFUSES: 0')
$enc = New-Object Text.UTF8Encoding $false
[IO.File]::WriteAllText((Join-Path $Tmp 'AGA-1.md'), ((($all + 'AFTER_COMMIT: PASS build 486 s, tests 2516/2516') -join "`r`n") + "`r`n"), $enc)
$partial = @($all | Where-Object { $_ -notmatch '^(ANOMALIES_PROCESSUS|GIT_STATUS_PRINCIPALE)' })
[IO.File]::WriteAllText((Join-Path $Tmp 'AGB-2.md'), (($partial -join "`r`n") + "`r`n"), $enc)

$out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGA-1,AGB-2,AGC-3' -ReportDir $Tmp)
$code = $LASTEXITCODE
$line = ($out -join "`n")
Check ($out.Count -eq 1) 'sortie : UNE seule ligne de bilan' "n=$($out.Count) out=$line"
Check ($line -match '^BILAN LOT 1/3 finis') 'bilan : 1 rapport complet sur 3 agents' $line
Check ($line -match 'AGA-1 15/15') 'agent complet : 15/15' $line
Check ($line -match 'AGB-2 13/15' -and $line -match 'manque ANOMALIES_PROCESSUS' -and $line -match 'GIT_STATUS_PRINCIPALE') 'agent partiel : 13/15 et les champs manquants nommes' $line
# prio:288 (D1096, option B) : DIAGNOSTICS_AS et EDITS_REFUSES sont obligatoires (15 champs) ; un rapport aux 13 champs d'origine n'est plus fini.
$old13 = @($all | Where-Object { $_ -notmatch '^(DIAGNOSTICS_AS|EDITS_REFUSES)' })
[IO.File]::WriteAllText((Join-Path $Tmp 'AGD-4.md'), (($old13 -join "`r`n") + "`r`n"), $enc)
$o13 = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGD-4' -ReportDir $Tmp) -join "`n")
Check ($o13 -match 'AGD-4 13/15 manque DIAGNOSTICS_AS,EDITS_REFUSES' -and $o13 -match '^BILAN LOT 0/1 finis') 'rapport aux 13 champs d''origine : 13/15, manque DIAGNOSTICS_AS,EDITS_REFUSES, pas fini' $o13
Check ($line -match 'AGC-3 sans rapport') 'agent sans rapport nomme' $line
Check ($line -match 'AFTER_COMMIT PASS build 486 s, tests 2516/2516') 'ligne AFTER_COMMIT de l''agent recopiee' $line
Check ($code -eq 1) 'code 1 tant qu''un agent n''a pas fini' "code=$code"

$out2 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGA-1' -ReportDir $Tmp)
$code2 = $LASTEXITCODE
Check ($code2 -eq 0 -and $out2.Count -eq 1 -and $out2[0] -match '^BILAN LOT 1/1 finis') 'lot complet : code 0, 1/1 finis' "code=$code2 out=$($out2 -join '|')"
# AXE 1 (renvois) : avec -MarkRead un rapport complet deja rendu une fois est annonce `deja lu` (marque dans <ReportDir>\.lu), jamais un rapport partiel ni un rapport change.
$Tmp2 = Join-Path ([IO.Path]::GetTempPath()) ('batchreport2-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp2 -Force | Out-Null
Copy-Item (Join-Path $Tmp 'AGA-1.md') (Join-Path $Tmp2 'AGA-1.md'); Copy-Item (Join-Path $Tmp 'AGB-2.md') (Join-Path $Tmp2 'AGB-2.md')
$r1 = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGA-1,AGB-2' -ReportDir $Tmp2 -MarkRead) -join [char]10)
$r2 = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGA-1,AGB-2' -ReportDir $Tmp2 -MarkRead) -join [char]10)
Check ($r1 -notmatch 'deja lu') 'renvoi : 1re lecture, rien n''est deja lu' $r1
Check ($r2 -match 'AGA-1 15/15 deja lu') 'renvoi : 2e lecture du rapport complet = deja lu' $r2
Check ($r2 -notmatch 'AGB-2 13/15[^;]*deja lu') 'renvoi : un rapport partiel n''est jamais marque lu' $r2
Add-Content -LiteralPath (Join-Path $Tmp2 'AGA-1.md') -Value 'AFTER_COMMIT: PASS build 500 s, tests 2517/2517'
$r3 = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGA-1' -ReportDir $Tmp2 -MarkRead) -join [char]10)
Check ($r3 -notmatch 'deja lu' -and $r3 -match 'tests 2517/2517') 'renvoi : rapport change depuis la lecture = relu en entier' $r3
$Tmp3 = Join-Path ([IO.Path]::GetTempPath()) ('batchreport3-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp3 -Force | Out-Null
Copy-Item (Join-Path $Tmp 'AGA-1.md') (Join-Path $Tmp3 'AGA-1.md')
$null = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGA-1' -ReportDir $Tmp3)
$r4 = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGA-1' -ReportDir $Tmp3) -join [char]10)
Check ($r4 -notmatch 'deja lu' -and -not (Test-Path (Join-Path $Tmp3 '.lu'))) 'sans -MarkRead : aucune marque ecrite, jamais deja lu' $r4
# AXE 2 (veilleur, GLORFINDEL-1435c) : -FromJour lit la liste des agents dans le tableau de Auto_Journey_Jour.md (colonne Agent), -Match filtre par motif ; plus besoin de nommer les N agents.
$Jour = Join-Path $Tmp3 'Jour.md'
$jl = @('## Agents du 2026-11-29', '', '| Agent | Worktree | Branche | Commits | Tache | C++ |', '| AGA-1 | wt-a | br-a | - | tache a | non |', '| AGB-2 | wt-b | br-b | - | tache b | non |', '| AGZ-9 | wt-z | br-z | - | autre seance | non |', '| AGA-1 | wt-a | br-a | - | doublon | non |', '', '## Bilan')
[IO.File]::WriteAllText($Jour, (($jl -join "`r`n") + "`r`n"), $enc)
Copy-Item (Join-Path $Tmp 'AGA-1.md') (Join-Path $Tmp3 'AGA-1.md') -Force
Copy-Item (Join-Path $Tmp 'AGB-2.md') (Join-Path $Tmp3 'AGB-2.md') -Force
$j1 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -FromJour $Jour -Match '^AG[AB]-' -ReportDir $Tmp3)
$j1c = $LASTEXITCODE
$j1l = ($j1 -join "`n")
Check ($j1.Count -eq 1 -and $j1l -match '^BILAN LOT 1/2 finis') 'veilleur : -FromJour + -Match = 2 agents du tableau, 1 fini' $j1l
Check ($j1l -match 'AGA-1 15/15' -and $j1l -match 'AGB-2 13/15' -and $j1l -notmatch 'AGZ-9') 'veilleur : agents du tableau rendus, AGZ-9 filtre par -Match, AGA-1 une seule fois' $j1l
Check ($j1c -eq 1) 'veilleur : code 1 tant qu''un agent du tableau n''a pas fini' "code=$j1c"
$j2 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -FromJour $Jour -ReportDir $Tmp3)
Check (($j2 -join "`n") -match '^BILAN LOT 1/3 finis' -and ($j2 -join "`n") -match 'AGZ-9 sans rapport') 'veilleur : sans -Match, tous les agents du tableau (3 distincts)' ($j2 -join "`n")
$j3 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -FromJour (Join-Path $Tmp3 'absent.md') -ReportDir $Tmp3)
Check ($LASTEXITCODE -eq 1 -and ($j3 -join "`n") -match '^BILAN LOT 0/0') 'veilleur : fichier du releve absent = 0/0, code 1, pas d''exception' ($j3 -join "`n")
Remove-Item $Tmp2, $Tmp3 -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ('batch_report_test : ' + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
