# FARAMIR-1228

APPELS_DECLARES: ~17 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 12:28 / 12:37 (Get-Date)
PREMIER_BUILD: via after_commit.ps1 (build 111 s)   BUILD: PASS   LAUNCHCHECK_DEBUT: vide (each dll newer than its sources)
TEST_ROUGE: b53f8f21 (hérité de FARAMIR-1155), assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (rouge NON VU à l'exécution : seul le tip c4c0744f a été compilé et lancé ; pas de build du commit test seul)
COMMITS: 0 nouveau (tip aube-1520 = 8faccdba merge main), merge_main_fait: oui
TESTS: after_commit.ps1 -> quick_check -Parts tests : 2744/2744 PASS ; HeroesOfLiberty.Monk.CommonMonkNoSeal = Success (Saved_Tests\Logs\quick_tests.log, 11.34.02, cvar hol.Monk.CommonCastsSeal mis à 0 dans le test) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: Retours\Q-sceau-moine-commun.md (existante, défaut codé cvar = 1) ; RETRAIT_CAPACITE: Sceau du Moine commun, derrière hol.Monk.CommonCastsSeal (défaut 1), branche aube-1520
FAIT / RESTE: FAIT : after_commit lancé, vert, test CommonMonkNoSeal passé. Vérification script : HOLCommandGridRules.as:250 lit Context.bMonkUnit, qui n'est rempli que par HOLCommandGrid::NoteSelectedUnitType (HOLCommandGrid.cpp:131, gaté par IsSealCasterType donc par le cvar) ; HOLGridActionBridge.as:23 ne s'exécute qu'au clic d'une case déjà affichée, et HOLPlayerController.cpp:2729 refiltre par IsSealCasterType : aucun correctif script nécessaire, donc pas de 2e commit. RESTE : réponse à Q-sceau-moine-commun, puis défaut du cvar à 0 (une ligne).
NON VÉRIFIÉ: rouge à l'exécution sur b53f8f21 ; case Sceau absente à l'écran pour un Moine Templiers (aucun essai visuel, cvar à 0)
PROCESSUS_DETACHES: aucun processus détaché
ANOMALIES_PROCESSUS: aucune (le build a attendu derrière Arwen, normal)
GIT_STATUS_PRINCIPALE: docs seuls modifiés (Auto_Journey_File.md, Auto_Journey_Jour.md, ChevalierEtMoine.md, ce rapport) : oui
AFTER_COMMIT: PASS build 111 s, tests 2744/2744
