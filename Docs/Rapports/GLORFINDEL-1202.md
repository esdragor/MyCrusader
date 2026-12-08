# GLORFINDEL-1202 (suite de GLORFINDEL-1155)

APPELS_DECLARES: ~37 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 12:03 / 12:13
PREMIER_BUILD: 12:04   BUILD: PASS (136 s, puis 20 s apres l'ajout)   LAUNCHCHECK_DEBUT: binaire perime (HOLWallLineBridge.h), build lance d'abord par build.ps1
TEST_ROUGE: aucun rouge possible : 84791b64 compile et passe vert des le premier lancement (hooks NativeManualOrder deja dans main) ; assertit l'effet : oui (aucun Move de suivi en file apres le Request*)   TEST_ROUGE_SEPARE: non (aucun correctif a livrer)
COMMITS: 1 (c3542018, 12:08, seuil 30 min ok), merge_main_fait: oui (Already up to date)
TESTS: HeroesOfLiberty.Follow.* : 9/9 Success, dont BuildingRequestsEndFollow ; puis avec RequestPlaceBuilding + RequestGarrisonUnits : Success, 5 "manual order ended the follow of 1 units" et 5 "not sent" attendus ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
AFTER_COMMIT: PASS build 7 s, tests 2744/2744
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel
BUILDS_DEMANDES: 0 de plus (build fait dans l'agent, demande par l'enonce). TESTS_SCRIPT_AJOUTES: 0. TYPES_A_EXPOSER: aucun.
FICHIERS: Source\HeroesOfLiberty\Tests\HOLFollowBridgeTests.cpp (cas 3 et 4 : player state slot 0, SetUnitSelection pour PlaceBuilding).
RESTE: RequestPlaceWallLine (GetCommandUnits aussi, meme montage). after_commit.ps1 n'a pas de filtre : le filtre Follow s'est lance a la main via UnrealEditor-Cmd (Automation RunTests HeroesOfLiberty.Follow).
JOURNAL: ligne ajoutee dans Docs\GDD\Systemes\07_UnitesCombatEtControle\ControleEtOrdres.md.
