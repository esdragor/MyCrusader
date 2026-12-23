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

## Avancement
- Chapitre Valeurs actuelles (lues dans le code) ecrit par HALDIR-1027 (branche haldir-v6-0935, commit e40a31ffb, docs seules, rien lance) ; reste : 5 points A valider (Defaut ne lit pas la table du biome de la carte, neige sans texture, densites de reference communes).

## Tâches
- [x] {prio:266 wt:Sauron} (script, Biomes, D656) Recolorer le decor d'identite de la carte (HOLBiome::RecolorIdentity via HOLBiomeApply::IdentityColorOf, HOLBiomeApplier.RecolorIdentityDecor) : branche biome-recolor-1315, 3 commits (SAURON-1320), tests 2855/2855, a voir en jeu (Cols en neige).

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 ajoutée (prio:266).
- 2026-12-12 13:41 SAURON-1320 : decor d'identite recolore par le biome (HOLBiomeApplier.RecolorIdentityDecor sur les composants Decor_<kind> du decor cuit ; matiere d'origine rendue au retour a la carte). Rouge 2852/2855 vu a 13:29, vert 2855/2855 a 13:40. Branche biome-recolor-1315, merge main non fait. Rendu en jeu non regarde.
- 2026-12-23 10:41 HALDIR-1027 : section Valeurs actuelles (lues dans le code) ajoutee a Biomes.md sur haldir-v6-0935 (e40a31ffb, merge main b0d834502). Constat : la regle est codee (5 lignes de table, liste du salon a 6 choix, poseur UHOLBiomeApplier, decor generique + recoloration du decor d identite) alors que l en-tete de la Regle dit rien code. A valider : Defaut (cle default) ne pose rien, le monde garde l aspect cuit de la carte, donc l etiquette Defaut du salon peut differer du monde. Docs seules, aucun test lance.
