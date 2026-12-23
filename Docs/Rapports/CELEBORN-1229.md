# CELEBORN-1229 : prio:142 melee_stuck_8 (revert 81371c2f, instrumentation, CAUSE / DEGRADE)

Verdict : DEGRADE confirme, CAUSE VUE, AUCUN correctif livre (instrumentation + cvar defaut 0). Branche walls-1520, prete, pas de push.

APPELS_DECLARES: ~28 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 12:31:46 / ~13:06
PREMIER_BUILD: 12:39 (after_commit)   BUILD: PASS (251 s)   LAUNCHCHECK_DEBUT: binaire perime avant mes edits (DLL 12:16 < sources 12:33, mes edits), reconstruit par after_commit
TEST_ROUGE: 4c46b7b9 (rouge VU par CELEBORN-1146 a 12:11, 2767/2768 Sanity.Stall), assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (le rouge reste ; apres le revert il se fermait, 8dd0297f le garde vert car AdvanceSlideSide a un parametre bGoalCommit = true par defaut : la regle existe et est testee, le jeu la passe derriere le cvar)
COMMITS: 2 (974cbdae revert de 81371c2f ; 8dd0297f instrumentation + cvar + scenario melee_stuck_8_gc1), dernier a 12:34, merge_main_fait: non (hors consigne)
TESTS: after_commit.ps1 -> PASS build 251 s, tests 2768/2768 ; TESTS_TAUTOLOGIQUES: 0
AFTER_COMMIT: PASS build 251 s, tests 2768/2768
ESSAIS: melee_stuck_8 et melee_stuck_8_gc1 rejoues -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn -TimeoutSec 85 (audit Sanity, pas un essai a l'ecran : LOGIQUE SEULEMENT, aucun E-*.md)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune (81371c2f retire derriere hol.Combat.RearSlideGoalCommit, defaut 0 = comportement d'avant le correctif)

FAIT :
- git revert de 81371c2f sur walls-1520 (974cbdae, le rouge 4c46b7b9 reste).
- Instrumentation (HOLSimulationProcessors.cpp, ent <= 16) : `SlideTurnWhy` (chaque tour de main : blocker, hand avant -> apres, goalSide, keptSide, shutBefore / shutAfter) et `GoalHeld` (avec le cvar a 1 : un tour du but que l'engagement retient, avec commitLeft). Cvar `hol.Combat.RearSlideGoalCommit` (defaut 0) ; scenario `melee_stuck_8_gc1` (cvar a 1).
- CAUSE VUE (logs scratchpad ab_melee_stuck_8_gc1_*.log) : le signe du GoalSide change avec le blocker (SlideTurnWhy ent 7 : blocker 3, goalSide 0.70, hand -1 -> 1 ; puis blocker 2 : goalSide -0.62 avec la main 1 : GoalHeld). L'engagement tient donc la main contraire au but 0,5 a 1 s (GoalHeld ent 3 / 6 / 7 / 12 : goalSide 0.5 a 0.8 avec hand -1, le soldat marche contre son but), puis la main tourne quand meme : l'orbite de 0,4 s devient une orbite de 1 s et d'autres unites tournent (#5, #6, #7, #12). Le defaut est dans la regle du but (le but est lu contre le blocker COURANT), pas dans la duree de l'engagement.
- Passes de 85 s (le Sanity se termine vers 50 s de jeu ; 420 s etait du temps mort) : defaut (= avant) pass 2 OK, passes 3 et 4 FAIL unit #7 spins 12,8 rad (identiques, 2 reversals), pass 1 invalide (coupee a 85 s avant le verdict) ; gc1 (= 81371c2f) pass 1 OK, pass 2 FAIL #12 23,0 rad (4 reversals), pass 3 FAIL #6 10,4 rad ; pass 4 FAIL #6 (570 deg en 3 s) et #14. Bilan : defaut 1 OK / 2 FAIL valides, gc1 1 OK / 3 FAIL. 8 passes par bras non jouees (temps) : la reference 5 OK / 3 FAIL de CELEBORN-1146 n'est pas retrouvee (defaut : 1 OK / 2 FAIL valides), les chiffres sont trop petits pour conclure mieux que "pas d'amelioration".

RESTE : autre correctif non ecrit : une main liee au groupe d'amis (pas au blocker courant) pour la regle du but, ou ne pas lire le but contre un blocker qui vient de changer ; le test rouge 4c46b7b9 ne le couvre pas. prio:142 NON cochee.

NON VERIFIE : 8 passes avant / apres (4 + 4 jouees, 1 invalide) ; la reference 5 OK / 3 FAIL ; aucun nouveau test rouge pour un autre correctif ; DIAGNOSTICS_AS: sans objet (aucun .as).
PROCESSUS_DETACHES: voir ligne finale de la reponse (stray_processes lance en dernier geste)
ANOMALIES_PROCESSUS: -TimeoutSec 420 coute 7 min a vide (melee_stuck_8 n'a pas de quit) ; la 1re passe de chaque lot est lente (cache froid).
GIT_STATUS_PRINCIPALE: modifs hors docs voulus : non (seul le document de sujet MeleeEtMarcheEnBloc.md via edit_line.ps1 + ce rapport)
