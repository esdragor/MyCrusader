# Archive 0a-JOUR-2210 (2026-12-02 22:1x) : journée du 2026-12-01 du Jour et en-tête du Retours (texte tel quel)

Sections retirées de `Auto_Journey_Jour.md` : J1 = « Agents du 2026-12-01 » (3 renvois), J2 = « Bilan du 2026-12-01 séance 10:26 », J3 = « Bilan du 2026-12-01 séance 17:12 », J4 = « Bilan du 2026-12-01 séance 21:56 ». Les puces marquées GARDÉ dans le Jour y sont aussi recopiées (le Jour garde sa copie). Copies complètes avant : `Auto_Journey_Jour_avant_2210.md`, `Auto_Journey_Retours_avant_2210.md`.

## J1

## Agents du 2026-12-01

**Séance de 21:56 du 2026-12-01 archivée le 2026-12-02 (0a-JOUR-1715)** : puces (défaut L30-1, fin 23:55 autonome, check-list lue L32, ETAPE0-2159) et 16 lignes du tableau d'agents (ELROND-2210 à FARAMIR-2332) copiées telles quelles dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-02_1715_archive.md` (J1) ; copie complète avant : `Docs\Archive\Auto_Journey_Jour_avant_1715.md`.

**Séance de 17:12 du 2026-12-01 archivée le 2026-12-02 (0a-JOUR-1051)** : puces (défaut L30-1, fin 19:12, check-list lue L32-5, programme ETAPE0-1718, demande du `/context` à la clôture) et 24 lignes du tableau d'agents (CELEBORN-1726 à BILAN-1852, dont FUSION-147 / 148 et SYNC-1856) copiées telles quelles dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-02_1051_archive.md` (J1) ; copie complète avant : `Docs\Archive\Auto_Journey_Jour_avant_1051.md`. Les lignes de la séance de 21:56 (ELROND-2210 à FARAMIR-2332) restent dans le tableau ci-dessous.

**Séance de 10:27 du 2026-12-01 archivée le 2026-12-02 (0a-JOUR-0956)** : puces (check-list lue, fin 12:27, FUSION-145) et 17 lignes du tableau d'agents (ARWEN-1106 à BILAN-1220) copiées telles quelles dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-02_0956_archive.md` (J1) ; leurs rapports restent dans `Docs\Rapports\`.


## J2

## Bilan du 2026-12-01 séance 10:26 : archivé le 2026-12-02 (0a-JOUR-0956), restes gardés

Bilan complet (impact joueur, FUSION-145 / 146, hors intégration, charge PC, Close 12:31, version launcher, 22 lignes de « Lecons appliquees 10:26 ») : `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-02_0956_archive.md` (J2). Deux puces GARDÉES ici, à reprendre telles quelles :

- **Restes réels** : spin de mêlée (résidu #2, `SlideAlongFriends` inverse la marche après un retarget, correctif C++ `HOLSimulationProcessors.cpp:463/972/1433`, reproduit 2 FAIL sur 7 passes, passes 8-16 non jouées) ; `Retours\Q-necro-ralentissement-1106.md` (ouverte, valeur par défaut NON codée) ; le Forum templier ne produit toujours aucun ouvrier ; succès de croisade (L12) et Prêcheur non branchés ; marche des croisés vers la cible non vérifiée ni à l'écran ni par test.

- **Leçon PROPOSÉE (L33-1, NON adoptée, aucun fichier de règle touché)** : (a) démarrage : la question fin/mode (10:28) a coupé la session 19 min alors que sync et ETAPE0 n'étaient pas lancés ; lancer sync + ETAPE0 en arrière-plan dans le MÊME tour que l'`AskUserQuestion`, et contrôle mécanique : heure de lancement d'ETAPE0 <= heure de la question + 2 min (lue au Jour) ; (b) `sync_worktrees.ps1` : un worktree dont le merge de main conflite (Arwen) a bloqué la commande 10 min (cause exacte de l'attente non diagnostiquée) ; faire un `git merge-tree --write-tree` d'abord (comme `integrate.ps1 -DryRun`), sauter le worktree avec la ligne `CONFLIT` et borner chaque worktree à 120 s, avec un test dans `sync_worktrees` ; contrôle : sortie de la commande sous 3 min même avec un conflit.


## J3

## Bilan du 2026-12-01 séance 17:12 : archivé le 2026-12-02 (0a-JOUR-1051), restes gardés

Bilan complet (impact joueur, démarrage, vagues, integ-147 / 148, synchro 18:56, rouges, budget `/context` 178,6k, Phase Close, version launcher, 29 lignes de « Lecons appliquees 17:12 ») : `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-02_1051_archive.md` (J2) ; copie complète avant : `Docs\Archive\Auto_Journey_Jour_avant_1051.md`. Détail : `Docs\Rapports\BILAN-1852.md`.

- **Restes réels et lot C++ prêt (un seul build)** : `HOLFactionRules.cpp:30` Templars_Worker -> LayBrother ; `HOLArtMigrationFrozen.inl` bloc LayBrother (L98-120) ; D1003 porte (C1 `GetPercentRefundDown`, C2 `RetireBuildingsForGate` `HOLScriptRpcPlayerActor.cpp:521-538`, C3 cvar `hol.Wall.GateRefundPercent` 25 -> 50, `CELEBORN-1818.md`) ; UE_LOG par réaffectation Order.Slot (Paysan #14 sur la place de #8, `GLORFINDEL-1818.md`) ; instrumentation `BindDamageRule` (4 UE_LOG, test `LibraryIsReflected`, `HOLSpecEffects::`) ; `SecondTierOption` (griser la Fosse) et `HOLCommandGrid.h:54` « key Q » -> W. Aussi : `knight_defi` et `crusade_call` au geste réel, 15 PNG de `deploy`, `renforts_column`.

- **Leçon PROPOSÉE (L33-2, NON validée, aucun fichier de règle touché)** : suspendre les commits de docs dans main avant toute intégration en prévenant chaque agent directement, et commiter `Docs/Domaines_pris.md` avant `integrate.ps1` ; piste outil : `commit_docs.ps1 -Only` accepte `Docs/Domaines_pris.md`.


## J4

## Bilan du 2026-12-01 séance 21:56 : archivé le 2026-12-02 (0a-JOUR-1715), restes gardés

Bilan complet de BILAN-2323 (impact joueur, démarrage, vagues, integ-149 / 150, régression temporaire, synchro, rouges vus, essais, échecs, questions, budget, version launcher, Phase Close, Placeholders) et 22 lignes de « Lecons appliquees 2026-12-01 (séance 21:56, BILAN-2323) » : `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-02_1715_archive.md` (J2, J3). Quatre puces GARDÉES ici, à reprendre telles quelles (détail : `Docs\Rapports\BILAN-2323.md`) :

- **RÉGRESSION TEMPORAIRE DANS main (jamais publiée)** : entre b2ba47a3 (22:48) et le merge de templiers-1520 par integ-150 (62fb51b0, 23:04:39 ; main = 36cb1d55 à 23:14), l'IA Templiers de `main` ne pouvait pas former d'ouvriers : integ-149 a fait entrer le Frère convers (`LayBrother` = ouvrier Templiers, 683eb96f) sans la partie IA (0868356e + c712e514, `git merge-base --is-ancestor` : absents de b2ba47a3, présents dans 36cb1d55). Établi par lecture du code (DIAG-ZOMBIE-2305), **sans partie jouée**. Leçon proposée L34-1.
- **Hors main et pourquoi** : **aube-1520 dd0d9662** (`WIP NOT GREEN`, after_commit 2611/2627 : 16 échecs = `DA_Art_LuminousMonk` et bloc `HOLArtMigrationFrozen.inl` absents (10 Sites.* + MigrationKeepsEveryType), `HOLMonkTests.cpp:54`, 4 tests script obsolètes depuis D1011 ; conflits attendus sur `BuildingTypes.uasset` / `UnitTypes.uasset`) ; **legions-1520** (rouge voulu `Test_LegionsNecropolisGrid`, D1026, Tour pas jouable sans effet).
- **Restes et lot C++ (PREP-2316, un seul build, rien codé)** : agent AUBE (aube-1520, après `git merge main` + `regen_tables.ps1`) : `HOLArtMigrationFrozen.inl` bloc LuminousMonk (23 lignes), `HOLMonkTests.cpp:54` + assertions positives, `make_luminousmonk_art.py` + `.uasset` + ligne `ArtVisuals.csv`, 4 tests script (`HOLConstruction_Test.as:1238`, `HOLCommandGrid_Test.as:650-661`, `HOLAIArmyArquebusier_Test.as:77-91`, `HOLUnitTierWorld_Test.as:53/67`), GatherText, `IsSealCasterType` : le Moine commun perd le Sceau (D1011), `HOLCommandGrid.h:54` « key Q » -> W ; agent UI : libellé « Malédiction » tronqué (`HOLGridCell.cpp:106-117`, mesure déjà dans `:430-530`) + `HOLGridCellStatusTests.cpp` ; agent NÉCRO : D1026 (`Technologies.csv:28`, réécriture de `Test_LegionsNecropolisGrid`, appelant de la levée à localiser) seulement si la question de la levée est tranchée. Sans C++ : tests Légions de l'IA (Zombie), prio:13 Frère convers (textes, `UnitStats.md`). Aussi : HUD 4 Bois (Celeborn), ja `Game.archive` / `.locres` -2 octets vs main (cause non vérifiée), fiches E d'Arwen et 6 PNG de `deploy` lus sur 21.
- **Leçons PROPOSÉES (L34-1 à L34-5, NON validées, ni check-list, ni procédure, ni `agent_rules.md`, ni `brief_commun.md` touchés)** : L34-1 : une branche qui change ce que lisent le code ou l'IA (nouvel ouvrier, nouvelle ligne de table) n'entre qu'avec son lecteur, ou après un `git grep` des lecteurs du type dans le rapport d'intégration (integ-149 : Frère convers sans IA, 26 min de régression dans main). L34-2 : un `gate_test` démarré avant le dernier commit n'est jamais écrit « PASS » sans la mention « ne couvre pas <sha> » (integ-147 puis integ-149) ; piste outil : `session_gate -Phase Merge` compare l'heure de démarrage de `gate_test` au dernier commit. L34-3 : `commit_docs.ps1 -Only` accepte `Docs/Domaines_pris.md` (3e séance de suite refusé) et `sync_worktrees.ps1` écrit la liste des fichiers en conflit (« System.Object[] »). L34-4 : ETAPE0 / `launch_agent.ps1` écrivent les lignes du tableau des agents avec 8 colonnes, ou `agents_table.ps1` accepte 6 colonnes. L34-5 : une question Q proposée par PREP ou un diagnostic est cherchée dans `Docs\GDD` (`git grep` D859, D1011) avant d'être écrite (2 des 3 de PREP-2316 étaient déjà tranchées).


## R1 (Retours, en-tête MISE À JOUR 2026-12-01 23:2x, BILAN-2323)

**MISE À JOUR 2026-12-01 23:2x (BILAN-2323, séance 21:56, fin 23:55)** : **0 fiche Q ouverte** depuis les réponses D1029 (`Q-necro-levee-appelant-2323` = A, en priorité) et D1030 (`Q-queued-straggler-place` = A, garder), fiches archivées ; citées ci-après comme ouvertes à 23:2x : `Q-queued-straggler-place` (GLORFINDEL-2210, défaut A : le traînard garde la dernière rangée) et `Q-necro-levee-appelant-2323` (la levée du Nécromancien n'a aucun appelant en jeu : brancher d'abord, Tour seule ou attendre ; défaut C). Les 3 questions de PREP-2316 : Honneur du Moine Lumineux = déjà tranchée (D859, +1 Honneur par 50 PV soignés), le Moine commun garde le Sceau = déjà tranchée (D1011 : Moine commun sans Honneur ni Sceau) ; aucune fiche pour elles. **Essais : AUCUN annoncé prêt** (le gate Essay n'a réussi sur aucun ; ESSAIS-2305 : `deploy` 17 PNG lus, 2 écarts et 1 qui ne prouve pas ; `crusade_call`, `necro_curse`, `wall_fine_block_slots` LOGIQUE SEULEMENT ; `wall_gate_replace` rejoué au journal, PNG « after » pris avant la correction du scénario ; fiches E lues, aucune close). main = 36cb1d55 (integ-149 puis integ-150, tests 2647/2647) ; aube-1520 (Moine Lumineux) et legions-1520 hors main. Launcher : 0.4.4 reste la dernière publiée (2026-11-28 13:28:59), verdict « nouvelle version » : NON, rien publié. Bilan : `Auto_Journey_Jour.md` ; rapport : `Docs\Rapports\BILAN-2323.md`.

## R2 (Retours, section 3, ligne « main : voir l'en-tête ... 23:2x »)

- main : voir l'en-tête « MISE À JOUR 2026-12-01 23:2x » ci-dessus (main = 36cb1d55, integ-149 puis integ-150). L'ancienne ligne « dernier code = 14a28bc2 (FUSION-148, 18:55) » est copiée telle quelle dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-02_1715_archive.md` (R1) ; copie complète de ce fichier avant : `Docs\Archive\Auto_Journey_Retours_avant_1715.md`.

