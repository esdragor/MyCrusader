# ELROND-1915 : CAUSE partiellement vue, correctif NON prouve (deploy vert au calme, rouge sous charge)

Tache : prio:320 diagnostic elrond-v5-1515 (deploiement jamais vert, after_commit non lance). Worktree HeroesOfLiberty-Elrond, branche elrond-v4-1910 (depuis elrond-v3-1800, qui contient les 2 commits utiles de elrond-v5-1515 : 6ff9d5f5d, 1b77720bf).

CAUSE (une ligne) : le scenario deploy reussit au calme (4 runs verts de 90 a 101 s, 19:13 a 19:25) mais sous charge CPU (16 boucles actives) la camera derive apres `hol.Camera.TestCursor off` (focus Y -2627, -2702, -2886 en 6 images au lieu de 1500, ~3570 cm/s vers la gauche) et le clic 0.5 0.5 ne touche plus le Mangonneau (timeout step 29/31). Cause de la derive NON PROUVEE : hypothese = "off" est une chaine non vide, donc bScriptedCursor reste vrai (HOLPlayerController.cpp:1034) et contourne bEdgeScroll=False des outils de test, puis GetCursorFraction (L1017-1027) lit le curseur reel ; mais `TestCursor ""` n'a PAS gueri le run charge (diag6, step 29).
Sortie complete : Docs\Rapports\ELROND-1915-diag.txt (+ diag2..diag6 : sorties de play.ps1 ; le journal du jeu du run charge diag5 est Saved\Logs\HeroesOfLiberty.log du worktree a 18.29 UTC, ecrase par diag6).
Sans C++ prouve par la chaine : deploy.txt -> hol.Camera.TestCursor (CVarTestCursor, HOLPlayerController.cpp:145) -> GetEdgeScroll L1029 -> AHOLRTSCamera::Pan (HOLRTSCamera.cpp:44) ; si la derive vient de IsForegroundWindow / GetMousePosition ou de bScriptedCursor = !IsEmpty() (L1034, devrait aussi traiter "off"), le correctif vit dans HOLPlayerController.cpp = C++.
Hypotheses ecartees par run (instrumentation hol.Camera.Report avant le clic) : camera au calme juste (focus -13373..-13400, 1523..1553) ; delai spawn -> clic de 50 ms a 450 ms : selection OK (le Mangonneau existe) ; dt / vitesse de pan : Pan est proportionnel a DeltaSeconds, 3 runs concordent ; diff main depuis 1b77720bf : rien qui touche la selection ou le clic.

APPELS_DECLARES: ~41 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 19:11 / 19:39
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (sans C++)   LAUNCHCHECK_DEBUT: vide (Get-StaleBinaryProblem vide a 19:13)
TEST_ROUGE: 7276ebd94 + assertit l'effet : non (assertit le texte du scenario : 0 ligne `TestCursor off`) + vu a 19:34 : deploy_timing_test FAIL (1), 17 lignes TestCursor off   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (7276ebd94 test, 627fde034 scenario + regex du test), dernier a 19:38, merge_main_fait: non (branche issue d'elrond-v3-1800 qui a deja fusionne main)
TESTS: deploy_timing_test.ps1 PASS apres correctif ; `play.ps1 deploy -Hidden` : VERT 4/4 au calme (19:13, 19:15, 19:18, 19:21), ROUGE 2/2 sous charge 16 boucles (19:26 step 31, 19:34 step 29 avec le correctif) ; quick_check / after_commit : NON LANCES. TESTS_TAUTOLOGIQUES: 1 (le test teste le texte du scenario, pas le comportement du jeu : il ne garde que la forme)
ESSAIS: aucun liste (pas de preflight)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : reproduction a volonte (16 boucles actives pendant play.ps1 deploy -Hidden) ; mesure de la derive de camera sous charge ; 4 hypotheses ecartees ; test + correctif de forme.
- RESTE (agent suivant) : rejouer sous la meme charge avec `hol.Camera.Report` AVANT le clic ET une 2e fois apres `wait 1` (l'instrumentation a ete retiree du scenario : l'insertion avant le clic a rate, le motif `frames 2 / hol.Mouse.Click 0.5 0.5 / waitlog Selection: Mangonel` apparait 2 fois) ; ajouter une ligne UE_LOG dans GetEdgeScroll (C++, lot groupe) qui nomme IsForegroundWindow, la fraction du curseur reel et bScriptedCursor quand le pan n'est pas nul ; si confirme : corriger `bScriptedCursor` L1034 (traiter "off" comme vide) = C++, TYPES_A_EXPOSER: aucun, lot C++ de la seance. En attendant, le scenario deploy est a juger sur machine calme ; un after_commit sous charge peut le rendre rouge a tort.
NON VERIFIE: la cause de la derive ; l'effet de `TestCursor ""` hors charge (vert, mais vert aussi avec "off") ; que la charge de 16 boucles reproduise celle du 15:35/15:45 (editeurs en file) ; les PNG du scenario (non ouverts) ; after_commit.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond (stray_processes.ps1 sans -Stop ; les 16 boucles de charge ont ete arretees par PID)
ANOMALIES_PROCESSUS: Edit multi-lignes / premier Edit apres le 6e appel (lecture de 9 appels avant le premier Edit : brief + sujets) ; sortie de 400 lignes d'un `Get-ChildItem` trop large au 6e appel ; un UnrealEditor (PID 8992) tourne a 19:37, pas le mien.
GIT_STATUS_PRINCIPALE: docs seuls modifies (Auto_Journey_File.md, Auto_Journey_Jour.md, Domaines_pris.md, GDD, Sujets/OutilsEtProcessus.md, EtapeDefini.md : autres sessions) : oui
DIAGNOSTICS_AS: sans Angelscript
EDITS_REFUSES: 0
