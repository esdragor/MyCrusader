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

## Avancement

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
