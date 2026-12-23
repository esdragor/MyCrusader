# BUG-moisson-killselected : les morts par hol.Cheat.KillSelected (et tout kill par KillUnitsWhere) ne nourrissent pas la Moisson du Seigneur damne

Decouvert par : CHEF-VAGUE3-2135 (RECETTE-2205, ecart) puis confirme par RECETTE-2245, 2026-12-23 22:50, binaire de main 66627814e (worktree Arwen, branche arwen-recette-2245, commit de scenarios 478c37a12).

GESTE EXACT : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\preflight.ps1 harvest_recette_2205 -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` (3 Abominations a toi dans le cercle de 10 m du Seigneur damne, selectionnees, `hol.Cheat.KillSelected`, puis `hol.Morale.Report 0`).

VU (journal) :
- `Cheat: 3 selected units killed` puis `hol.Morale.Report slot 0: 4 units, 0 with an effect` (attendu : 1 unite avec un effet, le Seigneur). PNG `harvest_recette_after_deaths.png` vu : Population 3/50, les 3 Abominations ont disparu, aucun effet de moral.
- Controle, morts par le VRAI combat (3 Lanciers de l'Aube tues par le Seigneur et une Abomination, `Combat: step 121/170/173 ... killed by`) : `hol.Morale.Report slot 0: 7 units, 1 with an effect` : la Moisson marche.
- Grande Moisson (touche C) : `Great Harvest announced`, puis Morale.Report apres Clear : 1 unite avec un effet : OK.

CAUSE (lue dans le code, non instrumentee) : `UHOLUnitSubsystem::KillUnitsWhere` (Source/HeroesOfLiberty/Simulation/HOLUnitSubsystem.cpp, juste avant `KillUnitIds`) met la vie a 0, `Activity = Dying`, `bDying = true` et appelle `MatchStats->RecordUnitDeath`, mais JAMAIS `UHOLUnitSubsystem::RecordUnitDeath` (HOLUnitSubsystem.cpp:914), qui est le seul a remplir `DeathLog` ; ce dernier n'est appele que par HOLCombatProcessor.cpp:694 (mort au combat). `HOLHarvestCast.as` lit `HOLUnitScript::GetRecentDeaths` (= DeathLog) : un kill par KillUnitsWhere est invisible pour la Moisson (et pour tout lecteur du journal de morts : HOLSpecializationSubsystem.cpp:96, corps releves, etc.). Fichier fautif = C++ : correctif = lot C++ (pas de correctif ici, consigne de la recette). A decider (question de design, non posee ici) : seul le cheat est concerne, ou aussi les autres appelants de KillUnitsWhere (coulees de lave, zones) : verifier lesquels doivent compter comme une mort pour la Moisson.

Pas de correctif tente. NON VERIFIE : les autres appelants de KillUnitsWhere ; le comportement en reseau.
