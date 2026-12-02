# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| integration-1720 | INTEG-1720 | Docs\Rapports\INTEG-1720.md, Docs\Integrate_integ-*.txt (fusions de essais-1520, templiers-1520, voies-cpp-1455, legions-int-2206 dans integ-150) | 2026-12-02 17:30 |
| MoineLumineux, HOLCommandGrid, ArtVisuals | FARAMIR-1720 | Source\HeroesOfLiberty\Tests\HOLMonkTests.cpp, Source\HeroesOfLiberty\Tests\HOLArtMigrationFrozen.inl, Source\HeroesOfLiberty\Player\HOLCommandGrid.h, Tools\Data\ArtVisuals.csv, Docs\GDD\Factions\OrdreDeLAube\ChevalierEtMoine.md | 2026-12-02 17:30 |
| MarcheRalentie, NecroCurse | GLORFINDEL-1720 | Source\HeroesOfLiberty\Commands\HOLUnitOrderProcessor.cpp, Source\HeroesOfLiberty\Commands\HOLUnitOrderProcessor.h, Script\Units\HOLNecroCurse.as, Script\Tests\HOLNecroCurse_Test.as | 2026-12-02 17:30 |
| rejeux-integration | CELEBORN-1720 | Script\Tests\HOLLegionsData_Test.as, Tools\Scenarios\necropolis_build*.txt, Tools\ja_terms_test.ps1 | 2026-12-02 17:30 |
| deploy-essais, EnginsDeSiege | ARWEN-1720 | Tools\Scenarios\deploy*.txt, Tools\Scenarios\crusade_call*.txt, Docs\GDD\Systemes\07_UnitesCombatEtControle\EnginsDeSiege.md | 2026-12-02 17:30 |
| FrereConvers | ELROND-1720 | Script\Tests\HOLLayBrother_Test.as, Docs\GDD\Factions\Templiers\FrereConvers.md | 2026-12-02 17:30 |
| IA-Legions-rage, Necromancien-levee | GALADRIEL-1720 | Script\AI\HOLAIRage.as, Script\AI\HOLAIRage_Test.as, Script\Factions\HOLRaiseRules.as, Script\Factions\HOLNecroTowerRules.as | 2026-12-02 17:30 |
| OutilsEtProcessus-sync | SAURON-1720 | Tools\AutoJourney\sync_worktrees.ps1, Tools\AutoJourney\sync_worktrees_test.ps1 | 2026-12-02 17:30 |
| commit_docs-NUL | GALADRIEL-1750 | Tools\AutoJourney\commit_docs.ps1, Tools\AutoJourney\commit_docs_test.ps1 | 2026-12-02 17:5x |
| IA-recherche-armures | ARWEN-1805 | Script\AI\HOLAITech.as, Script\AI\HOLAITech_Test.as | 2026-12-02 17:5x |
| Forum-nom-ecran | GALADRIEL-1800 | Tools\Scenarios\forum_name.txt, Tools\Scenarios\forum_name.look, Tools\Scenarios\forum_name.json | 2026-12-02 18:0x |
