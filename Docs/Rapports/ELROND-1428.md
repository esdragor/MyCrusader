# ELROND-1428 (gate_test complet pour prouver le correctif Check 7e5dcc999), worktree Elrond, branche recette-1630

APPELS_DECLARES: 14 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 14:29:43 / 14:54 (arret dur 14:56)
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun C++, aucun build)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: sans objet (rouge 1a624536f et correctif 7e5dcc999 de ELROND-1357, aucun code neuf ici ; assertit l'effet : oui)   TEST_ROUGE_SEPARE: oui (1357)
COMMITS: 0, merge_main_fait: sans objet (aucun commit ; Tools/AutoJourney de recette-1630 ne differe de main que par les 3 fichiers de 1357, a59489948 est ancetre)
TESTS: gate_test COMPLET lance 14:30:13 (PID 37680, sortie Docs\Rapports\0-GATE-ELROND-1428.txt) ; arrete par moi a 14:53:44 (t=1396 s) faute de temps, SANS synthese : 37 PASS, 0 FAIL au dernier cas atteint (merge: Docs\Autre.md modifie dans la copie principale -> FAIL (hors docs), cas L14-6 du groupe report/merge). Le cas ELROND-1357 (Check $false avec accolades) est en tete de sortie : PASS. Aucune ligne FAIL. Bilan final => N PASS, N FAIL : NON OBTENU. TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT gate_test complet lance des 14:30 en detache, sortie dans Docs\Rapports ; verifie avant (regle 9b) : Tools/AutoJourney de recette-1630 vs main = seulement les 3 fichiers de 1357 ; a59489948 (L32-4 F8Repo) est dans la branche.
- FAIT 37 cas PASS, 0 FAIL en 1396 s : le correctif Check n'a produit aucune exception ni FAIL parasite sur ~23 min de cas.
- RESTE : le gate_test complet dure plus de 23 min (1396 s pour 37 cas, ~38 s par cas ; ELROND-1357 avait mesure 900 s pour 44 lignes sur une machine moins chargee) : il ne tient pas dans un agent de 27 min. Le lancer detache SANS agent (session principale ou integrateur, `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Elrond\Tools\AutoJourney\gate_test.ps1 > sortie.txt`, lire la FIN du fichier) ou le decouper. Integrer recette-1630.
- Note : la duree croissante (cas "launch" 50-90 s chacun) merite un diagnostic separe (machine chargee par les autres agents de la vague ?) ; non investigue.
NON VERIFIE: synthese finale (cas restants non atteints) ; non-regression des cas apres "merge: Docs\Autre.md".
PROCESSUS_DETACHES: aucun (arbre de PID 37680 tue par taskkill /T ; stray_processes.ps1 -Stop : "aucun processus detache")
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: docs seulement (OutilsEtProcessus.md, Auto_Journey_File.md, EtapeDefini.md regeneres, ce rapport, 0-GATE-ELROND-1428.txt) : oui
