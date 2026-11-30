# Priorité : le socle commun des factions (relevé du 2026-11-16, remis à jour le 2026-11-28, corrigé le 2026-11-29 09:32 par GALADRIEL-0932c, remis à jour le 2026-11-30 par HALDIR-0953b d'après `ETAPE0-0953.md` § 1, chaque point revérifié dans main)

**Pour qui** : la prochaine séance Auto Journey (orchestrateur et agents). **Version du 2026-11-30 avant correction (main 050f0cc)** : `Docs\Archive\Priorite_Socle_Factions_2026-11-16_avant_0953.md`. Versions plus anciennes : `..._avant_0932.md` (2026-11-29), `..._avant_1128.md` (2026-11-26).
**Consigne de l'utilisateur** : concentrer la séance sur ce qui manque pour qu'**une faction quelconque** (Aube, Légions, Templiers, puis les autres) ait son identité jouable. Ce document dit **quoi faire en premier** ; le détail est dans les `*InProgress.md` et dans `Auto_Journey_File.md`.

**Relevé du 2026-11-30 (HALDIR-0953b), main = f112af7 (integ-140).** Chaque « fait » cite un sha vérifié par `git merge-base --is-ancestor <sha> main` (script `Tools\AutoJourney\status.ps1 -InMain <sha>`), ou un grep de main ; « absent » = la commande a répondu non. Branches hors main vérifiées par `git branch --no-merged main`. Aucun essai rejoué par moi. Avant de lancer une ligne : revérifier.

**Bilan en une ligne** : presque tout ce que le relevé du 2026-11-29 listait « à intégrer » est DANS main (séance 14:35, integ-133 à 139) ; l'Aube a reçu `HasEffect(9,1)` et la colonne de lumière des Renforts (integ-140, `aube-cpp-0953`) ; tout reste **LOGIQUE SEULEMENT** : aucun lot n'a été joué par un humain depuis le 2026-11-28 (4 essais verts de RECETTE-1435 à jouer).

## DANS main (à ne plus refaire)

- **Essais fiables** : `deploy_far` (ceeffd1), clics en fraction du viewport (1affd48, b358ce2), gate Essay à la commande exacte (L29-5, d5999f0). Les 4 fiches `E-faction_aim_free`, `E-monk_seal_slow`, `E-duel_challenge_accept`, `E-spec_voie_queue` ont été **jouées et OK par l'utilisateur le 2026-11-28** (0c1e42c) : plus rien d'ouvert.
- **Templiers** : `crusade-next-1127m8@7036333` (+ a627606) DANS main : appel de croisade et cible D88/D96 (SAURON-1435a, 3605f9d), pont duel -> gloire, `CrusadeCounts`, `CallMainCrusade`, tailles et recharges (b41f515, 7b730c0, 012c0f1, f18dd72), Chapelle de campagne (0388f68).
- **Aube** : `aube-cpp-1329d@8ddac23` DANS main avec le retrait de `ApplyAbsorbed` / `ApplyPerHp` (fdcd032, bf7b845, d936bf5) ; Défi du Chevalier (bouton 13ca144, IA `HOLAIBrain.as:137-157`) ; Renforts de l'Aube : règle (a52f041), ordre script, C++ de la liste (e4baebc), refus population / palier et Renforts aguerris (5f20891) ; **integ-140** : `HasEffect(9,1)` vrai (rouge acbadb9, correctif 8efe239, `HOLHeroSheet.h`) et colonne de lumière dorée (6862886, `HOLReinforcementColumnSubsystem`, dessin de débogage, derrière `hol.Dawn.Reinforcements` = 0).
- **Légions** : Fosse / Autel / Nécromancien en données (25858a9), malédiction du Nécromancien et case grisée (f7e9828, dd381fa), durée de rage sous la Fosse, Autel de sang (corps), malédictions : crochets posés.
- **Murs** : sous-division 4 (0189f59), règle `HOLWallDiagonalRules.as`, `wall-diag-0932@1659b69` : empreinte orientée, pièces tournées, corps de 1 m, collision (7dfd46d), mesuré (`wall_diag_smooth_cross` crossed=0) ; crédit de la porte (D921, 25 %).
- **IA / récolte** : Défi du Chevalier, tour hors ralliement, Caserne / Écurie / Champ de tir décalés ; `gather-switch-1329@8854367` (`hol.Gather.SwitchSource` / `SwitchRatio`), `PushedBacks` (4f3c147), cadence 4,5 Hz du suivi (12ce654, 5c34cb3).
- **Piégeur** : processeur Mass (75b8271) et effets écrits en règle script (b117176) ; l'application des touches et la pose joueur restent à intégrer (voir ci-dessous).
- **Outils** : L29-2 à L29-8, `after_commit`, `status.ps1`, `commit_docs.ps1`, lecture robuste de `SessionEnd.txt`, `orbit-block-1126m3@70d7ce1` (8 régressions rejouées PASS).

## Hors de main (`git branch --no-merged main`, 2026-11-30)

- **Vague 0953, non fusionnées** : `trap-apply-0953@9fdb0e0` (Piégeur : touches en jeu + pose joueur, C++, rouge 15cd391 non vu, build / tests à lire dans `AFTER-Sauron-*.txt`) ; `voies-0953` (Chapelle de campagne en voie B du palier 1, script, **non lancée**) ; `necro-0953@f98a638` (scénario `legions_necro_curse` ROUGE : case F non grisée, correctif C++) ; `walls-0953@318fa86` (scénarios `wall_fine_block` / `wall_fine_ghost`, **rejeu non fait**) ; `essais-0953` et `follow-0953` (docs et mesures).
- **`wall-smooth-default-1435d`** (6 commits, tests verts) : **EN ATTENTE d'un OK de l'utilisateur** (`Retours\Q-wall-smooth-default.md`, recommandation A) : elle retire à l'utilisateur l'escalier rempli (passe derrière `hol.Wall.SmoothDiagonal 0`) ; aucun agent ne la fusionne. Seul le scénario `wall_fine_block.txt` en a été repris.
- **`voies-1435`** : tests non verts et non vus : ne pas fusionner. **`necro-0953`** : rouge.
- **À jeter (remplacées)** : `sacred-rules-1127m`, `deploy-far-click-1127m`, `gate-endtext-1127m`. Branches déjà intégrées sous une autre branche : `gather-switch-1329`, `ai-gather-spin-1127m`, `gate-refund-credit-1126m3`, `legions-pit-rules-1127m`, `launch-lines-1127m3` (relire avant de les supprimer).
- Anciennes, hors socle, non relues : `integ-31` à `integ-80`, `fog`, `envelope`, `selection`, `visual`, `try-as-rpc`, `mut-d882`, `port-tests`, `launcher-l18` / `-l21`, `test-world-5`, `tower-wood-shaders-1125m`, `tools-l288-1125m`, `cheat-specialization`, `reminder-hook-1127m2`.

## Ordre de priorité (états d'après main f112af7 (integ-140))

| Ordre | Lot | Ce qui reste (vérifié) | C++ ? |
|---|---|---|---|
| 1 | Essais joués par un humain | Reste ouvert : les **4 essais verts de RECETTE-1435** (`deploy`, `wall_gate_replace`, `specialization_slot_templars`, `ai_knight_defi` : A JOUER, VU À L'ÉCRAN) et `E-wall_fine_ghost` (à refaire au geste réel, `walls-0953`) ; `E-deploy.md` : Réponse traitée (D939), part après un rejeu | non |
| 2 | Zigzag de récolte des Paysans | Reste `Gather zig source 75` (File:18) : cause lue par GLORFINDEL-0932a (chiffrage aller seul de `FindSourceSpot`), correctif C++ (`HOLGatherProcessor.cpp`) après le test rouge ; mesure `follow_crowd` et `ai_tower_sw0/sw1` à faire (cadre sans tour dans le PNG) | oui (lot C++) |
| 3 | Brancher les Templiers | `crusade-next` DANS main. Reste : `TickPreacher` (`HOLCrusadeSubsystem.cpp:125`), Prêcheur en jeu, mesure du bouton / RPC joueur au geste réel | oui (lot C++) |
| 4 | Brancher Aube et Légions | **Aube** : fait (voir plus haut) ; reste : **liste des appels (`FHOLReinforcementCall`) non répliquée** (un client pur ne voit aucune colonne), pas de test de la colonne, aspect final (art, son), recharge client du Défi (`HOLSimulationFragments.h:555`) et anneau de 8 m, bouton des Renforts (`bEffectCoded` encore faux). **Légions** : `RaiseTimeMs`, Tour des nécromanciens recherchable (levée), magasin de cadavres (aucun lecteur), icône / son / effet visuel de la malédiction, case F grisée côté client (cause non vue, `necro-0953`) ; scénario `legions_necro_curse` à rejouer. **Piégeur** : `trap-apply-0953` à intégrer, réseau (le piège n'est pas envoyé), détection par éclaireurs, clé `Trapper` | oui (lot C++) |
| 5 | Murs | D938 DANS main (pièces tournées, empreinte, collision). Reste : défaut `hol.Wall.SmoothDiagonal` = 1 (**attend l'OK de l'utilisateur**), cause de l'arrêt à 438 cm du Paysan #14 (`wall_fine_block`, non prouvée), verbe `waitnear` (C++), `E-wall_fine_ghost` | oui (lot C++, `waitnear`) |
| 6 | Voies de spécialisation | Valeurs d'effet = `Q-voies-effets-valeurs-1329c` (**sans réponse** : effets à 0, rien à coder) ; noms en / ja de la Chapelle écrits sur `voies-0953` (non fusionnée) ; branchement du choix de voie au palier 1 (slot 11) en cours (`voies-0953`, tests non lancés) | à voir |
| 7 | `orbit-block-1126m3` | FAIT (70d7ce1) | non |
| hors ordre | Publication | 0.4.4 **publiée** ; la publication 0.4.5 est une **décision de l'utilisateur**, hors plan | non |
| outils | Chaîne d'agents | 7 axes du budget de la principale (lignes AXE 1 à 7 de `Auto_Journey_File.md`) ; nettoyage de `Docs\Domaines_pris.md` | non |

Les lots 2 et 7 touchent la simulation Mass : un seul agent à la fois sur ces fichiers, un build groupé.

## Questions ouvertes (`Retours\`, 2026-11-30)

Aucune ligne `Reponse:` dans les `Q-*.md` (ETAPE0-0953 § 4). Sans réponse (défaut codé appliqué) : `Q-wall-smooth-default` (défaut de la diagonale lissée, **bloque** `wall-smooth-default-1435d`), `Q-voies-effets-valeurs-1329c`, `Q-aube-renforts-valeurs-0932e` (taille / coût / recharge), `Q-aube-valeurs-1329d` (3 cvars `hol.Honor.*` à 0), `Q-aube-ia-defi-1435a`, `Q-aube-batiments-valeurs-1435d`, `Q-altar-cadavres-0932e`, `Q-curses-0932f`, `Q-curses-1435b`, `Q-crusade-bouton-grille`, `Q-preacher-voie-foi-1329b`, `Q-file-reste-1127m`, `Q-retours-doutes-1126m`, et les `Q-0a-*` de nettoyage. **Fermées ou périmées** : `Q-chevalier-defi-touche` (aucun fichier dans `Retours\`, rien à faire), `Q-gate-refund-arrondi` (A appliqué, b87e7a3), `Q-legions-l9-valeurs` et `Q-sync-branche-prete-1126m` (plus de fichier).

## Déjà fait avant le 2026-11-26 (ne pas refaire)

Grille de commandes G-1 à G-6 en Angelscript ; murs D915, G8, G10 ; pouvoirs Aube D908, D909, D911, Sceau du Moine ; moral S2-a étapes 2 et 5, S2-c, `HOLMoraleView` ; IA D918, `TowersToEmpty` ; `hol.Cheat.Resources`, Frère infirmier ; socle multi-faction L0 et L2, catégorie « Profane », faction lue par l'IA (G4) ; Aube A1 (Hallebardier) et A2 (Chevalier Vertueux) ; essais joués par l'utilisateur le 2026-11-23 (`ai_sacred_light`, `faction_click_cast`, `ai_garrison`, `wall_line_long`) et le 2026-11-28 (voir plus haut) ; *Lumière sacrée*, flèche de tour T7 / T7b, S4-a, panneau cliquable, XP du duel 150, palissade ; D860, D861. Détail : versions archivées.

## Règles de séance à garder

Celles de `C:\Users\baudo\Documents\MyCrusader\Auto_Journey.md` : test rouge d'abord sur la vraie chaîne, `Tools\build.ps1 -LiveCoding=0`, `quick_check.ps1 -Parts`, scénario pour tout essai demandé, valeurs proposées puis choisies par l'utilisateur (D345), commits en anglais avec la ligne `Agent: <NOM>` en dernière ligne, fusion locale à chaque passe verte (D888), **jamais de push**. Code neuf en Angelscript, C++ par exception avec sa raison (D839). Mettre à jour le dossier `*InProgress.md` concerné et `EtapeDefini.md` à chaque avancée.
