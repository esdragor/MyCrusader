# ARWEN-0950 (2026-12-19, worktree Arwen, branche arwen-stray-0950, sans C++)

APPELS_DECLARES: ~32 (arret a 45 vus ; arret dur 10:53)
HEURE_DEBUT/HEURE_FIN: 09:55 / 10:02
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun C++ ; chaine d'appel = stray_processes.ps1 et son test, aucun .cpp)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: 59633c119 (stray_processes_test.ps1, vu a 09:57 : 3 verifications ROUGES sur 32, publish.ps1, son fils, package.ps1) + assertit l'effet : oui (le processus factice est encore vivant apres -Stop)   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (59633c119 test, 22b23f593 correctif), dernier a 09:59, merge_main_fait: non (branche creee depuis main 33a7998c8 ; main est a 05a201ede, docs seules ; DLL Arwen perimee, pas de fusion)
TESTS: stray_processes_test.ps1 : ROUGE (3) a 09:57 puis VERT a 09:59 (code 0) ; TESTS_TAUTOLOGIQUES: 0 (les processus factices sont tues ou epargnes par le vrai script lance en sous-processus)
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- TACHE 1 (prio:40, D1084) FAITE : git log --all --grep integ-199 = ba0f48621 (merge escarmouche-1400 dans integ-199, 2026-12-15 17:19) + REPONSES-0933. ba0f486 = tip de la branche integ-199, jamais dans main, MAIS ses deux parents 0ee18ae6 et e46c3b1dd (escarmouche-1400) sont dans main, et escarmouche-1400 est entree par df0c65fb1 (integ-200, 2026-12-16 10:15, dans main). Ligne integ-199 de Auto_Journey_Jour.md l.149 corrigee (sha garde + explication), pas archivee ; resultat au Journal de OutilsEtProcessus.md. La phrase « doute » de l'en-tete l.148 de Auto_Journey_Jour.md n'a pas ete touchee (a la session principale).
- TACHE 2 FAITE : cause = 0a-JOUR-0935 a lance stray_processes.ps1 -Stop avec Root = copie principale ; Tools\Package\publish.ps1 (Root dans la ligne de commande) n'etait pas dans Test-BuildProc, donc type Script, arrete. RunUAT / AutomationTool / build.ps1 etaient deja epargnes. Correctif : motif Tools[\\/]Package[\\/]*.ps1 dans Test-BuildProc (type Build : le processus et tous ses fils sont epargnes). Test : 5 verifications neuves (publish.ps1, son fils, package.ps1, RunUAT, fils de RunUAT).
- Ligne de file ajoutee : prio:41 wt:Arwen (OutilsEtProcessus.md), a fusionner : arwen-stray-0950 dans main par l'integration.
- TACHE 3 NON FAITE (rien de faisable sans C++) : prio:130 est dans main (arwen-lot-cpp-1940) mais Implemented reste False faute de type Academy dans BuildingTypes.csv (decision de contenu, non tranchee) ; prio:131 et prio:24 = C++. Journal ecrit dans 11_Technologies.md.
NON VERIFIE: stray_processes.ps1 jamais lance avec -Stop sur de vrais processus (seulement par le test, avec des cmd.exe factices) ; le correctif ne couvre que Tools\Package, pas d'autre outil d'une autre session hors build (ex. un play.ps1 -NoWait, un script de mesure d'un autre agent partageant le Root) ; pas de quick_check ni gate_test lances.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Arwen (liste sans -Stop, aucun processus lance par moi hors du test)
ANOMALIES_PROCESSUS: edits des docs via edit_line.ps1 dans Auto_Journey_Jour.md (fichier Auto_Journey*.md normalement reserve a la session principale, mais la tache de l'enonce l'ordonnait) ; un premier replace_text.ps1 a echoue sur des guillemets (corrige par Edit).
GIT_STATUS_PRINCIPALE: M Auto_Journey_Jour.md, M Docs/GDD/Systemes/11_Technologies.md, M Docs/Sujets/OutilsEtProcessus.md (docs voulus) ; pre-existants non touches : Docs/Rapports, .vscode, GALADRIEL2006_*.txt : oui
