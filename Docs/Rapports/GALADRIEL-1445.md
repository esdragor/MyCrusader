# GALADRIEL-1445 : Test_CGTables rouge apres le Canon toutes sauf Legions

Worktree HeroesOfLiberty-Galadriel, branche galadriel-libre-1915. Cause : ni le Canon ni le compte 27, mais la grille de l'Atelier de siege (la table donne 4 moteurs depuis le merge d8f32c13b, le test exigeait les cellules 2+ vides).

APPELS_DECLARES: 24 vus (arret a 45)
HEURE_DEBUT/HEURE_FIN: 14:42:27 / 14:52 (Get-Date)
PREMIER_BUILD: sans C++   BUILD: PASS (BUILDFIX-1310, build deja fait, aucun C++ touche par cette tache ; chaine d'appel : le correctif est dans Script/Tests/HOLCommandGrid_Test.as seul)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: rouge VU par BUILDFIX-1310 (tests 2981/2982, Test_CGTables) sur le tip 1bf5fb782, antecedent au correctif ; assertit l'effet : oui (cellules de la grille de l'Atelier de siege)   TEST_ROUGE_SEPARE: non (le rouge existait deja, vu par BUILDFIX-1310 ; le test lui-meme est le correctif : un seul commit a2cde3b42)
COMMITS: 2 (a2cde3b42 correctif, e3fe99ac0 deux .uasset), dernier a 14:46 (seuil 30 min), merge_main_fait: non (main a bouge de 69 fichiers depuis 1bf5fb782 ; un merge invaliderait le vert 2982/2982 : a faire par l'integrateur)
TESTS: quick_check.ps1 -Parts tests (du worktree, Tools\Tests\quick_check.ps1) : 2982/2982 PASS en 272 s, 14:51 ; TESTS_TAUTOLOGIQUES: 0 (les cellules attendues viennent de GetProducesOf lu dans la table, comparees a GetCommand calcule par la regle de grille)
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Lecture : le test pose 27 types constructibles = BuildingTypes.csv (27 lignes avec BuildGridSlot >= 0), juste ; les assertions Barracks/Archery/Chapel ne changent pas ; le Canon (UnitTypes.csv) n'entre pas dans cette grille.
- Cause : SiegeWorkshop.Produces = Ram, Mangonel, Trebuchet, Cannon (merge palier3-1410 d8f32c13b), test : cellules 2+ vides.
- a2cde3b42 : cellules 2.. = moteurs de GetProducesOf(SiegeWorkshop) dans l'ordre de la table, compte 4 lu de la table, reste vide.
- e3fe99ac0 : UnitTypes.uasset et BuildingTypes.uasset regeneres (git add par nom).
- Reste : fusion par l'integrateur (merge main + retest), jamais de push.
NON VERIFIE: le message exact de l'assertion rouge (le log de BUILDFIX-1310 ne donne que le nom du test) : la cause est deduite par lecture ; confirmee par le vert 2982/2982 apres correctif. Cannon absent de la grille Legions non teste ici (hors tache).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: aucune. Note : l'enonce cite Tools\AutoJourney\quick_check.ps1 qui n'existe pas ; le script est Tools\Tests\quick_check.ps1.
GIT_STATUS_PRINCIPALE: non inchangee hors docs voulus : modifies Palier3.md (mon sujet, via edit_line.ps1), Auto_Journey_File.md / EtapeDefini.md (regeneres) ; les autres (Auto_Journey_Jour.md, Signaux.md, Tutoriel.md, CELEBORN-1445.md, ENONCE-*) viennent d'autres agents.
