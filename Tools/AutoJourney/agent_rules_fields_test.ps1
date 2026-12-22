# agent_rules_fields_test.ps1 (FARAMIR-1115, prio:294, L19-2) : le bloc « Rapport final » d'agent_rules.md porte le champ
# DIAGNOSTICS_AS (consigne de brief_commun.md : relire les diagnostics Angelscript avant le rapport), et ce champ ne bloque pas
# batch_report.ps1 (un rapport aux 13 champs d'origine reste « fini » : les agents deja lances n'ont pas ce champ).
# Les valeurs attendues viennent des fichiers lus (bloc d'agent_rules.md, sortie de batch_report.ps1), jamais recopiees ici.
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Rules = Join-Path $Here 'agent_rules.md'
$Brief = Join-Path $Here 'brief_commun.md'
$Tool = Join-Path $Here 'batch_report.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output ("FAIL $Name " + $Detail) }
}
$rules = Get-Content -LiteralPath $Rules -Raw -Encoding UTF8
$block = if ($rules -match '(?s)## Rapport final.*?```\r?\n(.*?)```') { $Matches[1] } else { '' }
$blockLines = @($block -split '\r?\n' | Where-Object { $_.Trim() })
Check ($blockLines.Count -ge 13) 'agent_rules: le bloc Rapport final se lit (13 lignes de champs au moins)' "lignes=$($blockLines.Count)"
Check (@($blockLines | Where-Object { $_ -match '^DIAGNOSTICS_AS:' }).Count -eq 1) 'agent_rules: le bloc Rapport final porte UNE ligne DIAGNOSTICS_AS:' "bloc=$($blockLines.Count) lignes"
$brief = Get-Content -LiteralPath $Brief -Raw -Encoding UTF8
Check ($brief -match 'DIAGNOSTICS_AS: 0 erreur') 'brief_commun: la consigne DIAGNOSTICS_AS: 0 erreur existe (le champ de agent_rules.md la reprend)'
# FARAMIR-1145 (prio:287, L15-3 a L15-6) : champ EDITS_REFUSES, TEST_ROUGE « vu a l'execution », syntaxe des outils copiee de leur en-tete d'usage.
Check (@($blockLines | Where-Object { $_ -match '^EDITS_REFUSES:' }).Count -eq 1) 'agent_rules: le bloc Rapport final porte UNE ligne EDITS_REFUSES: (brief_commun.md regle 5 le demande)' "bloc=$($blockLines.Count) lignes"
Check ($brief -match 'EDITS_REFUSES: N') 'brief_commun: la consigne EDITS_REFUSES: N existe (le champ de agent_rules.md la reprend)'
$trLine = @($blockLines | Where-Object { $_ -match '^TEST_ROUGE:' })
Check ($trLine.Count -eq 1 -and $trLine[0] -match 'vu a <HH:MM>') 'agent_rules: la ligne TEST_ROUGE du bloc demande l''heure du rouge VU a l''execution (vu a <HH:MM> : compte ou ligne)' ($trLine -join '|')
# ARWEN-1824 (prio:291, AX-8) : champ TEST_ROUGE_VU oui/non juste apres TEST_ROUGE ; non = mutation de controle au tour suivant ; le champ est facultatif pour batch_report.
$vuIdx = -1; $trIdx = -1; for ($i = 0; $i -lt $blockLines.Count; $i++) { if ($blockLines[$i] -match '^TEST_ROUGE_VU:') { $vuIdx = $i }; if ($blockLines[$i] -match '^TEST_ROUGE:') { $trIdx = $i } }
$vuLine = @($blockLines | Where-Object { $_ -match '^TEST_ROUGE_VU:' })
Check ($vuLine.Count -eq 1) 'agent_rules: le bloc Rapport final porte UNE ligne TEST_ROUGE_VU:' ('lignes=' + $vuLine.Count)
Check ($vuLine.Count -eq 1 -and $vuLine[0] -match 'oui' -and $vuLine[0] -match 'non' -and $vuLine[0] -match 'mutation') 'agent_rules: la ligne TEST_ROUGE_VU dit oui / non et la mutation de controle au tour suivant' ($vuLine -join '|')
Check ($vuIdx -ge 0 -and $trIdx -ge 0 -and $vuIdx -eq ($trIdx + 1)) 'agent_rules: TEST_ROUGE_VU est la ligne juste apres TEST_ROUGE' ('vu=' + $vuIdx + ' tr=' + $trIdx)
Check ($rules -match '(?m)^## .*TEST_ROUGE_VU|TEST_ROUGE_VU[^\r\n]*mutation') 'agent_rules: une regle ou un champ relie TEST_ROUGE_VU a la mutation de controle' ''
# ARWEN-1824 (prio:276) : chaque lot C++ nomme son test rouge VU ou « mutation faite » ; la regle vit dans le texte de TEST_ROUGE_VU ET dans la regle 7 (meme phrase que le champ).
$cppRule = @($rules -split '\r?\n' | Where-Object { $_ -match 'lot C\+\+' -and $_ -match 'mutation faite' -and $_ -match 'TEST_ROUGE' })
Check ($cppRule.Count -ge 1) 'agent_rules: une ligne dit que chaque lot C++ nomme son test rouge VU ou mutation faite (champ TEST_ROUGE)' ('lignes=' + $cppRule.Count)
Check ($vuLine.Count -eq 1 -and $vuLine[0] -match 'lot C\+\+' -and $vuLine[0] -match 'mutation faite') 'agent_rules: le champ TEST_ROUGE_VU nomme le cas du lot C++ (test rouge vu ou mutation faite)' ($vuLine -join '|')
foreach ($tn in @('replace_text', 'agents_table', 'build_wait')) {
  $hdr = @(Get-Content -LiteralPath (Join-Path $Here ($tn + '.ps1')) -Encoding UTF8 -TotalCount 15)
  $usage = @($hdr | Where-Object { $_ -match ('Tools\\AutoJourney\\' + $tn + '\.ps1 ') } | ForEach-Object { ($_ -replace '^.*?(Tools\\AutoJourney\\)', '$1').Trim() })
  Check ($usage.Count -ge 1) ("en-tete de $tn.ps1 : une ligne d'usage se lit") "lignes=$($usage.Count)"
  foreach ($u in $usage) { Check ($rules.Contains($u)) ("agent_rules.md copie la syntaxe de $tn.ps1 depuis son en-tete : " + $u.Substring(0, [Math]::Min(70, $u.Length))) }
}
# Garde (prio:288, D1096 option B) : un rapport fait des lignes du bloc SAUF DIAGNOSTICS_AS et EDITS_REFUSES n'est PLUS fini (13/15) ; avec les deux il est fini (15/15) ; TEST_ROUGE_VU reste facultatif.
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ('agentrulesfields-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null
$enc = New-Object Text.UTF8Encoding $false
$old = @($blockLines | Where-Object { $_ -notmatch '^(DIAGNOSTICS_AS|EDITS_REFUSES|TEST_ROUGE_VU):' })
[IO.File]::WriteAllText((Join-Path $Tmp 'AGX-1.md'), (($old -join "`r`n") + "`r`n"), $enc)
$out = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGX-1' -ReportDir $Tmp) -join "`n")
Check ($out -match 'AGX-1 13/15 manque DIAGNOSTICS_AS,EDITS_REFUSES' -and $out -match '^BILAN LOT 0/1 finis') 'batch_report: un rapport sans DIAGNOSTICS_AS ni EDITS_REFUSES n''est plus fini (13/15)' $out
$full = @($blockLines | Where-Object { $_ -notmatch '^TEST_ROUGE_VU:' })
[IO.File]::WriteAllText((Join-Path $Tmp 'AGY-2.md'), (($full -join "`r`n") + "`r`n"), $enc)
$out2 = (@(& powershell -NoProfile -ExecutionPolicy Bypass -File $Tool -Agents 'AGY-2' -ReportDir $Tmp) -join "`n")
Check ($out2 -match 'AGY-2 15/15' -and $out2 -match '^BILAN LOT 1/1 finis') 'batch_report: le bloc du rapport final (sans TEST_ROUGE_VU, facultatif) est fini a 15/15' $out2
Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
Write-Output ('agent_rules_fields_test : ' + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
