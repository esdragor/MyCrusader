# Priorité : le socle commun des factions (relevé du 2026-11-16, remis à jour le 2026-11-28)

**Pour qui** : la prochaine séance Auto Journey (orchestrateur et agents). **Ancienne version (relevé du 2026-11-26 11:25, main 5dc2318)** : `Docs\Archive\Priorite_Socle_Factions_2026-11-16_avant_1128.md`.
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

- **`orbit-block-1126m3`** (Galadriel, b5735ed, 6 commits absents) : freinage FinalLeg limité à la marche de retour (Bug #19 d'`ai_tower`). Ligne `[ ]` de `Auto_Journey_File.md:17` : `integ-102` avec elle = **8 régressions** (camp, cut, gap, farm, hero dawn, dropoff, dropoffshift, dropoffmove). À décider : rejouer ou abandonner, puisque la tour n'est plus posée sur le ralliement (a9cd44e).
- **À jeter (remplacées)** : `sacred-rules-1127m` (L9 remplacé par la source unique 41b358d, A5a/A5c déjà dans main), `deploy-far-click-1127m` (diagnostics seuls, correctif fraction dans main via `mouse-fraction-1127m`), `gate-endtext-1127m` (patches déjà dans main).
- Anciennes, hors socle, non relues : `integ-31` à `integ-80`, `fog`, `envelope`, `selection`, `visual`, `try-as-rpc`, `mut-d882`, `port-tests`, `launcher-l18` / `-l21`, `test-world-5`, `tower-wood-shaders-1125m`, `tools-l288-1125m`.

## Ordre de priorité (états d'après main 052f328)

| Ordre | Lot | Ce qui reste (vérifié) | C++ ? |
|---|---|---|---|
| 1 | Essais joués par un humain | 15 fiches `E-*` dans `Retours\`, dont `E-faction_aim_free`, `E-spec_voie_queue`, `E-wall_gate_replace`, `E-wall_fine_ghost`, `E-wall_fine_block`, `E-monk_seal_slow`, `E-duel_challenge_accept` ; `E-deploy_far.md` porte encore une Réponse à relire. Tout ce qui précède est LOGIQUE SEULEMENT | non |
| 2 | Zigzag de récolte des Paysans | Cause vue au journal (GLORFINDEL-1127m6) : `FindSourceSpot` choisit une place au dos du bosquet (rang 5 à 10 sur 11, route 2 à 7 fois la ligne droite). Reste : test rouge puis correctif (place la plus courte en chemin) | oui (Mass) |
| 3 | Brancher les Templiers | `HOLCrusadeRules.as` / `HOLCrusadeCooldowns.as` sans appelant : appel de croisade, mini-croisade, recharges dans la partie | oui (lot C++) |
| 4 | Brancher Aube et Légions | Sources d'Honneur A5x / A10 et règles L9 à L11 : vérifier une à une lesquelles ont un appelant en jeu ; valeurs L9 en attente (`Q-legions-l9-valeurs`) | selon le cas |
| 5 | Murs | Porte orientée, D917 mur en diagonale, scénario `wall_fine_diagonal` : **aucune trace dans `Script\` ni `Tools\`** (grep du 2026-11-28) | règle script |
| 6 | Voies de spécialisation | Toujours **aucun effet en jeu** : aucun commit d'effet depuis le 2026-11-26 (détail `SpecializationInProgress.md`) | à voir |
| 7 | `orbit-block-1126m3` | Rejouer les 8 régressions ou abandonner la branche (voir plus haut) | oui (Mass) |
| hors ordre | Publication 0.4.4 `[B]` | Notes prêtes : `Docs\Notes\notes-0.4.4*.txt` fr / en / ja (0280bc9) ; **décision de l'utilisateur** | non |
| outils | Chaîne d'agents | 7 axes du budget de la principale (lignes AXE 1 à 7 de `Auto_Journey_File.md`) ; L14-5 essais au geste interne | non |

Les lots 2 et 7 touchent la simulation Mass : un seul agent à la fois sur ces fichiers, un build groupé.

## Questions ouvertes (`Retours\`, 2026-11-28)

Sans réponse : `Q-chevalier-defi-touche` (touche du Défi : Q, la case 4 actuelle, ou T comme D923), `Q-legions-l9-valeurs`, `Q-file-reste-1127m`, `Q-0a-file-1128`, `Q-sync-branche-prete-1126m`, et les anciennes `Q-clean-d-1126m`, `Q-file-reste-1126m`, `Q-retours-doutes-1126m` (défaut appliqué). `Q-gate-refund-arrondi` : A appliqué (b87e7a3).

## Déjà fait avant le 2026-11-26 (ne pas refaire)

Grille de commandes G-1 à G-6 en Angelscript ; murs D915, G8, G10 ; pouvoirs Aube D908, D909, D911, Sceau du Moine ; moral S2-a étapes 2 et 5, S2-c, `HOLMoraleView` ; IA D918, `TowersToEmpty` ; `hol.Cheat.Resources`, Frère infirmier ; socle multi-faction L0 et L2, catégorie « Profane », faction lue par l'IA (G4) ; Aube A1 (Hallebardier) et A2 (Chevalier Vertueux) ; essais joués par l'utilisateur le 2026-11-23 (`ai_sacred_light`, `faction_click_cast`, `ai_garrison`, `wall_line_long`) ; *Lumière sacrée*, flèche de tour T7 / T7b, S4-a, panneau cliquable, XP du duel 150, palissade ; D860, D861. Détail : version archivée.

## Règles de séance à garder

Celles de `C:\Users\baudo\Documents\MyCrusader\Auto_Journey.md` : test rouge d'abord sur la vraie chaîne, `Tools\build.ps1 -LiveCoding=0`, `quick_check.ps1 -Parts`, scénario pour tout essai demandé, valeurs proposées puis choisies par l'utilisateur (D345), commits en anglais avec la ligne `Agent: <NOM>` en dernière ligne, fusion locale à chaque passe verte (D888), **jamais de push**. Code neuf en Angelscript, C++ par exception avec sa raison (D839). Mettre à jour le dossier `*InProgress.md` concerné et `EtapeDefini.md` à chaque avancée.
