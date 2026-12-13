# GALADRIEL-1400 : IA et volcan, parties manquantes (prio:62, script, IA)

Branche volcan-ia-1400 (créée depuis palier3-1330, binaire à jour : elle CONTIENT donc palier3-1330), worktree HeroesOfLiberty-Galadriel. Sans C++. Aucun push, aucune fusion.

Chaîne d'appel prouvée (brief 3f) : HOLAIBrain.Think -> HOLAIOrder::IssueAIVolcanoEvacuation -> Source\HeroesOfLiberty\AI\HOLAIOrders.cpp:99 -> UHOLVolcanoSubsystem::EvacuateOwner. Le .cpp ne connaît aucun niveau : la décision « quand » se prend côté script, en amont de l'appel. La ligne n'est donc pas C++ pour la partie « Facile évacue tard ».

APPELS_DECLARES: ~32 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 14:02:41 / 14:23 (arrêt dur 14:42)
PREMIER_BUILD: sans C++   BUILD: sans objet (script seul, compilé par le lancement de quick_check)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: 0d853b808 (bouchon + 4 tests, vu à 14:09 : quick_check -Parts tests 2859/2863, Angelscript.UnitTests.Tests.HOLAIVolcano_Test.Test_AIVolcanoEasyEvacuatesLate rouge) ; assertit l'effet : oui pour la décision d'évacuation (valeur calculée par ShouldEvacuate sur de vraies vues de site), non pour le câblage de Think (monde requis)   TEST_ROUGE_SEPARE: oui
COMMITS: 2, dernier à 14:22 (9e190444b correctif), merge_main_fait: non (branche issue de palier3-1330, non fusionnée dans main)
TESTS: quick_check -Parts tests, après correctif 2860/2863 ; les 4 tests HOLAIVolcano_Test passent. Rouges restants, présents aussi avant le correctif donc sans lien : HOLCommandGridSweeps_Test.Test_CGSWResearchRowFits, HeroesOfLiberty.Art.Visual.MigrationKeepsEveryType, HeroesOfLiberty.UnitTier.ServerBoard (classés REGRESSION, pas dans known_reds.txt, à vérifier sur palier3-1330 à part) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (LOGIQUE SEULEMENT, pas de scénario)
QUESTIONS: aucune ; valeur par défaut codée : FHOLAIVolcanoData.EasyLateSeconds = 20 s (provisoire) ; RETRAIT_CAPACITE: aucune (Facile reste évacuant, plus tard ; Normal et Difficile inchangés)
FAIT / RESTE:
- FAIT : Script/AI/HOLAIVolcano.as (ShouldEvacuate : Normal et Difficile dès l'alerte, Facile quand la lave est à EasyLateSeconds ou moins, tous pendant l'éruption ; ReadSites) ; Script/Tests/HOLAIVolcano_Test.as (4 tests) ; HOLAIBrain.Think n'appelle plus IssueAIVolcanoEvacuation que si la règle le veut (sans site : rien lu).
- RESTE de la ligne prio:62 : (1) s'installer sur les pentes quand la fenêtre est loin (phase Rest ou Cooling du FHOLVolcanoSiteView) et repartir à l'alerte ; (2) courir au gisement neuf après refroidissement ; (3) Difficile attire l'armée ennemie sur un tracé juste avant l'éruption. Ces trois demandent les tracés des coulées, la position des pentes et celle du gisement neuf, que FHOLVolcanoSiteView ne donne pas.
- TYPES_A_EXPOSER: FHOLVolcanoSiteView doit donner les points du tracé de chaque coulée (ou une fonction HOLVolcano::GetFlowPoints(site, flow)), le tracé tiré pour l'éruption à venir, la place du gisement neuf ; BUILDS_DEMANDES: 1 (lot C++ pour ces trois champs, à grouper avec la prio:61 V9b) ; TESTS_SCRIPT_AJOUTES: 4 (Test_AIVolcanoNormalAndHardEvacuateAtTheAlert, Test_AIVolcanoEasyEvacuatesLate, Test_AIVolcanoEveryLevelEvacuatesWhileErupting, Test_AIVolcanoQuietSitesAskNothing)
- 2e tâche non prise : le quick_check a attendu 344 s l'éditeur (5 en file) et pris 691 s ; il restait moins de 10 min et de 15 appels.
NON VÉRIFIÉ: le câblage dans Think n'a pas d'essai dans une partie (aucun scénario volcan lancé) ; le seuil de 20 s ; DIAGNOSTICS_AS: relus par le compilateur script de quick_check seulement (0 erreur au lancement), pas par le serveur de langage VS Code.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: le premier appel quick_check de la séance a dépassé les 600 s du délai d'outil (file d'éditeurs de la machine) et a continué en tâche de fond ; il a fini seul, rien d'arrêté.
GIT_STATUS_PRINCIPALE: copie principale avec Auto_Journey_Jour.md, Docs\Rapports\ et la mise à jour de Volcan.md (docs voulus), plus EtapeDefini.md et Placeholders.txt modifiés par d'autres sessions : hors docs de cette tâche, non touchés par moi.
