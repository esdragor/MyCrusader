# GLORFINDEL-1137 (wallslots-1520, 2026-12-08 11:37-11:45)

- TACHE: prio:213 (Gather partage, GetAttackRange) DEJA FAITE dans main : f748ce4a (Gather partage par monde/image/nombre d'unites), 30fa0028 (cache de la table des types), cadence 4,5 Hz et MoveIsNeeded presents. Ligne cochee dans ControleEtOrdres.md (pas de code, aucun test).
- TACHE 2: prio:214, preuve par vrai Request* : test C++ `HeroesOfLiberty.Follow.UnitRequestsEndFollow` (HOLFollowBridgeTests.cpp), 7 Request* (Move, AttackMove, Stop, ToggleDeploy, MoveInLine, Gather, AttackUnit).
- COMMITS: 89f7aeed (test seul, trailer Agent: GLORFINDEL-1137). merge main fait (f3bf3791), D1039 0210bf08 intact.
- TEST_ROUGE: non vu : aucun rouge possible, le correctif (NativeManualOrder dans chaque Request*) est deja dans main ; le test est une preuve de non-regression. TEST_ROUGE_SEPARE: non (un seul commit, raison ci-dessus).
- TESTS_TAUTOLOGIQUES: 0 (appelle les vrais Request* puis NativeStep).
- BUILDS_DEMANDES: 1 (lot C++ : tests seuls). AFTER_COMMIT: non lance (pas demande). A lancer : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel\Tools\AutoJourney\after_commit.ps1 C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel`.
- TESTS_SCRIPT_AJOUTES: 0. TYPES_A_EXPOSER: aucun. LAUNCHCHECK_DEBUT: non lance (aucun build agent).
- RISQUE: AddExpectedError "not sent" (Contains, 0) suppose que les routes RPC absentes loguent "... not sent" ; si un Request* logge autrement, le test echouera a la compilation/execution : lire la sortie d'after_commit.
- RESTE prio:214: PlaceBuilding / DropOff / Garrison / AttackBuilding / PlaceWallLine par vrai Request* (selection ou batiment requis). prio:215 (reseau, deux machines) non commence.
- DOCS: ligne prio:213 cochee, journal ajoute dans ControleEtOrdres.md (edit_line + make_tracking).
