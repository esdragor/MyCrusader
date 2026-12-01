# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| Templiers : rouge Art.Visual.MigrationKeepsEveryType (lot 2 vague VAGUE2-1818) | ELROND-1818 | ArtVisuals.csv, UnitTypes.csv, Factions.csv, HOLArtVisual_Test, templiers-1520 | 2026-12-01 18:2x |
| IA Facile garnit sa tour attaquee (lot 2) | GALADRIEL-1818 | HOLAIGarrisonRules.as, HOLAIGarrisonRules_Test.as, HOLAIGarrisonCall_Test.as, ReglesIA.md | 2026-12-01 18:2x |
| Aube : Defi du Chevalier Q vers W (lot 2) | FARAMIR-1818 | GetKnightChallengeCell, HOLCommandGridKeys, Game.po, ja_terms_test.ps1 | 2026-12-01 18:2x |
| Murs : decoupage du lot C++ (lecture seule, lot 2) | CELEBORN-1818 | lecture seule : HOLConstructionRules.cpp, HOLConstructionSubsystem.cpp | 2026-12-01 18:2x |
| Paysan 14, H2 (lecture seule, lot 2) | GLORFINDEL-1818 | lecture seule : HOLUnitOrderProcessor.cpp, HOLWaitNearTests.cpp | 2026-12-01 18:2x |
| BindDamageRule, diagnostic (lecture seule, lot 2) | SAURON-1818 | lecture seule : HOLSpecEffectsLibrary.cpp, Binds.Cache | 2026-12-01 18:2x |
| Essais : crusade_call (lot 2) | ARWEN-1818 | Tools\Scenarios\crusade_call, Retours\E-crusade_call.md, Retours\Q-renforts-worktree-1818.md | 2026-12-01 18:2x |
