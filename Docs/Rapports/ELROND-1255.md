# ELROND-1255 : les flèches ne retirent plus rien à la pierre (D692 (1))

Effet en jeu : une armée d'archers n'abîme plus le Mur de pierre ; les archers ne le prennent plus pour cible (même règle `IsUnhurtBy` que la mêlée).

APPELS_DECLARES: ~38
HEURE_DEBUT/HEURE_FIN: 12:47 / 13:14
PREMIER_BUILD: 12:59 (1er build vert 205 s ; 2e 75 s)   BUILD: PASS   LAUNCHCHECK_DEBUT: binaire périmé à 12:51 (HOLBuildingTests.cpp 12:51:22 plus récent que la dll de 12:46) ; build lancé après le correctif, PASS
TEST_ROUGE: bc9368d5b (test seul, 12:51) ; assertit l'effet : oui (DamageBuilding Ranged sur StoneWall = 0 et PV inchangés ; règle pure GetBuildingDamage(Ranged, 0 %) = 0 ; garde bois : flèche = coup moins RangedArmor)   TEST_ROUGE_SEPARE: oui. Rouge VU 12:58 : quick_check tests 2851/2852, KO = Angelscript.UnitTests.Tests.HOLConstruction_Test.Test_Construction_Damage (les assertions script). Les assertions C++ de HOLBuildingTests.cpp n'étaient pas compilées dans le binaire de ce rouge (rouge vu côté script seulement) ; elles sont vertes depuis le build du correctif.
COMMITS: 3 sur pierre-tirs-1255 (bc9368d5b test, 50a95a432 correctif, d61d67cf9 tests BlessedRampart + helper de test), dernier à 13:07, merge_main_fait: non (branche neuve depuis main 3735da8c7)
TESTS: quick_check -Parts tests : 2852/2852 PASS (13:13, après correctif) ; entre deux, 2849/2852 : 3 tests HOLBlessedRampartEffect_Test attendaient « le mur de pierre est abîmé par une flèche » ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (pas de scénario joué ; règle de données, pas de geste nouveau)
QUESTIONS: aucune créée (Retours\Q-bois-tirs-zero.md citée par l'énoncé n'existe pas dans Docs\Rapports\Retours : à (re)poser par la session principale) ; valeur par défaut codée = pierre seule, bois inchangé ; RETRAIT_CAPACITE: les archers n'abîment plus la pierre (réponse du 2026-12-11) ; derrière le cvar `hol.Building.StoneStopsArrows` (1 par défaut, 0 = ancienne règle), même branche, pas de branche à part
FAIT / RESTE:
- FAIT HOLConstructionRules.cpp : `IsUnhurtBy` couvre Ranged à MeleeDamagePercent <= 0 (cvar), `GetBuildingDamage` à 4 arguments rend 0 sans plancher de 1 ; le processeur de combat écarte donc la pierre comme cible des tireurs (HOLCombatProcessor.cpp:720-724, aucun changement).
- FAIT tests : HOLBuildingTests (MeleeVersusMaterial), HOLConstruction_Test.as, HOLCombatTests (IsUnhurtBy Ranged), HOLBlessedRampartEffect_Test.as passé au siège via le nouvel assistant `HOLTestWorld::DamageBuildingBySiege` (HOLTestWorldLibrary.h/.cpp).
- RESTE : seul le Mur de pierre est à MeleeDamagePercent 0 dans Tools/Data/BuildingTypes.csv ; StoneGate, StoneTower et ReinforcedTower sont à 100 (donc les flèches leur retirent encore au moins 1 PV, et la mêlée aussi, contrairement à D692 (1)). Mettre 0 à ces 3 lignes (CSV + régénération de Content/Buildings/BuildingTypes.uasset) est lié à prio:241 ; non fait ici (hors des 30 min, uasset). Le bois reste sans changement, question à poser.
- Journal et Avancement : une ligne dans Fortifications.md (voir plus bas), la ligne prio:1 de Auto_Journey_File.md reste non cochée à cause du reste ci-dessus.
NON VÉRIFIÉ: aucun tir réel en partie (pas de scénario archers contre mur) ; la boucle « les archers cherchent une autre cible » n'est couverte que par la règle partagée IsUnhurtBy, pas rejouée ; le cvar à 0 n'est pas testé.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond
ANOMALIES_PROCESSUS: un grep récursif trop large au début (120 s, passé en arrière-plan, terminé) ; un appel PowerShell refusé par le classifieur car groupé avec un commit, relancé seul.
GIT_STATUS_PRINCIPALE: non inchangé : docs modifiés par d'autres sessions (Auto_Journey_File.md, Auto_Journey_Jour.md, EtapeDefini.md, 06_ConstructionEtBase.md, GarnisonEtTirDesTours.md, SessionEnd.txt, OutilsEtProcessus.md) ; je n'ai écrit que ce rapport (et une ligne de journal)
