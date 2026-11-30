# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| Mass suivi + recolte + ordres de deplacement | GLORFINDEL-1415 | HOLFollowOrders.as, HOLFollowOrders_Test.as, HOLGatherProcessor.cpp, HOLUnitOrderProcessor.cpp | 2026-11-30 14:20 |
| Grille de commandes + noms du jeu | ELROND-1415 | HOLCommandGrid.h, HOLCommandGridRules.as, HOLCommandGridAction.as, HOLCommandGridFace.as, HOLCommandGridKeys.as, HOLPlayerController.cpp, HOLGameNames.cpp | 2026-11-30 14:20 |
| Legions : Necropole, malediction, Tour | GALADRIEL-1415 | BuildingTypes.csv, Technologies.csv, HOLRpcPlayer.as, HOLNecroTowerRules.as, HOLUnitSubsystem.cpp | 2026-11-30 14:20 |
| Localisation + valeurs d'Honneur de l'Aube | FARAMIR-1415 | Game.po, fill_po.py, HOLDawnValues.as, HOLHonorSources.as, DefaultEngine.ini, ValueSheet.csv | 2026-11-30 14:20 |
| Scenarios et fiches E des murs | CELEBORN-1415 | wall_fine_block.txt, wall_fine_diagonal.txt, wall_fine_ghost.txt, wall_gate_replace.txt, wall_diag_smooth_cross_drag.txt, E-wall_fine_ghost.md, E-wall_gate_replace.md | 2026-11-30 14:20 |
| Voies : valeurs d'effet de combat | SAURON-1415 | Script\Specialization, HOLSpecEffects.as, HOLSpecEffects_Test.as | 2026-11-30 14:20 |
| Essais et recette independante | ARWEN-1415 | crusade_button.txt, ESSAIS-A-JOUER.md, LISEZ-MOI.md | 2026-11-30 14:20 |
