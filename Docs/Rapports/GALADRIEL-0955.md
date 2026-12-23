# GALADRIEL-0955 : prio:331 brancher file_vs_main.ps1 (launch_agent / launch_wave / gabarit d'enonce)

Branche `galadriel-0955` (depuis main) dans `C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel`. Sans C++ (outils PowerShell). Branche prete, aucun push, aucune fusion.

APPELS_DECLARES: ~24 (arret a 45 vus ; arret dur 10:29 non atteint)
HEURE_DEBUT/HEURE_FIN: 10:01 / 10:25
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (sans objet)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: 1f46cc48e (launch_agent_test.ps1 + parametres -Prio/-QueueFile/-QueueRepo en bouchon dans launch_agent.ps1), assertit l'effet : oui (FAIL code 1, ni enonce ni ligne de tableau ; enonce contient la commande) ; vu a 10:14 : 8 FAIL / 14 cas (6 PASS = cas sans effet attendu) ; TEST_ROUGE_SEPARE: oui
TEST_ROUGE_VU: oui
COMMITS: 2, dernier 10:24 (444f73ab2), merge_main_fait: non (sans C++)
TESTS: bloc GALADRIEL-0955 de launch_agent_test.ps1 isole (mini) 14/14 apres correctif ; launch_wave_test.ps1 26/26 (dont 2 cas neufs, ordinaire et -Integration) ; TESTS_TAUTOLOGIQUES: 0 (le code 3 / la ligne REFUS viennent de la vraie chaine file_vs_main.ps1 sur un faux Auto_Journey_File.md)
ESSAIS: aucun (outil PowerShell)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT launch_agent.ps1 : `-Prio N` (+ `-QueueFile`, `-QueueRepo` pour les tests). Sans `-Cpp`, avant tout (apres le bloc ForeignSession, meme avec -NoGate, meme sur -Integration) : `file_vs_main.ps1 -SansCpp -Prio N` ; code 3 = `FAIL ... REFUS` (code 1, rien d'ecrit) ; code 2 (prio absente / file illisible) = FAIL code 2 ; ligne PERIMEE = WARN en queue de la ligne PASS. Avec `-Cpp` ou sans `-Prio` : rien ne change.
- FAIT gabarit d'enonce : la ligne 5 (TACHE) dit la commande `file_vs_main.ps1 -SansCpp -Prio N` (code 3 = REFUS, PERIMEE = deja dans main) quand `-Prio` est donne ; l'enonce reste a 8 lignes.
- FAIT launch_wave.ps1 : FLAGS `-Prio N` documente et transmis ; `-QueueFile` / `-QueueRepo` transmis ; un refus ne fait FAIL que cet agent, les autres sont prepares.
- RESTE (principale) : edition d'Auto_Journey.md (etape 0), texte propose ci-dessous. RESTE aussi : 2e tache prio:333 non commencee (temps).
- Ligne prio:331 de la file NON cochee : la partie Auto_Journey.md / chef de vague reste a faire.

TEXTE PROPOSE pour Auto_Journey.md, etape 0 (et gabarit du chef de vague) :
> ETAPE0 lance `powershell -ExecutionPolicy Bypass -File Tools\AutoJourney\file_vs_main.ps1` (sans option) avant le plan : les lignes PERIMEE (sha dans main / DANS main) sont a cocher par la principale, les CLASSE C++ / editeur ne vont pas a un agent sans C++. Le chef de vague donne a CHAQUE agent sans C++ `-Prio N` (champ FLAGS de launch_wave.ps1 ou option de launch_agent.ps1) : `launch_agent` lance `file_vs_main.ps1 -SansCpp -Prio N` et refuse (FAIL, code 3 transmis) toute ligne C++ ou editeur ; un agent C++ recoit `-Cpp` et n'est pas controle.

NON VERIFIE:
- `launch_agent_test.ps1` COMPLET non rejoue apres le correctif (il dure plus de 10 min : un essai de 600 s a ete arrete) ; seul le bloc neuf (14 cas) a ete lance isole, plus launch_wave_test 26/26. Les anciens cas ne passent pas par -Prio (defaut 0), donc risque faible mais non vu. Commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel\Tools\AutoJourney\launch_agent_test.ps1` (long).
- Aucun essai reel de `launch_agent.ps1 -Prio` sur la vraie `Auto_Journey_File.md` (la prio:331 y est classee « sans C++ » : devrait passer).
- `launch_agent_test.ps1` et `file_vs_main` ne sont pas testes sous un gate reel (-NoGate partout dans le bloc neuf, comme les autres cas ; le controle est avant le gate).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: un `launch_agent_test.ps1` complet lance en avant-plan a depasse 600 s (passe en tache de fond, arrete par moi-meme par TaskStop) ; fichiers non suivis preexistants dans le worktree (Docs/Integrate_integ-102.*, GALADRIEL0950_build*.txt) non touches.
GIT_STATUS_PRINCIPALE: docs de suivi seulement (OutilsEtProcessus.md journal + fichiers generes par make_tracking) : oui
DIAGNOSTICS_AS: sans Angelscript
EDITS_REFUSES: 0
