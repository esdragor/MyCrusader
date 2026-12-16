# CELEBORN-1445 : prio:45 drain de vie du Nécromancien : ARRÊT (liaison C++ manquante, brief_commun 3f)

Impact joueur : aucun changement en jeu ; le Nécromancien ne vole toujours pas de PV, faute d'une liaison script -> PV d'unité.

APPELS_DECLARES: 15 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 14:47:03 / 14:50 (arrêt dur 15:16 non atteint ; tâche 2 non prise, voir FAIT / RESTE)
PREMIER_BUILD: sans C++   BUILD: NON COMPILÉ (aucun code)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun (aucun test écrit : un test de l'EFFET, PV de la cible qui baissent et PV du Nécromancien qui montent, ne s'écrit pas sans la liaison) + assertit l'effet : non   TEST_ROUGE_SEPARE: non (raison : arrêt par la chaîne d'appel, rien à commiter)
COMMITS: 0, merge_main_fait: non (branche neuve `necro-drain-1445` créée depuis le tip de `forum-tire-vide-1330` d66cb4cd1, vide)
TESTS: aucun lancé ; TESTS_TAUTOLOGIQUES: 0
TESTS_SCRIPT_AJOUTES: 0
BUILDS_DEMANDES: 1 (lot C++ des deux liaisons ci-dessous)
TYPES_A_EXPOSER:
  - `UHOLUnitScriptLibrary::GetUnitHealth(const UObject* World, int32 UnitId, float& OutHealth, float& OutMaxHealth) -> bool` (lit `FHOLUnitStateFragment::CurrentHealth` et `HOLCombat::GetMaxHealth`, comme `UHOLUnitSubsystem::WoundUnits`, `HOLUnitSubsystem.cpp:1613`).
  - `UHOLUnitScriptLibrary::DrainUnitHealth(const UObject* World, int32 FromUnitId, int32 ToUnitId, float Amount) -> float` : retire au plus `Amount` PV à la cible (jamais plus que ses PV), les rend au receveur (jamais au-delà de son maximum), renvoie les PV réellement volés ; la mort de la cible passe par le chemin normal (cadavre, `TakeDeath`) ; serveur et solo seulement. Test C++ rouge d'abord (D838) : `HeroesOfLiberty.Script.UnitDrainHealth`.
  Fichiers : `Source\HeroesOfLiberty\Simulation\HOLUnitScriptLibrary.h/.cpp` (premier .cpp de la chaîne : `HOLUnitScriptLibrary.cpp`, qui n'a que lieu, vivant, ennemis proches, portée, propriétaire, type, oisif, morts, `SpawnUnitFor`).
QUESTIONS: `C:\Users\baudo\Documents\MyCrusader\Retours\Q-necro-drain-1445.md` ([À RÉPONDRE], options A passif / B troisième effet du lancer X / C capacité à part, recommandation B, défaut codé B : `hol.Necro.DrainMode 1`, `hol.Necro.DrainHpPerSec 2`, `hol.Necro.DrainMaxTargets 5`) ; RETRAIT_CAPACITE: aucune
CHAÎNE D'APPEL (3f) : `HOLRpcPlayer.as:1410 CastNecroCurseNow` -> `HOLNecroCurse::CastCurse/CastCurseAt` -> `UHOLUnitSubsystem::CastNecroCurse(At)` (C++) ; côté script, `HOLUnitScript::` n'a aucune fonction de PV ; les PV vivent dans le fragment Mass `FHOLUnitStateFragment::CurrentHealth`, écrit seulement par `HOLCombatProcessor.cpp` et `HOLUnitSubsystem.cpp`.
FAIT / RESTE:
  - Fait : branche `necro-drain-1445` ; fiche Q ; suivi (`Necromancien.md` : ligne Avancement, ligne prio:45 réécrite « BLOQUÉ », entrée de Journal ; `EtapeDefini.md` et `Auto_Journey_File.md` régénérés par edit_line).
  - Reste (après le lot C++, un build) : test script rouge dans un nouveau `Script\Tests\HOLNecroDrain_Test.as` (une cible à portée perd N PV, le Nécromancien en gagne N, bornes : cible à 1 PV, Nécromancien plein, 5 cibles au plus) en commit seul ; puis correctif dans `Script\Units\HOLNecroCurse.as` (règle pure `HOLNecroDrain`, appelée par `CastNecroCurseNow`, `HOLRpcPlayer.as:1410`) avec les trois cvar `hol.Necro.*` ; ligne `Placeholders.txt` seulement si une icône ou un son provisoire est ajouté (aucun ici).
  - Tâche 2 non prise : les deux lignes `[ ]` de la file pour Celeborn (prio:142 et prio:143, `melee_stuck`) sont du C++ et hors énoncé ; l'énoncé ne nommait que prio:45.
NON VÉRIFIÉ: aucune exécution ; le choix de B comme défaut et les chiffres (2 PV/s, 5 cibles, Nécromancien à 70 PV d'après `UnitTypes.csv`) sont des propositions, non jouées ; l'absence de toute autre liaison de PV (Blueprint, autre bibliothèque) est établie par grep sur `Source\HeroesOfLiberty` et `Script`, pas par exécution.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn
ANOMALIES_PROCESSUS: aucune ; `IN_USE.txt` du worktree non modifié (dit « libre : CELEBORN-1320 », aucun code écrit dans le worktree).
DIAGNOSTICS_AS: 0 erreur (aucun fichier script touché)
GIT_STATUS_PRINCIPALE: non inchangé hors docs voulus : `Necromancien.md`, `EtapeDefini.md`, `Auto_Journey_File.md` (mes éditions par edit_line) ; `Auto_Journey_Jour.md` et `Placeholders.txt` étaient déjà modifiés avant moi ; reste = Docs\Rapports et Retours.
