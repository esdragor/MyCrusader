# CELEBORN-1415 (prio:142 suite, melee_stuck_8 rejoue apres 8194638f)

APPELS_DECLARES: 24 (une tache)
HEURE_DEBUT/HEURE_FIN: 14:16 / 14:39
PREMIER_BUILD: sans C++   BUILD: sans build   LAUNCHCHECK_DEBUT: vide (binaire a jour)
TEST_ROUGE: aucun (rejeu seulement ; cause vue, pas de correctif) ; assertit l'effet : sans objet   TEST_ROUGE_SEPARE: sans objet
COMMITS: 0, merge_main_fait: non (non demande)
TESTS: play.ps1 melee_stuck_8 -Hidden -Root Celeborn x5 apres 8194638f : 3 OK (1,2,5) / 2 FAIL Sanity spins (3 : #15 746 deg ; 4 : #11 544 deg), 0 FAIL Stall ; AVANT (CELEBORN-1456, da53d504) 4 OK / 5 FAIL sur 9 ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- CAUSE (pass 4, ent 11, blocker 16 ami, journal SlideTurn) : cycle de 0,05 s sur 4 etats out (-96,-170 / -234,-327 / -112,-157 / 20,4), sliding 1, way ~(-0,6;-0,8) a l oppose du wanted ~(-100;+690), target qui passe de (-291,-392) a (-0,0) a chaque pas : le cote tenu est contraire au wanted et la cible clignote ; 8194638f garde le cote hors combat mais ne couvre pas ce cas.
- RESTE : passes 6-16 non jouees (4 min la passe, arret dur) ; instrumenter qui fait clignoter la cible, puis test rouge + correctif ; prio:142 NON cochee. Journal ecrit dans MeleeEtMarcheEnBloc.md.
NON VERIFIE: passes 6-16 ; le nombre "avant" vient du journal de CELEBORN-1456 (pas rejoue sur le binaire d'avant).
PROCESSUS_DETACHES: script de passes et editeur de la passe 6 arretes a la main (stray_processes ne listait que des builds/en cours)
ANOMALIES_PROCESSUS: le script de passes a ecrit un summary vide ; verdicts lus dans les logs (scratchpad CELEBORN-1415_pass1..5.log)
GIT_STATUS_PRINCIPALE: non verifie