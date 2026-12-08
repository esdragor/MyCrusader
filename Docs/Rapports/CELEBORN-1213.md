COMPILE ET VERT (suite de CELEBORN-1202 ; aucun commit neuf, rien a corriger)

APPELS_DECLARES: ~24 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 12:14 / 12:26
PREMIER_BUILD: Tools\build.ps1 -LiveCoding=0 -Wait : PASS (115 s)   BUILD: PASS   LAUNCHCHECK_DEBUT: DLL perimees (HOLPlayerController.cpp, HOLGameScreen.cpp plus recents que les DLL) -> build fait d'abord
TEST_ROUGE: vu a 12:23 (log 11.22.29 UTC) : quick_check -Parts tests = 2743/2744, Test_WallNonStraightRefusedGateGhostTakesTheWallAngle {Fail}, obtenu en remettant Script/Buildings/HOLWallLineRules.as a 78c943a6 (sans la ligne Answer.Yaw de 72e82f80), puis correctif remis (git checkout 72e82f80 -- ..., arbre propre). Le rouge n'a PAS ete vu sur un checkout du seul commit 78c943a6 (le C++ de 72e82f80 n'influe pas sur ce test script) ; historique non reecrit.   TEST_ROUGE_SEPARE: oui (78c943a6 test, 72e82f80 correctif, 1202)
COMMITS: 0 neuf (72e82f80, 78c943a6 inchanges) ; merge_main_fait: non (hors tache)
TESTS: 2744/2744 PASS (Test_WallNonStraightRefusedGateGhostTakesTheWallAngle vert, Success) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: preflight wall_gate_45 PASS (46 s) ; PNG wall_gate_45_before et wall_gate_45_after OUVERTS et vus : ligne de palissade finie a 45 deg, puis dalle de porte dans la ligne, pieces voisines debout, une petite marche visible a l'endroit de la porte (construction a peine commencee). Chemin : Saved_Tests\Screenshots\WindowsEditor\HOL\. Ce scenario couvre le SUCCES (4 pieces) : LOGIQUE SEULEMENT (hol.Wall.GateOnWall interne). Pas de scenario du REFUS (mur de 3 pieces) ; pas d'Essai E-*.md liste.
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Fait : build, after_commit, rouge vu puis vert, preflight + PNG de wall_gate_45.
- Reste : essai a la souris du refus (fantome rouge incline comme le mur + message "Porte : 4 pieces de mur d'affilee") ; Game.po ja a relire ; un scenario wall_gate_45_refused (mur de 3 pieces) serait a ecrire pour voir le fantome rouge.
BUILDS_DEMANDES: 0   TESTS_SCRIPT_AJOUTES: 0   TYPES_A_EXPOSER: aucun
NON VERIFIE: affichage du message dans le HUD, fantome rouge incline en jeu, traduction ja ; DIAGNOSTICS_AS: scripts compiles par le jeu (aucune erreur au quick_check).
AFTER_COMMIT: PASS build 5 s, tests 2744/2744 (lance sur HEAD 72e82f80 avant le retrait temporaire du correctif ; HEAD et arbre inchanges depuis, non relance)
PROCESSUS_DETACHES: stray_processes -Stop : aucun
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: seul Fortifications.md (journal ajoute, par edit_line.ps1) ; Auto_Journey_*.md, OutilsEtProcessus.md deja modifies a l'entree
