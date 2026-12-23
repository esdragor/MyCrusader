# ELROND-1950 : CAUSE de la derive VUE et corrigee (bEdgeScroll vrai dans le jeu cache de play.ps1) ; deploy reste ROUGE sous charge (2e cause non vue, step 29)

Tache : prio:320 suite C++ (instrumentation de GetEdgeScroll, HOLPlayerController.cpp:1041-1051). Worktree HeroesOfLiberty-Elrond, branche elrond-v4-1910 (HEAD de depart 627fde034).

CAUSE (une ligne) : `play.ps1 -Hidden` lance le jeu avec l'option bEdgeScroll VRAIE (EdgeScrollSetting 1) ; des que le scenario vide `hol.Camera.TestCursor` (bScriptedCursor 0), GetCursorFraction lit le curseur REEL du poste (IsForegroundWindow 1, fraction (0.000, 0.153)) et la camera defile vers la gauche (pan (-1, 0)) a chaque image : le Mangonneau n'est plus au centre, le clic 0.5 0.5 ne le touche pas (timeout step 31).
Ligne vue (run charge 19:11 UTC, Docs\Rapports\ELROND-1950-diag-edgescroll.txt) : `EdgeScroll: pan (-1, 0) cursor fraction (0.000, 0.153) IsForegroundWindow 1 bScriptedCursor 0 TestCursor '' EdgeScrollSetting 1` sur chaque image apres `hol.Camera.TestCursor = ""`, et `Camera: focus (-13278, -8060)` puis `(-13278, -8778)` (derive Y de 718 cm en 4 images) au lieu de Y 1500 ; clic a l'image 89.
Run charge precedent (19:01, avant le rapport de focus) : aucune ligne EdgeScroll apres le dernier `""` : le curseur reel n'etait pas au bord ce coup-la (le rouge sous charge depend de la position du curseur du poste, pas de la charge elle-meme : la charge ne fait que rendre la fenetre cachee « premier plan »).
Hypothese de 1915 corrigee : `TestCursor off` (bScriptedCursor vrai) ou `""` ne change rien a la cause ; le commit 627fde034 (`""`) n'est pas a annuler : avec l'option eteinte, `""` est le bon etat (avec `off`, bScriptedCursor contournerait l'option eteinte, L1035-1036).

APPELS_DECLARES: ~45 (arret a 45 ou 20:37)
HEURE_DEBUT/HEURE_FIN: 19:53 / voir fin
PREMIER_BUILD: 19:54 (build_wait.ps1 : PASS en 30 s, un seul lot)   BUILD: PASS (build_wait, Saved\Logs\build_wait_result.txt)   LAUNCHCHECK_DEBUT: vide (Get-StaleBinaryProblem vide a 19:53)
TEST_ROUGE: 5c6566353 `play_hidden_test.ps1` (2 assertions) ; vu a 20:22 : `play.ps1 deploy -Hidden -DryRun` rend 0 ligne `edge scrolling off` (rouge) puis 1 apres le correctif 4c0613587 (vert) ; visible (sans -Hidden) : 0 ligne, voulu. Le rouge d'EFFET est le run charge 19:11 (deploy rouge step 31, EdgeScroll pan (-1, 0)). TEST_ROUGE_SEPARE: oui (test seul, puis correctif)
COMMITS: 3 (9dfb8f445 instrumentation C++, 5c6566353 test rouge, 4c0613587 correctif play.ps1), dernier a 20:23, merge_main_fait: non (branche issue d'elrond-v3-1800 qui a deja fusionne main)
TESTS: `play.ps1 deploy -Hidden` sous charge (16 boucles, 20:24) APRES le correctif : ROUGE step 29 (waitlog Selection: Mangonel) mais la derive est GUERIE : EdgeScrollSetting 0 dans le jeu, 0 ligne EdgeScroll de curseur reel apres le dernier `""`, GameUserSettings.ini remis a bEdgeScroll=True a la fin. Donc 2e cause, DISTINCTE, non vue : le clic 0.5 0.5 (image 72, 1 s apres l'apparition du Mangonneau a l'image 46) ne selectionne pas le Mangonneau SANS derive de camera (meme echec au run charge 19:01, avant correctif, qui n'avait deja aucune ligne EdgeScroll apres `""`) ; hol.Camera.Report n'a pas ete rejoue apres le correctif (plus de temps). Le scenario deploy reste donc rouge sous charge. play_hidden_test.ps1 complet : NON TERMINE (a depasse 5 min dans la file des editeurs, arrete) ; DryRun -Hidden : 1 ligne `edge scrolling off`, sans -Hidden : 0. TESTS_TAUTOLOGIQUES: 1 (l'assertion de play_hidden_test lit le texte du DryRun ; l'effet reel est le run charge de deploy)
ESSAIS: aucun liste (pas de preflight)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : UE_LOG dans GetEdgeScroll (n'ecrit que si le pan n'est pas nul) ; compile ; rejeu charge 16 boucles x2 : cause nommee par la ligne ; play.ps1 -Hidden ecrit bEdgeScroll=False (Set-TestEdgeScrollOff de Tools\Tests\TestSettings.ps1, comme check.ps1 / quick_check.ps1) dans Saved\Config\WindowsEditor\GameUserSettings.ini du worktree et remet le fichier d'avant dans le finally ; aucune modif de la fenetre visible de l'utilisateur ni de -NoWait.
- RESTE : decider si l'UE_LOG de GetEdgeScroll reste (une ligne par image de pan : bruyant ; a retirer ou a passer en Verbose, C++ du prochain lot) ; `-NoWait -Hidden` n'eteint pas l'option (retour immediat, pas de restauration possible) ; un jeu cache a la souris du poste dans une machine sans cursor reel n'est pas teste.
NON VERIFIE: voir bas du rapport.
PROCESSUS_DETACHES: les 2 x 16 boucles de charge etaient mes processus (arretes par PID) ; stray_processes.ps1 -Stop : voir bas
ANOMALIES_PROCESSUS: premier Edit au 6e appel ; play_hidden_test.ps1 (fait pour 20 s) a depasse 5 min dans la file des editeurs (attend un slot comme play.ps1) et a ete arrete ; un 1er run charge a manque la charge (la file d'editeur a retarde le jeu de 268 s : la charge est lancee apres « editeur libre » dans le 2e run).
GIT_STATUS_PRINCIPALE: docs seuls modifies par d'autres sessions
DIAGNOSTICS_AS: sans Angelscript
EDITS_REFUSES: 0
AFTER_COMMIT: PASS build 6 s, tests 3082/3082

PROCESSUS_DETACHES (stray_processes -Stop, 20:33): aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond
