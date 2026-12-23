# 8.5 Biomes *(D651 à D656, D660)*

[GDD](../../../../GDD.md) > [Carte](../08_Carte.md) > Biomes

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Biomes *(D651 à D656, 2026-11-03 ; chantier `BiomeInProgress.md`, rien codé)*** — l'**hôte** choisit au salon, pour tous les joueurs, un **biome** qui change l'ambiance visuelle de la carte : **couleur et texture du sol, soleil, ciel, brume, et décor posé**. **Cinq biomes pour commencer** : herbe fraîche, steppe sèche, automne, forêt sombre, neige. **N'importe quel biome sur n'importe quelle carte** (la Forêt en neige, Les Cols en herbe fraîche). La carte **garde les formes de son décor d'identité** (D576 : rochers de Cols, roseaux d'El Dorado, au même endroit), que le biome **recolore** (Cols en neige : rochers blancs givrés), et le biome **remplace le décor générique** (fleurs, touffes, buissons) par le sien. **Purement visuel** : aucun effet sur la navigation, les ressources (arbres à bois, or, pierre, baies), les rochers de jeu, l'IA ni les neutres ; **aucune ombre** (D258), **mat, aucun reflet ni post-traitement** (D265). La **mini-carte ne reprend pas** la couleur du sol du biome.

## Décisions

**D651** (B-Q1, demande « un système de biome réglable dans le salon pour changer l'ambiance », § 8 Carte) : le biome est un **réglage du salon choisi par l'hôte, pour tous les joueurs** (comme la carte et la taille), pas une option vidéo locale : tous voient la même ambiance, les captures se comparent. Écartées : un choix par joueur (deux joueurs voient deux jeux), hôte + remplacement local.

**D652** (B-Q2, § 8, précise D651) : le biome change **aussi le décor posé** (arbres de décor, touffes), en plus du sol, du soleil, du ciel et de la brume. Conséquence technique notée au journal : le décor, aujourd'hui cuit dans chaque fichier de carte par la recette Python, doit être **généré au chargement** (même algorithme, même graine chez tous) ; cuire cartes × biomes × tailles de fichiers n'est pas viable.

**D653** (B-Q3, § 8, précise D651) : **cinq biomes pour commencer** : **herbe fraîche, steppe sèche, automne, forêt sombre, neige**. Leurs valeurs (couleurs du sol, soleil, ciel, brume, décor générique) seront proposées sur captures et jugées par l'utilisateur ; la neige demandera sans doute une texture de sol propre.

**D654** (B-Q4, § 8, précise D651) : **n'importe quel biome s'applique à n'importe quelle carte** ; pas de liste de biomes permis par carte.

**D655** (B-Q5, § 8 et interface, précise D651) : la **mini-carte ne reprend pas** la couleur du sol du biome.

**D656** (B-Q6, § 8, précise D576 et D652) : **la carte garde les formes de son décor d'identité** (rochers de Cols, roseaux d'El Dorado, aux mêmes endroits) et **le biome les recolore** (Cols en neige : rochers blancs givrés) ; le biome **remplace le décor générique** (fleurs, touffes, buissons) par le sien (neige : touffes gelées, buissons nus). Les recettes de cartes séparent donc le décor d'identité du décor générique. Écartées : le biome remplace tout (la carte perd ce qui la rend lisible), le biome s'ajoute sans recolorer (rochers gris sur sol blanc). **Aucun effet de jeu** : navigation, ressources, rochers de jeu, IA et neutres inchangés ; D258 et D265 restent en vigueur.

**D660** (Biomes B0/B1, § 8, règles pures de Faramir du 2026-11-03, **valeurs provisoires à confirmer**) : le premier choix de la liste du salon est « défaut de la carte » (`MapDefault` = -1) ; le biome neige ne porte aucune texture de sol tant qu'une texture CC0 n'est pas choisie ; les couleurs des 5 biomes sont celles des ambiances de `ambience.py`.

## Valeurs actuelles (lues dans le code)

Constat du 2026-12-23 (lecture seule, aucun test lancé, HALDIR-1027) : **la règle est codée, contrairement au « rien codé » de la ligne d'en-tête de la Règle** (écrite le 2026-11-03) ; ce sont les valeurs de départ des tables qui sont lues ici, pas un essai en jeu. Tout est en Angelscript (`Script/Biomes/`), sauf la lecture de la clé de la partie (`Source/HeroesOfLiberty/Match/HOLBiomeReadLibrary.cpp`).

  - **Cinq biomes, une ligne de table chacun** (`HOLBiomeRules.as`, `HOLBiome::At`) : indices 0 `fresh_grass` (Herbe fraîche), 1 `dry_steppe` (Steppe sèche), 2 `autumn` (Automne), 3 `dark_forest` (Forêt sombre), 4 `snow` (Neige) ; un indice hors table rend l'herbe fraîche (un paquet corrompu ne lit jamais hors table). Nombres entiers seulement (couleurs et lumières en millièmes, soleil en dixièmes de lux, brume en 0,0001, distances en cm) pour que serveur et clients s'accordent au chiffre près (D468).
  - **Ce que porte une ligne** : trois couleurs de sol (A principale, B grandes taches, C taches rares), texture de détail CC0 (taille d'une répétition 900 cm, force 70 % par défaut), soleil (couleur, force, hauteur, cap), lumière du ciel (teinte, force), brume de hauteur (couleur, densité, distance de départ), teinte du décor d'identité (couleur et pourcentage) et densité du décor générique.
  - **Table des valeurs** (soleil : force en lux / hauteur / cap ; brume : densité réelle = valeur sur 10 000 / départ en cm ; décor : densité en % de la référence) :

    | Biome | Texture de détail | Soleil | Brume | Teinte du décor d'identité | Décor générique |
    |---|---|---|---|---|---|
    | Herbe fraîche | `grass_ground` | 10 / -50 / 30 | 0,012 / 2000 | aucune (0 %) | 100 % : fleur, touffe, buisson |
    | Steppe sèche | `sparse_grass` | 10,5 / -52 / 30 | 0,008 / 2500 | 35 % vers (176,150,96) | 70 % : herbe sèche, touffe, buisson |
    | Automne | `forest_ground_06` | 9,5 / -42 / 45 | 0,014 / 1800 | 35 % vers (150,96,48) | 90 % : feuilles mortes, touffe, buisson |
    | Forêt sombre | `forest_ground_06` | 7,5 / -42 / 15 | 0,018 / 1500 | 40 % vers (40,52,44) | 110 % : fougère, touffe, buisson |
    | Neige | aucune (force 0 %) | 10,5 / -48 / 60 | 0,010 / 2000 | 70 % vers (235,242,250) | 60 % : touffe gelée, buisson nu |

  - **Neige sans texture de sol** : `DetailTexture` vide et force 0 tant qu'aucune texture CC0 de neige n'est choisie (D660) ; seules les trois couleurs de sol (gris-bleu clair, 0,55 / 0,58 / 0,62 pour A) donnent la neige.
  - **Bornes de lisibilité** (`HOLBiome::LightsInBounds`, testées sur les cinq lignes par `HOLBiomeRules_Test.as`) : couleurs de soleil et de ciel entre 840 et 1000 millièmes avec un écart de 120 % au plus ; soleil 7 à 12 lux, hauteur -70 à -35, cap -30 à 80 ; ciel 850 à 1300 millièmes ; brume 300 à 1000 millièmes avec un écart de 200 % au plus, densité 0,004 à 0,025, départ 0 à 4000 cm. Ce sont les bornes de `BOUNDS` de `Tools/Editor/maps/ambience.py`, pour que couleurs d'équipe, cercles de sélection, barres de vie et ressources restent lisibles (D258, D265).
  - **Le choix du salon** : liste de six choix (`HOLBiomeLabel::Choices`, écran `HOLNewGameScreen.as`) : « Défaut : <biome de la carte> » puis les cinq biomes dans l'ordre de la table ; clés de la configuration de partie `default, fresh_grass, dry_steppe, autumn, dark_forest, snow` (`Manager/HOLManager/Lobbies/LobbyRules.cs`, `Biomes`, défaut `default`). Libellés localisés (espace `HOLBiomes`, `Game.po`).
  - **Biome propre de chaque carte** (`Tools/Data/Maps.csv`, colonne `Biome`) : Plain `fresh_grass`, Steppe `dry_steppe`, Hinterland `fresh_grass`, ElDorado `dry_steppe`, Cols `snow`, Forest `dark_forest`, Fords `fresh_grass`, Crown `autumn`. **Cette colonne ne sert qu'à l'étiquette « Défaut : ... » du salon** (seul lecteur : `HOLNewGameScreen.as`).
  - **Application au monde** (`UHOLBiomeApplier`, sous-système de script, regarde toutes les 0,25 s) : la clé de la partie ou `hol.Biome.Index` (0 à 4, remplace la partie ; -1 par défaut) donne le biome voulu ; sur changement il retire le décor posé, mémorise l'aspect de la carte (soleil, ciel, brume, sol), pose le sol, les lumières et la brume (`ApplyToWorld`), pose le décor générique (`LayDecor`) puis recolore le décor d'identité (`RecolorIdentityDecor`). **Retour à « Défaut »** : l'aspect mémorisé est rendu (`RestoreMapLook`), le décor d'identité retrouve sa matière.
  - **« Défaut » ne pose rien** : `HOLBiomeApply::WantedBiome` rend -1 pour la clé `default` (et pour une clé inconnue) ; le monde garde alors **l'aspect cuit dans le fichier de la carte** (`ambience.py`), sans passer par la ligne de table du biome propre de la carte ; l'étiquette du salon annonce donc un biome dont le jeu ne lit pas la table.
  - **Sol** : seules les instances `MI_Ground_*` de la carte sont reprises (rendues dynamiques une fois puis réutilisées) ; une autre matière dynamique n'est jamais recolorée.
  - **Décor générique** (`HOLBiomeDecor::Plan`, `HOLDecorRules.as`, port de `decor_transforms` de `Tools/Editor/maps/common.py`, mêmes nombres que le Python vérifiés par `HOLDecorRules_Test.as` et `Tools/Tests/biome_decor_golden.py`) : un emplacement par type de la liste du biome (3 types, 2 pour la neige) ; **densités de référence provisoires** 60, 30, 20 par hectare pour les trois premiers emplacements (`ReferenceDensities`, au milieu de ce que demande le décor cuit des cartes ; les cartes n'ont pas encore leurs propres densités) ; nombre posé = référence × densité du biome ÷ 100, **au moins 1** si la référence en pose (un biome est plus clairsemé, jamais nu, D566) ; graine de disposition `hol.Biome.LayoutSeed` (1 aujourd'hui) ; distance de dégagement **800 cm** autour des emplacements de départ, des champs et blocs de sources ; au plus 30 essais par place ; coupé à **12 000 cm** comme le décor cuit ; taille tirée entre 0,75 et 1,25 du type.
  - **Aspect de chaque type de décor** (`HOLBiomeDecor::Look`, formes de base du moteur, aucune nouvelle illustration ; taille X/Y/Z en % ; couleur mate en millièmes linéaires) : touffe cône 55/55/60 (75,115,35) ; buisson sphère 150/150/70 (110,90,40) ; herbe sèche cône 50/50/75 (200,170,75) ; feuilles mortes sphère aplatie 90/90/12 (190,100,40) ; fougère cône 65/65/50 (40,90,30) ; touffe gelée cône 55/55/55 (550,620,700) ; buisson nu sphère 110/110/60 (70,55,40) ; fleur (aussi le type de repli) sphère aplatie 45/45/28 (450,450,400).
  - **Purement visuel** (D656) : le décor posé n'a **aucune collision** (`NoCollision`) et **aucune ombre** (`SetCastShadow(false)`) ; le décor d'identité garde forme, place, tour et taille, seule la couleur change (`HOLBiome::Recolor`, mélange entier arrondi vers le bas : même résultat serveur et clients) ; un objet de jeu (`bGameObject`) revient intact. Aucune ligne du poseur ne touche la mini-carte (D655 tenu par absence d'accès, pas par une règle écrite).
  - **Décor d'identité** : les composants cuits `Decor_<type>` de la carte sont recolorés, la matière et la couleur d'origine mémorisées et rendues au retour à « Défaut » ; la teinte passe par l'octet sRGB (`IdentityColorOf` : linéaire -> 8 bits -> règle -> linéaire).

### A valider

  - **« Défaut » ne lit pas la table du biome de la carte** : le salon dit « Défaut : Neige » pour Cols, mais le jeu garde la lumière cuite de la carte ; est-ce voulu (la carte reste telle qu'elle est) ou « Défaut » doit-il poser la ligne `snow` de la table ? À trancher ; aujourd'hui les deux aspects peuvent différer.
  - **Neige sans texture** : aucune texture de sol CC0 choisie ; le sol de neige reste des couleurs unies.
  - **Densités de référence communes** (60, 30, 20 par hectare) : provisoires, identiques pour toutes les cartes ; chaque carte devrait nommer les siennes.
  - **Valeurs de table provisoires** : tout est à juger sur captures (D660) ; l'état du jugement de l'utilisateur n'est pas lu dans le code.
  - **Lecture à refaire** : aucun test lancé ; les chiffres viennent des tables lues, pas d'un essai en jeu ; la lisibilité des couleurs d'équipe sur les cinq biomes n'est pas vérifiée ici.

## Avancement
- Chapitre Valeurs actuelles (lues dans le code) ecrit par HALDIR-1027 (branche haldir-v6-0935, commit e40a31ffb, docs seules, rien lance) ; reste : 5 points A valider (Defaut ne lit pas la table du biome de la carte, neige sans texture, densites de reference communes).

## Tâches
- [x] {prio:266 wt:Sauron} (script, Biomes, D656) Recolorer le decor d'identite de la carte (HOLBiome::RecolorIdentity via HOLBiomeApply::IdentityColorOf, HOLBiomeApplier.RecolorIdentityDecor) : branche biome-recolor-1315, 3 commits (SAURON-1320), tests 2855/2855, a voir en jeu (Cols en neige).

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 ajoutée (prio:266).
- 2026-12-12 13:41 SAURON-1320 : decor d'identite recolore par le biome (HOLBiomeApplier.RecolorIdentityDecor sur les composants Decor_<kind> du decor cuit ; matiere d'origine rendue au retour a la carte). Rouge 2852/2855 vu a 13:29, vert 2855/2855 a 13:40. Branche biome-recolor-1315, merge main non fait. Rendu en jeu non regarde.
- 2026-12-23 10:41 HALDIR-1027 : section Valeurs actuelles (lues dans le code) ajoutee a Biomes.md sur haldir-v6-0935 (e40a31ffb, merge main b0d834502). Constat : la regle est codee (5 lignes de table, liste du salon a 6 choix, poseur UHOLBiomeApplier, decor generique + recoloration du decor d identite) alors que l en-tete de la Regle dit rien code. A valider : Defaut (cle default) ne pose rien, le monde garde l aspect cuit de la carte, donc l etiquette Defaut du salon peut differer du monde. Docs seules, aucun test lance.
