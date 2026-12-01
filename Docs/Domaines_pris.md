# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| HOLFactionRules.cpp, HOLArtMigrationFrozen.inl, HOLTemplarsBrother_Test.as, LayBrother | ELROND-2210 | Source\HeroesOfLiberty\Match\HOLFactionRules.cpp, Source\HeroesOfLiberty\Tests\HOLArtMigrationFrozen.inl, Script\Tests\HOLTemplarsBrother_Test.as | 2026-12-01 22:10 |
| HOLConstructionSubsystem, HOLScriptRpcPlayerActor.cpp, HOLWallLineRules.as, wall_gate_replace | CELEBORN-2210 | Source\HeroesOfLiberty\Buildings\HOLConstructionSubsystem.cpp/.h, Source\HeroesOfLiberty\Net\HOLScriptRpcPlayerActor.cpp, Script\Buildings\HOLWallLineRules.as + son test | 2026-12-01 22:10 |
| HOLUnitOrderProcessor.cpp, HOLWaitNearTests.cpp, wall_fine_block_slots, Order.Slot | GLORFINDEL-2210 | Source\HeroesOfLiberty\Commands\HOLUnitOrderProcessor.cpp, Source\HeroesOfLiberty\Tests\HOLWaitNearTests.cpp, Tools\Scenarios\wall_fine_block_slots.* | 2026-12-01 22:10 |
| Content\Localization\Game, UnitTypes.csv, Moine, ChevalierEtMoine | FARAMIR-2210 | Content\Localization\Game\**, Tools\Data\UnitTypes.csv (ligne du Moine), Script Aube / Moine + tests du Moine | 2026-12-01 22:10 |
| Script\Legions, HOLCommandGridRules.as, HOLLegionsData_Test.as, HOLRpcPlaceLane_Test.as, GetNecroCurseCell | GALADRIEL-2210 | Script\Legions\**, Script\Player\HOLCommandGridRules.as:58, Script\Tests\HOLLegionsData_Test.as, Script\Tests\HOLRpcPlaceLane_Test.as | 2026-12-01 22:11 |
| Script\Specialization, HOLSpecEffects.as, HOLSpecEffects_Test.as, StartSpecialization, Script\AI | SAURON-2210 | Script\Specialization\HOLSpecEffects.as, Script\Specialization\HOLSpecEffects_Test.as, Script\AI (choix de voie) | 2026-12-01 22:11 |
| crusade_call, deploy, ai_knight_defi, Tools\Scenarios | ARWEN-2210 | Tools\Scenarios\crusade_call.*, Tools\Scenarios\deploy.*, Tools\Scenarios\ai_knight_defi.* | 2026-12-01 22:11 |
