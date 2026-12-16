# GALADRIEL-1330 (Palier 3 : reste script et donnees, 13 rouges anterieurs, question Canon de l'Aube)

Impact joueur : aucun changement en partie aujourd'hui (palier 3 inatteignable) ; les tests de tables du palier 3 sont de nouveau d'accord avec les donnees (13 rouges -> 3).

APPELS_DECLARES: ~33 (arret a 45 vus ; premier Edit au 18e appel environ : le rouge devait d'abord etre vu, seuil du 6e non tenu)
HEURE_DEBUT/HEURE_FIN: 13:26 / ~13:41 (Get-Date)
PREMIER_BUILD: sans C++   BUILD: sans objet   LAUNCHCHECK_DEBUT: vide (Get-StaleBinaryProblem vide a 13:27)
TEST_ROUGE: les 13 tests rouges ANTERIEURS (tip a9d2d61e8), VUS a 13:31 : quick_check -Parts tests 2846/2859 (log Saved\Logs\GALADRIEL1330_qc_start.txt) ; commits de correction : a142b8006 (7 .as) puis 115958530 (donnee) + assertit l'effet : oui (vraies tables CSV / .uasset, vrai ChooseResearch / grille)   TEST_ROUGE_SEPARE: oui (rouge existant sur le tip avant tout commit ; correctifs en 2 commits)
COMMITS: 2 sur palier3-1330 (a142b8006 tests, 115958530 donnee), dernier a ~13:36, merge_main_fait: non (tip a9d2d61e8 contient deja main du 13:1x)
TESTS: quick_check -Parts tests : 2846/2859 (13 rouges) -> 2856/2859 a 13:38 (log Saved\Logs\GALADRIEL1330_qc_green.txt) ; TESTS_TAUTOLOGIQUES: 0 (aucun test neuf : tests existants remis d'accord avec les tables)
ESSAIS: aucun (logique seulement)
QUESTIONS: Retours\Q-canon-aube-1330.md (defaut A : Canon de l'Aube seule, code dans c28a4ecb8 non fusionne) ; Retours\Q-forge-cinq-lignes-1330.md (defaut : aucune valeur codee, donnees inchangees, test reste rouge) ; RETRAIT_CAPACITE: aucune

FAIT:
- Cause des 13 rouges : tests figes sur les tables d'avant G7-G8 (Technologies.csv 32 -> 45 lignes, Trebuchet et Cannon ajoutes a UnitTypes.csv).
- a142b8006 : Test_SiegeTechnologies et Test_TableImportSiegeTechnologies (3 techniques a l'Atelier : Contrepoids) ; Test_SiegeRemaining_TableMangonel (2 autres lignes a zone : Trebuchet, Cannon) ; Test_TechnologyTable_Playable (28 jouables : 8 lignes III) ; Test_UnitTierTable / OpensSoldiers (Trebuchet et Cannon MinTier 3) ; Test_UnitTierSiegeEnginesNotListed REECRIT et renomme Test_UnitTierSiegeEnginesListedAtTier3 (reference dans docs historiques seulement : SAURON-1118m.md, AngelscriptInProgress.md archive) ; Test_CGResearch (Ferme : 6 techniques dans l'ordre de la table, Centre : Cloche + Levee de la garnison) ; Test_CGForgeLines (13 techniques, W passe a Lames III).
- 115958530 : Trebuchet SightRadius 4000 -> 5000 (portee 4500 + case 400 = 4900), UnitTypes.uasset regenere (regen_tables exit 0) : Test_VisionSightRadius vert.
- Canon de l'Aube : question posee (Retours\Q-canon-aube-1330.md), aucun travail dessus. Lignes MainCentre / SecondaryCentre de BuildingTypes.csv non touchees.
RESTE (3 rouges, 2856/2859) :
1. Test_CGSWResearchRowFits (script) : la Forge a 5 lignes de recherche (Poudre raffinee a la Forge, D181, sans prerequis) pour 4 cases W X C V ; DESIGN : Retours\Q-forge-cinq-lignes-1330.md (A recommandee : Requires=RangedAttackIII ; une cellule de Technologies.csv + regen + Test_CGForgeLines). Cause deduite des donnees, le message du test n'est pas dans le log de quick_check.
2. HeroesOfLiberty.UnitTier.ServerBoard (C++, lot TYPES_A_EXPOSER) : Source\HeroesOfLiberty\Simulation\HOLUnitTierBridgeTests.cpp ~L52-60 : Trebuchet et Cannon `{1,1,1,1}` (NotListed) -> `{2,2,2,0}` (TierTooLow aux paliers 0-2, Available au 3) ; commentaire L48-50 a mettre a jour.
3. HeroesOfLiberty.Art.Visual.MigrationKeepsEveryType (C++ + assets) : `HOLArtMigrationTests.cpp` exige `/Game/Art/Units/<Type>/DA_Art_<Type>` et une ligne gelee dans `HOLArtMigrationFrozen.inl` pour chaque ligne de UnitTypes.csv ; Trebuchet et Cannon n'ont ni l'un ni l'autre (Content\Art\Units\ n'a que Mangonel). A faire : creer les DA_Art_Trebuchet / DA_Art_Cannon (comme DA_Art_Mangonel) + lignes gelees .inl (lot C++).
Produces de SiegeWorkshop (Trebuchet / Cannon) : toujours sur palier3-1410-siegeworkshop, attend InPrototype (HOLSiegeRules.cpp:19, lot C++).
Commande de verification pour la session principale : powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel\Tools\Tests\quick_check.ps1 -Parts tests (attendu 2856/2859, les 3 rouges ci-dessus).

NON VERIFIE: le message exact de chaque assertion rouge n'est pas dans le log (quick_check ne l'imprime pas) : les causes sont deduites de la lecture des tests et des CSV ; confirmees par le passage rouge -> vert de 10 des 13 tests, pas pour les 3 restants (cause 1 deduite, 2 et 3 lues dans le C++). DIAGNOSTICS_AS: non relus dans l'editeur VS Code (la compilation script a quand meme reussi : 2859 tests charges). merge main non fait (inutile). Aucun test de bout en bout Trebuchet / Cannon en jeu.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: premier Edit tardif (rouge a voir d'abord, quick_check 4 min) ; un Select-String -Recurse invalide (appel perdu) ; IN_USE.txt ecrit par PowerShell. Le quick_check.ps1 est dans Tools\Tests\ (pas Tools\). Fichier Retours\Q-art-mesh-batiments-1330.md non cree par moi (autre agent).
GIT_STATUS_PRINCIPALE: hors docs voulus (Palier3.md, Auto_Journey_File.md, EtapeDefini.md par edit_line, Retours\Q-canon-aube-1330.md et Q-forge-cinq-lignes-1330.md) : oui pour mon fait ; autres modifications deja la (Auto_Journey_Jour.md, OrdreDeLAube.md, ControleEtOrdres.md, VisuelEtAnimations.md, Placeholders.txt).
