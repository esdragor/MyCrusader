# Visuel et animations

[GDD](../../GDD.md) > Visuel et animations

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

> **Sous-documents** : [Artistes](VisuelEtAnimations/Artistes.md).

## Décisions

**D666** (VI-Q3 = B, § 8 et interface, visuel des bâtiments, réponse de l'utilisateur du 2026-11-04) : **la couleur du joueur sur le Forum est portée par des bannières** (un mât et un drapeau sur chacune des 4 tourelles) ; le toit garde sa texture de bois. Écartés : le toit à la couleur du joueur (recommandation de la session), les deux ensemble (un drapeau de la couleur du toit disparaît devant lui). Les autres bâtiments suivent le même principe quand leur visuel est fait.

**D746** (§ 7.1, Forum, revue des dix échantillons K à T, réponse du 2026-11-08) : **aimés : K, L (drapeau à remonter), M, N, O, Q (drapeau à remonter), T ; pas aimés : P, R, S.** Tour 2 (`forum_review2`) à partir des aimés, drapeau plus haut sur L et Q ; la hauteur de la tourelle d'angle reste libre.

**D749** (§ 7.1, Forum, revue des dix échantillons du tour 2 U à AD, réponse du 2026-11-08) : **aimés : U, V, W, X, Y, Z, AA, AB ; pas aimés : AC et AD.** Le drapeau haut sur les dérivées de L et Q est validé. Un tour 3 n'est pas nécessaire sauf demande ; l'élection finale du Forum reste à faire par l'utilisateur parmi les aimés.

**D762** (§ art, placeholders, réponse du 2026-11-09 à `Q-placeholders-direction`, comme recommandé) : **PQ-2 = A** : « stylisé et franc » partout (ressources, décor, bâtiments) ; les unités gardent le mannequin avec des accessoires de couleur jusqu'au prototype. **PQ-3 = A** : pas de logo avant le nom définitif (ligne `[rien]` gardée dans `Placeholders.txt`). **PQ-4 = A** : `Tools\check_placeholders.ps1` échoue si un type à `Mesh` vide ou à mannequin n'a pas sa ligne dans `Placeholders.txt` (et inversement), appelé par `quick_check`, test rouge d'abord.

**D763** (§ art, placeholders, réponse du 2026-11-09 à `Q-placeholders-ordre`, comme recommandé) : **PQ-1 = A** : premier lot de remplacement = ressources et décor (arbre, baies, filons, rochers), méthode des dix échantillons, un lot à la fois. **PQ-5 = A** : fusionner `visual` dans `main` d'abord ; l'élection finale du Forum (D749) se fait avant.

**D782** (§ art, placeholders des ressources, précise D762 et D763, 2026-11-12, choix du 2026-11-11 sur l'essai `resources_compare`) : **l'arbre prend le style C, les baies, le filon de pierre et le filon d'or le style A** ; ces styles sont à figer (mesh dans `SourceTypes`, filons petit / moyen / gros), les lignes de `Placeholders.txt` tombent au remplacement. Dossier : `PlaceholdersInProgress.md`.

**D787** (§ art, animation d'attaque du Lancier, 2026-11-12, réponse du 2026-11-12 à `Q-spear-grip`) : **B : mains échangées sur la hampe : main DROITE derrière, à la hanche droite ; main GAUCHE devant** (prise d'estocade à deux mains, aucun bras ne croise le corps). Toute l'attaque et la première image de la chute (`spear_fall`) sont à reposer et à revoir à l'œil. Écartés : A (prise actuelle, bras gauche dans le torse), C (lance au centre, façon pique). Dossier : `NeutralsInProgress.md`.

**D790** (§ art, placeholders des ressources, complète D782, 2026-11-12, réponse du 2026-11-12 à `Q-resources-tree-size`, comme recommandé) : **A : l'arbre C garde la taille vue dans `resources_compare` : 7,5 m de haut, couronne dès 1,1 m, 2,4 m de large**. Écartés : B (silhouette C dans l'ancien gabarit de 5 m), C (proportions C réduites à 5 m). Dossier : `PlaceholdersInProgress.md`.

**D795** (§ 14 Animations, précise D787, 2026-11-14, réponse du 2026-11-14 à `Q-spear-grip-b-look`, comme recommandé) : **Q1 = A : la prise B du Lancier (D787), telle que cuite (e0cb438), est gardée** (la main gauche « levée » vue de dos est un effet de la caméra de jeu, pas une pose fausse) ; **Q2 = A : l'Homme d'armes, coup en travers : limite de `arm_body_check` relevée à 5 cm pour `maa_attack` seul** (fait, 132b234 sur hero-j8-close ; `spear_attack` reste à 1 cm). Écartés : Q1 B (baisser la main gauche, avant-bras dans le ventre) et C (prise A, bug d'origine) ; Q2 B (corriger la pose) et C (laisser rouge). Journal : `AnimationsInProgress.md`.

**D820** (Décor des cartes, part de rochers à facettes, D800, D802, 2026-11-15, réponse à `Q-rocks-proportion`) : **Q1 C** : **6 rochers à facettes sur 8 (75 %)**, un rocher rond de temps en temps (`ROCK_STYLE = "C"`, `Tools\Editor\maps\common.py`, défaut codé) ; clôt D802 (« la proportion exacte reste à fixer »). **Q2 C** : `mapSize Small` n'est donné qu'aux scénarios **qu'on montre à l'utilisateur**, au fil de leurs essais, en rejouant chacun ; les autres des 196 scénarios restent sur la carte de test. Le changement ne se voit en partie qu'après la **régénération des cartes** (éditeur seul, pas encore faite). Journal : `VisualInProgress.md`.

**D488** (Unités — Allure et gestes de l'Arbalétrier, 2026-10-26, § 7.1) : **Arbalète à étrier** (AR-Q3, A) tenue à deux mains, couchée devant le buste au repos et en marche, **carquois de carreaux à la hanche droite**, corps à la couleur du joueur. **Tir** (AR-Q4, A) : boucle de 2,125 s qui démarre chargée, épaule et tire à 12 %, puis **recharge à l'étrier** (pied droit dedans, corde tirée à la noix, carreau pris à la hanche et posé) ; carreau chargé caché du tir à sa pose ; un ordre de marche coupe le geste (hit and run, comme l'Archer). **Chute à lui** (AR-Q6, C, choix de l'utilisateur ; précisée A) : touché de flanc, quart de tour, à genoux puis **face contre terre**, l'arbalète lui échappe et tombe devant sa tête. Écartés : pavois dans le dos (identité de l'Arbalétrier à pavois des Templiers), chapel de fer, tir à 25 %, pas de recharge montrée, chute des soldats ou calque de l'Archer, chute à genoux puis sur le flanc (trop proche du Paysan).

**D1024** (Forum : quelle variante devient le modèle final, précise D746, D749, D763 ; 2026-12-01, `Q-ecarts-docs-1201` question 34, option C) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **C** : revoir `forum_review` (K à T) et `forum_review2` (U à AD) avant de choisir ; les joueurs gardent K jusque-là. Recommandation suivie : C, parce que le choix se fait à l'œil, que les deux essais existent déjà et que la dernière revue date du 2026-11-08.

## Avancement

### Animations

- Variantes de chutes par type (2 ou 3, choisies par unité) *(après le prototype)*

### Biomes *(D651-D656, D660, `BiomeInProgress.md`)*

- Biomes : B0 à B3 avancés dans main ; coût S1 / S2 et B4 en tâches ; B5 et lecture des couleurs soleil / ciel / brume du monde (C++) à vérifier
- Forum, revue K à T (2026-11-08) : avis de l'utilisateur à vérifier

### Visuel des bâtiments (branche `visual`, Sauron, FUSIONNÉE dans `main` le 2026-11-06, 2eba156) *(`VisualInProgress.md`)*

- Visuel des bâtiments : Forum « K » retenu ; autres bâtiments, coût S1 et question ouverte sur les limites du kit pour la variété des factions : à vérifier

## Tâches

- [?] {prio:210 wt:libre} (attend l'utilisateur, D1024) choisir le Forum final après avoir revu les essais `forum_review` (K à T) et `forum_review2` (U à AD) ; K reste en jeu jusque-là.
- [ ] {prio:97 wt:libre} (à décider par l'utilisateur, 2026-11-13 soir) voie de l'Arquebusier (les GIF n'ont ni lettres ni animation neuve : pas de choix, voir la ligne Sauron), projectile visible des engins de siège (C++ de présentation), largeur « proche » de BUILD LENT (N/2..2N).
- [ ] {prio:260 wt:Sauron} (sans C++) rochers D802 : FAIT EN PARTIE 2026-11-15 SAURON-1115a (visual 36a4be8, test rouge bf9d823) : ROCK_STYLE (A/C/D, defaut C) + FacetBoulder/FacetStone dans DECOR_KINDS + mapSize sur rocks_compare/resources_compare + resources_game.* au .gitignore ; reste : regeneration des cartes (editeur seul), Q-rocks-proportion REPONDU (Q1 C, Q2 C : D820) ; SAURON-1308 13:09 : regeneration NON faite, un UnrealEditor d'une autre session tourne (pid 63608, depuis 13:02) donc pas seul ; a refaire editeur libre
- [ ] {prio:261 wt:Sauron} VOIE A VALIDEE par l'utilisateur 2026-11-14 ; DANS LE JEU sur `visual` (8fd7cef, scenario arquebusier_gestes preflight PASS, a essayer par l'utilisateur, a fusionner) ; FAIT 2026-11-14 SAURON-1114f (83396ea) : bras droit 0 cm, balle SM_Bullet, fumee (MuzzleSmoke), test MuzzleSmoke, test des soldats armes etendu ; ESSAI JOUE OK par l'utilisateur 2026-11-14 (apres reglage : fumee divisee par 5) ; FUMEE TRANSLUCIDE FAITE 2026-11-14 SAURON-1114h (cc69bac, ESSAI JOUE OK par l'utilisateur 2026-11-14) ; FUSIONNE dans main b61178a (2026-11-14) ; reste : son (attend le chantier audio de combat A4), corps propre (attend l'artiste), mort neuve (chute de l'Arbalétrier gardee par l'utilisateur) ; FAIT EN PARTIE 2026-11-14 SAURON-1114c (voie A : gestes neufs + GIF avec lettres `Saved\AnimPreviewrquebus_new_A.gif`, question à reposer, non commité ; reste : réponse de l'utilisateur, voie B/C si choisies, bras droit 4 cm dans le tronc image 56) ; ligne d'origine : (sans C++, hors jeu, 2026-11-14, Q-arquebusier-modele restée ouverte) Arquebusier : l'utilisateur dit que les GIF n'ont pas de lettres et ne montrent que les gestes de l'Arbalétrier ; créer de VRAIS gestes neufs (tir + recul + fumée, rechargement à la baguette ; marche arme sur l'épaule en option), refaire des GIF avec la lettre du candidat écrite à l'écran, puis reposer la question ; `AnimationsInProgress.md`.
- [ ] {prio:262 wt:Sauron} (sans C++, machine calme, HORS SÉANCE (créneau à part), Sauron/visual, ~25 min) Mesures S1/S2 du décor générique des Biomes (2128 pièces HISM sur la Plaine) : `biome_decor_cost.ps1 -Rounds 3` ; lancer seul, sans autre éditeur ; aucun chiffre le 2026-11-08 (machine jamais libre).
- [?] {prio:263 wt:Sauron} (attend l'utilisateur) Biomes B4 : colonne biome de Maps.csv après son jugement des cinq looks (Q2 = B) ; `E-biome_decor_tour.md`, `Q-biomes-look.md`.
- [ ] {prio:264 wt:Sauron} (2026-11-10, Sauron, apres le lot ressources et decor PQ-1) Modele de l'Arquebusier ET ses animations (marche, tir a poudre, rechargement, mort ; aujourd'hui celles de l'Arbalétrier) : corps propre, fumee de poudre, son de tir (Placeholders.txt ligne 27) ; dix echantillons vus dans le jeu, l'utilisateur dit aime / pas aime ; Palier3InProgress.md. **2026-11-13 Sauron-1113c : tour 1 HORS JEU fait (planche A-J, `Tools\Editor\arquebus_sheet.py`, branche visual), attend `Retours\Q-arquebusier-modele.md`. 2026-11-13 Sauron-1113d : GIF animes voies A et B faits (`Tools\Editor\arquebus_gif.py`, ebd758a sur visual ; chemins dans la fiche), attend toujours la reponse.**
- [ ] {prio:265 wt:Sauron} (sans C++, suite E8b, SAURON-1124sa, 2026-11-24 soir) mesures S1/S2 du décor des Biomes : HORS SÉANCE (machine calme, créneau à part, ligne 190) : ne pas lancer

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [AnimationsInProgress.md](../../Docs/Archive/Journaux/AnimationsInProgress.md).
Ancien journal (archivé tel quel) : [ArtistesInProgress.md](../../Docs/Archive/Journaux/ArtistesInProgress.md).
Ancien journal (archivé tel quel) : [BiomeInProgress.md](../../Docs/Archive/Journaux/BiomeInProgress.md).
Ancien journal (archivé tel quel) : [VisualInProgress.md](../../Docs/Archive/Journaux/VisualInProgress.md).

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E48, D746, D749, D763) : QUESTION POSÉE. Aucune élection finale trouvée après D749 (2026-11-08), que D763 voulait avant la fusion de `visual` ; l'utilisateur avait gardé K « pour l'instant » le 2026-11-03 (`Docs/Archive/Journaux/VisualInProgress.md:76`, `Tools/Editor/forum_layout.py:471`). Le jeu montre toujours K avec bannières : la fiche `DA_Art_MainCentre` pointe vers `/Game/Buildings/Forum/SM_Forum`, dont le fichier n'a pas changé depuis le 2026-11-04 (119c616c, avant les revues) ; le Centre secondaire emploie aussi ce modèle. L'avis sur K à T est déjà connu (D746), et les essais `forum_review` et `forum_review2` existent encore ; aucun n'a été lancé.
- 2026-12-07 SAURON-1308 13:0x (voies-cpp-1455, sans code, aucun commit) : prio:260 regeneration des cartes NON faite (UnrealEditor pid 63608 d'une autre session lance 13:02, pas seul) ; prio:261 et 264 relues : tout le reste attend (son = chantier audio de combat A4, corps propre = artiste, mort neuve = choix utilisateur, Q-arquebusier-modele) donc rien a faire sans trancher un design ; prochaine etape : relancer 260 editeur libre, file de build vide (`-Multiprocess`), cartes rocks_compare / resources_compare / resources_game.* puis regarder les rochers.
- 2026-12-07 SAURON-1410 14:15 (voies-cpp-1455, aucun code, aucun commit) : main fusionne (2fe6b028), Tools\build.ps1 -Root Sauron PASS 129 s (DLL a jour) ; prio:260 regeneration des cartes NON faite : UnrealEditor-Cmd pid 26356 d'Arwen (quick_tests Angelscript.UnitTests, lance 14:12) tourne, donc pas seul ; prio:261/262/264/265 : attendent artiste / son A4 / choix utilisateur / creneau HORS SEANCE, rien de faisable sans trancher un design ; prochaine etape : relancer 260 quand plus aucun UnrealEditor ni build (-Multiprocess), cartes rocks_compare / resources_compare.
- 2026-12-07 SAURON-1432 14:31 (voies-cpp-1455, aucun code, aucun commit) : prio:260 regeneration des cartes NON faite : aucun UnrealEditor a 14:29 mais un build C++ d'une autre session tourne (dotnet pid 38780 depuis 14:28, 8 cl.exe) donc file de build non vide (agent_rules 13) ; 261..265 inchanges (artiste / son A4 / choix utilisateur / creneau hors seance) ; prochaine etape : relancer 260 editeur libre ET aucun build, editeur en -Multiprocess, recettes Tools\Editor\create_match_maps_multi.py (un nom de carte Map:Size, supprimer d'abord les cartes presentes), rocks_compare / resources_compare / resources_game.*.
