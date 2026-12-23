# CELEBORN-0918 : p142 melee_stuck, rejeu melee_stuck_8_gh1 (RearSlideGroupHand)

APPELS_DECLARES: 31
HEURE_DEBUT/HEURE_FIN: 09:19:55 / 09:42 (arret dur 09:48 respecte)
PREMIER_BUILD: sans C++   BUILD: sans objet (aucun build)   LAUNCHCHECK_DEBUT: vide (binaire a jour, Get-StaleBinaryProblem sans sortie) sans C++
TEST_ROUGE: sans objet (rejeu, aucun test ni correctif ecrit ; e5de577dd est le rouge de l'ancienne tache, non rejoue) + assertit l'effet : sans objet   TEST_ROUGE_SEPARE: non (aucun commit : rien a corriger, voir FAIT)
COMMITS: 0, merge_main_fait: oui (bb50f5931 deja en tete du worktree walls-1520)
TESTS: ab_matrix melee_stuck_8 defaut (cvar 0) 4 OK / 4 FAIL sur 8 passes (matrice N=16 coupee a 8 par le temps : 80 s par passe) ; melee_stuck_8_gh1 (cvar 1, b0ab71fdb) PASS 0/8, verdict RED, invalid 0 ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun essai a voir (rejeu -nullrhi via repeat_scenario, pas de PNG)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : chaine d'appel : hol.Combat.RearSlideGroupHand = HOLSimulationProcessors.cpp:241 (C++), aucun .ini/.as ne le pose ; le basculer par defaut = edit C++ ou ini neuf.
- FAIT : defaut (cvar 0) : runs 2,5,7,8 OK ; FAIL runs 1,3,4 (unit #5 spins 634 deg en 3 s) et run 6 (unit #2 spins sur 8 s).
- FAIT : gh1 (cvar 1) : 8/8 FAIL (unit #6 / #3, spins 592-626 deg en 3 s) : GroupHand DEGRADE le defaut (4/8 -> 0/8).
- TRANCHE : RearSlideGroupHand ecarte, defaut 0 garde (aucun correctif a livrer, aucun commit) ; confirme CELEBORN-1352 (GroupHand a echoue).
- RESTE prio:142 : residu #2 intact, correctif C++ dans SlideAlongFriends (HOLSimulationProcessors.cpp:463/972/1433) : lot C++ de la seance, test rouge C++ d'abord ; N=16 du defaut non atteint (8 passes).
- Tables : Saved\ab_matrix\CELEBORN-0918_gh1.txt ; logs : Saved_Tests\Logs\scenario_melee_stuck_8_run1-8.log et scenario_melee_stuck_8_gh1_run1-8.log (worktree Celeborn). Le tableau default+gh1 N=16 initial a ete interrompu (kill de ab_matrix apres la passe 8, run9 orpheline tuee).
NON VERIFIE: N=16 (8 passes seulement par config) ; cause du spin du residu #2 non rejouee avec instrumentation (SlideTurnWhy / GoalHeld presents, non lus ce tour).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn
ANOMALIES_PROCESSUS: la matrice N=16 a ete coupee a la main (Stop-Process de ab_matrix et repeat_scenario, puis de l'editeur orphelin de la passe 9) pour tenir l'heure d'arret ; gh1 relance en N=8 seul. Premier Edit de code : aucun (tache de rejeu).
GIT_STATUS_PRINCIPALE: non inchange hors docs voulus (le depot avait deja des fichiers modifies avant ; mes seules ecritures : MeleeEtMarcheEnBloc.md, EtapeDefini.md (genere), ce rapport)
