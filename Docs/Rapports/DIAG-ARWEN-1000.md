# DIAG-ARWEN-1000 : GridCell.NameInStatusZone (pas une regression) et net 2 clients (cause non vue, instrumentation livree)

Impact joueur : aucun changement de jeu. (1) Le rouge `GridCell.NameInStatusZone` n'est pas venu de haldir-v6-0800 : « Improved Alarm Bell » deborde de la case W en anglais depuis toujours, le test l'a seulement rendu visible. (2) `net 2 clients` : 5 passages sur 5 sans rouge, cause du rouge unique non vue ; une ligne de diagnostic et la copie des journaux de chaque passage sont en place pour le prochain rouge.

CAUSE: (1) pas de regression, a poser a la reponse de Retours\Q-haldir-0900-alarm-bell-w.md. (2) non vue (voir hypothese, non prouvee).

## 1. GridCell.NameInStatusZone : deja rouge avant c2ed2d631 ?

- Le test n'existait pas avant `601c79948` (HALDIR-0900, 2026-12-23 09:16) : message du commit « known red », « Red seen at 09:04 (3143/3145) », ligne ajoutee a `Tools\Tests\known_reds.txt` dans le meme commit. Il a ete ecrit rouge pour un cas deja la (nom anglais « Improved Alarm Bell » 2 lignes a la borne 0,60, zone de 1 ligne : statut sur 2 lignes D889 + bande de touche 20 px).
- Diff `c2ed2d631..HEAD` du code UI (`git diff c2ed2d631 HEAD -- Source/HeroesOfLibertyUI`) : HOLGridCell.cpp/.h (mesure par unite de coupure, HALDIR-0805), HOLGameScreen.cpp / HOLScriptScreen.cpp (2 lignes, bouton LastBulwark), le fichier de test. Aucun changement de Content ni de Config.
- Pour un nom latin la mesure est identique : `SplitNameBreakUnits` rend un mot par unite, `AfterSpace` vaut vrai pour tout mot apres le premier, donc l'ecart avant chaque unite est la largeur d'un espace (le premier est ignore), comme l'ancien `SpaceWidth` ; `MeasureNameWords`, `CountNameLines`, `ComputeNameLineFit` (ecarts mis a l'echelle comme avant), `GetNameLineCount` et `FitNameToWidth` rendent les memes nombres. Les regles de zone (`RefreshNameZone`, `GetNameZoneLines`, statut 2 lignes) ne sont pas dans le diff.
- Conclusion : ce n'est pas une regression de haldir-v6-0800 ; pas de test rouge ni de correctif (regle 17 : trancher la mise en page est la question `Q-haldir-0900-alarm-bell-w.md`, defaut code = aucune correction, rouge connu).

## 2. net 2 clients : 5 rejeux

Le rouge d'INTEG-0935 (`Docs\INTEG0935_qc2.txt`) : `client 1 et client 2 : the 10 units where the server has them (10 seen, at most 172 cm off)` (seuil 100). Le controle (`quick_check.ps1` section « army ») compare le DERNIER `Units where` du client (un seul, pris apres `wait 18` + signal croise + `wait 1`, hol.Units.Where) au DERNIER rapport du serveur qui contient les 10 identifiants, c'est-a-dire un rapport de la fin du match (le serveur en ecrit un toutes les 5 s, ligne 453). Les deux clients ont le meme ecart (172) : c'est le meme rapport serveur et les memes soldats.

Passages (`quick_check -Parts net`, `-Hidden` par defaut) : voir ligne RUNS en fin de fichier. Passage 3 mesure (journaux copies dans `Saved_Tests\DIAG-ARWEN-1000\102300-*`) : rapport client a 19:57 (UTC), les soldats du serveur sont `Moving` jusqu'a 19:42, tous a moins de 20 cm de la position du client des 19:47 et jusqu'au dernier rapport serveur (22:47) ; marge entre l'arret des soldats et le rapport client : 10 a 15 s, ecart final 7 cm.

HYPOTHESE (non prouvee, aucun passage rouge vu) : le rouge vient d'une marge plus courte quand la machine est chargee (INTEG-0935 : 3 passages de quick_check en meme temps que d'autres agents ; ici le passage 2 a attendu 378 s un editeur libre) : le client prend son rapport avant que les 5 soldats de la marche aient fini de se placer, et on le compare a la position FINALE du serveur (172 cm = distance restant a un soldat). Rien au journal ne le montre : pas de correctif (brief 3g : CAUSE non vue, seule l'instrumentation est livree). Si le prochain rouge montre `last two identical` / ecart a un rapport serveur proche, le correctif de test serait de comparer au rapport serveur le plus proche dans le temps du rapport client, ou d'attendre l'arret des soldats avant `hol.Units.Where` (un waitlog, pas une attente fixe).

Instrumentation (commits `feda8607f`, `857895e66`, `Tools\Tests\quick_check.ps1`) : une ligne `net army diag (client N)` a chaque passage (nombre de rapports client, 83 rapports serveur, ecart max a chaque rapport serveur, ecart par unite) et la copie du journal serveur et client de chaque passage dans `Saved_Tests\DIAG-ARWEN-1000\<HHmmss>-quick_net_*.log`. DEFAUT CONNU de la ligne : la liste « ecart a chaque rapport serveur » imprime la meme valeur (15694) pour tous les rapports : l'ecart max y est faux (les copies de journaux, elles, sont bonnes et la serie correcte est dans `DIAG-ARWEN-1000_series.ps1` du bac a sable) ; a corriger au prochain passage si la ligne doit servir (cause non cherchee faute d'appels).

APPELS_DECLARES: ~44 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 09:54 / voir fin (arret dur 10:53)
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun C++ ; machine_free.ps1 : FREE a 09:55, aucun build necessaire)   LAUNCHCHECK_DEBUT: vide (Get-StaleBinaryProblem 09:55, binaire a jour)
TEST_ROUGE: sans objet (aucun correctif : pas de regression en (1), cause non vue en (2))   TEST_ROUGE_SEPARE: non (aucun correctif)
TEST_ROUGE_VU: non (aucun test neuf ; aucun correctif livre)
COMMITS: 2 (feda8607f, 857895e66, branche arwen-diag-1000, outil de test seulement), dernier a 10:08, merge_main_fait: non (sans C++ : regle 3p ; pas de fusion dans main)
TESTS: `quick_check -Parts net` : passage 1 PASS (357 s), passage 2 PASS (net 2 clients PASS, run fini 10:15, 13 min dont 378 s d'attente d'editeur), passage 3 PASS (10:24) ; passage 4 PASS (10:31), passage 5 PASS (10:38) : 5 PASS / 5 (net 2 clients PASS a chaque fois) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune (Retours\Q-haldir-0900-alarm-bell-w.md existe deja, defaut code : aucune correction) ; RETRAIT_CAPACITE: aucune
FAIT / RESTE: (1) classement NameInStatusZone : pas de regression, preuve par diff et par l'historique du test ; (2) instrumentation livree, 5 passages sur 5 verts ; RESTE : voir un rouge avec la ligne diag pour fixer la cause, corriger la ligne diag (valeurs constantes), correctif du controle seulement ensuite.
NON VERIFIE: (1) le test NameInStatusZone n'a PAS ete execute sur le code de c2ed2d631 (aucune compilation de l'ancien HOLGridCell : equivalence par lecture du diff, pas par mesure) ; (2) la cause du rouge a 172 cm (aucun rouge rejoue), l'hypothese de charge machine ; la liste « ecart a chaque rapport » de la ligne diag est fausse ; quick_check complet non lance.
PROCESSUS_DETACHES: voir fin du fichier
ANOMALIES_PROCESSUS: le wrapper de passages (script du bac a sable) copiait les journaux de `Saved\Logs` alors qu'ils sont dans `Saved_Tests\Logs` : le passage 1 n'a pas laisse de copie ; corrige par la copie faite dans quick_check. `WaitForChanged` d'un seul appel bloquant a ete utilise pour attendre (sans boucle ni sleep) ; il passe en arriere-plan apres 180 s.
GIT_STATUS_PRINCIPALE: voir fin du fichier
DIAGNOSTICS_AS: sans Angelscript
EDITS_REFUSES: 0
RUNS: 1 PASS 357 s (09:56), 2 PASS (10:15), 3 PASS (10:24), 4 PASS (10:31), 5 PASS (10:38) : 5/5, aucun rouge rejoue, donc la cause du rouge unique reste non vue.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Arwen
GIT_STATUS_PRINCIPALE: 42 fichiers suivis modifies (docs et Retours des autres sessions, tels qu'au depart) ; ce rapport et la ligne d'Avancement de OutilsEtProcessus.md sont mes seules ecritures : oui
HEURE_FIN: 10:40
