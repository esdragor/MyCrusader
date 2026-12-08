# ELROND-1520 : tir de batiment (tour de bois), regle pure en script

RESULTAT : regle pure `HOLBuildingFire` (Script\Buildings\HOLBuildingFireRules.as) + 4 tests script sur la VRAIE table (ligne TowerWood). Le processeur C++ (HOLCombatProcessor : parcourir les batiments finis, lancer la fleche, degats de la ligne) reste a faire dans le lot C++ (aucun lecteur des colonnes tant qu'il n'existe pas).

APPELS_DECLARES: 14 (arret a 45)
HEURE_DEBUT/HEURE_FIN: 15:19 / 15:24
PREMIER_BUILD: sans C++   BUILD: NON COMPILÉ (script seul)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: 76060a91 (stub qui compile, renvoie des reponses fausses) + assertit l'effet : oui (qui tire, qui est touche, nombre de tirs en 10 s)   TEST_ROUGE_SEPARE: oui (rouge NON vu a l'execution : seul after_commit a tourne, apres le correctif)
COMMITS: 2 (76060a91 test + stub, 4006afae correctif), dernier a 15:2x, merge_main_fait: non (branche templiers-1520)
TESTS: after_commit.ps1 : PASS build 5 s, tests 2759/2759 ; TESTS_TAUTOLOGIQUES: 0 (portee, cadence, tireur a vide lus de la ligne TowerWood ; nombre de tirs calcule par la regle)
AFTER_COMMIT: PASS build 5 s, tests 2759/2759
ESSAIS: aucun
QUESTIONS: aucune (Q-towerwood-tir deja repondue A) ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : CanFire(Row, State, Occupants) = attaque > 0 + fini + (tire a vide ou occupants > 0) ; NearestTargetIndex (plan sol, Z ignore) ; StepCooldown (cadence BuildingAttackInterval, reste du pas conserve).
- RESTE (C++, lot groupe) : dans HOLCombatProcessor, par pas : pour chaque batiment fini, CanFire, NearestTargetIndex sur les ennemis vivants, StepCooldown, lancer la fleche (meme file que les unites), degats = BuildingAttack ; exposer les fonctions ou les rappeler du C++ ; test C++ Mass (D838) « tour finie, ennemi a portee : PV baissent ; hors portee : intacts ; en construction : ne tire pas » ; fleches par occupant a confirmer a part ; Placeholders.txt a mettre a jour au modele/tir.
- Aucun C++ ecrit, TYPES_A_EXPOSER: aucun, BUILDS_DEMANDES: 0, TESTS_SCRIPT_AJOUTES: 4 (Test_TowerFiresWhenFinishedEvenEmpty, Test_BuildingWithoutAttackNeverFires, Test_TargetIsTheNearestFoeInReach, Test_CadenceFollowsTheRowInterval).
NON VÉRIFIÉ: le rouge du 1er commit (jamais lance seul) ; le test de cadence tolere +-1 tir ; `FHOLBuildingTypeRow.BuildingFiresEmpty` de la TowerWood vrai (assertie par HOLBuildingAttackColumns_Test deja verte).
PROCESSUS_DETACHES: aucun lance
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: non verifie (docs seulement ecrits : ce rapport)
