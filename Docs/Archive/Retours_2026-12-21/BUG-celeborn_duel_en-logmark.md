# BUG-celeborn_duel_en-logmark : « jamais eu de demande de duel » : le scénario reste bloqué avant le duel, les notes couvrent la fenêtre du défi

Découvert par : l'utilisateur, essai `celeborn_duel_en` de 16:07 (rapporté 16:17), agent BUG-DUEL-1620 (16:20, branche `bug-duel-1620` dans HeroesOfLiberty-Glorfindel).
Impact joueur : la fenêtre de défi (Accepter / Refuser) n'apparaît jamais devant lui : le scénario ne l'a pas amené jusque-là, et quand l'IA défie quand même, les 4 notes du scénario couvrent la fenêtre 6,5 s puis elle expire.

## Cause (VUE dans les journaux, pas supposée)
- `HOLTestSequence.cpp` : `waitlog <texte>` ne cherche que les lignes écrites DEPUIS LA DERNIÈRE COMMANDE (`LogMark = Watcher->Num()` à chaque pas qui est une commande moteur : `hol.*`, `r.*`, `open`... ; seul `quiet <commande>` laisse le repère).
- `celeborn_duel_en.txt` faisait `wait 60` / `hol.Camera.Focus -12000 0` / ... / `waitlog Tutorial: the wave of AI slot 1 is repelled` : le Focus déplace le repère APRÈS la fin du `wait`, donc une vague repoussée PENDANT le `wait` n'est plus jamais vue.
- Essai de l'utilisateur (`Saved\Logs\HeroesOfLiberty-backup-2026.12.21-15.09.10.log`, 16:07-16:09) : la vague part au pas 59 (15:07:24), le héros du joueur combat (« Hero XP: slot 0 +105 (combat) », 15:08:10, il a joué : sélection, cri), la vague est repoussée au pas 1074 = 51 s (15:08:15), `wait 60` finit 15:08:25, le Focus passe, le `waitlog ... repelled` n'arrive jamais. Le scénario reste au pas ~34 : pas de `notereset` (les 4 notes restent, en haut au centre, là où s'affiche la fenêtre du défi), pas de F4 ni de clic droit. L'IA défie quand même (15:08:52, « AI slot 1 challenges slot 0 at step 1809 ») ; personne n'a répondu, « Duel ended ... end 2 » (expirée) 15:08:58 ; l'utilisateur a fermé à 15:09:09 (Alt-F4), avant le timeout de 60 s du pas.
- Pourquoi le pré-vol était PASS : il est seul, sans héros qui se bat : la vague est repoussée 98 s après son départ (pas 2014 au pré-vol, 2019 au 1er essai de l'utilisateur 16:04 et dans GLORFINDEL-1453), donc APRÈS le `wait 60` et le Focus. Le pré-vol a vu la fenêtre (PNG `celeborn_duel_en_defi`), le 1er essai de l'utilisateur (16:04) l'a aussi montrée puis le clic Accepter scripté est parti 0,5 s après (fenêtre visible < 1 s). Aucun crochet de test ne force le défi : c'est l'IA du tutoriel (HOLAITutorial.as, DuelStep) qui défie quand son héros est à moins de 1100 cm de celui du joueur.
- Étendue : `celeborn_duel_fr`, `celeborn_duel_ja`, `tutoriel_lot2` (même suite), `ai_normal` (`wait 3`, `hol.Camera.FocusNear`, `waitlog feint, phase 2`) et `art_try` (`hol.Camera.FocusNear`, `waitlog hol.Art.Try: first shot`) ont le même motif.

## Correctif (branche `bug-duel-1620`, HeroesOfLiberty-Glorfindel)
- `ea4d3321d` (rouge, test seul) : `Tools\Scenarios\LogMarkLoss.ps1` (`Get-LogMarkLoss`) + `logmark_loss_test.ps1` + 3 fixtures : FAIL 4 (celeborn_duel_en / fr / ja, tutoriel_lot2), 3 contrôles OK.
- `392265295` (vert) : `quiet hol.Camera.Focus -12000 0` dans les 4 scénarios du tutoriel, `quiet hol.Camera.FocusNear` dans `ai_normal` et `art_try` ; préflight 2c2 (`preflight.ps1`) : FAIL si un `waitlog` suit un `wait` et un placement de caméra sans commande entre eux. Test vert : 6 scénarios OK + 3 contrôles, `pan_exposure_test.ps1` PASS.
- Rejeu : voir Docs\Rapports\BUG-DUEL-1620.md.

## Intégré (INTEG-DUEL-1645, 2026-12-21 16:4x)
- `bug-duel-1620` (392265295) fusionné dans main : `3a8c1d300` (branche `integ-duel-1645`, fusion --no-ff puis avance rapide ; 15 fichiers sous `Tools\Scenarios`, zéro fichier sous Source / Script / Content / Config). `logmark_loss_test`, `pan_exposure_test`, `preflight_selftest` PASS ; `session_gate -Phase Merge` sans FAIL.
- Pré-vol rejoué sur la copie principale (main 3a8c1d300, DLL 15:45 à jour) : `celeborn_duel_en` PASS (145 s) ; les 2 PNG rouverts : fenêtre de défi 100 % anglaise (« The hero of player 2 challenges you to a duel », 7 s, Accept / Refuse, notes vidées) puis duel lancé (cercle rouge, « Attacking »). Fiche `E-celeborn_duel_en.md` remise à jour (corrigée, à rejouer par l'utilisateur) et remise dans le bloc de tête de `ESSAIS-A-JOUER.md`. Sortie : `Docs\Rapports\INTEG-DUEL-1645-preflight.txt`.
- Limite : ce pré-vol, seul, voit la vague repoussée à ~98 s (après le `wait 60`) ; le cas « repoussée tôt » est couvert par le rejeu zz de BUG-DUEL-1620 (a FAIL / b PASS) et par `logmark_loss_test`, pas par ce pré-vol.

## Reste
- Rejeu par l'utilisateur de `celeborn_duel_en` (commande dans `E-celeborn_duel_en.md`) pour clore le bug.
- `ai_normal` et `art_try` : corrigés sans rejeu (changement de texte `quiet`).
- Une vague repoussée très tôt (< 60 s) fait désormais passer au chapitre 7 pendant le `wait` : la marche F4 + clic droit part après le `wait 60` ; le défi de l'IA peut alors arriver pendant ce `wait` si le héros du joueur est près du point de rencontre (non vu, hypothèse).
## CLOS (CLOTURE-1655, 2026-12-21 16:5x) : l utilisateur a rejoue celeborn_duel_en apres le correctif (main 3a8c1d300) et repondu OK : bug clos, fiche archivee dans Docs\Archive\Retours_2026-12-21\.
