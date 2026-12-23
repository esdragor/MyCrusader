# CELEBORN-1100 (murs sans C++, walls-0953, 2026-11-30 11:00-11:26)

APPELS_DECLARES: ~38 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 11:00:34 / 11:26
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (sans C++)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun (aucun correctif ecrit, pas de cause vue) ; assertit l'effet : sans objet   TEST_ROUGE_SEPARE: non (aucun correctif)
COMMITS: 1 (scenario wall_diag_smooth_cross_drag, non passe), merge_main_fait: non
TESTS: preflight wall_fine_hand PASS (263 s) ; preflight wall_diag_smooth_cross_drag FAIL (run 1 : timeout step 41, run 2 : FAIL statique pan exposure, non lance) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: wall_fine_hand : preflight PASS, PNG wall_fine_hand_after ouvert, LOGIQUE SEULEMENT (geste interne hol.Wall.PlaceLine), play.ps1 wall_fine_hand -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn ; wall_diag_smooth_cross : aucun essai liste, fiche E-wall_diag_smooth_cross.md inchangee (LOGIQUE SEULEMENT d'ARWEN-1035)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

FAIT
- TACHE 1 wall_fine_hand REJOUE (log Saved_Tests\Logs\scenario_wall_fine_hand.log) : 10 fondations posees puis 10 `finished Palisade` (-14950,-5450 -> -14050,-4550), `Build report` lu, `Camera: focus (-14500,-5000)`. Largeur MESUREE des fondations = 100 cm : `FindSpot ... body (-15000,-5500)-(-14900,-5400)` = carre 100 x 100 cm (pas SmoothDiagonal 0, donc non tourne), pas de 100 en x et en y (141 cm le long de la diagonale). Prix 1-2 bois par piece (10 pieces = 13 bois). PNG ouvert : une diagonale continue de ~11 blocs bleus sur socle gris, sud-ouest -> nord-est, le Paysan batisseur bleu a la derniere piece, un bloc gris plus haut (MainCentre ?) ; pas de trou ; je ne distingue pas une fondation nue d'une piece finie sur ce PNG (compte fait par le journal). Distance du Paysan #14 au but : n'existe pas dans ce scenario (c'est wall_fine_block : 233,5 cm, CELEBORN-1035).
- TACHE 2 (geste reel, deux glissers) : PAS FINIE. Acquis : le glisser reel (clic, vraies touches A puis D, hol.Mouse.Drag 0.36 0.60 -> 0.60 0.28, 90 images, SmoothDiagonal 1 explicite) pose `Placement: Palisade wall line (-13751,-5668) to (-12558,-4454)` = 13 pieces yaw 45, x - y = -8083 ; le mode pose FINIT apres un glisser (`Placement: ended`, `Selection: none`) : le 2e glisser exige de reselectionner le Paysan puis A, D. Le scenario wall_diag_smooth_cross_drag.txt (2 glissers, camera du 2e a (-12257,-2736), Paysan IA au milieu (-12343,-4673) -> (-12767,-4249), releves a 1,5 s et 6 s) est ecrit mais JAMAIS JOUE jusqu'au bout : run 1 timeout (2e glisser sans mode pose, corrige), run 2 refuse par le preflight statique (`ClickUnit` 40 images apres Camera.Focus, max 10 : mettre `frames 8` avant le clic). Pas de crossed= releve, pas de PNG, fiche E non remplacee.

RESTE
- Prochain agent : dans wall_diag_smooth_cross_drag.txt, ramener `frames 40` a `frames 8` avant `hol.Select.ClickUnit -1` (L36-37), relancer preflight (le json/look sont des copies de wall_diag_smooth_cross), lire `Units report` a 1,5 s et 6 s ; la ligne mesuree est x - y = -8083 (la sonde hol.Wall.DiagonalProbe doit prendre l'offset -8100, pas -9500). Si le Paysan est du cote x - y < -8100 a 1,5 s : fente. Puis ecrire Retours\E-wall_diag_smooth_cross.md.
- ALERTE : le 1er glisser du run 2 (preflight a continue malgre FAIL statique, 11:25) a pose (-13751,-4571)->(-12558,-3357) au lieu de (-13751,-5668)->(-12558,-4454) du run 1 : meme geste, sol d'appui different de 1097 cm en y (camera decalee / defilement ?) : le calcul d'alignement du 2e glisser n'est donc pas reproductible, a elucider d'abord.

NON VÉRIFIÉ: alignement du 2e glisser sur l'arrivee du 1er (calcul de camera non joue) ; que ClickUnit -1 reselectionne le Paysan au 2e tour ; le milieu de la ligne (-12555,-4461) est un calcul.
PROCESSUS_DETACHES: voir stray_processes.ps1 -Stop lance en dernier geste (aucun attendu)
ANOMALIES_PROCESSUS: 2 runs fenetres masquees ; play.ps1 -Hidden du probe wall_diag_smooth_cross_probe : timeout a `waitlog Starting hero of slot 0 spawned at` (300 s perdues), cause non cherchee (preflight/check.ps1 sur le meme debut passe) ; le probe a ete supprime
GIT_STATUS_PRINCIPALE: inchangee hors docs voulus : oui (EtapeDefini.md, Auto_Journey_File.md, ce rapport)
