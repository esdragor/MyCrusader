# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| HOLAIBrain.as, HOLAIArmy.as, HOLAIAltar.as, HOLAIRelay.as, HOLAINeeds.as, LayBrother, ArtVisuals.csv, make_unit_stats.py | ELROND-2240 | Script\AI\HOLAIBrain.as, HOLAIArmy.as (l. 327+ seulement), HOLAIAltar.as, HOLAIRelay.as, HOLAINeeds.as + test IA du Frere convers ; Tools\Data\ArtVisuals.csv (ligne LayBrother), placeholders_map.csv, Tools\make_unit_stats.py, UnitStats.md ; PAS de Content\Localization | 2026-12-01 22:42 |
| wall_gate_replace, HOLWallLineRules.as, HOLWallLineRules_Test.as | CELEBORN-2240 | Tools\Scenarios\wall_gate_replace.*, Script\Buildings\HOLWallLineRules.as (commentaires), Script\Tests\HOLWallLineRules_Test.as (commentaires l. 962/982) | 2026-12-01 22:42 |
| wall_fine_block_slots, waitnear | GLORFINDEL-2240 | Tools\Scenarios\wall_fine_block_slots.* | 2026-12-01 22:42 |
| HOLCommandGrid.cpp, HOLPlayerController.cpp, HOLTechnologyRules.cpp, HOLGameNames.cpp, HOLFactionRules.cpp, Factions.csv, LuminousMonk, regen_tables | FARAMIR-2240 | Source\HeroesOfLiberty\...\HOLCommandGrid.cpp, HOLPlayerController.cpp, HOLTechnologyRules.cpp, HOLGameNames.cpp, HOLFactionRules.cpp, Tools\Data\Factions.csv, UnitAbilities.csv, Content\Units + Content\Buildings (tables regenerees), Content\Localization\Game (GatherText) | 2026-12-01 22:42 |
| legions_necro_curse, HOLNecroCurse.as | GALADRIEL-2240 | Tools\Scenarios\legions_necro_curse.*, Script\Units\HOLNecroCurse.as (sonde NoteCast) | 2026-12-01 22:42 |
| HOLGarrisonView.as, HOLGarrisonView_Test.as, HOLCommandGridRules.as, HOLCommandGrid_Test.as, talents_heal | SAURON-2240 | Script\Garrison\HOLGarrisonView*.as, Script\Player\HOLCommandGridRules.as (case Sortir tous), Script\Tests\HOLCommandGrid_Test.as, Tools\Scenarios\talents_heal.txt | 2026-12-01 22:42 |
| crusade_call, ai_knight_defi, deploy | ARWEN-2240 | Tools\Scenarios\crusade_call.*, Tools\Scenarios\ai_knight_defi.*, Tools\Scenarios\deploy.* | 2026-12-01 22:42 |
