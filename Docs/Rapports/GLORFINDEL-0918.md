# GLORFINDEL-0918 (2026-12-10, wallslots-1520, sans build, aucun commit)

APPELS_DECLARES: 27 (arret a 45 vus ; arret volontaire : les deux taches sont du C++, regle 3f de brief_commun.md)
HEURE_DEBUT/HEURE_FIN: 09:19:55 / 09:22:20 (Get-Date PowerShell ; l'arret dur etait 09:49)
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun code)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun (pas de code) + assertit l'effet : non   TEST_ROUGE_SEPARE: non (rien a separer : aucun commit)
COMMITS: 0, merge_main_fait: non (worktree Glorfindel = tip de main 2fca7fe00)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun. p221 impossible sans C++ (voir FAIT / RESTE). Pas de preflight, pas de PNG.
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- p221 (essai Maj + clic droit sur un allie) : chaine d'appel suivie jusqu'au premier .cpp. Maj n'est lu pour OrderAt que par `bSelectAddHeld`, pose par l'action Enhanced Input SelectAdd (`HOLPlayerController.cpp:850` -> `HandleSelectAdd` :5562). `hol.Select.RightClickGround X Y` (:280, `ScriptRightClickAt` :5497) n'a pas d'argument shift, et aucune commande `hol.*` ne tient Maj (`hol.UI.Key` est de l'UI, `HOLUIKey.cpp`). Un essai « geste reel » ne peut donc pas tenir Maj sans C++.
  LOT C++ (liaison a exposer au script) : argument optionnel `shift` de `hol.Select.RightClickGround` (`bSelectAddHeld = true` autour de `HandleOrder()` + `HandleOrderCompleted()`, valeur remise apres, modele `hol.Select.AttackMove ... [shift]` :302). Ensuite, scenario `follow_shift_ally` sur le modele de `follow_short.txt` (4 Hommes d'armes, Paysan allie, `hol.Follow.OwnUnits 1`) : clic droit normal sur le Paysan = suivi ("FollowBridge: follow started"), Maj + clic droit = ordre Move en file, pas de ligne "follow started", file precedente gardee ; PNG a lire avec le .look.
- p219 (patrouille, script d'abord) : la partie script existe deja (`Script\Orders\HOLPatrolRules.as` + `HOLPatrolOrders.as`, bdb2a6211 : Begin / Step / EndPatrols, 3 tests dans `HOLPatrolOrders_Test.as`). Ce qui manque est tout en C++ : aucun symbole « Patrol » dans `Source\`. Lot C++ : (1) classe `UHOLPatrolBridge` (jumelle de `Source\HeroesOfLiberty\Player\HOLFollowBridge.h/.cpp` : `NativeStep`, `NativeManualOrder`) ; (2) case F de la grille (`HOLCommandGrid.h/.cpp`, a cote de `AttackMoveCell = 4`, puis clic gauche au sol comme `hol.Select.AttackMove`) ; (3) appel `NativeManualOrder` de la patrouille aux ~25 sites ou `HOLPlayerController.cpp` appelle deja `UHOLFollowBridge::NativeManualOrder` (l. 1463, 3174-3446, 3690-3851, 4783-4810, 5217) ; (4) `NativeStep` dans le Tick (l. 2223). Puis en script : `Script\Orders\HOLPatrolBridge.as` (jumelle de `HOLFollowBridge.as`, Holder de `FHOLPatrolBook`) et un scenario `patrol_f`. Un jumeau script sans le pont C++ ne serait pas testable (aucune entree) : non livre.
- p217 : revue sans action, rien fait.
- Suivi : `## Avancement`/`## Tâches` (lignes prio:221 et prio:219) et `## Journal` de `Docs\GDD\Systemes\07_UnitesCombatEtControle\ControleEtOrdres.md` mis a jour par `edit_line.ps1` ; `Auto_Journey_File.md` / `EtapeDefini.md` regeneres (make_tracking).
- TYPES_A_EXPOSER: UHOLPatrolBridge (classe de base C++ pour HOLPatrolBridge.as) ; argument `shift` de hol.Select.RightClickGround. BUILDS_DEMANDES: 1 (lot C++ groupe p221 + p219, a lancer par la session principale). TESTS_SCRIPT_AJOUTES: 0.
NON VERIFIE: les numeros de ligne de `HOLPlayerController.cpp` viennent d'un Grep sur le tip de wallslots-1520 ; le nombre de sites `NativeManualOrder` (~25) n'a pas ete recompte ligne a ligne ; aucune verification que `bSelectAddHeld` seul suffit au chemin clic allie de OrderAt (d96ecd31 garde par `!bShift`, lu dans la ligne prio:218, pas dans le code).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel
ANOMALIES_PROCESSUS: aucune ; `Get-Date` a avance de ~2 min seulement sur ~27 appels.
GIT_STATUS_PRINCIPALE: modifie hors docs voulus : non (seuls ControleEtOrdres.md, Auto_Journey_File.md, EtapeDefini.md bougent pour moi ; le reste du statut etait deja modifie avant la seance)
