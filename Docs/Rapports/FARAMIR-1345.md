# FARAMIR-1345 (aube-1520, sans C++ : scenario .txt/.json/.look seulement)
APPELS_DECLARES: ~36 (arret a 14:17)
HEURE_DEBUT/HEURE_FIN: 13:50 / 14:15
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun build demande)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: 28f0eac51 (scenario rampart_blessed, PNG : palissades hors champ) ; assertit l'effet : non (scenario d'essai, le journal prouve le sort : "Blessed Rampart put down by slot 0, Honor now 60")   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (28f0eac51 rouge, a8c32fcb5 correctif camera), dernier 14:14, merge_main_fait: non
TESTS: preflight rampart_blessed 13:55 : 1 FAIL (fichiers non commites, regle par le commit), le reste OK ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: rampart_blessed : preflight 1re passe OK (clic FactionBox1 + clic sol, jauge 100->60, recharge 60 s) ; PNG before/after OUVERTS : palissades absentes (camera sur le centre) ; correctif camera NON rejoue (preflight en file d'editeur, 7 editeurs, non fini a 14:12) ; LOGIQUE SEULEMENT, pas de fiche E-.
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE: scenario + .look + .json commites ; reste : rejouer le preflight (powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\preflight.ps1 rampart_blessed -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir), ouvrir les 3 PNG (palissades visibles ?), ecrire Retours\E-rampart_blessed.md, gate Essay -Root Faramir -Essay rampart_blessed, puis play.ps1 rampart_blessed -Root ... L'effet du sort n'a aucun halo (non code).
NON VERIFIE: camera corrigee non rejouee ; palissades visibles non vues ; un preflight lance dans mon appel (id bate2n8x1) peut encore tourner et ecraser les PNG.
PROCESSUS_DETACHES: aucun (stray_processes 14:12)
ANOMALIES_PROCESSUS: premier sed sans effet (CRLF), correctif commite avec 1 commit vide refuse ; preflight bloque >15 min par la file d'editeurs.
GIT_STATUS_PRINCIPALE: non verifie
