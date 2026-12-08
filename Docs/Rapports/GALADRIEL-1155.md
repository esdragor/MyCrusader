# GALADRIEL-1155 (prio:60, Tour des necromanciens, D1008) : regle de couloir faite, branchement = lot C++

1. TACHE : prio:60 Tour des necromanciers : le choix gratuit au Forum (palier 2 option 1) ferme la Fosse (option 0) et ouvre la recherche payante a la Necropole. PARTIEL : regle pure + test faits ; branchement grille / serveur = C++.
2. BRANCHE / WORKTREE : legions-int-2206, C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel ; `git merge main` fait (735a7932).
3. COMMITS : test rouge 01ff617d (bouchon CanResearch / IsGridResearchOpen qui renvoient true + Script\Tests\HOLSpecResearchLane_Test.as) ; correctif 3626783c (Script\Specialization\HOLSpecBuildingUnlock.as : NecroTowerOption, IsLaneTechnology, IsGridResearchOpen, CanResearch). MinTier 2 / Implemented True deja en donnees (d515170a, 4e68b260).
4. TEST_ROUGE: NON VU par l'agent (pas de quick_check dans un agent, brief_commun) ; rouge attendu a la session principale sur 01ff617d : Test_SpecResearchLaneTowerNeedsTheChoice, Test_SpecResearchLaneTowerAndPitExcludeEachOther, Test_SpecResearchLaneOnlyTheLegionsTower (3 FAIL attendus). TEST_ROUGE_SEPARE: oui.
5. TESTS_SCRIPT_AJOUTES: 3 (les trois ci-dessus) ; TESTS_TAUTOLOGIQUES: 0 (CanBuild(DamnedPit) reel et CanResearch lisent la meme Chosen[2]).
6. COMMANDE : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel\Tools\Tests\quick_check.ps1 -Parts tests` (script seul : pas de build). Pas de C++ dans ces commits : BUILDS_DEMANDES: 0.
7. CHAINE D'APPEL (3f) : la regle est script (HOLSpecBuildingUnlock.as). Le BRANCHEMENT est C++ : (a) HOLPlayerController.cpp:2340-2358 (contexte de grille d'un batiment seul) ne remplit pas FHOLGridContext::SecondTierOption (rempli seulement dans GetUnitsContext :2451, non appele pour un batiment) ; (b) le clic de recherche est execute en C++ (HOLPlayerController.cpp:2843, faits :3010 GatherResearchFacts) : le refus serveur doit appeler CanResearch.
8. TYPES_A_EXPOSER: aucun ; lot C++ propose : (a) GetSpecialization().GetChosen(2) dans la branche batiment ; (b) HOLCommandGridRules.as:245 : `Result.bGreyed = !HOLSpecBuildingUnlock::IsGridResearchOpen(Result.TypeName, Context.SecondTierOption)` + test de grille ; (c) refus serveur (CanResearch). Ne PAS faire (b) sans (a) : la Tour serait grisee en permanence.
9. DIAGNOSTICS_AS: non relus (pas d'editeur) ; le code suit la forme de CanBuild.
10. EDITS_REFUSES: 0. PROCESSUS_DETACHES: aucun lance.
11. NON VERIFIE : compilation des scripts, rouge et vert a l'execution ; que l'option 1 du palier 2 des Legions soit bien appliquee a 45 s (HOLSpecEffects.as non lu).
12. SUIVI : Necropole.md (Journal 2026-12-08 12:00, ligne sous la tache prio:60) ; IN_USE.txt libere.
13. 2e TACHE : non faite (la tache restante est du C++).
