# SAURON-1355 : Forum garni, 1 seule fleche vue au lieu de 4

APPELS_DECLARES: ~35 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 13:54 / 14:03 (Get-Date)
PREMIER_BUILD: 13:57 (test seul, 94 s, PASS)   BUILD: 2 builds PASS (94 s, 81 s), build.ps1 -LiveCoding=0 -Wait ; branche forum-fleches-1355 (worktree Sauron)
CAUSE: VUE. La simulation tire bien 1 + occupants fleches (HOLCombatProcessor.cpp:1004 ArrowCount, boucle Shot ; journal SAURON-1304 "looses arrow 1..4 of 4" ; test HeroesOfLiberty.BuildingShot.ArrowsPerOccupant vert a 0/1/3 occupants, Launched = 1 + occupants). Le defaut est a l'AFFICHAGE : ReleaseBuildingArrows (et AHOLBuilding::ShowArrowShot sur un client) appelle UHOLArrowSubsystem::Launch avec le MEME FHOLArrowLaunch pour les 4 fleches (meme origine, meme but, meme depart, meme duree) : elles volent sur une seule ligne, on voit une fleche.
TEST_ROUGE: 615203d58 (HeroesOfLiberty.BuildingShot.VolleyDrawnApart + accesseur UHOLArrowSubsystem::GetInFlightFrom) ; rouge VU : echecs "arrow N leaves from a place of its own" a 1 et 3 occupants, 0 occupant vert.
COMMITS: 2 (615203d58 rouge, 8caeef041 correctif ; dernier 14:02 ; merge main : deja a jour)
CORRECTIF: HOLArrowSubsystem.cpp Launch : la n-ieme jumelle (meme origine / but / instant) prend une voie laterale (45 cm, alternant droite / gauche), gardee jusqu'a l'impact (Tick). HOLArrowSubsystem.h : FArrow.Origin / Goal / Lateral. Ca vaut aussi pour les volees d'unites identiques (jamais le cas en pratique).
TESTS: VolleyDrawnApart + ArrowsPerOccupant verts ; lot HeroesOfLiberty.BuildingShot + HeroesOfLiberty.Combat + HeroesOfLiberty.Arrow : 44 tests, 0 echec. Pas de quick_check complet. TESTS_TAUTOLOGIQUES: 0 (le test passe par la vraie UHOLArrowSubsystem::Launch ; il reproduit l'appel de ReleaseBuildingArrows, pas la boucle entiere).
ESSAIS: aucun [A ESSAYER] ; a rejouer par l'integrateur apres fusion : preflight.ps1 forum_garrison (hol.Arrow.Scale 3) et regarder le PNG forum_garrison_during : 4 fleches en eventail.
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
BUILDS_DEMANDES: 0 de plus ; TESTS_SCRIPT_AJOUTES: 0 (le test est C++ : la chaine d'affichage est C++, D838 ne s'applique pas a lui) ; TYPES_A_EXPOSER: aucun
LAUNCHCHECK_DEBUT: NON VERIFIE (sortie de Get-StaleBinaryProblem non notee ; build -LiveCoding=0 -Wait lance a 13:57, PASS)
TEST_ROUGE_SEPARE: oui (git : 615203d58 13:56 test seul, rouge vu, puis 8caeef041 14:01 correctif ; champ ajoute par ARWEN-1410)
NON VERIFIE: rendu a l'ecran (4 fleches en eventail : preflight forum_garrison non rejoue, PNG forum_garrison_during non ouvert) ; aucun quick_check complet (lot BuildingShot + Combat + Arrow seulement, 44 tests) ; cote client reseau (AHOLBuilding::ShowArrowShot) non teste ; voie laterale de 45 cm choisie par l'agent, non validee visuellement.
PROCESSUS_DETACHES: NON VERIFIE (stray_processes non lance ou non note ; builds -Wait termines, un build detache meurt avec l'agent)
ANOMALIES_PROCESSUS: NON VERIFIE (non note ; la tache prio:1 reste ouverte tant que le rejeu visuel n'a pas eu lieu)
GIT_STATUS_PRINCIPALE: NON VERIFIE (sortie de git status non notee ; ecrit seulement : ce rapport et le journal de GarnisonEtTirDesTours.md, d'apres FAIT / RESTE)
FAIT / RESTE:
- FAIT : cause, rouge, correctif, journal et avancement dans Docs/GDD/Systemes/06_ConstructionEtBase/GarnisonEtTirDesTours.md. La tache `[ ] {prio:1}` reste ouverte (pas cochee) tant que le rejeu visuel n'a pas eu lieu.
- RESTE : fusion de forum-fleches-1355 dans main (par la session principale), rejeu visuel forum_garrison, puis cocher la tache prio:1 et clore la fiche Retours\BUG-forum_garrison-fleches.md. Placeholders.txt : aucun provisoire ajoute ni retire.
