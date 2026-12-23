# CELEBORN-1520 : cause du 2e ClickUnit de wall_diag_smooth_cross_drag

Branche walls-1520 (de walls-1455), sans C++ (chaine : hol.Select.ClickUnit -> HOLControllerCommandsC10a.as:78/248 -> HOLControllerCommand::SelectAtFraction -> AHOLPlayerController::SelectAt (HOLPlayerController.cpp:1253) -> SetUnitSelection (:1878) ; premier .cpp = HOLPlayerController.cpp, non touche).
Commits : 255de04 (journal : cause + rouge), 54972af (correctif .txt, 2e waitlog), 640015c (TestCursor off avant le 2e glisser). Aucun push, aucune fusion dans main.

## CAUSE (vue, aucun correctif avant)
Le jeu est juste, le scenario attendait une ligne qui n'existe pas. Journal du run 14:22 (Saved\Logs\HeroesOfLiberty.log) : une seule ligne `Selection:` (1er clic). Le 2e ClickUnit est bien fait (`Click on unit #13 at (0.538, 0.498)`) mais le Paysan #13 est deja selectionne : EndPlacement (HOLPlayerController.cpp:3372) ne vide pas la selection (aucune ligne `Selection: none`) et SetUnitSelection rend sans BroadcastSelection quand `UnitIds == SelectedUnits` (:1886), donc pas de ligne `Selection:` et le `waitlog Selection: Peasant #` expire (timeout step 43). L'hypothese « clic avale » de CELEBORN-1455 est fausse.

## Correctifs (scenario)
1. 2e `waitlog Selection: Peasant #` -> `waitlog Click on unit #` ; l'effet (batisseur selectionne) est prouve par `waitlog Placement: Palisade (cost` (A, D l'exigent).
2. Defaut 2 trouve au preflight : `hol.Camera.TestCursor 0.5 0.5` restait actif, le 2e glisser etait un point (`wall line (-12257, -2736) to (-12257, -2736)`, 1 piece yaw 0) : `hol.Camera.TestCursor off` ajoute apres le 2e clic (640015c).

## 13 champs
APPELS_DECLARES: ~38 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 15:28:23 / voir fin du rapport (arret dur 15:44)
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (sans objet)   LAUNCHCHECK_DEBUT: vide (Get-StaleBinaryProblem 15:31, sortie vide)
TEST_ROUGE: rouge VU = timeout step 43 du run 14:22-14:24 (journal, pas rejoue a 15h) ; commit 255de04 (journal) puis 54972af (correctif) ; assertit l'effet : oui (le scenario joue la vraie chaine ClickUnit puis touches A, D puis glisser)   TEST_ROUGE_SEPARE: oui (255de04 avant 54972af), mais le rouge n'est pas un test neuf : c'est le scenario existant, rouge relu dans le journal
COMMITS: 3, dernier a 15:37 (seuil 30 min), merge_main_fait: non (walls-1455 avait fait main a 15:24 ; pas refait)
TESTS: preflight.ps1 wall_diag_smooth_cross_drag -Root Celeborn apres 54972af : PASS 15:35 (1er run, sans timeout, 2e ClickUnit `Click on unit #13 at (0.505, 0.516)` puis `Placement: Palisade (cost` OK, Sanity OK 312 pas, 14 unites) ; 2e preflight apres 640015c : voir plus bas ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: wall_diag_smooth_cross_drag : preflight PASS (1er run), PNG wall_diag_smooth_cross_line et _after OUVERTS : la ligne diagonale de pieces est vue (13 pieces, un seul segment : le 2e glisser etait a un point, voir correctif 2), le Paysan de l'IA reste du cote sud-est ; LOGIQUE SEULEMENT (le 2e glisser n'est pas aligne avec le 1er : le sol d'appui du 1er glisser varie de ~1100 cm en y entre runs, (-13749,-4574) a 14:22, (-12953,-5370) au preflight ; non elucide, reste de CELEBORN-1455) ; aucun essai liste. Commande utilisateur non donnee.
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE: FAIT cause du 2e ClickUnit vue + corrigee + preflight 1er run PASS ; defaut TestCursor trouve et corrige. RESTE : l'alignement du 2e glisser (meme x - y que le 1er) reste non reproductible (depart du 1er glisser variable entre runs) ; E-wall_diag_smooth_cross.md non ecrit ; Placeholders.txt non touche (rien de provisoire ajoute ou retire).
2e PREFLIGHT (apres 640015c, 15:38) : PASS ; 2e ClickUnit OK ; 2e glisser = vraie ligne `(-12558, -3357) to (-11365, -2143)`, 13 pieces yaw 45 ; Sanity OK 324 pas. MAIS les deux glissers ne sont PAS bout a bout : le 1er finit a (-12558, -4960) (x - y = -7598), le 2e commence a (-12558, -3357) (x - y = -9201), ecart de 1600 cm en y (le sol d'appui du 1er glisser derive d'un run a l'autre : -4574 / -5370 / -6174 en y de depart) ; la fente de joint n'est donc pas mesuree. PNG du 2e run non rouverts (les PNG ouverts sont ceux du 1er run).
NON VERIFIE: l'alignement des deux glissers (cause de la derive du sol d'appui = camera / FindSpot ? non vue, reste de 1455) ; le crossed=1 a 1,5 s ; aucun rejeu sur le build final de la principale (Haldir interdit) ; Build.Report / crossed du scenario non relus.
PROCESSUS_DETACHES: voir stray_processes en fin de rapport
ANOMALIES_PROCESSUS: heredoc bash `python - <<EOF` bloque 120 s (tache de fond abandonnee, sans effet) ; EtapeDefini.md : fins de ligne du blob HEAD mixtes (git diff entier), contenu inchange hors ma ligne 39 (diff -w : 16 insertions, 1 suppression, celles des autres sessions comprises).
GIT_STATUS_PRINCIPALE: modifie = docs de la copie principale seulement (EtapeDefini.md, ma ligne) : oui

Fichiers susceptibles de conflit : Tools\Scenarios\wall_diag_smooth_cross_drag.txt, FortificationsInProgress.md.
