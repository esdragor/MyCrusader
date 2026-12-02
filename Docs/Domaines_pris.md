# Domaines et fichiers pris (AXE 4, TOOLS-1128)

Tenu par un agent de docs (une ligne par domaine tenu, retiree a la fusion). Lu par `Tools\AutoJourney\launch_agent.ps1 -Domain <mots ou chemins>` : si un autre agent tient le meme mot (casse ignoree) ou le meme dossier, la ligne de sortie du lanceur porte `WARN domaine pris par <AGENT>` et l'enonce le dit. Regle : `Tools\AutoJourney\brief_commun.md` 3k ; test : `domaines_pris_test.ps1`. Les mots peuvent etre des chemins (`Script\AI`, `Tools\AutoJourney`), des noms de fichier ou des mots-cles de domaine, separes par des virgules.

| Domaine | Agent | Fichiers | Depuis |
|---|---|---|---|
| croisade-serveur | ARWEN-2230 | Script\Net\HOLRpcPlayer.as, Tools\Scenarios\crusade_* | 2026-12-02 22:3x |
| lay-brother-ouvrier | ELROND-2230 | Script\Tests\HOLLayBrother_Test.as, Tools\Scenarios\lay_brother_* | 2026-12-02 22:5x |
| defi-chevalier-client | FARAMIR-2230 | Script\Tests\HOLKnightChallenge*, Script\Net\HOLRpcPlayer.as (NoteCast), Source\HeroesOfLiberty\*Knight*, HOLSimulationFragments.h:555 | 2026-12-02 22:5x |
| scenario-monk-luminous | SAURON-2230 | Tools\Scenarios\monk_luminous.*, Retours-monk_luminous.md, Script\AI\HOLAIWorker_Test.as (Legions IA) | 2026-12-02 22:5x |
| rembourser-paye-pose-reelle | CELEBORN-2230 | Script\Tests\HOLWallPlacePaid_Test.as.pending (worktree Celeborn, walls-1520), Docs\GDD\Systemes\06_ConstructionEtBase\Fortifications.md | 2026-12-02 22:5x |
| malediction-necro-effet | GLORFINDEL-2230 | Tools\Scenarios\necro_curse_walk.*, Script\Tests\HOLNecroCurse*, Script\Units\HOLNecroCurse.as, HOLUnitSubsystem.cpp (CastNecroCurseAt), HOLHeroSubsystem.cpp (StartNecroCurseSlow) | 2026-12-02 22:5x |
| levee-cadavres | GALADRIEL-2230 | Script\Factions\HOLRaiseOrder.as, Script\Net\HOLRpcPlayer.as (StartRaise), HOLUnitSubsystem.cpp (RecordUnitDeath), HOLUnitScriptLibrary, HOLCommandGrid.h (RaiseCorpse) | 2026-12-02 22:5x |
