# CELEBORN-0947 (walls-1520, melee_stuck residu #2, instrumentation)
CAUSE: vue (partielle, un run) : le saut du wanted au nord vient du detour du look-ahead (AvoidBodies), pas de SlideWantedWay. Ligne preuve : WantedJump H1 AvoidBodies: ent 15 pos -10217,-188 pre -0.99,-0.11 post -0.11,0.99 detour blocker 10 side -1 turn 9 (puis blocker 14 side +1 : post -0.18,-0.98 plein sud, pendant que la main de SlideBlink s'est retournee 1 -> -1 au pas 407). Sens de glissade et sens du detour choisis chacun de leur cote.
APPELS_DECLARES: ~44 (arret a 45)
HEURE_DEBUT/HEURE_FIN: 09:47 / 10:02
PREMIER_BUILD: 09:49 (after_commit)   BUILD: PASS (40 s)   LAUNCHCHECK_DEBUT: non lance (after_commit build)
TEST_ROUGE: aucun (cause vue en fin de fenetre, pas de temps ni d'appels) + assertit l'effet : non   TEST_ROUGE_SEPARE: non (pas de test)
COMMITS: 1 (6a753164 6a753164 instrumentation), dernier 09:48, merge_main_fait: non
TESTS: after_commit PASS build 40 s, tests 2762/2762 ; melee_stuck_8 -Hidden 1 run : Sanity FAIL unit #15 (8 reversals) ; TESTS_TAUTOLOGIQUES: 0
AFTER_COMMIT: PASS build 40 s, tests 2762/2762
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE: FAIT lignes WantedJump H1 (AvoidBodies) et H2 (wanted a rebours de last) dans HOLSimulationProcessors.cpp (~1441 / ~1486), ent<=16. RESTE : test rouge C++ (glissade tenue dont FHOLDetourFragment.Side change de main au changement de blocker : le wanted doit garder le cote de SlideWay), puis correctif en deux commits ; retirer les logs ensuite. Journal : MeleeEtMarcheEnBloc.md (ligne 73, l'heure y est 10:05 par erreur, reelle 10:02). Journal du run : C:\Users\baudo\AppData\Local\Temp\claude\s\538781958241\scratchpad\CELEBORN-0947_run1.log
NON VERIFIE: un seul run (le FAIL tombe sur #15, pas #12 ; meme famille) ; H1 prouve la correlation par pas, pas qu'un correctif sur la main du detour supprime le FAIL.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn

ANOMALIES_PROCESSUS: attente du build par boucle bornee PowerShell (Start-Sleep 5, regle 3d) car la notification de fond n'arrivait pas ; Edit refuse 'not found' (CRLF/tabs) : remplace par script CELEBORN-0947_edit.ps1 (EDITS_REFUSES: 3).
GIT_STATUS_PRINCIPALE: docs seuls, hors code : oui
 M Auto_Journey_File.md
 M Auto_Journey_Jour.md
 M Docs/GDD/Factions/LegionsNoires.md
 M Docs/GDD/Factions/OrdreDeLAube.md
 M Docs/GDD/Factions/OrdreDeLAube/ChevalierEtMoine.md
 M Docs/GDD/Factions/Templiers/AppelDeCroisade.md
