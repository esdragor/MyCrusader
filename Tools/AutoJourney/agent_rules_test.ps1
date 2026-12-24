# agent_rules_test.ps1 : test de Tools\AutoJourney\agent_rules.md (SAURON-1127m2, ligne de file "agents de 25-30 min qui enchainent 2 taches ; rapport final de 3 lignes").
# agent_rules.md doit dire les memes limites que brief_commun.md : arret a 30 min ou 45 appels, 2 taches enchainees, reponse finale de 3 lignes.
# Aucun C++, aucun editeur. Usage : powershell -ExecutionPolicy Bypass -File <ce fichier>   (PASS/FAIL par cas, code 1 s'il y a un FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Rules = Join-Path $Here 'agent_rules.md'
$Brief = Join-Path $Here 'brief_commun.md'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
Check (Test-Path $Rules) 'agent_rules.md present'
Check (Test-Path $Brief) 'brief_commun.md present'
$r = [IO.File]::ReadAllText($Rules, [Text.Encoding]::UTF8)
$b = [IO.File]::ReadAllText($Brief, [Text.Encoding]::UTF8)

# La reference : brief_commun.md porte deja les trois limites (sinon ce test compare avec du vide).
Check (($b -match '30 min') -and ($b -match '2 t.ches') -and ($b -match '3 lignes')) 'brief_commun.md : 30 min, 2 taches, 3 lignes'

# agent_rules.md doit les porter aussi, dans la section Heure et duree (avant la section Ecriture).
$sec = ''
$mm = [regex]::Match($r, '(?s)## Heure et dur.e(.*?)\n## ')
if ($mm.Success) { $sec = $mm.Groups[1].Value }
Check ($sec.Length -gt 100) 'agent_rules.md : section Heure et duree trouvee'
Check ($sec -match '30 min') 'agent_rules.md : arret a 30 min'
Check ($sec -match '45 appels') 'agent_rules.md : arret a 45 appels vus'
Check ($sec -match '45 min' -and $sec -match '60 appels') 'agent_rules.md : agent C++ = 45 min ou 60 appels vus (prio:3, 2026-12-24)'
Check ($sec -match '2 t.ches') 'agent_rules.md : 2 taches enchainees'
Check ($sec -match '3 lignes') 'agent_rules.md : reponse finale de 3 lignes'
Check ($r -notmatch '(?i)\b15 min\b|25 appels') 'agent_rules.md : plus de 15 min / 25 appels (limites de 2026-11-16 remplacees)'

# L29-4 (SAURON-1127m4) : le rapport final porte un champ RETRAIT_CAPACITE (capacite retiree + branche ou cvar, ou aucune), sur la ligne QUESTIONS pour garder 13 champs.
$rep = ''
$rm = [regex]::Match($r, '(?s)## Rapport final.*?```\r?\n(.*?)```')
if ($rm.Success) { $rep = $rm.Groups[1].Value }
Check ($rep.Length -gt 200) 'agent_rules.md : bloc du rapport final trouve'
Check ($rep -match '(?m)^QUESTIONS:.*RETRAIT_CAPACITE:') 'agent_rules.md : le rapport final a le champ RETRAIT_CAPACITE (ligne QUESTIONS)'
Check ($rep -match 'RETRAIT_CAPACITE:[^\r\n]*aucune') 'agent_rules.md : RETRAIT_CAPACITE dit aucune quand rien n est retire'
Check ($r -match '(?s)3h.*RETRAIT_CAPACITE|RETRAIT_CAPACITE.*3h|L29-4') 'agent_rules.md : le champ renvoie a la regle L29-4 (3h de brief_commun.md)'
Check (($rep -split '\r?\n' | Where-Object { $_ -match '^[\p{Lu}_/ ]+:' }).Count -eq 16) 'agent_rules.md : le rapport final garde 13 champs + DIAGNOSTICS_AS (L19-2, FARAMIR-1115) + TEST_ROUGE_VU (ARWEN-1824, prio:291) + EDITS_REFUSES (L15-3, FARAMIR-1145)'

# ELROND-1357 (lecons outils du 2026-11-30) : la regle 9b dit de ne pas couper la sortie d'un gate par Select-Object -First et de comparer Tools\AutoJourney avant d'attendre un gate_test ; gate_test.ps1 le rappelle en tete de sortie.
Check ($r -match '(?s)9b\..*Select-Object -First') 'agent_rules.md : regle 9b (ne pas couper la sortie d un gate par Select-Object -First)'
Check ($r -match '(?s)9b\..*gate_test.*compare .Tools.AutoJourney') 'agent_rules.md : regle 9b (comparer Tools\AutoJourney avant d attendre un gate_test)'
$gt = [IO.File]::ReadAllText((Join-Path $Here 'gate_test.ps1'), [Text.Encoding]::UTF8)
Check ($gt -match 'Write-Output .NOTE gate_test.*Select-Object -First') 'gate_test.ps1 : rappel en tete de sortie (Select-Object -First)'

Write-Output ("agent_rules_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
if ($Fails -gt 0) { exit 1 } else { exit 0 }
