# CELEBORN-1455 (prio:142 suite, melee_stuck_8 #11 : qui fait clignoter la cible) - CAUSE: non vue

APPELS_DECLARES: 31 (une tache ; la 2e n'a pas ete prise : plus assez de temps pour une passe de 4 min)
HEURE_DEBUT/HEURE_FIN: 14:49 / 15:19
PREMIER_BUILD: 14:56   BUILD: PASS (64 s, 14:58)   LAUNCHCHECK_DEBUT: 14:50 : dll 14:10 plus ancienne que HOLSimulationProcessors.cpp 14:50 (apres mon edit ; le build l'a resolu)
TEST_ROUGE: aucun (cause non vue, brief_commun 3g) ; assertit l'effet : sans objet   TEST_ROUGE_SEPARE: sans objet
COMMITS: 1 (1ca4bbde, 14:58, instrumentation seule), merge_main_fait: oui (merge 15:18, docs seulement)
TESTS: play.ps1 melee_stuck_8 -Hidden -Root Celeborn x4 (14:58-15:14) : 4 Sanity OK, 0 spins ; deux issues seulement (passes 1 = 4 identiques a la ligne pres de SlideBlink ; 2 = 3) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
AFTER_COMMIT: PASS build 5 s, tests 2755/2755 (lance avant le merge de main, qui n'a apporte que des docs)
FAIT / RESTE:
- Le « clignotement » du SlideTurn est Target de SlideAlongFriends (HOLSimulationProcessors.cpp:1164) : Step.bMoves vrai = Left*Hand*vitesse = (-291,-392), faux = creep 0 = (0,0) ; donc c'est un cote tenu qui se ferme / s'ouvre un pas sur deux (bWayShut dans HOLCombatRules.h AdvanceSlideSide, IsShut(+-Left) du processeur).
- Instrumentation livree : UE_LOG `SlideBlink` (ent <= 16, pas sans marche) : cote avant/apres, kept, goalSide, keptSide, shutL/shutR + l'ami qui ferme, shutAfter, blocker, dt. Hypotheses : H1 un ami pres du seuil 0,7 de IsShut ferme un pas sur deux ; H2 la regle du but retourne le cote ; H3 le blocker change.
- Rejeu : l'unite #11 n'echoue dans aucune des 4 passes ; les attentes vues (ent 12, cote -1 ferme par l'ami 16, shutAfter 0,05 a 0,25 puis tour) sont la regle voulue. RESTE : rejouer jusqu'a un FAIL Sanity #11 (2 FAIL sur 5 avant) et lire ses lignes SlideBlink ; pas de test rouge ni de correctif avant. Journal : MeleeEtMarcheEnBloc.md.
NON VERIFIE: que SlideBlink montre bien la cause d'un FAIL #11 (aucun FAIL rejoue) ; l'arret dur (15:28) empechait des passes de plus.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn
ANOMALIES_PROCESSUS: aucune (le build a attendu un build d'Elrond, ~7 min)
GIT_STATUS_PRINCIPALE: hors docs voulus, inchange (M Auto_Journey_Jour.md, ?? .vscode/ deja la au depart) : oui
