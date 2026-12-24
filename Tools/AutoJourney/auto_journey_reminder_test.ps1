# auto_journey_reminder_test.ps1 : test du hook UserPromptSubmit .claude\hooks\auto_journey_reminder.ps1 (SAURON-1127m2, ligne de file "hook L19-1 aligne sur la regle (e)").
# Le hook injecte la regle du chef d'orchestre quand l'utilisateur lance Auto_Journey ; il doit dire la regle EN VIGUEUR (rapport final de 3 lignes,
# agents de 30 min qui enchainent 2 taches, enonce ecrit par launch_agent.ps1) et la ligne qu'il demande d'ecrire doit passer le gate Launch de session_gate.ps1.
# Aucun C++, aucun editeur. Usage : powershell -ExecutionPolicy Bypass -File <ce fichier>   (PASS/FAIL par cas, code 1 s'il y a un FAIL)
$ErrorActionPreference = 'Continue'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Root = Split-Path -Parent (Split-Path -Parent $Here)
$Hook = Join-Path $Root '.claude\hooks\auto_journey_reminder.ps1'
$Gate = Join-Path $Here 'session_gate.ps1'
$Fails = 0
function Check([bool]$Ok, [string]$Name, [string]$Detail = '') {
  if ($Ok) { Write-Output "PASS $Name" } else { $script:Fails++; Write-Output "FAIL $Name $Detail" }
}
function Invoke-Hook([string]$Prompt) {
  $json = (@{ prompt = $Prompt } | ConvertTo-Json -Compress)
  $lines = @($json | & powershell -NoProfile -ExecutionPolicy Bypass -File $Hook)
  return ($lines -join "`n")
}

Check (Test-Path $Hook) 'hook present' $Hook
Check (Test-Path $Gate) 'session_gate.ps1 present' $Gate

# 1. Un message qui ne lance pas Auto_Journey (rapport d'agent qui nomme le fichier) : le hook se tait.
$quiet = Invoke-Hook 'Rapport SAURON-1127m2 : Auto_Journey_File.md mis a jour'
Check ($quiet.Trim() -eq '') 'prompt sans lancement : aucune sortie' $quiet

# 2. Une phrase de lancement : JSON valide avec additionalContext.
$raw = Invoke-Hook 'commence ton Auto_Journey'
$ctx = ''
try { $ctx = [string](($raw | ConvertFrom-Json).hookSpecificOutput.additionalContext) } catch { }
Check ($ctx.Length -gt 100) 'prompt de lancement : additionalContext non vide' $raw

# 3. La ligne demandee au Jour passe le gate Launch (regex de session_gate.ps1) pour la derniere lecon de la check-list.
$m = [regex]::Match($ctx, "'(check-list lue par ETAPE0 \(L(\d+)\))'")
Check $m.Success 'le hook dit d ecrire la ligne check-list lue par ETAPE0 (L<N>)'
if ($m.Success) {
  $gateSrc = [IO.File]::ReadAllText($Gate)
  $gateAccepts = $gateSrc.Contains('check-list lue (?:par ETAPE0 )?\(L')
  $line = $m.Groups[1].Value
  Check ($gateAccepts -and ($line -match ('check-list lue (?:par ETAPE0 )?\(L' + $m.Groups[2].Value + '\)'))) 'la ligne du hook est acceptee par le gate Launch' $line
}

# 4. La regle en vigueur : la principale ne lit pas la check-list, elle lit le resume ; l'ETAPE0 la lit.
Check ($ctx -match 'ETAPE0' -and $ctx -match 'Auto_Journey_Resume\.md') 'le hook renvoie a l etape 0 et au resume'
# 5. Rapport final de 3 lignes (consigne du 2026-11-25), plus de rapports de 10 lignes.
Check (($ctx -match '3 lignes') -and ($ctx -notmatch '10 lignes')) 'rapports de 3 lignes (pas 10)' ($ctx -replace "`n", ' ' | Select-String -Pattern 'rapports[^;.]*' -AllMatches | ForEach-Object { $_.Matches.Value } | Select-Object -First 1)
# 6. Agents de 30 min qui enchainent 2 taches ; enonce ecrit par launch_agent.ps1.
Check (($ctx -match '30 min') -and ($ctx -match '2 t.ches')) 'agents de 30 min, 2 taches enchainees'
Check ($ctx -match 'launch_agent\.ps1') 'le hook nomme launch_agent.ps1 pour les enonces'
# 7. Defaut autonome = seances de 4 h (consigne de l'utilisateur du 2026-12-03, RULE4H-0100 ; avait remplace 4 h par 2 h le 2026-11-30), plus 2 h.
Check (($ctx -match 'lancement \+ 4 h') -and ($ctx -notmatch 'lancement \+ 2 h') -and ($ctx -match '2026-12-03') -and ($ctx -match '1 h 30') -and ($ctx -match 'subagent_tokens')) 'defaut autonome : fin = lancement + 4 h (pas 2 h), chef neuf par vague de 1 h 30, somme des tokens' (($ctx -replace "`n", ' ' | Select-String -Pattern 'lancement \+ \d h' | ForEach-Object { $_.Matches.Value } | Select-Object -First 1))

# 7. Regle de l'utilisateur du 2026-11-30 (SAURON-1110) : chef de vague. Un sous-agent prepare la vague et la lance par launch_agent.ps1 (sans -NoGate),
# rend un seul rapport ; la principale garde le veilleur, l'integration, l'avance de main et la cloture.
Check ($ctx -match 'chef de vague') 'le hook dit la regle chef de vague'
Check (($ctx -match 'chef de vague') -and ($ctx -match '-NoGate') -and ($ctx -match 'veilleur')) 'chef de vague : launch_agent.ps1 sans -NoGate, la principale garde veilleur, integration, main, cloture'

# 8. Regles du bilan du 2026-12-07 (REPONSES-1640, PRINC-PROC-1100) : le hook et le resume les disent.
$Resume = Join-Path $Root 'Auto_Journey_Resume.md'
$res = [IO.File]::ReadAllText($Resume, [Text.Encoding]::UTF8)
Check (($ctx -match '(?i)arri.re-plan') -and ($ctx -match 'relance')) 'hook : le chef lance ses agents EN ARRIERE-PLAN et relance a chaque fin (prio:21)'
Check (($ctx -match 'etape 6') -and ($ctx -match 'deja commit')) 'hook : file vide = etape 6, ETAPE0 verifie qu une tache n est pas deja commitee (prio:22)'
Check ($ctx -match 'commit_docs[^.;]*AVANT[^.;]*sync_worktrees') 'hook : cloture, commit_docs AVANT sync_worktrees (prio:26)'
Check (($ctx -match '-Recette') -and ($ctx -match '45 min') -and ($ctx -match '5 scenarios')) 'hook : recette de 45 min, 5 scenarios au plus par agent (prio:28)'
Check (($ctx -match 'autant que la seance en contient') -and ($ctx -notmatch 'deux vagues par seance') -and ($ctx -match '8 h')) 'hook : duree alignee (4 h, 8 h sur demande, une vague de 1 h 30 par chef, autant que la seance en contient)'
Check ($res -notmatch '(?i)deux vagues par s.ance') 'resume : plus de deux vagues par seance'
Check (($res -match '(?i)arri.re-plan') -and ($res -match 'commit_docs') -and ($res -match '(?i)-Recette') -and ($res -match '8 h')) 'resume : arriere-plan, commit_docs avant sync, recette, 8 h sur demande'
Check (($res -match '(?i)autant que la s.ance en contient') -and ($res -match 'ETAPE0|étape 0') -and ($res -match '(?i)d.j. commit')) 'resume : une vague par chef autant que la seance en contient ; ETAPE0 anti-doublon'
# prio:4 (demande de l'utilisateur 2026-12-24, ELROND-1025t) : agent DECOUPEUR avant chaque vague, branche dans ETAPE0 / chef de vague
$aj = [IO.File]::ReadAllText((Join-Path $Root 'Auto_Journey.md'), [Text.Encoding]::UTF8)
$ajDec = [regex]::Match($aj, '(?m)^.*DECOUPEUR.*$').Value
Check (($ajDec -match 'DECOUPEUR') -and ($ajDec -match '(?i)une session d.agent') -and ($ajDec -match 'premier Edit') -and ($ajDec -match 'fichier:ligne')) 'Auto_Journey.md : DECOUPEUR, ligne = une session d agent, fichier:ligne du premier Edit'
Check (($ajDec -match '(?i)sous-lignes') -and ($ajDec -match '(?i)script d.abord') -and ($ajDec -match '(?i)lot C\+\+')) 'Auto_Journey.md : ligne trop grosse eclatee en sous-lignes [ ], script d abord, lot C++ ensuite'
Check (($ajDec -match 'ETAPE0') -and ($ajDec -match '(?i)chef de vague') -and ($ajDec -match '(?i)avant (chaque|le lancement)')) 'Auto_Journey.md : le DECOUPEUR est branche dans ETAPE0 / le chef de vague, avant chaque vague'
Check (($ctx -match 'DECOUPEUR') -and ($ctx -match 'premier Edit') -and ($ctx -match '(?i)sous-lignes') -and ($ctx -match '(?i)une session d.agent')) 'hook : DECOUPEUR avant chaque vague, premier Edit, sous-lignes, une session d agent'
Check (($res -match 'DECOUPEUR') -and ($res -match 'premier Edit') -and ($res -match '(?i)sous-lignes')) 'resume : DECOUPEUR avant chaque vague, premier Edit, sous-lignes'
$resLines = @($res -split "`r?`n")
if ($resLines[-1] -eq '') { $resLines = $resLines[0..($resLines.Count - 2)] }
Check ($resLines.Count -le 40) 'resume : 40 lignes au plus' ([string]$resLines.Count)
Write-Output ("auto_journey_reminder_test : " + $(if ($Fails -eq 0) { 'PASS' } else { "$Fails FAIL" }))
if ($Fails -gt 0) { exit 1 } else { exit 0 }
