# CELEBORN-1146 (walls-1520, diagnostic prio:142 melee_stuck_8, C++ processeur Mass)

CAUSE: vue pour le cas #11 de CELEBORN-1016 (rejoue a l'identique a la passe 8, 712 cm / net 122 cm / 15,2 rad / 2 reversals) : orbite autour de 3 amis immobiles (14, 15, 10), rien de ferme ; HOLCombat::AdvanceSlideSide (HOLCombatRules.h ~492) retourne la main par la regle du but a chaque changement de blocker (le GoalSide, lu contre le NOUVEAU blocker, change de signe) et remet ShutSeconds a 0 (pas d'engagement). Lignes preuve (ent 11) : SlideFlip t 16806262.19 kept 1 goalSide -0.60 keptSide 0.98 shut 0.00 moves 1 blocker 15 hand -1 ; t 262.59 goalSide 0.80 blocker 10 ; t 263.09 goalSide -0.66 blocker 15 ; t 263.54 goalSide 0.63 blocker 10 ; t 263.99 blocker 15 ; t 264.54 blocker 10 (un flip toutes les 0,4 a 0,55 s). Journal : scratchpad CELEBORN-1146_prior1016.log, CELEBORN-1146_pass8.log.
AUTRES FAMILLES vues (cause NON vue) : passe 1 unit #10 (ent 10) : aucun SlideFlip, sliding 0, wanted qui alterne est/ouest (676,-169 / -696,44 / 696,27) sans blocker ; passe 3 unit #11 : 1 seul SlideFlip, 0 reversal, rotation continue de 10,3 rad (cercle autour d'un ami, pas la regle du but).

APPELS_DECLARES: ~45 (arret a 45)
HEURE_DEBUT/HEURE_FIN: 11:47 / ~12:28 (Get-Date)
PREMIER_BUILD: 12:07 (after_commit sur le rouge)   BUILD: PASS (92 s sur le correctif)   LAUNCHCHECK_DEBUT: vide (binaire a jour a 11:47)
TEST_ROUGE: 4c46b7b9 (Sanity.Stall, bloc CELEBORN-1146 : aucun second tour par la regle du but en 20 pas, orbite a GoalSide alterne -0,6 / 0,8) + assertit l'effet : oui (le delai entre deux tours est CALCULE par AdvanceSlideSide) ; rouge VU 12:11 : after_commit FAIL tests 2767/2768 HeroesOfLiberty.Sanity.Stall   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (4c46b7b9 test rouge sans bouchon, 81371c2f correctif : State.ShutSeconds = Commit > 0 ? -Commit : 0 apres un tour par la regle du but), dernier 12:15, merge_main_fait: non
TESTS: after_commit sur 81371c2f = PASS build 92 s, tests 2768/2768 (12:19) ; TESTS_TAUTOLOGIQUES: 0
AFTER_COMMIT: PASS build 92 s, tests 2768/2768
PASSES melee_stuck_8 -Hidden (script scratchpad CELEBORN-1146_passes.ps1, -NoWait + verdict) :
- AVANT (da 474014be + aaebc864, passes 1-8 de 11:48 a 12:06) : 5 OK / 3 FAIL (1 unit #10 3 reversals ; 3 unit #11 0 reversal ; 8 unit #11 2 reversals = le cas de la cause). Rappel 1016 : 1 FAIL sur 1.
- APRES (81371c2f, passes 1-5 de 12:19 a 12:25) : 0 OK / 5 FAIL (1 unit #7 2 reversals ; 2, 3, 4 unit #5 543 deg en 3 s, IDENTIQUES au cm ; 5 unit #12 4 reversals). Le #11 ne FAIL plus, mais d'autres unites FAIL : le correctif n'ameliore pas le scenario, il semble le DEGRADER (5/5 FAIL contre 3/8).
ESSAIS: aucun liste ; commande : play.ps1 melee_stuck_8 -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Cause du cas #11 nommee (ci-dessus), test rouge vu puis vert, mais le correctif NE FAIT PAS passer melee_stuck_8 : ne pas fusionner 81371c2f en l'etat ; recommandation : `git revert 81371c2f` (garder 4c46b7b9 seulement si le test est adapte), puis instrumenter les nouvelles familles (#5 identique x3 apres correctif : un engagement de 1 s apres un tour par le but retient peut-etre l'unite du mauvais cote ; #10 wanted est/ouest sans blocker ; #11 cercle sans flip).
- prio:142 NON cochee.
NON VERIFIE: que les 5 FAIL apres soient causes par 81371c2f (pas de passes sur 474014be+aaebc864 dans la meme heure avec le meme binaire autre que les 8 avant ; echantillons de 8 et 5) ; l'origine de #10 et du #11 de la passe 3.
PROCESSUS_DETACHES: stray_processes.ps1 lance par le script de passes a chaque passe et a la fin (aucun detache)
ANOMALIES_PROCESSUS: mon premier script de passes (play.ps1 sans -NoWait, TimeoutSec 420) attendait le timeout entier par passe (l'editeur ne sort pas) : tue apres la passe 1 et remplace par le modele de CELEBORN-0937 ; attente par ping pour ne pas utiliser Start-Sleep ; 3 min perdues a attendre apres le rouge.
GIT_STATUS_PRINCIPALE: docs seuls (journal MeleeEtMarcheEnBloc.md l.75 ajoute par edit_line.ps1) : oui
