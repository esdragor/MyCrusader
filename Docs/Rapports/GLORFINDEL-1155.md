# GLORFINDEL-1155 (prio:214, suite du test des Request* de construction)

NON COMPILE (aucun build ni test lance dans l'agent). Arret a 11:58 sur une tache faite ; la 2e tache n'etait pas prise (voir RESTE).

- HEURE_DEBUT: 11:56 (Get-Date PowerShell) ; fin 11:58.
- WORKTREE: C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel (wallslots-1520), `git merge main` fait (a jour).
- COMMITS: 84791b64 "Test: Follow.BuildingRequestsEndFollow ..." (un seul commit).
- FICHIERS: Source\HeroesOfLiberty\Tests\HOLFollowBridgeTests.cpp (+ include Buildings/HOLBuilding.h, + test).
- TESTS: HeroesOfLiberty.Follow.BuildingRequestsEndFollow : vrais RequestBuildUnits, RequestDropOffUnits, RequestAttackBuilding avec un AHOLBuilding spawne dans le monde de test ; clic droit sur allie (suivi), Request*, pas de suivi, assertion : aucun Move de suivi mis en file. TESTS_TAUTOLOGIQUES: 0.
- TEST_ROUGE: non vu : les hooks NativeManualOrder sont deja dans main (1122m : BuildUnits :3772, DropOff :3791, AttackBuilding :5175, PlaceBuilding :3648) et le hook de RequestCastUnitAbility existe deja (:4757, GLORFINDEL-1342, test CastUnitAbilityEndsFollow). Aucun correctif a livrer, donc pas de second commit.
- TEST_ROUGE_SEPARE: non (rouge impossible, correctif deja present).
- BUILDS_DEMANDES: 1 (lot C++ : `Tools\build.ps1 -LiveCoding=0` puis after_commit.ps1 sur wallslots-1520, filtre Follow.).
- TESTS_SCRIPT_AJOUTES: 0. TYPES_A_EXPOSER: aucun. LAUNCHCHECK_DEBUT: non lance (pas de build dans l'agent).
- RISQUE A VERIFIER AU BUILD : SpawnActor<AHOLBuilding> dans le monde de test (comme HOLAIArmyTests.cpp:237) et l'erreur « not sent » attendue pour chacune des trois routes (BuildUnits, DropOff, AttackBuilding).
- RESTE : RequestPlaceBuilding et RequestPlaceWallLine (passent par GetCommandUnits : selection requise), RequestGarrisonUnits (garde IsSpectator a verifier) ; hooks lus presents.
- JOURNAL: ligne ajoutee en fin de Docs\GDD\Systemes\07_UnitesCombatEtControle\ControleEtOrdres.md.
- QUESTIONS: aucune. PLACEHOLDERS: aucun. APPELS: ~14 vus.
