# GALADRIEL-1410 (Palier 3 : G10-G16 sans C++, prio:168)

Impact joueur : aucun changement en partie aujourd'hui (le palier 3 est inatteignable) ; a palier 3 l'IA Normal recherche maintenant Forge III et camps / ferme III.

APPELS_DECLARES: ~45 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 14:11 / 14:25
PREMIER_BUILD: sans C++   BUILD: sans objet   LAUNCHCHECK_DEBUT: vide (Get-StaleBinaryProblem vide a 14:17)
TEST_ROUGE: 9e2263afc (Test_AIResearchesTheLevelIIITechnologiesAtTier3 ; VU rouge a 14:21 : tests 2845/2859, le test dans la liste des echecs) + assertit l'effet : oui (choix de recherche reel de HOLAITech::Choose sur la vraie table)   TEST_ROUGE_SEPARE: oui
COMMITS: 2 sur palier3-1255 (9e2263afc test, ee714e64f correctif), dernier a ~14:23, merge_main_fait: non (tip 4897580a6 deja fusionne main). Branche annexe palier3-1410-siegeworkshop (c28a4ecb8) = voir ci-dessous.
TESTS: quick_check -Parts tests rouge 2845/2859 -> vert 2846/2859 (le test de la tache passe, aucune nouvelle rouge) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (logique seulement)
QUESTIONS: aucun fichier Retours\Q-*.md cree. A poser : le Canon est-il de l'Aube seule (Faction Dawn, comme l'Arquebusier ; defaut code dans c28a4ecb8) ? ; RETRAIT_CAPACITE: aucune

FAIT:
- G10 / G14 (IA) : les 8 lignes III (PloughIII, DoubleAxesIII, WheelbarrowIII, MinerPicksIII, MeleeAttackIII, RangedAttackIII, InfantryArmorIII, CavalryArmorIII) ajoutees a Script/AI/HOLAITech.as DefaultSettings Order ; MinTier 3 : aucune au palier 2. ForArmy non etendu (les III armures gardent l'ordre Infanterie puis Cavalerie).
- Produces de SiegeWorkshop = Ram, Mangonel, Trebuchet, Cannon, Cannon Faction Dawn (Legions : Ram, Mangonel, Trebuchet), tests rouge / vert (technology_table_test.py, legions_roster_test.py, HOLSiegeRemaining_Test.as), .uasset regeneres (regen_tables exit 0) : sur la branche palier3-1410-siegeworkshop (c28a4ecb8 sur 7e3b62ae1), PAS sur palier3-1255.
  Raison (chaine d'appel, brief 3f) : HOLProductionSubsystem.cpp:505 -> HOLSiege::Check -> HOLSiegeRules.cpp:19 `InPrototype` = Ram ou Mangonel seulement, donc Trebuchet / Cannon seraient des boutons refuses (NotInPrototype) des le palier 1. Ordre du lot C++ : InPrototype (HOLSiegeRules.cpp:19-22 ; le test script HOLSocleLibraries_Test.as:18-27 qui epingle "the other two wait (D77)" a mettre a jour), puis cherry-pick de c28a4ecb8 / 7e3b62ae1.
RESTE (C++, TYPES_A_EXPOSER) : InPrototype ; filtre de faction (colonne Faction de Technologies.csv lue par la grille / la production, G11 / D715 4) ; consommateurs GunpowderDamage, ShooterRange, WallTowerHealth (Fortifications), TrebuchetDeploySpeed, GarrisonArrows (5 techniques Implemented False, G11-G13) ; MaxLevel 9 (HOLHeroXPRules.h:32, G16) ; Bastion et IA Bastion (G9 / G14) ; G15 visuel / son.

NON VERIFIE: 13 tests rouges ANTERIEURS sur le tip 4897580a6 (avant mes commits, vus dans quick_check 14:21 et 14:24) : Siege.HOLSiegeRules_Test.Test_SiegeTechnologies, HOLCommandGrid_Test.Test_CGResearch, HOLCommandGridSweeps_Test.Test_CGForgeLines et Test_CGSWResearchRowFits, HOLSiegeRemaining_Test.Test_SiegeRemaining_TableMangonel, HOLTableImport_Test.Test_TableImportSiegeTechnologies, HOLTechnologyTable_Test.Test_TechnologyTable_Playable, HOLUnitTierRules_Test.Test_UnitTierOpensSoldiers / Test_UnitTierSiegeEnginesNotListed / Test_UnitTierTable, HOLVisionRules_Test.Test_VisionSightRadius, HeroesOfLiberty.Art.Visual.MigrationKeepsEveryType, HeroesOfLiberty.UnitTier.ServerBoard (pas dans known_reds.txt : REGRESSION ; cause probable = tables elargies en G7-G8, tests figes sur l'ancienne grille ; non diagnostiques ici). Log : C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel\Saved\Logs\GALADRIEL1410_qc_green.txt. Le rouge du test .as de la branche annexe n'a pas ete execute (seuls les tests python l'ont ete : rouge 2 + 1 problemes, vert 0).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: `git reset --hard 4897580a6` sur ma propre branche palier3-1255 pour retirer mes 2 commits SiegeWorkshop apres les avoir gardes sur palier3-1410-siegeworkshop (aucun travail d'un autre touche). Premier Edit au 18e appel environ (apres 5e : seuil non tenu, lecture du brief et de la file).
GIT_STATUS_PRINCIPALE: hors docs voulus (Palier3.md, Auto_Journey_File.md, EtapeDefini.md par edit_line / make_tracking) : modifications deja presentes avant (Auto_Journey_Jour.md, Specialisations.md, 10_DuelDeHeros.md, OutilsEtProcessus.md) : oui pour mon fait
