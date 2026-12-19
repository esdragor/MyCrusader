# brief_commun_test.ps1 : brief_commun.md porte les regles L29-2, L29-3 et L29-4 (SAURON-1127m3). Aucun C++, aucun editeur.
# Usage : powershell -ExecutionPolicy Bypass -File <ce fichier>   (PASS/FAIL par cas, code 1 s'il y a un FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Brief = Join-Path $Here 'brief_commun.md'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
$t = [IO.File]::ReadAllText($Brief, [Text.Encoding]::UTF8)
Check ($t -match 'L29-2' -and $t -match 'cha.ne d.appel') 'L29-2 : la chaine d appel jusqu au premier .cpp est dite'
# L29-3 : bug de cause inconnue = run instrumente d'abord, aucun correctif avant une cause vue au journal
$m3 = [regex]::Match($t, '(?m)^3g\..*$')
Check ($m3.Success) 'L29-3 : une regle 3g existe'
Check ($m3.Success -and $m3.Value -match 'L29-3') 'L29-3 : 3g cite L29-3' $m3.Value
Check ($m3.Success -and $m3.Value -match 'instrument' -and $m3.Value -match 'journal' -and $m3.Value -match 'aucun correctif') 'L29-3 : run instrumente, cause vue au journal, aucun correctif avant' $m3.Value
Check ($m3.Success -and $m3.Value -match '4f3c147') 'L29-3 : cite le cas 4f3c147 (spin, faux positif Sanity)' $m3.Value
# L29-4 : un changement qui retire une capacite va sur une branche a part ou derriere un cvar, question avant le commit
$m4 = [regex]::Match($t, '(?m)^3h\..*$')
Check ($m4.Success) 'L29-4 : une regle 3h existe'
Check ($m4.Success -and $m4.Value -match 'L29-4') 'L29-4 : 3h cite L29-4' $m4.Value
Check ($m4.Success -and $m4.Value -match 'retire' -and $m4.Value -match 'branche . part' -and $m4.Value -match 'cvar' -and $m4.Value -match 'question') 'L29-4 : retire une capacite, branche a part ou cvar, question avant le commit' $m4.Value
Check ($m4.Success -and $m4.Value -match 'fc3b85f') 'L29-4 : cite le cas fc3b85f (Templiers sans Chapelle)' $m4.Value
# PRINC-PROC-1100 (REPONSES-1640, 2026-12-07) : 3m = recette de 45 min (30 min = 5 scenarios sans PNG regardes), 3n = tout garde-fou de launch_agent / session_gate a un test -Integration
$m5 = [regex]::Match($t, '(?m)^3m\..*$')
Check ($m5.Success) 'prio:28 : une regle 3m existe'
Check ($m5.Success -and $m5.Value -match '-Recette' -and $m5.Value -match '45 min' -and $m5.Value -match '30 min' -and $m5.Value -match '5 sc.narios' -and $m5.Value -match 'deux agents') 'prio:28 : 3m dit -Recette, 45 min, 30 min = 5 scenarios, deux agents' $m5.Value
$m6 = [regex]::Match($t, '(?m)^3n\..*$')
Check ($m6.Success) 'prio:25 : une regle 3n existe'
Check ($m6.Success -and $m6.Value -match 'garde-fou' -and $m6.Value -match 'launch_agent' -and $m6.Value -match 'session_gate' -and $m6.Value -match '-Integration' -and $m6.Value -match 'test') 'prio:25 : 3n dit que tout garde-fou de launch_agent / session_gate a un test sur -Integration' $m6.Value
# prio:297 (L20-5, CELEBORN-1824) : l'agent C++ fait un build incremental avant le rapport si la file est vide et la memoire libre >= 16 Go, sinon relecture seule
$m7 = [regex]::Match($t, '(?m)^3o\..*$')
Check ($m7.Success) 'prio:297 : une regle 3o existe'
Check ($m7.Success -and $m7.Value -match 'L20-5' -and $m7.Value -match 'build incr.mental' -and $m7.Value -match 'avant le rapport') 'prio:297 : 3o cite L20-5, build incremental avant le rapport' $m7.Value
Check ($m7.Success -and $m7.Value -match 'file de build' -and $m7.Value -match 'vide' -and $m7.Value -match '16 Go' -and $m7.Value -match 'm.moire') 'prio:297 : 3o pose la condition file de build vide et memoire libre >= 16 Go' $m7.Value
Check ($m7.Success -and $m7.Value -match 'RELECTURE_CPP' -and $m7.Value -match 'L20-2' -and $m7.Value -match 'sinon') 'prio:297 : 3o garde la relecture seule (RELECTURE_CPP, L20-2) sinon' $m7.Value
Check ($t -match 'sauf si l.+nonc. le demande ou si la r.gle 3o') 'prio:297 : le premier paragraphe renvoie a 3o (exception a pas de build dans un agent)'
# prio:282 (AX-2) : une tache sans C++ ne fait pas git merge main en cours de route (la session principale synchronise)
$m8 = [regex]::Match($t, '(?m)^3p\..*$')
Check ($m8.Success) 'prio:282 : une regle 3p existe'
Check ($m8.Success -and $m8.Value -match 'sans C\+\+' -and $m8.Value -match 'git merge main' -and $m8.Value -match 'jamais' -and $m8.Value -match 'en cours de route') 'prio:282 : 3p interdit git merge main en cours de route a une tache sans C++' $m8.Value
Check ($m8.Success -and $m8.Value -match 'agent_rules' -and $m8.Value -match 'sync_worktrees') 'prio:282 : 3p prime sur agent_rules (merge avant rapport) et renvoie a sync_worktrees' $m8.Value
Write-Output ("brief_commun_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
