# FARAMIR-1108 (prio:4, gate-refund-credit-1126m3 -> aube-1520)

APPELS_DECLARES: 24 (environ)
HEURE_DEBUT/HEURE_FIN: 11:09 / 11:13
PREMIER_BUILD: sans C++   BUILD: NON COMPILE   LAUNCHCHECK_DEBUT: sans C++
  Preuve sans C++ : seuls Script/Buildings/HOLWallLineRules.as, Script/Net/HOLRpcPlayer.as (ServerPlaceWallLine) et Script/Tests/HOLWallLineRules_Test.as changent ; la chaine d'appel ServerPlaceWallLine -> GateLinePoseRetireIndices (neuf, script) -> GateCancelIndices / OrderCancelBuilding (existants) ne touche aucun symbole C++ neuf.
TEST_ROUGE: c74d9610 (Test_WallLineGateLineKeepsTheWallStandingAtThePose, stub qui retire encore tout a la pose), assertit l'effet : oui (jeu d'indices retires au pose calcule par la vraie GateRetireIndices)   TEST_ROUGE_SEPARE: oui. Rouge NON VU a l'execution (pas de lancement de tests dans l'agent).
COMMITS: 2 (c74d9610 test, 07f3b3bc correctif), dernier 11:11, merge_main_fait: non (non demande)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Compare : main n'a jamais ecrit l'equivalent. La pose d'une porte tracee en ligne retirait tout a la pose (HOLRpcPlayer.as ServerPlaceWallLine), alors que GateConstructionStarted (HOLWallLineBridge.as:41) retire deja au 1er travail avec le remboursement D1003. 79f47eac / 46c7a1e8 / f0f829fc / 0dcf758b sont compatibles : annulation des sites non finis au pose conservee.
- Integre : 628ef4d porte a la main (la fonction GateLineRetireIndices n'existait pas dans main, cherry-pick impossible) : GateLineRetireIndices + GateLinePoseRetireIndices (vide) dans HOLWallLineRules.as, appel dans ServerPlaceWallLine.
- RESTE : lancer quick_check (Test_WallLineGateLineKeepsTheWallStandingAtThePose doit etre rouge sur c74d9610, vert sur 07f3b3bc) ; essai en jeu : tracer une porte en ligne sur un mur fini, le mur reste debout a la pose et disparait au 1er travail.
NON VERIFIE: tests non lances, rouge non vu, retrait au 1er travail d'une porte tracee en ligne non vu en jeu (point deja ouvert ELROND-1128e), plusieurs portes d'une ligne : GateConstructionStarted retire par porte avec l'axe lu du yaw.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Faramir
ANOMALIES_PROCESSUS: aucune (premiere passe python -I avait ecrit un fichier partiel dans le worktree, corrige avant commit)
GIT_STATUS_PRINCIPALE: hors docs voulus inchange : oui (Fortifications.md et EtapeDefini.md modifies par edit_line.ps1, Auto_Journey_Jour.md / SessionEnd.txt deja modifies)
