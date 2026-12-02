# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| deploy-essais, EnginsDeSiege | ARWEN-1110 | Tools\Scenarios\deploy*.txt, Tools\Scenarios\crusade_call*.txt, Docs\GDD\Systemes\07_UnitesCombatEtControle\EnginsDeSiege.md | 2026-12-02 11:10 |
| porte-50, prix-paye | CELEBORN-1110 | Script\Tests\HOLGateRefund_Test.as, Tools\Scenarios\wall_gate*.txt, Docs\GDD\Systemes\06_ConstructionEtBase\Fortifications.md | 2026-12-02 11:10 |
| FrereConvers, Game.po-templiers | ELROND-1110 | Script\Tests\HOLLayBrother_Test.as, Tools\Data\placeholders_map.csv, Tools\make_unit_stats.py, Docs\GDD\Factions\Templiers\FrereConvers.md | 2026-12-02 11:10 |
| MoineLumineux, HOLCommandGrid, ArtVisuals | FARAMIR-1110 | Source\HeroesOfLiberty\Tests\HOLMonkTests.cpp, Source\HeroesOfLiberty\Tests\HOLArtMigrationFrozen.inl, Source\HeroesOfLiberty\Player\HOLCommandGrid.h, Docs\GDD\Factions\OrdreDeLAube\ChevalierEtMoine.md | 2026-12-02 11:10 |
| Necromancien-levee, HOLGridCell | GALADRIEL-1110 | Script\Factions\HOLRaiseRules.as, Script\Factions\HOLNecroTowerRules.as, Script\Tests\HOLRaiseRules_Test.as, Source\HeroesOfLibertyUI\Widgets\HOLGridCell.cpp, Source\HeroesOfLibertyUI\Tests\HOLGridCellStatusTests.cpp | 2026-12-02 11:10 |
| MarcheRalentie, NecroCurse | GLORFINDEL-1110 | Source\HeroesOfLiberty\Commands\HOLUnitOrderProcessor.cpp, Source\HeroesOfLiberty\Commands\HOLUnitOrderProcessor.h, Script\Units\HOLNecroCurse.as, Script\Tests\HOLNecroCurse_Test.as | 2026-12-02 11:10 |
| SpecBuildingUnlock, IA-Legions | SAURON-1110 | Script\Specialization\HOLSpecBuildingUnlock.as, Script\AI\HOLAIWorker*.as, Script\Tests\HOLSpecBuildingUnlock_Test.as | 2026-12-02 11:10 |
| rejeux-integration, OutilsEtProcessus | CELEBORN-1120 | Docs\Sujets\OutilsEtProcessus.md, Tools\Scenarios\necropolis_build*.txt, Script\Tests\HOLLegionsNecropolis*_Test.as, Tools\ja_terms_test.ps1 | 2026-12-02 11:12 |
