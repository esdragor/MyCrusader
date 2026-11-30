# Priorité : le socle commun des factions (relevé du 2026-11-16, remis à jour le 2026-11-28, lots 2 à 5 et 7 corrigés le 2026-11-29 09:32 par GALADRIEL-0932c d'après `ETAPE0-0932.md` § 1, chaque lot revérifié dans main)

**Pour qui** : la prochaine séance Auto Journey (orchestrateur et agents). **Version du 2026-11-29 avant correction (main 052f328)** : `Docs\Archive\Priorite_Socle_Factions_2026-11-16_avant_0932.md`. **Ancienne version (relevé du 2026-11-26 11:25, main 5dc2318)** : `Docs\Archive\Priorite_Socle_Factions_2026-11-16_avant_1128.md`.
**Consigne de l'utilisateur** : concentrer la séance sur ce qui manque pour qu'**une faction quelconque** (Aube, Légions, Templiers, puis les autres) ait son identité jouable. Ce document dit **quoi faire en premier** ; le détail est dans les `*InProgress.md` et dans `Auto_Journey_File.md`.

**Relevé du 2026-11-28 (session principale), main = 052f328, 356 commits depuis 5dc2318.** Chaque « fait » cite un sha vérifié par `git merge-base --is-ancestor <sha> HEAD` sur main, ou un grep de main. « Absent » = la commande a répondu non. Branches hors main vérifiées par `git cherry HEAD <branche>`. Aucun essai rejoué par moi. Avant de lancer une ligne : revérifier (`Tools\AutoJourney\status.ps1 -InMain <sha>`).

**Bilan en une ligne** : les 6 lots de l'ordre du 2026-11-26 sont dans main, **LOGIQUE SEULEMENT** : aucun n'a été joué par un humain.

## Ce qui est DANS main depuis le relevé du 2026-11-26 (à ne plus refaire)

- **Essais fiables** : cause de `deploy_far` = pixel de scénario (ceeffd1) ; `hol.Mouse.Click` / `Hover` acceptent une fraction du viewport (1affd48, `HOLUIMouse.cpp` `ResolveTarget`), 12 scénarios passés en fraction (b358ce2), waitlog corrigés (a88da06) ; gate Essay qui valide la commande exacte, L29-5 (d5999f0, dfc4152, 25a2b67).
- **Défi du Chevalier (D923)** : bouton fait (13ca144) ; chaîne `HOLPlayerController.cpp:2690` puis `HOLRpcPlayer.as:1115` puis `HOLKnightChallenge::CastChallenge` ; scénario `knight_defi`. La case 4 est la touche **Q**, pas T (question ouverte, voir plus bas).
- **Moral S2-a étape 3** : `RageMs` n'est plus lu par `HOLCombatProcessor` (commentaires `:1159`, `:2568`, `:3352`) ; l'affichage lit le fragment de moral via `HOLRageVisual::GetRageMs` (`HOLSelectionMarkers.cpp:791`, `HOLInterpolatedInstancesProcessor.cpp:586`). Correctif `PushedBacks` (4f3c147, `morale-look-fix-1125m`) fusionné.
- **Murs D921** : cvar `hol.Wall.GateRefundPercent` = 25 (`HOLWallLineRules.as:23`), crédit C++ (`gate-refund-credit-1126m3`), arrondi vers le haut par pièce (b87e7a3, `Q-gate-refund-arrondi` = A) ; le fantôme de la porte n'est plus bloqué par ses propres palissades (963d0de) ; la porte posée sur ses palissades remplacées saute la sonde navmesh (49ab7bf) ; scénario `wall_gate_replace` sur lignes de journal (4ca317e). Empreinte visible `wall-footprint-1125m` (cb854ad) fusionnée.
- **IA** : `ai_tower` rejoué, la tour n'est plus posée sur le ralliement (a9cd44e) ; Caserne / Écurie décalées du ralliement (4a6fe92) ; Champ de tir à côté de la Caserne (9c15db6) ; journaux du zigzag de récolte `hol.Gather.LogWalks` (a9a95b6).
- **Grille G-5b/c** : Produce, Build (10e95d6), Research, Trade (3aae014) décidés par le script via `DecideCosted` ; `market-quote-1125s` et `tests-bindings-1125s` fusionnées ; `hol.Select.Banner` / `PlantBannerAt` retirés (90ddd76).
- **Chapelle D920** : `Tools\Data\BuildingTypes.csv:13` `Chapel` réservée à `Dawn;Templars` ; `spec-voie-1125m` fusionnée (fc3b85f dans main) ; clés `Voie*` présentes dans les 3 `Game.po`.
- **Soin** : la marque + / ++ du Moine passe par `AHOLGameHUD::DrawHUD` (46e744b), test `Monk.HealMark` corrigé (ef1065d).
- **Outils** : L29-2, L29-3 (`launch_agent.ps1`), L29-4 (`RETRAIT_CAPACITE`), L29-6 (`sync_worktrees.ps1`), L29-8 (`commit_docs.ps1`), lecture robuste de `SessionEnd.txt` (745d310).

## En plus de l'ordre prévu (dans main, règles pures en script, non branchées en jeu sauf mention)

- **Aube** : sources d'Honneur A5a défendre, A5c duels (de2806d), A5b soin, A5d absorbé (d91b638), A5e tenir un relais sous pression (d3bc9ff), A10 Monastère (43715c3).
- **Légions** : L9 effets de bâtiment, source unique `HOLPitEffectRules` (41b358d), Fosse damnée (f219aed), Autel de sang (5e46e8c), Tour des nécromanciens (c2ff594) ; L10 technologies de faction (bddb9a6) ; L11 Cimetière maudit (9cd7845), Abomination (25f4980).
- **Templiers** : taille de la croisade (b41f515), taille de la mini-croisade D136 (7b730c0), issue de la mini-croisade (012c0f1), recharges indépendantes (f18dd72). **Aucun appelant en jeu** : lot C++ à faire.

## Hors de main (`git branch --no-merged`, 2026-11-28)

- **`orbit-block-1126m3`** : **FAIT, DANS main** (integ-123, `orbit-block-1126m3@70d7ce1`, vérifié `git merge-base --is-ancestor 70d7ce1 main` = oui le 2026-11-29 ; 8 régressions build rejouées PASS, GLORFINDEL-1329b). Plus rien à rejouer ni à abandonner (ancienne ligne : « b5735ed, 6 commits absents », périmée).
- **À jeter (remplacées)** : `sacred-rules-1127m` (L9 remplacé par la source unique 41b358d, A5a/A5c déjà dans main), `deploy-far-click-1127m` (diagnostics seuls, correctif fraction dans main via `mouse-fraction-1127m`), `gate-endtext-1127m` (patches déjà dans main).
- Anciennes, hors socle, non relues : `integ-31` à `integ-80`, `fog`, `envelope`, `selection`, `visual`, `try-as-rpc`, `mut-d882`, `port-tests`, `launcher-l18` / `-l21`, `test-world-5`, `tower-wood-shaders-1125m`, `tools-l288-1125m`.

## Ordre de priorité (états d'après main 052f328)

| Ordre | Lot | Ce qui reste (vérifié) | C++ ? |
|---|---|---|---|
| 1 | Essais joués par un humain | 15 fiches `E-*` dans `Retours\`, dont `E-faction_aim_free`, `E-spec_voie_queue`, `E-wall_gate_replace`, `E-wall_fine_ghost`, `E-wall_fine_block`, `E-monk_seal_slow`, `E-duel_challenge_accept` ; `E-deploy_far.md` porte encore une Réponse à relire. Tout ce qui précède est LOGIQUE SEULEMENT | non |
| 2 | Zigzag de récolte des Paysans | **Mis à jour 2026-11-29** : `gather-switch-1329@8854367` DANS main (integ-122, cvars `hol.Gather.SwitchSource` / `SwitchRatio`), `PushedBacks` (4f3c147) et `IsPlaceWalk` (2608d69) DANS main. Reste seulement `Gather zig source 75` (File:18) : `ai_tower -Hidden` donne encore des « Gather zig », cause lue par GLORFINDEL-0932a (chiffrage aller seul de `FindSourceSpot`, plan dans `ETAPE0-0932.md`) ; le correctif est du C++ (`HOLGatherProcessor.cpp`), après le test rouge | oui (lot C++) |
| 3 | Brancher les Templiers | **Mis à jour 2026-11-29** : pont duel -> gloire, `CrusadeCounts`, `CallMainCrusade` DANS main (integ-122 / 124). **`crusade-next-1127m8@7036333` (CallMainNow + `hol.Crusade.Call`, commits a627606 et 7036333) n'est PAS dans main** (`git merge-base --is-ancestor` = non, 2026-11-29) : à intégrer. Reste : bouton / RPC joueur, cible D88, `TickPreacher` (`HOLCrusadeSubsystem.cpp:125`), Prêcheur en jeu | oui (lot C++) |
| 4 | Brancher Aube et Légions | **Mis à jour 2026-11-29** : Aube : soin du siège + crédit d'absorption C++ DANS main (integ-124, `aube-cpp-1329d@8ddac23`), jumeaux `ApplyHealed` retirés ; `ApplyAbsorbed` et `ApplyPerHp` retirés sur la branche `aube-cpp-1329d` (fdcd032 + fadf8f6, bf7b845 + d936bf5 ; pas encore dans main, `git merge-base` = non) ; les 3 cvars `hol.Honor.*` restent à 0 (inertes) tant que `Q-aube-valeurs-1329d` n'a pas de réponse. Légions : Fosse / Autel / Nécromancien EN DONNÉES et coût du Guerrier damné en script DANS main (integ-123, `dawn-honor-sources-1127m@25858a9`), les 2 tests C++ rouges réparés ; il manque les effets C++ de L9 (durée de rage, malédictions, magasin de cadavres : aucun lecteur, D836) | oui (lot C++) |
| 5 | Murs | **Mis à jour 2026-11-29** : sous-division 4 par défaut DANS main (integ-125, `wall-subdiv-1329@0189f59`) ; règle script `HOLWallDiagonalRules.as` (+ `Script\Tests\HOLWallDiagonalRules_Test.as`) DANS main (grep de main) ; la ligne « aucune trace » du relevé du 2026-11-28 était fausse. Reste le C++ seul de D938 (pièce tournée, empreinte, navmesh, collision, aperçu ; CELEBORN-0932a `wall-diag-0932@1659b69`, non compilé) | oui (lot C++) |
| 6 | Voies de spécialisation | Toujours **aucun effet en jeu** : aucun commit d'effet depuis le 2026-11-26 (détail `SpecializationInProgress.md`) | à voir |
| 7 | `orbit-block-1126m3` | **FAIT 2026-11-29** : DANS main (integ-123, `70d7ce1`), 8 régressions build rejouées PASS (GLORFINDEL-1329b) ; plus rien à rejouer | non |
| hors ordre | Publication 0.4.4 `[B]` | Notes prêtes : `Docs\Notes\notes-0.4.4*.txt` fr / en / ja (0280bc9) ; **décision de l'utilisateur** | non |
| outils | Chaîne d'agents | 7 axes du budget de la principale (lignes AXE 1 à 7 de `Auto_Journey_File.md`) ; L14-5 essais au geste interne | non |

Les lots 2 et 7 touchent la simulation Mass : un seul agent à la fois sur ces fichiers, un build groupé.

## Questions ouvertes (`Retours\`, 2026-11-28)

Sans réponse : `Q-chevalier-defi-touche` (touche du Défi : Q, la case 4 actuelle, ou T comme D923), `Q-legions-l9-valeurs`, `Q-file-reste-1127m`, `Q-0a-file-1128`, `Q-sync-branche-prete-1126m`, et les anciennes `Q-clean-d-1126m`, `Q-file-reste-1126m`, `Q-retours-doutes-1126m` (défaut appliqué). `Q-gate-refund-arrondi` : A appliqué (b87e7a3).

## Déjà fait avant le 2026-11-26 (ne pas refaire)

Grille de commandes G-1 à G-6 en Angelscript ; murs D915, G8, G10 ; pouvoirs Aube D908, D909, D911, Sceau du Moine ; moral S2-a étapes 2 et 5, S2-c, `HOLMoraleView` ; IA D918, `TowersToEmpty` ; `hol.Cheat.Resources`, Frère infirmier ; socle multi-faction L0 et L2, catégorie « Profane », faction lue par l'IA (G4) ; Aube A1 (Hallebardier) et A2 (Chevalier Vertueux) ; essais joués par l'utilisateur le 2026-11-23 (`ai_sacred_light`, `faction_click_cast`, `ai_garrison`, `wall_line_long`) ; *Lumière sacrée*, flèche de tour T7 / T7b, S4-a, panneau cliquable, XP du duel 150, palissade ; D860, D861. Détail : version archivée.

## Règles de séance à garder

Celles de `C:\Users\baudo\Documents\MyCrusader\Auto_Journey.md` : test rouge d'abord sur la vraie chaîne, `Tools\build.ps1 -LiveCoding=0`, `quick_check.ps1 -Parts`, scénario pour tout essai demandé, valeurs proposées puis choisies par l'utilisateur (D345), commits en anglais avec la ligne `Agent: <NOM>` en dernière ligne, fusion locale à chaque passe verte (D888), **jamais de push**. Code neuf en Angelscript, C++ par exception avec sa raison (D839). Mettre à jour le dossier `*InProgress.md` concerné et `EtapeDefini.md` à chaque avancée.
