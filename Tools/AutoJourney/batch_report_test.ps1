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
  'FAIT / RESTE:', ('NON V' + [char]0xC9 + 'RIFI' + [char]0xC9 + ': le son'), 'PROCESSUS_DETACHES: aucun', 'ANOMALIES_PROCESSUS: aucune', 'GIT_STATUS_PRINCIPALE: inchangee : oui')
$enc = New-Object Text.UTF8Encoding $false
[IO.File]::WriteAllText((Join-Path $Tmp 'AGA-1.md'), ((($all + 'AFTER_COMMIT: PASS build 486 s, tests 2516/2516') -join "`r`n") + "`r`n"), $enc)
$partial = @($all | Where-Object { $_ -notmatch '^(ANOMALIES_PROCESSUS|GIT_STATUS_PRINCIPALE)' })
[IO.File]::WriteAllText((Join-Path $Tmp 'AGB-2.md'), (($partial -join "`r`n") + "`r`n"), $enc)

$out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGA-1,AGB-2,AGC-3' -ReportDir $Tmp)
$code = $LASTEXITCODE
$line = ($out -join "`n")
Check ($out.Count -eq 1) 'sortie : UNE seule ligne de bilan' "n=$($out.Count) out=$line"
Check ($line -match '^BILAN LOT 1/3 finis') 'bilan : 1 rapport complet sur 3 agents' $line
Check ($line -match 'AGA-1 13/13') 'agent complet : 13/13' $line
Check ($line -match 'AGB-2 11/13' -and $line -match 'manque ANOMALIES_PROCESSUS' -and $line -match 'GIT_STATUS_PRINCIPALE') 'agent partiel : 11/13 et les champs manquants nommes' $line
Check ($line -match 'AGC-3 sans rapport') 'agent sans rapport nomme' $line
Check ($line -match 'AFTER_COMMIT PASS build 486 s, tests 2516/2516') 'ligne AFTER_COMMIT de l''agent recopiee' $line
Check ($code -eq 1) 'code 1 tant qu''un agent n''a pas fini' "code=$code"

$out2 = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGA-1' -ReportDir $Tmp)
$code2 = $LASTEXITCODE
Check ($code2 -eq 0 -and $out2.Count -eq 1 -and $out2[0] -match '^BILAN LOT 1/1 finis') 'lot complet : code 0, 1/1 finis' "code=$code2 out=$($out2 -join '|')"
Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ('batch_report_test : ' + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
