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
Write-Output ("brief_commun_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
exit $(if ($Fails -eq 0) { 0 } else { 1 })
