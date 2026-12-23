# ELROND-1135 (templiers-1520, worktree HeroesOfLiberty-Elrond) : MangonelSplashBuildings VERT, cause = le test (pieces de mur de 1 m, pas 4 m)

APPELS_DECLARES: ~24
HEURE_DEBUT/HEURE_FIN: 11:37 / 11:44
LAUNCHCHECK_DEBUT: dll du 2026-12-11 11:33 plus vieille que HOLMangonelBuildingSplashTests.cpp (edite 11:38) : normal, build lance apres l edit
PREMIER_BUILD: 11:39 PASS 50 s (un seul build, apres le correctif de test)   BUILD: PASS 11:39 -> 11:40
TEST_ROUGE: VU a 11:29 par ELROND-1103 (fab336ee0 + 29d96417b : "to be 2, but it was 1") ; non rejoue ici (aucun code de production touche) ; assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (fab336ee0 test + bouchon, 29d96417b correctif de code, 9e4942cf4 correctif du test)
COMMITS: 1 neuf (9e4942cf4, branche templiers-1520, "Agent: ELROND-1135"), merge_main_fait: non, aucun push
TESTS: Automation HeroesOfLiberty.Combat.MangonelSplashBuildings lance 11:40:39 -> 11:41:23 : Success ; UE_LOG "Building damaged" : Palisade 400 -> 300 PV, StoneWall 1200 -> 1100 PV ; mur lointain et mur du tireur intacts (assertions du test) ; quick_check complet NON lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

## CAUSE
Pas un defaut du code : `IsWallPieceType` (HOLConstructionRules.cpp:56) = Palisade et StoneWall ; `GetPieceFootprint` / `AHOLBuilding::GetPieceBox` (HOLBuilding.cpp:476) les divisent par `hol.Wall.SubDivision` (4 par defaut, HOLConstructionRules.cpp:89-93), donc la piece fait 1 m (D898 G6) et `GetBodyBounds()` de meme. Le test (commentaire "4 m wide") posait le mur de pierre en x=-350 : bord a 300 cm du tir, hors du rayon 250. La palissade en x=300 n etait touchee que parce que son bord tombait pile a 250 cm (inset 0 dans le monde de test, `<=`). Les pistes (2) type / PV nuls et (3) IsFoundation sont ecartees : le mur a bien perdu 100 PV une fois place a portee.

## FAIT / RESTE
- Correctif = test seul (HOLMangonelBuildingSplashTests.cpp) : palissade en x=150, mur de pierre en x=-200 (bords a 100 et 150 cm), commentaire corrige. Aucun UE_LOG ajoute (il n y en avait pas dans DamageBuildingsInArea ; le log de DamageBuilding existant a suffi).
- Journal et Avancement de Fortifications.md mis a jour (edit_line.ps1).
- RESTE : prio:60 (pierre = siege seul, bois = melee reduite + siege ; colonne de table dans BuildingTypes.csv, `HOLConstruction::GetBuildingDamage`, HOLConstructionRules.cpp:431) non commence : trop gros pour les 20 min restantes (table + regen + C++ + test rouge/vert) ; `quick_check -Parts tests` a lancer par la session principale ; fusion de templiers-1520.

## NON VERIFIE
- Le splash dans la simulation Mass (aucun test d integration, seulement DamageBuildingsInArea) ; le reste de la suite de tests.

PROCESSUS_DETACHES: aucun
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: mes seules ecritures : Docs\Rapports\ELROND-1135.md, journal et avancement de Fortifications.md, EtapeDefini.md regenere par make_tracking ; le reste vient d autres sessions
