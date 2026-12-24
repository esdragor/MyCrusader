# UserPromptSubmit hook (2026-11-20, lesson L19-1): when the user's prompt starts an Auto_Journey session,
# inject the conductor rule and the checklist reading into Claude's context. Prints nothing otherwise.
$ErrorActionPreference = 'SilentlyContinue'
$raw = [Console]::In.ReadToEnd()
try { $in = $raw | ConvertFrom-Json } catch { exit 0 }
$prompt = [string]$in.prompt
# Only the launch phrases ("commence ton Auto_Journey", "commence un auto journee", "continue / reprends ... auto journ..."),
# not any message that merely names Auto_Journey_File.md (agent reports arrive as prompts too).
if ($prompt -notmatch '(?i)\b(commence|continue|reprends|lance|relance)\b[^\r\n]{0,40}auto[ _\-]?journ') { exit 0 }

$checklist = 'C:\Users\baudo\Documents\MyCrusader\Auto_Journey_Checklist.md'
$last = 'L?'
if (Test-Path $checklist) {
    $nums = [regex]::Matches((Get-Content $checklist -Raw), '\bL(\d+)-') | ForEach-Object { [int]$_.Groups[1].Value }
    if ($nums) { $last = 'L' + ($nums | Measure-Object -Maximum).Maximum }
}

$text = @"
RAPPEL AUTO_JOURNEY (hook du projet, lecon L19-1 du 2026-11-20) :
0. L30-1 (2026-11-28) : NE RIEN ATTENDRE au lancement. Defaut = AUTONOME, fin = lancement + 4 h (consigne de l'utilisateur du 2026-12-03 : seances de 4 h par defaut, 8 h possibles sur demande, remplace 2 h du 2026-11-30 ; un chef de vague NEUF par vague : une vague d'environ 1 h 30 par chef, autant que la seance en contient ; garder le maximum d'agents, economiser le contexte de la principale ailleurs), sauf si la phrase de lancement dit autre chose. Premiers appels = Docs\SessionEnd.txt (defaut) + les 4 agents 0a + veilleur, PUIS l'AskUserQuestion fin/mode, qui n'est qu'une confirmation : sans reponse on continue (sync, ETAPE0, agents de travail) avec le defaut ; une reponse arrivee plus tard corrige SessionEnd.txt.
1. NE PAS lire $checklist toi-meme : l'agent de l'etape 0 la lit EN ENTIER (apres le nettoyage 0a, AVANT le premier agent de travail) et te rend 30 lignes ; la principale lit Auto_Journey_Resume.md (40 lignes) au lieu d'Auto_Journey.md ; ecrire dans Auto_Journey_Jour.md la ligne 'check-list lue par ETAPE0 ($last)'.
2. La session principale est le CHEF D'ORCHESTRE : elle lance les agents, lit leurs reponses finales de 3 lignes (le rapport complet est dans Docs\Rapports\<AGENT>.md), tient le tableau des agents, lance build.ps1 / quick_check en UNE commande d'arriere-plan et avance main. Chaque agent dure 30 min (ou 45 appels) et enchaine 2 taches de sa file ; son enonce est ecrit par Tools\AutoJourney\launch_agent.ps1 (fichier Docs\Rapports\ENONCE-<AGENT>.txt, sortie d'une ligne PASS/FAIL).
2b2. DECOUPEUR AVANT CHAQUE VAGUE (demande de l'utilisateur du 2026-12-24, prio:4) : ETAPE0 / le chef de vague fait passer chaque ligne de file prevue au plan par un agent DECOUPEUR (lecture seule sur le code) : la ligne doit tenir en une session d'agent et porter le fichier:ligne du premier Edit ; une ligne trop grosse est eclatee en sous-lignes [ ] dans son document de sujet (script d'abord, lot C++ ensuite) et seules les sous-lignes entrent au plan.
2b. CHEF DE VAGUE (regle de l'utilisateur du 2026-11-30) : un sous-agent chef de vague prepare la vague, la lance par launch_agent.ps1 (sans -NoGate) et ne rend qu'UN rapport ; la session principale garde le veilleur, l'integration, l'avance de main et la cloture. Depuis la consigne de l'utilisateur du 2026-12-03 : UN chef de vague NEUF par vague d'environ 1 h 30 (autant de vagues que la seance en contient) ; chaque chef additionne dans son rapport les tokens (subagent_tokens des notifications) de chaque agent qu'il lance, et le bilan de cloture donne le cout total reel de la seance (principale + sous-agents directs + agents enfants). Le chef lance ses agents EN ARRIERE-PLAN (run_in_background) et relance a chaque fin d'agent, jamais au premier plan (bilan du 2026-12-07 : 5 worktrees restes libres 30 a 60 min en vagues 1 et 2). File vide : le chef applique l'etape 6 (ligne suivante d'EtapeDefini.md, puis chapitre GDD non commence) au lieu de laisser un worktree libre (Sauron est reste 2 h sans agent) ; ETAPE0 verifie qu'une tache n'est pas deja commitee dans une autre branche (ELROND-1010 a refait prio:22).
2c. CLOTURE, RECETTE ET GARDE-FOUS (bilan du 2026-12-07, REPONSES-1640) : commit_docs AVANT sync_worktrees (un commit de docs apres la sync a donne 16 FAIL au gate Close) ; recette = launch_agent.ps1 -Recette, agent de 45 min (30 min = 5 scenarios sans PNG regardes), deux agents = deux lancements -Recette ; tout nouveau garde-fou de launch_agent / session_gate a un test sur -Integration (brief_commun.md 3n).
3. Tout le reste va a un SOUS-AGENT : correction d'une erreur de compilation vue a l'integration, diagnostic d'un rouge, retouche d'un outil ou d'un scenario, pre-vols et lecture des PNG, fiches E et Q, en-tete des Retours, enregistrement des reponses.
4. Chemins ABSOLUS pour toute ecriture [IO.File] (le repertoire du processus est la copie principale).
5. BUDGET (regle imperative du 2026-11-23) : session principale <= 300k tokens ; enonces de 8 lignes ; tableau et points detailles delegues ; un message d'une ligne par evenement.
"@

$out = @{ hookSpecificOutput = @{ hookEventName = 'UserPromptSubmit'; additionalContext = $text } }
$out | ConvertTo-Json -Depth 4 -Compress
exit 0
