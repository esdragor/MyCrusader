[GDD](../../../GDD.md) > Carte

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

> **Sous-documents** : [Effets de terrain](08_Carte/Terrain.md) ; [Brouillard, vue et furtivité](08_Carte/Brouillard.md) ; [Camps neutres](08_Carte/CampsNeutres.md) ; [Cartes, tailles et ressources](08_Carte/CartesEtRessources.md) ; [Biomes](08_Carte/Biomes.md).

## 8. Carte

### 8.1 Terrain

Le terrain influence le déplacement, la visibilité, le positionnement, la défense, les lignes de tir et les événements.

Types possibles : forêt, plaine, montagne, marais, rivière, volcan, ruines, zones sacrées, zones corrompues.

Le terrain doit créer des décisions, pas seulement des bonus numériques.

**[Effets de terrain](08_Carte/Terrain.md)** : ce que font la forêt, le marais, le gué, la route, la hauteur et les zones sacrées ou corrompues.

**⚠️ Points de vigilance pour l'équilibrage :**

- **Symétrie des cartes :** forêts, marais, gués, routes et hauteurs (et, hors compétitif, zones sacrées ou corrompues) sont répartis de façon équitable entre toutes les positions de départ, de 2 à 8 joueurs.
- **Zones alignées *(décision D40)* : cartes compétitives neutres.**
  - Sur les cartes compétitives (classées), **la carte ne pose aucune zone sacrée ou corrompue**. Ces zones n'existent que si une capacité de faction les crée : elles sont **temporaires, visibles et contrables**.
  - Les zones alignées posées par la carte restent possibles sur les cartes non classées et dans les scénarios.
  - Pas d'affinité de terrain par faction : le terrain (forêt, marais, etc.) agit de la même façon pour tout le monde. Cela reste cohérent avec l'élite purement statistique des Héritiers (D39).

### 8.2 Brouillard de guerre

**[Brouillard, vue et furtivité](08_Carte/Brouillard.md)** : vision, carte au départ, mémoire, rayons de vue, zones de furtivité, modes et protection par le réseau.

### 8.3 Exploration

La carte contient : ressources, passages, points élevés, objectifs, ruines, monstres, événements, ressources contestées.

Explorer donne : information, XP potentielle, opportunités, accès à des ressources. Le scouting doit être une activité stratégique réelle.

### 8.4 Unités neutres et monstres

**[Camps neutres](08_Carte/CampsNeutres.md)** : brigands et créatures, réaction des camps, XP, point sur la minicarte, IA et liens avec les factions.

### 8.5 Tailles et cartes *(décisions D490 à D496)*

**[Cartes, tailles et ressources](08_Carte/CartesEtRessources.md)** : tailles, places de départ, budgets de ressources, forêts, sols et décor, dessin de chaque carte.

**[Biomes](08_Carte/Biomes.md)** : ambiance visuelle choisie par l'hôte au salon, sans effet de jeu.

## Décisions

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D796, D810, D844) : Suivi de « Forêt et gué » (tâche de priorité 207 et ligne d'avancement) : la tâche demande encore F4 (cavalerie 80 %, siège 70 %), supprimé par D844, et l'avancement garde F2 (couvert), supprimé par D796 ; dans le code, F4 est neutralisé (100 %) et le combat lit déjà le gué F5 (HOLCombatProcessor.cpp l. 792), mais aucun appel de jeu à l'arrêt de charge en marais (StopsCharge) n'a été trouvé ; à vérifier, puis réduire la tâche à ce qui reste.

### Unités et héros

- Sites sacrés : S5 à S7 en tâche ; autres étapes (S8 à S13 : IA, visuel, clôture) à vérifier dans le journal archivé ; chiffres (rayon, prise, or, nombre) à régler

### Cartes (branche `maps`, Haldir, FUSIONNÉE dans `main` le 2026-11-06, 584f434, rien poussé)

- Bord de la carte : validé par l'utilisateur (`edge_walk_4`) ; capacité de héros et point de ralliement hors limites à vérifier

## Tâches

- [ ] {prio:230 wt:Glorfindel} (C++) Sites sacrés : S5 vue répliquée et visibilité, S6 or, S7 option de partie, colonne unité sainte (S10 victoire faite) ; `SacredSitesInProgress.md`. | Glorfindel-30 2026-11-11 16:55 : S5 vue répliquée PROUVÉE sur le réseau (netfog/netfogoff PASS, de32993, net-playtest) ; reste S6 UI, S7, S3 colonne sainte. | Glorfindel 2026-11-13 18:3x : S7 NON COMMENCE (appels epuises sur L54). | Glorfindel 2026-11-13 18:5x (sans C++) : S7 partie script FAITE (HOLSiteOption.as, rouge 86e5118, vert 934e786, tests 1226/1226), Q-sites-nomade-distance posee (defaut B) ; reste S7 C++ (bSacredSites, case du salon, C#, appel Nomade), S6 UI, S3 colonne sainte. | GLORFINDEL-1114a 2026-11-14 11:0x : S6 UI deja faite (D788) ; S7 appel Nomade [PERIME 11-15 : les groupes Nomades sont dans main, GameModeBase.cpp:772 lit deja les distances de sites], grisage non fait (aucune source du nombre de sites par carte) ; S3 : test rouge 1c09cae VU ROUGE (Sites.HolyColumn, 1257/1258), code vert a faire (etapes au journal). | GLORFINDEL-1114b 2026-11-14 11:1x : S3 VERT 75de2c2 (DANS main, verifie 11-15), tests 1258/1258 ; reste S7 grisage par carte. | GLORFINDEL-1115a 2026-11-15 09:4x : S7 grisage par carte EN COURS (test HeroesOfLiberty.UI.NewGame.SacredSitesBox, net-playtest) ; E-disconnect_1v1 preflight PASS, PNG vus, redonne [A ESSAYER]. | GLORFINDEL-1115b 2026-11-15 10:15 : S7 grisage par carte VERT cf7d33f (rouge e3ccea1), tests 1269/1269 ; accord NumSites / cartes fed20bd ; reste reponse Q-sites-grisage (defaut A) et essai a geste reel. | périmée en partie (ETAPE0-1122 §3) : 1c09cae ancêtre de integ-50

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [FogInProgress.md](../../../Docs/Archive/Journaux/FogInProgress.md).
Ancien journal (archivé tel quel) : [ForestFordInProgress.md](../../../Docs/Archive/Journaux/ForestFordInProgress.md).
Ancien journal (archivé tel quel) : [MapsInProgress.md](../../../Docs/Archive/Journaux/MapsInProgress.md).
Ancien journal (archivé tel quel) : [NeutralsInProgress.md](../../../Docs/Archive/Journaux/NeutralsInProgress.md).
Ancien journal (archivé tel quel) : [SacredSitesInProgress.md](../../../Docs/Archive/Journaux/SacredSitesInProgress.md).
Ancien journal (archivé tel quel) : [TerrainForestFordInProgress.md](../../../Docs/Archive/Journaux/TerrainForestFordInProgress.md).
