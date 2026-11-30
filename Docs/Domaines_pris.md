# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| Mass ordres : UE_LOG Order.Slot + verbe waitnear (C++) | GLORFINDEL-1455 | HOLUnitOrderProcessor.cpp (ligne ~1762 seulement), HOLTestSequence.cpp | 2026-11-30 14:58 |
| IA : pose de la Chapelle de campagne (script) | ELROND-1455 | HOLAIBrain.as, HOLAIForum.as (ou fichier IA neuf), tests Script\AI | 2026-11-30 14:58 |
| Legions : Necropole, malediction, Tour | GALADRIEL-1415 | BuildingTypes.csv, Technologies.csv, HOLRpcPlayer.as, HOLNecroTowerRules.as, HOLUnitSubsystem.cpp | 2026-11-30 14:20 |
| Aube : verification des valeurs d Honneur D942 + suite script | FARAMIR-1455 | HOLHonorGameValues_Test.as, HOLDawnValues.as, HOLHonorSources.as (Game.po, ValueSheet.csv, DefaultEngine.ini : lot, pas touches) | 2026-11-30 14:58 |
| Murs : fiches E, index, scenarios (sans Haldir) | CELEBORN-1455 | wall_*.txt/.look, E-wall_fine_ghost.md, E-wall_gate_replace.md, FortificationsInProgress.md | 2026-11-30 14:58 |
| Voies : branchement des effets au combat (C++) | SAURON-1455 | HOLCombatProcessor.cpp (~3366), nouveau HOLSpecEffectsLibrary.h/.cpp + test C++, HOLSpecEffects.as | 2026-11-30 14:58 |
| Essais : fiches E, index, crusade_button (sans Haldir) | ARWEN-1455 | crusade_button.txt/.look, ESSAIS-A-JOUER.md, E-deploy / E-specialization_slot_templars / E-ai_knight_defi / E-renforts_column / E-fieldchapel_cell, ScenariosInProgress.md | 2026-11-30 14:58 |
