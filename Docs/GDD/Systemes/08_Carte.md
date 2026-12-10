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

**D974** (Cartes, limite de marche au bord, § 8, toutes les cartes ; 2026-11-05, après son bug « ils peuvent aller un carré 1/4 trop loin » ; décision de l'utilisateur : « Limite au pied des arbres ») : **les unités s'arrêtent au pied des arbres de la bande du bord** ; essai `edge_walk_4` joué le 2026-11-06 ~18:25 : « ça fonctionne ». Dans le code, la limite est à 7 m des bornes de la carte (`PlayInset` 700).

## Avancement

### Unités et héros

- Sites sacrés : S5 à S7 en tâche ; autres étapes (S8 à S13 : IA, visuel, clôture) à vérifier dans le journal archivé ; chiffres (rayon, prise, or, nombre) à régler

### Cartes (branche `maps`, Haldir, FUSIONNÉE dans `main` le 2026-11-06, 584f434, rien poussé)

- Bord de la carte : validé par l'utilisateur (`edge_walk_4`) ; bannière et point de ralliement hors limites : bornage commité sur `essais-1520` (ARWEN-1044, d5e4a2452 test, cf9573d79 correctif), after_commit PASS build 168 s, tests 2797/2797 (ARWEN-1115, 11:27, merge main fait 5e175d59e), à fusionner

## Tâches

- [ ] {prio:60 wt:libre} (C++, lot, raison : code appelé par entité et par pas, Cavalerie, D672, D345, D841 ; vérification du 2026-12-01, E27) Cavalier léger : ajouter la charge du prototype et l'arrêter en marais. D'abord demander à l'utilisateur les valeurs que D672 ne donne pas (distance de course, bonus du premier coup, recharge), puis test rouge C++ de la simulation : après la course demandée, le premier coup a le bonus ; course trop courte, recharge en cours ou marais, pas de bonus. Ensuite colonnes de charge dans UnitTypes.csv, branchement dans le combat et lecture de FHOLTerrainRules::StopsCharge ; vérifier en jeu hors du marais et dans le marais d'El Dorado. Réponse D995 : la session propose les valeurs de départ, à régler dans un essai.
- [ ] {prio:230 wt:Glorfindel} (C++) Sites sacrés : S5 vue répliquée et visibilité, S6 or, S7 option de partie, colonne unité sainte (S10 victoire faite) ; `SacredSitesInProgress.md`. | Glorfindel-30 2026-11-11 16:55 : S5 vue répliquée PROUVÉE sur le réseau (netfog/netfogoff PASS, de32993, net-playtest) ; reste S6 UI, S7, S3 colonne sainte. | Glorfindel 2026-11-13 18:3x : S7 NON COMMENCE (appels epuises sur L54). | Glorfindel 2026-11-13 18:5x (sans C++) : S7 partie script FAITE (HOLSiteOption.as, rouge 86e5118, vert 934e786, tests 1226/1226), Q-sites-nomade-distance posee (defaut B) ; reste S7 C++ (bSacredSites, case du salon, C#, appel Nomade), S6 UI, S3 colonne sainte. | GLORFINDEL-1114a 2026-11-14 11:0x : S6 UI deja faite (D788) ; S7 appel Nomade [PERIME 11-15 : les groupes Nomades sont dans main, GameModeBase.cpp:772 lit deja les distances de sites], grisage non fait (aucune source du nombre de sites par carte) ; S3 : test rouge 1c09cae VU ROUGE (Sites.HolyColumn, 1257/1258), code vert a faire (etapes au journal). | GLORFINDEL-1114b 2026-11-14 11:1x : S3 VERT 75de2c2 (DANS main, verifie 11-15), tests 1258/1258 ; reste S7 grisage par carte. | GLORFINDEL-1115a 2026-11-15 09:4x : S7 grisage par carte EN COURS (test HeroesOfLiberty.UI.NewGame.SacredSitesBox, net-playtest) ; E-disconnect_1v1 preflight PASS, PNG vus, redonne [A ESSAYER]. | GLORFINDEL-1115b 2026-11-15 10:15 : S7 grisage par carte VERT cf7d33f (rouge e3ccea1), tests 1269/1269 ; accord NumSites / cartes fed20bd ; reste reponse Q-sites-grisage (defaut A) et essai a geste reel. | périmée en partie (ETAPE0-1122 §3) : 1c09cae ancêtre de integ-50
- [ ] {prio:65 wt:Arwen} (C++, lot, raison : code appelé par le serveur et lié au script ; D974, `edge_walk_4` ; ARWEN-1044, ARWEN-1115) Bord de la carte : bornage du point de ralliement et de la bannière FAIT sur `essais-1520` (d5e4a2452 test + liaison `HOLTestWorld::SpawnMapBounds`, cf9573d79 correctif `AHOLMapBounds::ClampToPlayable`) ; AFTER_COMMIT PASS build 168 s, tests 2797/2797 le 2026-12-10 11:27 (aucun rouge vu à l'exécution : le test n'a jamais été compilé avant le correctif) ; reste : fusion de essais-1520 -> Docs/GDD/Systemes/08_Carte.md

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [FogInProgress.md](../../../Docs/Archive/Journaux/FogInProgress.md).
Ancien journal (archivé tel quel) : [ForestFordInProgress.md](../../../Docs/Archive/Journaux/ForestFordInProgress.md).
Ancien journal (archivé tel quel) : [MapsInProgress.md](../../../Docs/Archive/Journaux/MapsInProgress.md).
Ancien journal (archivé tel quel) : [NeutralsInProgress.md](../../../Docs/Archive/Journaux/NeutralsInProgress.md).
Ancien journal (archivé tel quel) : [SacredSitesInProgress.md](../../../Docs/Archive/Journaux/SacredSitesInProgress.md).
Ancien journal (archivé tel quel) : [TerrainForestFordInProgress.md](../../../Docs/Archive/Journaux/TerrainForestFordInProgress.md).

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E27, D796, D810, D844) : BUG À LA LECTURE (rien joué), tâche de priorité 60. Deux manques distincts. (1) Gué : le combat applique bien 120 % dans une zone Ford (HOLCombatProcessor.cpp:792, HOLTerrainSubsystem.cpp:108-115), mais la recette des Gués ne crée aucune zone de ce type : fords.py n'a pas de fonction zones() (seuls eldorado.py:171 et forest.py:123 en ont une) et common.py:2116 n'en crée pas sans elle ; d'après les recettes (fichiers .umap non ouverts), D810 n'a donc pas d'effet sur cette carte. La tâche ouverte prio 207 (Auto_Journey_File.md:172) couvre déjà ce point ; la réduire à « peindre les zones Ford (type 4) aux gués dans fords.py, régénérer Les Gués et vérifier 120 % de dégâts reçus », sans F4 (D844) ni F2 (D796) ; le C++ de F5 est déjà branché. (2) Charge : D672 (1) (réponse CV-Q1 de l'utilisateur) demande la charge du Cavalier léger au prototype et dit que le marais l'empêche, D841 demande de brancher cet arrêt ; or UnitTypes.csv n'a aucune colonne de charge, aucun code de charge n'a été trouvé dans la simulation, et StopsCharge n'est appelé que par sa liaison et les tests. Aucune tâche ouverte trouvée dans Auto_Journey_File.md pour cette charge ; la tâche ci-dessous ne couvre que ce point (2).
- 2026-12-10 10:1x (ARWEN-1007, `essais-1520`, sans C++, rien commité) : vérification LUE du bord de la carte pour la capacité de héros et le point de ralliement (D974, `edge_walk_4` validé). Seul le déplacement joueur est borné (`UHOLCommandSubsystem::IssueMoveOrder`, `HOLCommandSubsystem.cpp:215-223`, `GetPlayableArea` = bornes moins 700 cm). MANQUE 1 : ralliement. Chaîne `ServerSetRallyPoint` (HOLRpcPlayer.as:2292) → `HOLRpcBridge::OrderSetRallyPoint` → `HOLPlayerOrders::SetRally` (HOLPlayerOrders.as:232) → `UHOLCommandScriptLibrary::IssueRallyOrder` (HOLCommandScriptLibrary.cpp:370) → `HOLProductionSubsystem.cpp:414/435` `SetRallyPoint(Order.Location)` : aucun bornage ; un client modifié (ou un clic hors zone dans les 50 m de sol au-delà des bornes) pose le drapeau hors zone et les unités nées y marchent. MANQUE 2 : bannière. `IssueHeroAbilityOrder` (HOLCommandSubsystem.cpp:114) garde `Location` tel quel, `HOLHeroSubsystem.cpp:271` → `PlantBanner` (:698) ne teste que la portée 1600 cm autour du héros : un héros au pied des arbres plante à jusqu'à 16 m, soit ~9 m hors zone. Les deux correctifs vivent dans des .cpp (règle 3f, brief_commun) : tâche C++ (lot), pas de test rouge script possible sans liaison de test posant un `AHOLMapBounds` dans `HOLTestWorld` (HOLTestWorldLibrary.cpp n'en a aucun ; HOLAIBuildOrders_Test.as:168-171 rallye en monde de test sans bornes). Tâche prio 65 posée ; GetLocalPlayerSlot (ARWEN-0943) non revu.
- 2026-12-10 10:5x (ARWEN-1044, `essais-1520`) : test rouge `Script/Tests/HOLMapBoundsClamp_Test.as` (rallye à 9000 cm hors bornes ; bannière à portée hors zone) + liaison de test `HOLTestWorld::SpawnMapBounds` / `GetMapPlayableArea` (d5e4a2452), puis correctif (cf9573d79) : `AHOLMapBounds::ClampToPlayable` unique, repris par `IssueMoveOrder`, `HOLProductionSubsystem` (rallye au sol seulement : site et source gardent leur place) et `HOLHeroSubsystem::PlantBanner` (portée testée sur le point demandé, bannière plantée au point borné). Rouge NON vu à l'exécution (pas de build dans l'agent).
- 2026-12-10 11:27 (ARWEN-1115, `essais-1520`) : after_commit relancé 11:17 sur cf9573d79 : PASS build 168 s, tests 2797/2797 (Docs\Rapports\AFTER-Arwen-111726.txt) ; aucun rouge à corriger (le rouge du test n'a jamais été vu à l'exécution) ; merge main fait (5e175d59e), non retesté ; reste la fusion de la branche.
- 2026-12-10 11:47 (ARWEN-1145, `essais-1520` 5e175d59e) : after_commit lance pour valider le merge main ; resultat ci-dessous des qu il est la.
- 2026-12-10 12:11 (ARWEN-1145, `essais-1520`) : after_commit NON TERMINE a l arret dur : ticket de build waiting depuis 11:48 derriere Glorfindel (compiling depuis 11:47). Prochaine etape : relancer after_commit.ps1 sur le worktree Arwen quand la file est libre, coller la ligne PASS/FAIL ; dernier vert connu cf9573d79 2797/2797. Rapport : Docs\Rapports\ARWEN-1145.md.
