[GDD](../../../GDD.md) > Carte

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## 8. Carte

### 8.1 Terrain

Le terrain influence le déplacement, la visibilité, le positionnement, la défense, les lignes de tir et les événements.

Types possibles : forêt, plaine, montagne, marais, rivière, volcan, ruines, zones sacrées, zones corrompues.

Le terrain doit créer des décisions, pas seulement des bonus numériques.
**Acquis :** la hauteur modifie le combat. Les tireurs placés plus haut que leur cible reçoivent un bonus (§ 6.2, D23).

**Effets de terrain *(décision D33)* : peu de règles, mais fortes et lisibles.**

| Terrain | Effet |
|---|---|
| **Forêt** | bloque la vision (embuscades) ; ralentit la cavalerie et le siège ; **pas de couvert** (supprimé, D796) |
| **Marais** | ralentit tout le monde ; **empêche la charge** de la cavalerie lourde |
| **Gué / rivière** | passage étroit, ralentissement ; défense réduite pour les unités dans l'eau *(écart sur la carte Les Gués, D496 : eau infranchissable hors des gués, gués sans ralentissement, pont large, § 8.5)* |
| **Route** | vitesse augmentée |
| **Hauteur** | bonus des unités à distance (D23) |
| **Zones sacrées / corrompues** | bonus pour la faction alignée, léger malus pour la faction opposée ; **sur les cartes compétitives, créées uniquement par des capacités de faction** (D40) |

**⚠️ Points de vigilance pour l'équilibrage :**

- **Symétrie des cartes :** forêts, marais, gués, routes et hauteurs (et, hors compétitif, zones sacrées ou corrompues) sont répartis de façon équitable entre toutes les positions de départ, de 2 à 8 joueurs.
- **Zones alignées *(décision D40)* : cartes compétitives neutres.**
  - Sur les cartes compétitives (classées), **la carte ne pose aucune zone sacrée ou corrompue**. Ces zones n'existent que si une capacité de faction les crée : elles sont **temporaires, visibles et contrables**.
  - Les zones alignées posées par la carte restent possibles sur les cartes non classées et dans les scénarios.
  - Pas d'affinité de terrain par faction : le terrain (forêt, marais, etc.) agit de la même façon pour tout le monde. Cela reste cohérent avec l'élite purement statistique des Héritiers (D39).
- ~~**Couvert en forêt**~~ : **supprimé (D796, 2026-11-14)** : la forêt ne réduit pas les dégâts à distance ; le point de vigilance sur l'Archer de l'Aube tombe avec lui.
- **Marais anti-charge :** il ne doit pas annuler entièrement une faction à cavalerie lourde sur une carte riche en marais.
- **Valeurs :** à régler en test, avec des modificateurs modérés. La règle doit se *sentir* sans décider seule d'une bataille.

### 8.2 Brouillard de guerre

Le joueur ne voit pas toute la carte. La vision dépend des unités, bâtiments, héros, tours, éclaireurs et capacités.

La reconnaissance est une ressource stratégique. Le Cercle de l'Ombre doit exceller dans cette dimension.

**Règles du brouillard** *(séance du 2026-10-23, § 22)* :

- **Carte au départ *(décision D381)*** : **noire** (inexplorée : ni terrain, ni ressources, ni bases), comme AoE2 et AoE4 ; option de partie **« Carte explorée »** cochable au lancement (terrain et ressources révélés, unités et bâtiments ennemis cachés hors de vue), pour l'entraînement, les tournois ou les parties rapides.
- **Mémoire sous le brouillard *(décision D382)*** : comme AoE, une zone explorée hors de vue garde le **terrain**, les **ressources** et les **bâtiments ennemis tels qu'au dernier coup d'œil** (« fantômes », parfois déjà détruits), sur la carte et la mini-carte ; **jamais les unités**. Une destruction hors de vue ne s'apprend qu'en retournant voir (sauf le forum, D353).
- **Vue et terrain *(décision D383)*** : la vue est un **cercle par unité** ; une unité en **hauteur voit plus loin** (bonus modéré, comme AoE4) ; la **forêt bloque la vue à travers elle** (D33) sans rendre furtives les unités qui s'y trouvent. **La furtivité vient, pour l'instant, de zones dédiées posées par la carte** *(précision de l'utilisateur)*, ni forêt ni hautes herbes : les unités qui s'y tiennent sont cachées, sauf pour un ennemi tout proche ou entré dans la zone (comme les bosquets d'AoE4). Placement symétrique (level design).
- **Protection par le réseau *(décision D518)*** : le serveur n'envoie à chaque joueur que ce que **son camp voit ou a exploré** (unités, bâtiments, ressources) ; la réplication des unités se fait **par camp** (D270 refaite), pas à tous. Un client modifié ne lit pas la carte. Les règles de jeu restent aussi côté serveur.
- **Trois modes *(décision D522)*** : **Normal** (défaut), **Carte explorée** et **Sans brouillard** (tout visible), tous trois au menu et au salon ; Sans brouillard est aussi le défaut des tests et des scénarios. *Réalisation (F8, 2026-10-31)* : le mode est le champ `fogMode` de la configuration de partie (menu « Brouillard », réglage du salon `settings.fog`, `match.json`) ; absent du fichier = Sans brouillard ; la console `hol.Fog.Mode` (0 à 2) le remplace, -1 suit la configuration.

### 8.3 Exploration

La carte contient : ressources, passages, points élevés, objectifs, ruines, monstres, événements, ressources contestées.

Explorer donne : information, XP potentielle, opportunités, accès à des ressources. Le scouting doit être une activité stratégique réelle.

### 8.4 Unités neutres et monstres

Les créatures neutres peuvent protéger des ressources, occuper des ruines, bloquer des passages, devenir des objectifs, ou être exploitées par certaines factions :

- Enfants du Dragon : interaction avec les créatures **mise de côté *(D315)*** (la faction n'a plus de bêtes depuis D149 ; à reprendre avec les camps) ;
- Cercle de l'Ombre : utilisation de créatures comme diversion ;
- Légions Noires : réanimation éventuelle de certains cadavres.

**Présence légère et ciblée *(décision D32)*, après le prototype :**

- **Quelques camps par carte**, placés symétriquement, qui **gardent quelque chose de précieux** : gisement riche, passage stratégique.
- **Pas de réapparition :** un camp nettoyé l'est pour la partie.
- **XP modérée**, comptée dans la part « Exploration + Événements » (~15 %, D05).
- Point d'appui pour les mécaniques de faction : cadavres (Légions Noires), diversion (Cercle de l'Ombre) ; celle des Enfants du Dragon est mise de côté avec les camps *(D315)*.
- Pas de chasse aux monstres façon Warcraft 3 : le combat contre les neutres reste une décision ponctuelle, pas une voie de progression.

### 8.5 Tailles et cartes *(décisions D490 à D496)*

**Cinq tailles nommées *(D490)*, chacune faite pour un nombre de joueurs**, aux proportions des tailles d'AoE2 ramenées à la plus grande carte (880 m, D344) ; 8 joueurs au plus (D01) :

| Taille | Faite pour | Côté |
|---|---|---|
| **Petite** | 2 joueurs | 440 m (110 cases) |
| **Moyenne** | 4 joueurs | 616 m (154 cases) |
| **Normale** | 6 joueurs | 732 m (183 cases) |
| **Grande** | 8 joueurs | 808 m (202 cases) |
| **Immense** | 8 joueurs, plus de place | 880 m (220 cases) |

- **La taille fixe le nombre de places** : une taille trop petite pour les joueurs déjà assis est grisée, les places au-delà de la taille sont fermées.
- **Un fichier par carte et par taille *(D491)***, fait par la **recette** de la carte, qui reçoit la taille. On choisit la **carte** puis la **taille**, dans deux listes.
- **Places de départ *(D492)*** : en cercle (2 face à face, 4 aux points cardinaux, 6 et 8 réguliers) ; **tirées au hasard** au lancement selon la graine de la partie. Avec l'option **« Équipes ensemble »**, cochée par défaut, les alliés sont côte à côte.
- **Ressources au choix de chaque carte *(D493)*** : chaque carte place ses ressources, dans la base de chaque joueur comme sur le reste de la carte. Seule règle commune : l'équité entre les places (§ 8.1).
  - *Exemple* : une carte **El Dorado** sans or dans les bases, mais avec beaucoup de mines au centre.
  - **Plaine** : la même base à toutes les tailles (bois, baies, pierre et or à ~60 m). Les ressources neutres, entre voisins et au centre, sont ajoutées selon la place libre.

**Cartes du prototype *(D496, D498)*** — retenues pour le prototype, chacune avec sa recette appelée par taille :

- **El Dorado** : pas d'or dans les bases, un amas de filons d'or au centre, entouré de marais.
- **Les Gués** : une rivière coupe la carte, et **l'eau ne se traverse pas**, sauf aux **passages où l'eau est basse**. Au milieu, un **pont large** : une armée y passe en formation, alors qu'aux passages elle défile en file. Le pont peut être détruit par le siège, et les villageois le refont **gratuitement**.
  - **Écart avec D33** : sur cette carte, les gués **ne ralentissent pas**.
- **La Forêt profonde** : une forêt dense entre les bases, avec des clairières et des routes ; les routes sont rapides mais exposées.
- **La Couronne** : les bases sont sur des plateaux autour d'une cuvette centrale riche, avec peu de rampes.
- **La Steppe** : une plaine ouverte, avec des ressources éparpillées en petits gisements ; on s'étend tôt et il n'y a aucun point unique à tenir.
- **Les Cols** : des montagnes découpent la carte en 2 ou 3 couloirs entre les bases, chacun avec ses ressources et ses hauteurs.
- **L'Arrière-pays** : le centre est vide. Les richesses sont derrière chaque base, en bord de carte, et on y accède par des chemins qui longent les bords.

**Décor et vides *(D566, D576, D578)*** — rien qui ne serve au jeu : pas de décor générique ni de remplissage. Une carte peut avoir **son** décor d'identité si elle en a besoin pour se lire (rochers en montagne, sable ou terre brune en terrain aride, sable ou roseaux au bord de l'eau), décidé carte par carte. Les grands espaces vides sont acceptés pour l'instant (à rediscuter avec le gibier et les points d'intérêt).

**Biomes *(D651 à D656, 2026-11-03 ; chantier `BiomeInProgress.md`, rien codé)*** — l'**hôte** choisit au salon, pour tous les joueurs, un **biome** qui change l'ambiance visuelle de la carte : **couleur et texture du sol, soleil, ciel, brume, et décor posé**. **Cinq biomes pour commencer** : herbe fraîche, steppe sèche, automne, forêt sombre, neige. **N'importe quel biome sur n'importe quelle carte** (la Forêt en neige, Les Cols en herbe fraîche). La carte **garde les formes de son décor d'identité** (D576 : rochers de Cols, roseaux d'El Dorado, au même endroit), que le biome **recolore** (Cols en neige : rochers blancs givrés), et le biome **remplace le décor générique** (fleurs, touffes, buissons) par le sien. **Purement visuel** : aucun effet sur la navigation, les ressources (arbres à bois, or, pierre, baies), les rochers de jeu, l'IA ni les neutres ; **aucune ombre** (D258), **mat, aucun reflet ni post-traitement** (D265). La **mini-carte ne reprend pas** la couleur du sol du biome.

## Décisions

**D651** (B-Q1, demande « un système de biome réglable dans le salon pour changer l'ambiance », § 8 Carte) : le biome est un **réglage du salon choisi par l'hôte, pour tous les joueurs** (comme la carte et la taille), pas une option vidéo locale : tous voient la même ambiance, les captures se comparent. Écartées : un choix par joueur (deux joueurs voient deux jeux), hôte + remplacement local.

**D652** (B-Q2, § 8, précise D651) : le biome change **aussi le décor posé** (arbres de décor, touffes), en plus du sol, du soleil, du ciel et de la brume. Conséquence technique notée au journal : le décor, aujourd'hui cuit dans chaque fichier de carte par la recette Python, doit être **généré au chargement** (même algorithme, même graine chez tous) ; cuire cartes × biomes × tailles de fichiers n'est pas viable.

**D653** (B-Q3, § 8, précise D651) : **cinq biomes pour commencer** : **herbe fraîche, steppe sèche, automne, forêt sombre, neige**. Leurs valeurs (couleurs du sol, soleil, ciel, brume, décor générique) seront proposées sur captures et jugées par l'utilisateur ; la neige demandera sans doute une texture de sol propre.

**D654** (B-Q4, § 8, précise D651) : **n'importe quel biome s'applique à n'importe quelle carte** ; pas de liste de biomes permis par carte.

**D655** (B-Q5, § 8 et interface, précise D651) : la **mini-carte ne reprend pas** la couleur du sol du biome.

**D656** (B-Q6, § 8, précise D576 et D652) : **la carte garde les formes de son décor d'identité** (rochers de Cols, roseaux d'El Dorado, aux mêmes endroits) et **le biome les recolore** (Cols en neige : rochers blancs givrés) ; le biome **remplace le décor générique** (fleurs, touffes, buissons) par le sien (neige : touffes gelées, buissons nus). Les recettes de cartes séparent donc le décor d'identité du décor générique. Écartées : le biome remplace tout (la carte perd ce qui la rend lisible), le biome s'ajoute sans recolorer (rochers gris sur sol blanc). **Aucun effet de jeu** : navigation, ressources, rochers de jeu, IA et neutres inchangés ; D258 et D265 restent en vigueur.

**D660** (Biomes B0/B1, § 8, règles pures de Faramir du 2026-11-03, **valeurs provisoires à confirmer**) : le premier choix de la liste du salon est « défaut de la carte » (`MapDefault` = -1) ; le biome neige ne porte aucune texture de sol tant qu'une texture CC0 n'est pas choisie ; les couleurs des 5 biomes sont celles des ambiances de `ambience.py`.

**D664** (§ 8 Cartes, même réponse) : **la Steppe double encore ses arbres** : 600 par joueur, Immense 720 (900 ne tient pas : la Steppe Immense à 900 n'est pas résolue en 7 min, 720 en 412 s hors éditeur), en bosquets de 30 à 40 arbres (son esprit gardé). **Toutes les autres cartes** (Plaine, Forêt, Cols, Arrière-pays, El Dorado, Gués, Couronne) ont de **vraies forêts de 200 arbres ou plus** : blobs organiques à clairières, jamais des carrés de 16 ; budget 400 (Forêt 600, Immense 600 / 720), 2 ou 3 forêts de 200 à 230 arbres par joueur.

> Note de lecture (découpage des docs, D664) : en partie remplacée : restent les forêts de 200 arbres ou plus à clairières et les bosquets de 30 à 40 de la Steppe ; les nombres d'arbres ont changé le 2026-11-05 (réponse de l'utilisateur sans numéro D), voir « À VÉRIFIER ».

**D665** (§ 8 Cartes et § 12 Volcan, même réponse) : **le sol n'est plus gris** : chaque carte hors Steppe a un sol texturé à elle (couleur unie, texture CC0, sans plaques ; cause du gris : la Plaine n'avait pas de `GROUND` et les cinq autres copiaient celui de la Steppe). **Un mesh d'autel**, placeholder assumé (2 marches noires, pilier noir, haut rouge, formes de base du moteur, sans collision ni ombre), dessiné sur le site d'autel de chaque carte à volcan, par le serveur comme par les clients. **À confirmer** : les couleurs des sols des Cols, Gués, Couronne et El Dorado sont un choix provisoire de la session (réglables), l'autel n'est pas encore vu à l'écran.

**D673** (Q-autel-gues = A, § 8.5 et § 12 Volcan, précise D607 et D665, réponse de l'utilisateur du 2026-11-04) : **sur Les Gués à 2 joueurs, l'autel du volcan se tient sur le pont du milieu**, au centre de la carte (symétrique, lieu disputé), comme le relais a été sorti de l'eau ; il laisse environ 9 m de passage sur les 16 m du pont (sans collision pour l'instant). Écartés : une berge tirée au sort, pas d'autel sur cette carte. À coder par le chantier Cartes (`fords.py`, site du volcan).

**D674** (CQ2 = A, § 8.5, précise D496, réponse de l'utilisateur du 2026-11-04) : **El Dorado, valeurs figées** : tout l'or du budget (10 000 par joueur, 15 000 en Immense) au centre, aucun dans les bases ; marais de 30 m de large autour de l'amas, qui ralentit tout à 60 % de la vitesse (`hol.Terrain.MarshSpeedPercent`). Réglables en test d'équilibrage. Écartés : marais plus dur, moitié de l'or à la maison.

> Note de lecture (découpage des docs, D674) : en partie remplacée : restent tout l'or au centre et le marais de 30 m à 60 % ; les montants d'or ont changé le 2026-11-05 (Q-Maps-Budget = B, sans numéro D), voir « À VÉRIFIER ».

**D675** (CQ-sols = A, § 8.5 et § 15, précise D665, réponse de l'utilisateur du 2026-11-04) : **une famille de teinte distincte par carte** pour les sols (Steppe paille/dorée, Plaine vert vif, Gués vert-bleu, Couronne rouge-brun, El Dorado ocre sable, etc.) afin qu'aucune paire de cartes ne se ressemble ; les couleurs sont préparées par le chantier Cartes et validées en un lancement de `maps_review`. Écartés : ne changer que la Steppe, laisser comme c'est.

**D758** (§ 8 et § 14.4, camps neutres, précise D611 à D613, réponse du 2026-11-09 à `Q-neutrals-ia-camps`) : **option B : l'IA évalue les camps neutres** (`CampPolicy` 1, valeur déjà codée dans `FHOLAIArmyData`) : un camp vu compte comme n'importe quel ennemi dans la marge de la vague (1,5), la vague attend d'être assez forte pour battre adversaires et camps vus, sans aller au camp exprès. Rien à changer. **Option C (nettoyer d'abord, cible de vague en plus) : après le prototype**, avec les vraies créatures. Écartée : A (ignorer).

**D767** (§ 8, cartes, précise le réglage `GLADE_FORCE`, réponse du 2026-11-09 à `E-glade-sweep`, Q15) : **les huit variantes de clairières (A à H) plaisent toutes : un style de clairières différent par carte** (B/C pour la Forêt, D/E pour la Plaine, G pour la Steppe, etc., styles de `Q-glade-style.md`) ; les forêts peintes à la main (Cols, Couronne, El Dorado, Arrière-pays, Plaine Normale, Forêt Moyenne) restent intactes. `GLADE_FORCE` reste 0 jusqu'à la régénération unique des 7 cartes, tâche à part.

**D776** (§ 8.4 et § 15, indicateur des camps neutres N7, précise D381 à D383, 2026-11-12, réponse du 2026-11-11 à `Q-neutrals-camp-indicator`, comme recommandé) : **Q1 = C : un client ne reçoit l'état que des camps déjà vus par lui** (le camp entre dans sa liste quand son brouillard l'a découvert, puis suit comme un bâtiment vu ; B, hôte et solo seulement, reste en place tant qu'aucune carte ne pose de camp) ; **Q2 = B : un point sur la minicarte, rouge = vivant, gris = nettoyé**, à la position du camp, aucun point pour un camp non découvert ; libellé de survol à fixer. Écartés : réplication de tous les camps, ligne de texte sous les sites, les deux. Dossier : `NeutralsInProgress.md`.

**D789** (§ 8.4 et § 15, minicarte, complète D776, 2026-11-12, réponse du 2026-11-12 à `Q-neutrals-camp-hover`, comme recommandé) : **A : rien au survol d'un point de camp neutre pour le prototype** (la minicarte n'a pas de survol ; la couleur rouge / gris porte l'information). Écartés : B (infobulle « Camp neutre : N gardes »), C (survol de tous les points). Dossier : `NeutralsInProgress.md`.

**D796** (§ 8.1 Effets de terrain, retire une partie de D33, 2026-11-14, réponse du 2026-11-14 à `Q-forest-cover`, hors des options proposées) : **on supprime le couvert des forêts : la forêt ne réduit PAS les dégâts à distance reçus** (ni zone peinte, ni arbres proches, ni pourcentage : Q1 et Q2 deviennent sans objet). La forêt garde ses autres effets : elle **bloque la vue à travers elle** sans rendre furtif (D383) et **ralentit la cavalerie et le siège** (pas encore codé, valeur à fixer). Conséquence : la règle pure du couvert (`HOLTerrain::InForest`, `DamagePercentAt`, `ScaledDamage`, zone `Forest`, arbres, cvars `hol.Terrain.ForestByTrees` et `hol.Terrain.ForestRangedPercent`, F1 de `ForestFordInProgress.md`) et l'étape F2 (lecture par le combat) n'ont plus de raison d'être. Journal : `ForestFordInProgress.md`.

> Note de lecture (découpage des docs, D796) : en partie remplacée : le ralentissement de la cavalerie et du siège, gardé ici, est supprimé par D844 ; restent la suppression du couvert et la vue bloquée.

**D810** (Forêt lente et gué, § 8.1, reste de D33, 2026-11-15, réponse à `Q-forest-ford`) : **Q1 A** : « être en forêt » (et « sur un gué ») = une **zone peinte par la carte**, comme le marais et la route ; une clairière laissée par les bûcherons reste lente tant que la zone n'est pas repeinte (le couvert est supprimé, D796). **Q2 A** : **cavalerie 80 %** de la vitesse en forêt, **siège 70 %**, **dégâts reçus 120 %** sur un gué (défend comme à 83 %) ; l'infanterie n'est pas ralentie. Sur *Les Gués* (D496) la défense réduite est gardée (défaut codé, non contredit). Valeurs dans `FHOLTerrainSettings` (`HOLTerrainRules.as`) ; branchement C++ du mouvement et du combat à faire. Journal : `TerrainForestFordInProgress.md`.

> Note de lecture (découpage des docs, D810) : en partie remplacée par D844 (plus de 80 % ni 70 % en forêt) ; restent les zones peintes et les 120 % de dégâts reçus sur un gué.

**D824** (Zones de furtivité, § 8.2, D383, 2026-11-15, réponse à `Q-stealth`) : **Q1 A** : un ennemi « tout proche » (qui voit l'unité cachée) = **2 cases, 800 cm** (`hol.Stealth.RevealDistance 800`, défaut codé). **Q2 B** : **certaines cartes seulement**, celles à bosquets (par exemple une carte forestière, 2 à 4 zones symétriques) ; une carte ouverte reste sans zone (aucune carte n'en pose aujourd'hui : level design, `MapsInProgress.md`). **Q3 B** : un **bosquet d'arbres bas** distinct de la forêt **+ contour discret au sol** quand on survole ou qu'une de ses unités y entre ; ses propres unités dans la zone sont à demi transparentes. Rien n'est dessiné à ce stade. Journal : `StealthInProgress.md`.

**D841** (Terrain, `Q-terrain-regles-sans-appelant`, 2026-11-17 09:3x, réponse de l'utilisateur) : option **A**. On **branche D810** : le mouvement et le combat lisent les règles de forêt (F4 : cavalerie 80 %, engins 70 %), de gué (F5 : 120 % de dégâts reçus) et d'arrêt de charge en marais ; les règles et leurs tests restent. Le branchement touche le pas Mass (C++) : une tâche à part, avec build, chantier `TerrainForestFordInProgress.md`.

> Note de lecture (découpage des docs, D841) : en partie remplacée par D844 (F4 n'est plus lu) ; restent le gué F5 et l'arrêt de charge en marais.

**D844** (Terrain, forêt, `Q-terrain-formation`, modifie D810 et D841, 2026-11-17 ~15:3x, réponse de l'utilisateur « on enlève le ralentissement en forêt ») : **la forêt (F4) ne ralentit plus personne** (ni la cavalerie 80 %, ni le siège 70 %, isolés ou en bloc de formation) ; la question du bloc mixte disparaît. Le **gué F5 garde ses 120 % de dégâts reçus** (D810 Q2) et le **marais** (arrêt de charge, vitesse) reste. Le branchement de D841 ne lit donc plus F4 ; le code de F4 est à retirer ou neutraliser dans `HOLTerrainRules.as` / `FHOLTerrainSettings` (tâche à part).

**D863** (Brigands, complète D858 ; 2026-11-20 ~12:30, réponse à `Q-brigands-lancier`, option A) : les Brigands gardent le Lancier (`Camps.csv` garde `Spearman`), aucun changement. Fiche : `Docs\Archive\Retours_2026-11-20\Q-brigands-lancier.md` ; `NeutralsInProgress.md`.

**D887** (Furtivité, rendu de « à demi transparentes », précise D824 Q3 B ; 2026-11-22 ~22:05, réponse à `Q-stealth-rendu`, dans la conversation : « comme recommandé ») : **A, Masked + tramage**, lu dans le 5e float d'instance par les trois matériaux `M_UnitPlayerColor*`, **si la mesure de charge à 2000 unités est acceptable** ; sinon **C** (teinte / désaturation sans transparence). Aucun seuil n'est fixé : mesurer avant / après et montrer les chiffres. Écarté : B Translucent. Fiche : `Docs\Archive\Retours_2026-11-22\Q-stealth-rendu.md`.

**D520** (Brouillard — Mémoire et reconnexion, 2026-10-29, § 8.2) : **Le serveur garde, par camp, l'exploré et la liste des fantômes de bâtiments, et les renvoie à la reconnexion** (choix de l'utilisateur, conforme à la recommandation) ; le client fabrique ses fantômes quand l'acteur s'en va et les efface quand sa case revient en vue sans lui. Précise D382, D518. Écartés : l'exploré seul (carte grise sans bâtiments mémorisés), rien (reconnexion = carte noire).

**D521** (Brouillard — Cadence de la vue, 2026-10-29, § 8.2) : **Au pas fixe, seulement pour les observateurs qui changent de case** (choix de l'utilisateur, conforme à la recommandation) : un compteur par case et par camp, un disque ôté et un disque posé au changement de case, rien tant qu'un observateur reste dans sa case. Écartés : tout recalculer toutes les 0,2 s, tout reconstruire à chaque pas.

**D523** (Brouillard — Rayons de vue, 2026-10-29, § 8.2, § 8.3) : **Vue longue, façon AoE4** (choix de l'utilisateur, contre la recommandation A) : de départ, en cases de 4 m, **mêlée, Paysan et Homme d'armes 8**, **tireurs 10**, **héros 12**, **maison et camps 5**, **caserne et bâtiments de production 8**, **forum et centre secondaire 16**, chantier la moitié du fini, ruine 0 ; la vue dépasse toujours la portée d'au moins une case ; **valeurs provisoires, à régler en test** (colonne `SightRadius`, UnitStats.md). Écartés : vue plus courte façon AoE2, tableau de départ (6, 8, 9, 12).

**D525** (Brouillard — La texture chez le client, 2026-10-29, § 8.2) : **Le client calcule la texture du brouillard par la règle pure** depuis ce qu'il reçoit (observateurs de son camp, arbres des cases explorées), sans trafic (choix de l'utilisateur, conforme à la recommandation) ; un écart d'une case au bord de la vue est sans conséquence, ce que le serveur envoie restant la vérité. Précise D518. Écartés : grille envoyée par le serveur, calcul client avec empreinte de correction.

**D526** (Brouillard — Le bord de la vue, 2026-10-29, § 8.2) : **Délai de grâce d'environ 0,5 s avant de libérer l'emplacement d'une unité qui sort de la vue d'un camp** (choix de l'utilisateur, conforme à la recommandation) : l'unité reste envoyée, cachée à l'affichage, pendant ce délai ; si elle revient avant, rien ne change ; valeur à régler en test. Précise D518. Écartés : libérer tout de suite, grâce seulement pour les unités en mouvement.

**D562** (Brouillard — Le noir à l'écran, 2026-10-30, § 8.2) : **Le brouillard se dessine par un post-process** (F-Q3, choix de l'utilisateur après comparaison sur captures, conforme à la recommandation) : une texture de la grille (une valeur par case : 0 inexploré, environ 0,45 exploré, 1 en vue) du camp du joueur local, lue par la position du monde que le post-process reconstruit depuis la profondeur ; elle couvre le sol, les arbres, les rochers, les bâtiments et le ciel, aux bords doux d'une case. La même texture servira la mini-carte. Vérifié sur une scène chargée (centre, forêt, bande explorée, bord). Précise D381, D382. Écarté : un plan dédié au-dessus des objets (laisse le ciel, ne couvre pas ce qui dépasse sa hauteur).

**D564** (Carte — Budget de ressources par joueur, 2026-10-29, § 8.5) : **Un budget commun à toutes les cartes, par joueur et hors fermes** (M-Q4 = A, puis M-Q4b, choix de l'utilisateur ; `MapsInProgress.md`). Règle posée après l'essai de la Steppe (« pas assez de ressources de tout ») : **aucun problème de ressource avant au moins les trois quarts d'une partie classique (30 min, D02)**, sauf contre-ordre de la carte. Calcul de la séance : ~45 Paysans actifs en moyenne x 0,5 récolte/s x 1 350 s, soit ~30 000 récoltés dont un tiers par les fermes (infinies), marge x1,5. **Petite à Grande : 150 arbres (15 000 bois), 4 filons d'or (10 000), 2 filons de pierre (5 000), 15 buissons de baies (3 000) ; Immense seule à x1,5 : 225 / 6 / 3 / 23.** Un joueur = les sources dont sa place est la plus proche. Contrôlé par le test commun `Map.Table` (colonne `Budget` de `Maps.csv`). La Plaine, qui ne tient pas ce budget (180 sources pour 2 joueurs à Petite), est à remettre au budget après les nouvelles cartes.

> Note de lecture (découpage des docs, D564) : en partie remplacée : restent le principe du budget commun et la définition du territoire ; TOUS les montants et nombres d'arbres sont périmés (arbres : D663, D664, puis réglage du 2026-11-05 ; or, pierre et baies : réponse Q-Maps-Budget = B du 2026-11-05, sans numéro D), voir les lignes « À VÉRIFIER » ; El Dorado (D674) et La Couronne (budget `centre` de Maps.csv) ont leur or au centre ; la remise au budget de la Plaine est faite dans sa recette (budget `standard`).

**D565** (Carte — Positions naturelles, même carte à chaque partie, 2026-10-29, § 8.5) : **Des cartes qui ont l'air de cartes, sans hasard par partie** (M-Q5, M-Q6 = A, choix de l'utilisateur, après l'essai de la Steppe : « très robotique, les forêts sont des carrés ou des rectangles »). Les positions et les formes sont **naturelles** (bosquets organiques en blob, allongés ou en haricot, clairières, arbres isolés ; pastilles de baies irrégulières ; gisements lointains non alignés), mais **la carte est la même à chaque partie** : ni variantes tirées par partie, ni génération au lancement ; l'équité reste garantie par le budget par territoire (D564) et la couche proche identique. **Les forêts sont des paquets de 14 arbres** (demande de l'utilisateur à l'essai de l'Arrière-pays), répartis par territoire. Les obstacles naturels (rochers qui bloquent) sont permis sur les cartes en général mais **pas dans la Steppe**, dont le principe est l'inverse.

> Note de lecture (découpage des docs, D565) : en partie remplacée : les paquets de 14 arbres sont remplacés par les forêts de 200 arbres ou plus et les bosquets de 30 à 40 de la Steppe (D664), et les clairières par un style propre à chaque carte (D767) ; D652 prévoit de générer au chargement le décor posé seulement, avec la même graine chez tous ; le budget cité (D564) n'a plus les mêmes montants.

**D567** (Carte — Effets de terrain visibles et filons de tailles variées, 2026-10-30, § 8.5) : **M-Q2 = A : seuls les effets de terrain visibles** (marais, forêt, route, eau) ; couvert et hauteur viennent après le prototype. **M-Q9 = A, précisée : des filons de tailles variées, à valeur égale** : six types (500, 1 000, 2 500 standard et 5 000 d'or ou de pierre), mélangés par territoire à **valeur égale (10 000 or, 5 000 pierre, Immense x1,5, D564)**, soit 14 sources minérales par territoire au lieu de 9 à 11 ; pas de gibier avant le prototype (il demande la chasse). Reste M-Q3 (le pont des Gués, § 8.5), à poser avant la carte Les Gués.

> Note de lecture (découpage des docs, D567) : en partie remplacée : les tailles 500, 1 000, 2 500 et 5 000 et les totaux 10 000 or et 5 000 pierre (Immense x1,5) sont périmés (réponse Q-Maps-Budget = B du 2026-11-05, sans numéro D, voir « À VÉRIFIER ») ; le couvert en forêt est supprimé (D796) et la forêt ne ralentit plus personne (D844) ; M-Q3 est tranchée (D496, option A) ; El Dorado et La Couronne ont leur or au centre ; restent les effets visibles seuls, la hauteur après le prototype, la valeur égale par territoire et le gibier plus tard.

**D568** (Carte — L'Arrière-pays : poches et murs, 2026-10-29, § 8.5) : **Une poche derrière chaque base** (A-Q1 = A, choix de l'utilisateur), entre la base et le bord et dans les coins du carré : gros filons d'or et de pierre, grande forêt ; accès par les chemins du bord, jamais par le centre. **Poches cernées de longs murs de rochers irréguliers** (A-Q2 = A : affleurements, pas des lignes droites) avec une ou deux ouvertures sur un **couloir de bord d'environ 20 m** ; une ceinture de rochers entre le centre et le bord, aux rares passages. Le centre n'est plus vide (D566) : il est chargé de ressources. À Petite, Moyenne et Normale la poche est en **croissant** (ailes) ; ceinture à 26 m, ouvertures de 14 m (plan à tester). Budget standard (D564), clé `Hinterland`, noms « L'Arrière-pays », « The Hinterland », « 奥地 ».

> Note de lecture (découpage des docs, D568) : « Le centre est vide » (texte du § 8.5 sur L'Arrière-pays) est remplacé par cette décision et D566 ; l'obligation de remplir les vides est retirée (D578) ; les montants du budget standard cité (D564) sont périmés, voir « À VÉRIFIER ».

**D594** (Carte — Les Cols : une chaîne entre chaque paire de places, 2026-11-01, § 8.5) : **CQ4 = A** (réponse de l'utilisateur, conforme à la recommandation) : **une chaîne de montagnes (20 m de roche) entre chaque paire de places voisines**, du bord de la carte jusqu'à une place centrale libre (20 % du demi-côté), avec **2 cols de 16 m par chaîne** ; chaque base a son vallon, trois couloirs mènent chez le voisin (la place centrale et les deux cols), 8 joueurs = 16 cols. C'est la seule forme équitable pour toute place (mêmes passages autour de chacune). Réglages `HOL_COLS_PASSES` (1 à 3 cols) et `HOL_COLS_PLAZA`. Écartés : B (un massif en anneau autour du centre) ; C (1 ou 2 chaînes qui traversent la carte). Précise D492. Journal : `MapsInProgress.md` (C4).

**D595** (Carte — Les Gués : anneau d'eau à 4-8 joueurs, rivière droite à 2, 2026-11-01, § 8.5) : **CQ5 = C** (réponse de l'utilisateur, conforme à la recommandation) : **de 4 à 8 joueurs, un anneau d'eau** autour du centre (la forme des chaînes des Cols tournée sur chaque place) : les bases sont à l'extérieur, le centre riche de l'autre côté de l'eau, **un gué par base et un pont large devant chacune** ; **à 2 joueurs, une rivière droite** qui coupe la carte en deux moitiés (un joueur de chaque côté), un pont large au milieu et 2 gués de part et d'autre. M-Q3 = A reste : le pont tombé devient un chantier qu'un Paysan relève sans coût (D496). Écartés : A (anneau partout) ; B (rivière droite partout, inéquitable à 6 ou 8 joueurs). Précise D493. Journal : `MapsInProgress.md` (C7).

> Note de lecture (découpage des docs, D595) : précisée par le réglage de l'utilisateur du 2026-11-05 (sans numéro D, MapsInProgress.md archivé l. 543-545) : à 2 joueurs, la rivière va jusqu'au bout du sol, on ne la contourne pas par les bords de la carte.

**D596** (Carte — Forêt profonde : routes à 130 % ; Couronne sans hauteur, 2026-11-01, § 8.5) : **CQ6a = A, CQ6b = A** (réponses de l'utilisateur, conformes aux recommandations ; seuls les effets de terrain visibles, M-Q2 = A, D567) : les **routes de la Forêt profonde vont à 130 % de la vitesse** (zones rondes alignées en couloir de 8 m, sans effet sur la forêt ; le ralentissement de la cavalerie et du siège attend leur arrivée) ; **La Couronne est un anneau de falaises de roche, sans hauteur**, autour de chaque base, avec **une rampe de 16 m par base** vers une cuvette centrale riche : chaque base est un fortin à une porte ; pas de bonus de hauteur des tireurs (D23) avant le relief. Écartés : routes à 150 % ; pas de routes avant la cavalerie ; attendre le relief pour la Couronne. Précise D33 et D567. Journal : `MapsInProgress.md` (C5, C6).

> Note de lecture (découpage des docs, D596) : en partie remplacée : le ralentissement de la cavalerie et du siège en forêt n'est plus attendu, il est supprimé (D844) ; les « plateaux » du § 8.5 (La Couronne) sont, pour l'instant, ces anneaux de falaises sans hauteur.

**D611** (Neutres — Un camp charge à vue, 2026-11-01, § 8.4) : **NQ1 = A** (réponse de l'utilisateur, conforme à la recommandation) : **un camp neutre charge à vue** : dès qu'une unité adverse entre à ~15 m du poste, tout le camp charge, et rentre quand la menace est partie (laisse ~30 m) ; un camp est un obstacle actif, on l'évite ou on le prépare, l'éclaireur isolé se fait tuer, un passage gardé est vraiment fermé. Réglage `hol.Camp.Aggro` 0 (par défaut). Écartés : B (seulement quand on l'attaque) ; C (à vue pour les armées seulement). Précise D32. Journal : `NeutralsInProgress.md`.

**D612** (Neutres — L'XP d'un camp nettoyé est partagée au prorata des dégâts, 2026-11-01, § 8.4) : **NQ2 = C** (réponse de l'utilisateur, conforme à la recommandation) : l'XP d'un camp nettoyé (modérée, famille « Exploration + Événements », D05) est **partagée au prorata des dégâts** de chaque propriétaire (les points perdus à l'arrondi vont au plus gros) ; personne n'est volé ni ne perd tout ; la somme fait toujours l'XP du camp. Réglage `hol.Camp.Credit` 2 (par défaut). Écartés : A (le dernier coup) ; B (le plus de dégâts prend tout). Précise D32. Journal : `NeutralsInProgress.md`.

**D613** (Neutres — Des brigands au prototype, des créatures ensuite, 2026-11-01, § 8.4) : **NQ3 = C** (réponse de l'utilisateur, conforme à la recommandation) : au prototype, un camp neutre est fait de **« brigands »** : les types existants (Lancier, Homme d'armes, Archer, Arbalétrier) appartenant au neutre, de couleur grise ; **de vraies créatures** (loups, ogres...) viendront après le prototype, avec leurs stats et modèles. Les camps sont une liste de types dans une table `Tools/Data/Camps.csv` : on y met les créatures le jour où elles existent, sans rien refaire. Écartés : A seule (jamais de créatures) ; B seule (créatures avant le prototype). Précise D32. Journal : `NeutralsInProgress.md`.

> Note de lecture (découpage des docs, D613) : « Après le prototype » (§ 8.4, D32) ne vaut plus que pour les vraies créatures ; les Brigands gardent le Lancier (D863).

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D33, D810, D844) : Gué hors de la carte Les Gués : le tableau du § 8.1 (D33) dit « ralentissement » et « défense réduite » ; D810, D841 et D844 ne donnent que les 120 % de dégâts reçus, sans valeur de ralentissement ni suppression écrite, et le code (HOLTerrainRules.cpp) ne ralentit que le marais (la forêt est à 100 %) ; à trancher : le ralentissement au gué est-il abandonné ou reste-t-il à chiffrer ?

- À VÉRIFIER (découpage des docs, rien changé ; D674) : Or du budget, tout au centre à El Dorado : D674 (2026-11-04) dit 10 000 par joueur (Immense 15 000) ; la réponse Q-Maps-Budget = B du 2026-11-05 (jamais numérotée, MapsInProgress.md archivé l. 546) et les données disent 21 000 (Immense 25 000), avec des filons de 2 000, 2 500, 3 000 et 4 000 ; vérifié dans SourceTypes.csv, MINERAL_AMOUNTS de common.py et HOLMapTableTests.cpp, pas dans les fichiers de carte ; tout l'or au centre, la largeur (30 m) et la vitesse (60 %) du marais concordent avec le code ; montants à confirmer et à numéroter.

- À VÉRIFIER (découpage des docs, rien changé ; D663, D664) : Arbres par joueur : D663 et D664 disent 400 (Immense 600), Steppe 600 (Immense 720), Forêt profonde 600 (Immense 720) et 2 ou 3 forêts par joueur ; le réglage de l'utilisateur du 2026-11-05 (« x3 sauf Steppe x1,5 », confirmé à 12:27, jamais numéroté, MapsInProgress.md archivé l. 543-551) et les recettes disent 1 200 (Immense 1 800 ; facteur réduit pour Cols Grande x2, Cols Immense et Arrière-pays Normale x2,5) et Steppe 600 (Immense 900) ; pour la Forêt profonde, la recette dit 1 200 (Immense 1 800) et 2 400 pour la Moyenne peinte ; le même journal redit « 400 arbres/joueur » le 2026-11-08 (l. 710) ; vérifié dans steppe.py, plain.py, forest.py et les planchers de HOLMapTableTests.cpp, pas dans les fichiers de carte ; valeurs à confirmer et à numéroter.

### Unités et héros

- Sites sacrés : S5 à S7 en tâche ; autres étapes (S8 à S13 : IA, visuel, clôture) à vérifier dans le journal archivé ; chiffres (rayon, prise, or, nombre) à régler

### Cartes (branche `maps`, Haldir, FUSIONNÉE dans `main` le 2026-11-06, 584f434, rien poussé)

- Cartes : faites et dans main ; reste en tâches : la régénération unique et `bSitesLaidByMaps` (encore `false` dans main le 2026-12-01)
- Bord de la carte : validé par l'utilisateur (`edge_walk_4`) ; capacité de héros et point de ralliement hors limites à vérifier
- Cartes : `sizes`, `aiduel`, `crossings` et `hinterland_paths` n'ont pas été rejoués juste après la fusion 584f434 : les rejouer avec la régénération unique
- Cartes : forêts « en blobs » à balayer dans l'éditeur (à vérifier)
- El Dorado : marais 30 m à 60 % et tout l'or au centre figés (D674, 2026-11-04). Sols : une teinte distincte par carte (D675, à coder, valider par `maps_review`). Non mesuré : coût en i/s du sol CC0 à 2 000 unités non mesuré

### Brouillard de guerre *(`FogInProgress.md`)*

- F0-F9 dans `main` ; reste `-Full` et mesures de clôture, essai de l'utilisateur sur les fantômes / arbres (à vérifier), contrôle `netfogview` (coupe d'arbres vue) écrit, à jouer ; image du brouillard d'un éliminé non vue

### Forêt et gué, reste de D33 (chapitre B4) *(`ForestFordInProgress.md`, worktree Haldir, branche `maps`, DANS main depuis la fusion groupée 2026-11-13 21:23 (15bbd25) : règle pure F1 `InForest` dans `Script/Terrain/HOLTerrainRules.as`)*

- Forêt et gué : D810 tranché, branchement F4 / F5 en tâche ; F2 (couvert en forêt contre les tirs, lu par le combat) à vérifier

### Unités neutres et camps *(`NeutralsInProgress.md`)*

- N1-N5 et table `Camps.csv` dans `main` ; NQ1 / NQ2 tranchés (D611-D612) ; reste N2 (placement dans les cartes), N7 (affichage)
- Camps neutres, N7 (indicateur) : `HOLCampSubsystem::GetCampState` n'est pas appelé par le script (2026-12-01) ; liaison C++ et pose des camps (N2) à vérifier

### Retours d'essai

- Neutres : `melee_loops` partiel, allers-retours #7 / #9 et rotations du siège 0 (2026-11-06) ; état plus récent dans les tâches de mêlée

## Tâches

- [ ] {prio:207 wt:Galadriel} (C++, D810 Q-forest-ford = A + A) branchement F4 / F5 : zone peinte, cavalerie 80 %, siege 70 % en foret, degats recus 120 % sur un gue (HOLTerrainRules.as aux valeurs A) ; `TerrainForestFordInProgress.md` (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:230 wt:Glorfindel} (C++) Sites sacrés : S5 vue répliquée et visibilité, S6 or, S7 option de partie, colonne unité sainte (S10 victoire faite) ; `SacredSitesInProgress.md`. | Glorfindel-30 2026-11-11 16:55 : S5 vue répliquée PROUVÉE sur le réseau (netfog/netfogoff PASS, de32993, net-playtest) ; reste S6 UI, S7, S3 colonne sainte. | Glorfindel 2026-11-13 18:3x : S7 NON COMMENCE (appels epuises sur L54). | Glorfindel 2026-11-13 18:5x (sans C++) : S7 partie script FAITE (HOLSiteOption.as, rouge 86e5118, vert 934e786, tests 1226/1226), Q-sites-nomade-distance posee (defaut B) ; reste S7 C++ (bSacredSites, case du salon, C#, appel Nomade), S6 UI, S3 colonne sainte. | GLORFINDEL-1114a 2026-11-14 11:0x : S6 UI deja faite (D788) ; S7 appel Nomade [PERIME 11-15 : les groupes Nomades sont dans main, GameModeBase.cpp:772 lit deja les distances de sites], grisage non fait (aucune source du nombre de sites par carte) ; S3 : test rouge 1c09cae VU ROUGE (Sites.HolyColumn, 1257/1258), code vert a faire (etapes au journal). | GLORFINDEL-1114b 2026-11-14 11:1x : S3 VERT 75de2c2 (DANS main, verifie 11-15), tests 1258/1258 ; reste S7 grisage par carte. | GLORFINDEL-1115a 2026-11-15 09:4x : S7 grisage par carte EN COURS (test HeroesOfLiberty.UI.NewGame.SacredSitesBox, net-playtest) ; E-disconnect_1v1 preflight PASS, PNG vus, redonne [A ESSAYER]. | GLORFINDEL-1115b 2026-11-15 10:15 : S7 grisage par carte VERT cf7d33f (rouge e3ccea1), tests 1269/1269 ; accord NumSites / cartes fed20bd ; reste reponse Q-sites-grisage (defaut A) et essai a geste reel. | périmée en partie (ETAPE0-1122 §3) : 1c09cae ancêtre de integ-50
- [ ] {prio:244 wt:Haldir} (cartes, D824 Q-stealth Q2 = B) poser 2 a 4 zones de furtivite symetriques sur quelques cartes a bosquets (carte forestiere), pas sur les cartes ouvertes ; level design, MapsInProgress.md ; regle dans StealthInProgress.md ; FAIT HALDIR-1122a (regle ZonesForMap, Forest = 4 zones, table a valider, f1b4bc9 / 19139aa / 5e9e381, tests NON LANCES) ; reste : valider la table, centre sur les positions de depart des camps (liaison C++ si besoin) | DOCS-1122c : f1b4bc9, 19139aa, 5e9e381 DANS integ-50 (integ-49 : zones de Forest), tests 2083/2083, main non avancé ; reste réel : valider la table (4 zones relevées au journal par ARWEN-1122e : (6600,7700) (-6600,-7700) (7700,-5500) (-7700,5500)), centre sur les départs des camps, rendu (Q-stealth-rendu) ; non coché
- [ ] {prio:245 wt:Haldir} (cartes, Haldir, TÂCHE À PART, éditeur seul, 2026-11-10) UNE seule régénération des 7 cartes (réponse « oui » du 2026-11-09 sur `glade_sweep`) : choisir d'abord le style de chaque carte générée (B/C Forêt, D/E Plaine, G Steppe..., `Q-glade-style.md`), réglage par carte dans `Tools\Editor\maps\common.py` ; CONDITIONS DE DÉPART : `bSitesLaidByMaps = true` (ligne C++ ci-dessous), lettre + Q-sites-nombre + AHOLSiteLayout, `SITES_CLEAR_SOURCES = True` ; `-Multiprocess`, au plus 2 éditeurs ; ensuite `tests,sizes`, `crossings`, `hinterland_paths` (Moyenne/Grande à rejouer ; Petite PASS, sites_test 24 s au 2026-11-08), `aiduel`, perf S5 à 14 400 arbres, mesure de perf et scénario `maps_review` ; forêts peintes à la main non touchées ; plan P1-P5 dans `MapsInProgress.md`.
- [?] {prio:246 wt:Haldir} (attend l'utilisateur) El Dorado : valeurs finales après CQ2 (`hol.Terrain.MarshSpeedPercent`, `HOL_ELDORADO_GOLD`), marche en bloc dans le marais non testée, essai map_eldorado.
- [ ] {prio:247 wt:Haldir} (C++ puis éditeur, Haldir) `bSitesLaidByMaps = true` (une ligne de `HOLMapTableTests.cpp`, test rouge = couche de sites exigée par carte) avant la régénération unique des 7 cartes ; `MapsInProgress.md` (P3). (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [FogInProgress.md](../../../Docs/Archive/Journaux/FogInProgress.md).
Ancien journal (archivé tel quel) : [ForestFordInProgress.md](../../../Docs/Archive/Journaux/ForestFordInProgress.md).
Ancien journal (archivé tel quel) : [MapsInProgress.md](../../../Docs/Archive/Journaux/MapsInProgress.md).
Ancien journal (archivé tel quel) : [NeutralsInProgress.md](../../../Docs/Archive/Journaux/NeutralsInProgress.md).
Ancien journal (archivé tel quel) : [SacredSitesInProgress.md](../../../Docs/Archive/Journaux/SacredSitesInProgress.md).
Ancien journal (archivé tel quel) : [TerrainForestFordInProgress.md](../../../Docs/Archive/Journaux/TerrainForestFordInProgress.md).
