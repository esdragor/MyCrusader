# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| legions releve, HOLLegionTechRules, HOLCursedCemeteryRules, HOLAbominationRules, KnightChallenge | FARAMIR-0932a | Script\Factions\HOLLegionTechRules.as, HOLCursedCemeteryRules.as, HOLAbominationRules.as, Script\Tests\*Legion* | 2026-11-29 09:46 |
| honneur aube, HOLHonorSources, ApplyAbsorbed, HOLPitEffectRules | GALADRIEL-0932a | Script\Factions\HOLHonorSources.as, Script\Tests\HOLHonorHeal_Test.as | 2026-11-29 09:5x |
| deploy, demontage, HOLUnitOrderProcessor | ELROND-0932a | Source\HeroesOfLiberty\Commands\HOLUnitOrderProcessor.cpp, Source\HeroesOfLiberty\Tests\HOLDeployButtonTests.cpp | 2026-11-29 09:47 |
| honneur aube suite, ApplyPerHp, HOLHonorHeal_Test, HOLHonorHealRate_Test | GALADRIEL-0932b | Script\Factions\HOLHonorSources.as, Script\Tests\HOLHonor*_Test.as | 2026-11-29 09:5x |
| Tools\Scenarios, legions_warrior, deploy.txt | ARWEN-0932a | Tools\Scenarios\deploy.txt, deploy.look, legions_warrior.txt, legions_warrior.json | 2026-11-29 09:44 |
| murs diagonale, empreinte orientee, HOLWallDiagonalRules | CELEBORN-0932a | Source\HeroesOfLiberty\Buildings\HOLConstructionRules.h/.cpp, Source\HeroesOfLiberty\Tests\HOLBuildingTests.cpp | 2026-11-29 09:5x |
