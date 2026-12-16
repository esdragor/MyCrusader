# SAURON-1530 : prio:82 Maçonnerie, réparation par les Paysans plus rapide et moins chère (script)

Impact joueur : la règle existe et est testée, mais le jeu répare ENCORE comme avant tant que le lot C++ (prio:83) n'a pas branché le drapeau Maçonnerie.

APPELS_DECLARES: 17 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 15:28:02 / 15:41 (arrêt dur 15:57 ; une seule tâche, deux quick_check de 267 s)
PREMIER_BUILD: sans C++   BUILD: sans build   LAUNCHCHECK_DEBUT: sans C++ (côté livré)
TEST_ROUGE: c0ac12e87 (vu 15:34 : tests 2869/2871, les deux seuls KO = Test_MasonryRepairsFasterAndCheaper et Test_MasonryKeepsCrewCap) ; assertit l'effet : oui (PV rendus et ressources prises calculés par la règle, valeurs à la main en commentaire)   TEST_ROUGE_SEPARE: oui
COMMITS: 2 sur maconnerie-1530 (neuve depuis bastion-aube-1445 2d0f1f230) : c0ac12e87 (bouchon + 2 tests), fb1417b93 (correctif, 15:35), dernier à ~15:40 ; merge_main_fait: non (non demandé, branche prête)
TESTS: quick_check -Parts tests : 2871/2871 PASS à 15:39 (267 s) ; TESTS_TAUTOLOGIQUES: 0 ; TESTS_SCRIPT_AJOUTES: 2 (Test_MasonryRepairsFasterAndCheaper, Test_MasonryKeepsCrewCap) ; BUILDS_DEMANDES: 1 (lot C++ prio:83)
ESSAIS: aucun (logique seulement, pas de scénario)
QUESTIONS: Retours\Q-maconnerie-1530.md (2 questions : vitesse A +25 / B +50 / C +100 ; coût A -10 / B -25 / C -50 ; défaut codé B/B : hol.Repair.MasonrySpeedPercent 50, hol.Repair.MasonryCostPercent 25, 0 = comme avant) ; RETRAIT_CAPACITE: aucune
TYPES_A_EXPOSER: aucun type nouveau ; liaison C++ à modifier : UHOLRepairBridge (HOLRepairBridge.h/.cpp : BP_PointsRepaired, BP_ResourceCost, NativePointsRepaired, NativeResourceCost prennent bMasonry) ; HOLRepairBridge.as (suit la signature) ; HOLBuildProcessor.cpp ApplyRepair L1099 et L1112 (Owner est déjà trouvé L1084-1094 : passer Owner->HasTechnology/équivalent de Masonry, lu comme HOLGameStateTestLibrary::HasTechnology).
FAIT / RESTE:
- Preuve de la chaîne d'appel (3f) : clic droit -> HOLPlayerController.cpp:1449 NativeCanRepair ; travail par pas -> HOLBuildProcessor.cpp:1099/1112 (ApplyRepair, pas HOLUnitOrderProcessor) -> UHOLRepairBridge::Native* (sans joueur) -> HOLRepairBridge.as -> HOLRepairRules.as. La règle ne sait pas QUEL joueur : le correctif complet vit dans le premier .cpp (HOLBuildProcessor.cpp) : tâche C++ prio:83 ajoutée à Fortifications.md.
- Fait (script) : HOLRepairRules::PointsRepaired(..., bMasonry) et ResourceCost(..., bMasonry) (surcharges ; bMasonry=false = ancien chemin, appel inchangé), 2 cvars, CanRepair intacte (ne lit aucune tech), plafond de l'équipe gardé, coût en int64.
- Reste : lot C++ prio:83 ; réponse de l'utilisateur à Q-maconnerie-1530 ; test joué (réparation avec Maçonnerie recherchée) après le branchement ; la branche n'a PAS été fusionnée.
- Commande pour la session principale (après fusion) : Tools\Tests\quick_check.ps1 -Parts tests du worktree.
NON VÉRIFIÉ: aucun jeu réel (réparation en partie avec Maçonnerie) ; DIAGNOSTICS_AS: 0 erreur au sens de la compilation des scripts par quick_check (serveur de langage VS Code non relu) ; HOLBuildSettings / stat Masonry du CSV (Implemented=False l.19 : à vérifier que la recherche est possible).
PROCESSUS_DETACHES: stray_processes -Stop a listé PID 40852 UnrealEditor-Cmd.exe (lancé à 15:04, avant mon départ, dans le worktree Sauron ; non lancé par moi, donc non arrêté) ; mes deux quick_check sont terminés.
ANOMALIES_PROCESSUS: quick_tests.log « held by another process » (l'éditeur PID 40852 d'un autre lancement), quick_check a écrit un journal horodaté ; sans effet sur le résultat. Edits : EDITS_REFUSES: 0 ; un -Append combiné à -Match refusé par edit_line (relancé sans -Match).
GIT_STATUS_PRINCIPALE: M Auto_Journey_File.md, Auto_Journey_Jour.md, Docs/GDD/.../Fortifications.md (mon édition), Docs/GDD/Systemes/11_Technologies.md, Placeholders.txt (autres sessions), ?? Retours/Q-maconnerie-1530.md (le mien) et Q-spectre-marquage-1530.md (autre) : inchangé hors docs voulus : oui pour mes fichiers.
