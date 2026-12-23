# ELROND-0953c (worktree HeroesOfLiberty-Elrond, voies-1435, suite de 0953b)

APPELS_DECLARES: ~38 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 10:52:57 / 11:04 (Get-Date)
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (sans C++)   LAUNCHCHECK_DEBUT: sans C++   BUILDS_DEMANDES: 0
TEST_ROUGE: db04a33 (assertion V = FieldChapel ajoutee, EmptyI cellule 11 inchangee) VU a 10:58 : tests 2582/2583, Test_CGTables seul. Assertit l'effet : oui (GetAgeBuilding sur la vraie table CSV)   TEST_ROUGE_SEPARE: oui (db04a33 puis a64f6b4)
COMMITS: 2 (db04a33, a64f6b4 a 10:59), merge_main_fait: non. Jamais de push.
TESTS: quick_check -Parts tests : 2583/2583 PASS VU a 11:03 (238 s) sur a64f6b4 ; TESTS_TAUTOLOGIQUES: 0 ; TESTS_SCRIPT_AJOUTES: 1 assertion (Test_CGTables)
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- CAUSE: test faux, pas un bug. HOLCommandGrid_Test.as listait EmptyI.Add(11) (cellule 11 de la page I = libre) ; FieldChapel y est (BuildingTypes.csv l.24 : Age 0, BuildGridSlot 11). Assertion V = FieldChapel remise, bloc EmptyI retire.
- IA : Script/AI/* choisit des batiments par nom (n"Barracks"...), aucune boucle sur IsBuildable : ne pose pas FieldChapel ; l'apprendre = decision de design (voie B requise), non fait.
- Face de la grille (griser V sans voie B) : FHOLGridContextView (HOLCommandGrid.h) n'a pas de champ voie ; il faut un champ C++ + remplissage C++ puis regle script dans GetAgeBuilding (HOLCommandGridRules.as:402) : a mettre au lot C++. TYPES_A_EXPOSER: champ voie du palier 1 dans FHOLGridContextView.
- Reste lot C++ : LOCTEXT FieldChapel dans HOLGameNames.cpp.
NON VERIFIE: affichage en jeu de la cellule V ; nom en/ja a l'ecran.
DIAGNOSTICS_AS: non relus (compile par quick_check)
PROCESSUS_DETACHES: aucun
ANOMALIES_PROCESSUS: Auto_Journey_File.md n'avait pas de ligne ELROND-0953a/b (ligne ajoutee sous 0932e)
GIT_STATUS_PRINCIPALE: docs seulement (EtapeDefini, Auto_Journey_File, journaux) : oui
