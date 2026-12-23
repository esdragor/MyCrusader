# ELROND-1103 (templiers-1520, worktree HeroesOfLiberty-Elrond) : ROUGE VU, CORRECTIF COMMITE ET COMPILE, VERT PARTIEL (1/2 batiments)

APPELS_DECLARES: ~33
HEURE_DEBUT/HEURE_FIN: 11:06 / 11:35 (le build vert a ete lance a 11:30, avant l arret)
LAUNCHCHECK_DEBUT: dll du 2026-12-10 16:50 plus vieille que HOLCombatProcessor.h : build lance 11:07 (PASS, 1222 s, binaire du bouchon)
PREMIER_BUILD: 11:07 PASS 1222 s (bouchon fab336ee0)   BUILD: PASS 11:30 -> 11:33 (172 s, correctif 29d96417b)
TEST_ROUGE: VU a 11:29 : HeroesOfLiberty.Combat.MangonelSplashBuildings, "two buildings hit ... to be 2, but it was 0", palissade et mur de pierre sans perte de PV (HOLMangonelBuildingSplashTests.cpp:52-54) ; assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (fab336ee0 test + bouchon, 29d96417b correctif)
COMMITS: 2 (fab336ee0 deja la ; include Simulation/HOLUnitTypes.h DEJA dans fab336ee0, rien a commiter ; 29d96417b correctif), merge_main_fait: non
TESTS: Automation HeroesOfLiberty.Combat (43 tests, lance a 11:34 sur le binaire 11:33) : 42 PASS, 1 FAIL = MangonelSplashBuildings, maintenant "to be 2, but it was 1" (HOLMangonelBuildingSplashTests.cpp:52) et "the stone wall lost health" faux (:54) ; la PALISSADE perd des PV (:53 passe) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

## FAIT / RESTE
- Le script ELROND-1030_fix.ps1 a ete lance UNE fois (4 "ok") : vraie DamageBuildingsInArea (HOLConstructionSubsystem.cpp), FArrow::AreaBuildingDamage (HOLCombatProcessor.h), remplissage a la creation de la fleche + appel apres la boucle d unites (HOLCombatProcessor.cpp ~L1774-1830). Compile du premier coup.
- RESTE (prio:61) : le MUR DE PIERRE du test (centre x=-350, 4 m de large, bord a -150, rayon 250) n est pas touche alors que la palissade (x=300) l est. Pistes non verifiees, dans l ordre : (1) `GetBodyBounds()` d un StoneWall est plus mince que le Footprint 400x400 du CSV (Shape BlockAndTower) : tracer la boite ; (2) `Setup(TEXT("StoneWall"), 1, 1)` ne donne pas de type / PV dans le monde de test (le .uasset de la table ne connait peut-etre pas StoneWall : ARWEN-1030 a ajoute des lignes sans regenerer) : `GetType()` nul ou `GetHealth() <= 0` ferait sauter le mur dans la boucle ; (3) `IsFoundation()` vrai pour le mur. Un `UE_LOG` par mur ecarte dans DamageBuildingsInArea tranche en un build de 3 min.
- Lancer pour verifier : `Tools\build.ps1 -LiveCoding=0 -Wait` puis `UnrealEditor-Cmd.exe HeroesOfLiberty.uproject -ExecCmds="Automation RunTests HeroesOfLiberty.Combat.MangonelSplashBuildings;SoftQuit" -nullrhi -unattended -Multiprocess -LiveCoding=0` (1 min).
- prio:60 (pierre = siege seul, bois = melee reduite + siege) : PAS commence (plus de temps). Note : `HOLConstruction::GetBuildingDamage` (HOLConstructionRules.cpp:431) ne prend que `RangedArmor` pour Ranged, jamais de famille d attaque ; colonne de table a ajouter a BuildingTypes.csv (D692).
- Aucun quick_check complet lance (seule la famille Combat).

## NON VERIFIE
- Que le mur de pierre soit une vraie cible (voir pistes) ; aucun test d integration Mass (le splash dans la simulation pas teste, seulement DamageBuildingsInArea).

PROCESSUS_DETACHES: aucun (builds attendus jusqu a la fin, UnrealEditor-Cmd terminee)
ANOMALIES_PROCESSUS: le build du bouchon a pris 1222 s (machine chargee par d autres builds) ; le build lance a 10:38 par ELROND-1030 etait mort (log fige 10:54), relance
GIT_STATUS_PRINCIPALE: mes seules ecritures : Docs\Rapports\ELROND-1103.md, journal de Fortifications.md ; le reste (Auto_Journey_*.md, Domaines_pris.md...) vient d autres sessions
