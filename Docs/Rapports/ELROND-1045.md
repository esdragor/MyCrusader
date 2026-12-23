# ELROND-1045 - prio:25 croises sans ordres possibles (D89, C++ Mass) : FAIT, COMPILE, rouge VU puis vert

```
APPELS_DECLARES: ~24 (arret 11:15 non atteint ; 2e tache non prise : la ligne etait "finir" + selection, il restait 15 min)
HEURE_DEBUT/HEURE_FIN: 10:46 / 11:01
PREMIER_BUILD: 10:47 (build_wait.ps1 sur 804e80851, PASS 98 s ; le build de 10:04 avait fini a 10:29, DLL 10:29:56)   BUILD: PASS (4 builds incrementaux, tous PASS, dernier 106 s, 10:58)   LAUNCHCHECK_DEBUT: Get-StaleBinaryProblem vide a 10:47 (DLL du 10:29 a jour)
BUILDS_DEMANDES: 0 (aucun lot restant)   TESTS_SCRIPT_AJOUTES: 0   TYPES_A_EXPOSER: aucun
TEST_ROUGE 1 (ordres) : vu a 10:49 sur 804e80851 : HeroesOfLiberty.Crusade.RefusesPlayerOrders FAIL, "walk refused" 3 au lieu de 0, "hold refused" 3 au lieu de 0, "mixed selection" 4 au lieu de 1 (HOLCrusadeSubsystemTests.cpp:462/464/470)   TEST_ROUGE_SEPARE: oui
TEST_ROUGE 2 (selection) : vu a 10:56 sur 260b4dad1 : HeroesOfLiberty.Crusade.RefusesPlayerSelection FAIL, "crusaders alone cannot be selected" 3 au lieu de 0 (:537), "mixed selection keeps the population only" 4 au lieu de 1 (:541)   TEST_ROUGE_SEPARE: oui (test seul 260b4dad1, puis correctif 1d039b302)
VERT: 10:50 sur 1e8ba3234 : HeroesOfLiberty.Crusade.* 19/19 Success (RefusesPlayerOrders, BirthContingents, BirthContingentsDefeated, BirthAtRally ... verts) ; 10:58 sur 1d039b302 : Crusade + Follow + Player + Selection = 33/33 Success, 0 Fail.   TESTS_TAUTOLOGIQUES: 0 (chaine reelle : BirthContingents / RequestUnits / ServeBirthRequests, IssueMoveOrder / IssueCombatOrder, SetUnitSelection + GetSelectedUnits)
POINT_D_ENTREE_SELECTION: Source\HeroesOfLiberty\Player\HOLPlayerController.cpp:1963 AHOLPlayerController::SetUnitSelection : toutes les routes y passent (SelectAt :1315, SelectSameTypeAt :1397, SelectInBox :1434, SelectNextIdleWorker :2041, PurgeSelection :2323, SelectControlGroup :6056, SelectArmy :6090, SelectHero :6131, bibliotheque HOLControllerCommandLibrary.cpp:473 hol.Select.*). Correctif : RemoveAll(IsOutsidePopulation) en tete, avant le test IsEmpty.
COMMITS (elrond-0955, hors main, jamais pousse) : 804e80851 (rouge ordres + stub), 1e8ba3234 (correctif ordres), 260b4dad1 (rouge selection), 1d039b302 (correctif selection). merge_main_fait: non (a jour a la creation 10:03 ; aucune fusion demandee, integ par un agent INTEG).
ESSAIS: aucun (pas de preflight ni de jeu : logique seule, test d'automatisation)
QUESTIONS: aucune ; RETRAIT_CAPACITE: oui par design D89 (le joueur ne selectionne ni ne commande plus les croises, branche elrond-0955, pas de cvar : le jeu l'exige)
FAIT / RESTE:
 FAIT : ordres refuses (HOLCommandSubsystem.cpp, DropCrusaders) puis selection refusee (SetUnitSelection), rouge vu / vert vu des deux.
 RESTE : fusion de elrond-0955 dans main par un agent INTEG (puis build groupe) ; machine_free.ps1 non lance (build incremental fait quand meme : file vide, 29 Go libres).
NON VERIFIE: garnison par un vrai batiment (IssueGarrisonOrder filtre mais test sans batiment) ; IssueGatherOrder / IssueDropOffOrder / IssueRageOrder / IssueUngarrison* non filtres (un croise ne recolte pas, a confirmer) ; selection au clic reel dans le jeu (aucun scenario play.ps1 lance) ; suite complete des tests (seulement Crusade + Follow + Player + Selection, 33 tests).
PROCESSUS_DETACHES: stray_processes non lance (consigne CHEF-V1-1000 : pas de -Stop) ; aucun process lance par moi encore vivant (builds et tests ont fini en appel bloquant).
GIT_STATUS_PRINCIPALE: docs seules (AppelDeCroisade.md : ligne prio:25 cochee, 1 ligne de Journal, via edit_line.ps1) : oui
DIAGNOSTICS_AS: sans Angelscript (0 erreur)
EDITS_REFUSES: 0
```
