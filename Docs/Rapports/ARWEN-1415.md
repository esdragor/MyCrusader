# ARWEN-1415 (prio:130 Vetherans / Logistique / Maconnerie) : liaison manquante, aucun code

APPELS_DECLARES: ~24 (arret a 45 vus ; seuil de 80 juge sur tool_uses de la session principale)
HEURE_DEBUT/HEURE_FIN: 14:23:14 / 14:26:37
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun code ecrit)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun (pas de code : brancher les effets demande du C++, voir preuve) + « assertit l'effet : non applicable »   TEST_ROUGE_SEPARE: non (aucun commit ; raison : la chaine passe par un .cpp, consigne L29-2 de l'enonce = ne pas coder)
COMMITS: 0 (branche furtif-vue-1530 intacte sur 81b7bb729), merge_main_fait: non (rien a fusionner)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
BUILDS_DEMANDES: 0   TESTS_SCRIPT_AJOUTES: 0
TYPES_A_EXPOSER: voir ci-dessous (lot C++)

FAIT / RESTE:
- PREUVE par Grep (L29-2) : les trois statistiques n'ont aucun lecteur script, et leur chaine d'appel arrive dans un .cpp avant tout calcul.
  1. CoreUnitHealth (Vetherans) : PV max = HOLCombat::GetMaxHealth(Constants, Level, Percent) (C++). Le pourcentage est stocke par
     UHOLUnitSubsystem::GetTechnologyHealthPercent / ApplyTechnologyHealth (Source/HeroesOfLiberty/Simulation/HOLUnitSubsystem.cpp:1579-1650, entites Mass),
     et filtre par HOLSiege::GetHealthStat (Source/HeroesOfLiberty/Siege/HOLSiegeRules.cpp:58-64) qui ne connait que Ram -> RamHealth. Aucun appel script (Script/ : 0 occurrence de GetMaxHealth / ApplyTechnologyHealth hors un commentaire de HOLAIRepair.as).
  2. ArmyMarchSpeed (Logistique) : la vitesse est calculee dans Source/HeroesOfLiberty/Commands/HOLUnitOrderProcessor.cpp:127-150 (GetTypeSpeed, WorkerSpeedPercent[Owner] rempli a 728-740 par GetTechnologyBonusPercent(WorkerSpeedStat)), processeur Mass par pas. Aucun appel script.
  3. WallTowerHealth (Maconnerie, PV) : AHOLBuilding::GetMaxHealth = Type->MaxHealth (Source/HeroesOfLiberty/Buildings/HOLBuilding.cpp:342-345), aucun appel script. Tech portee aussi par Fortifications (Technologies.csv:43).
- Partie Maconnerie de la REPARATION (+50 % vitesse, -25 % cout, 2 %/Paysan/s, 5 max, 50 % du prix pour tout reparer) : DEJA FAITE et dans le code, rien a coder : Script/Buildings/HOLRepairRules.as (cvar hol.Repair.MasonrySpeedPercent 50, MasonryCostPercent 25), HOLRepairBridge.as, HOLRepairRules_Test.as:39-53, et branchement C++ Source/HeroesOfLiberty/Simulation/HOLBuildProcessor.cpp:1098-1114 (bMasonry = Has(Masonry)) avec test C++ HOLRepairMasonryTests.cpp (prio:83). Reste de la Maconnerie : seulement les PV des murs et tours (point 3).
- Technologies.csv : Implemented des lignes Masonry / Veterans / Logistics / Fortifications LAISSE A False (aucun effet code ; passer a True mentirait et ouvrirait la recherche).
- Seconde tache de la file d'Arwen (prio:129 / 131 : mesure a 2000 unites, stress_ab refuse tant qu'un autre editeur tourne) non prise : editeur seul, pas de build en agent.
- Suivi ecrit dans Docs/GDD/Systemes/11_Technologies.md : sous-ligne LIAISON MANQUANTE sous la tache prio:130 (laissee [ ]) + ligne de Journal.

TYPES_A_EXPOSER (lot C++ a grouper, un build) :
  (a) HOLSiege::GetHealthStat (ou un successeur) elargi : stat CoreUnitHealth pour les types du socle (categorie), stat WallTowerHealth pour les types de batiment mur / tour, et application du pourcentage au PV max du batiment (AHOLBuilding::GetMaxHealth / HOLCombat::GetMaxHealth) ; ApplyTechnologyHealth saute deja les PV courants quand le pourcentage change.
  (b) un bonus ArmyMarchSpeed lu dans HOLUnitOrderProcessor hors combat (comme WorkerSpeedPercent).
  Ensuite seulement : tests rouge d'abord (D838 : tests de la simulation Mass en C++), puis Implemented = True dans Tools/Data/Technologies.csv + regeneration de la table + HOLTechnologyTable_Test.as et technology_table_test.py (compte des jouables).

NON VERIFIE: aucun test lance, rien execute ; la preuve est de la lecture (Grep + Read) du worktree Arwen @ 81b7bb729 ; non verifie qu'aucun autre site (Blueprint, uasset) ne lit ces statistiques.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Arwen
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: hors docs voulus inchange (Auto_Journey_File.md / EtapeDefini.md regeneres par edit_line.ps1 ; 11_Technologies.md edite) : oui
