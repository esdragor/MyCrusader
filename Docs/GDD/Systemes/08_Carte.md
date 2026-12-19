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

- Sites sacres : anneau de marque des sites FAIT sur glorfindel-v2-1115 (GLORFINDEL-1115 / 1145, b388da408, tests 3045/3045), sites_gesture et sites_win REJOUES et VUS (PNG ouverts, anneau nomme dans les .look), a fusionner ; reste les etapes S8 a S13 (IA, visuel, cloture)

### Cartes (branche `maps`, Haldir, FUSIONNÉE dans `main` le 2026-11-06, 584f434, rien poussé)

- Bord de la carte : validé par l'utilisateur (`edge_walk_4`) ; bannière et point de ralliement hors limites : bornage commité sur `essais-1520` (ARWEN-1044, d5e4a2452 test, cf9573d79 correctif), after_commit PASS build 168 s, tests 2797/2797 (ARWEN-1115, 11:27, merge main fait 5e175d59e), à fusionner

## Tâches

- [ ] {prio:60 wt:libre} (C++, lot, raison : code appelé par entité et par pas, Cavalerie, D672, D345, D841, D1059 ; vérification du 2026-12-01, E27) Cavalier léger : ajouter la charge du prototype et l'arrêter en marais. Valeurs données par l'utilisateur le 2026-12-13 (D1059 = A, provisoires, à régler dans un essai) : course de 8 m, premier coup +50 %, recharge 10 s ; test rouge C++ de la simulation : après la course demandée, le premier coup a le bonus ; course trop courte, recharge en cours ou marais, pas de bonus. Ensuite colonnes de charge dans UnitTypes.csv, branchement dans le combat et lecture de FHOLTerrainRules::StopsCharge ; vérifier en jeu hors du marais et dans le marais d'El Dorado. Réponse D995 : la session propose les valeurs de départ, à régler dans un essai.
- [ ] {prio:230 wt:Glorfindel} (C++ ; relu 2026-12-19) Sites sacres : S3, S5, S6, S7 faits et dans main (D822 = A). GLORFINDEL-1115 2026-12-19 11:3x : anneau de marque des sites en jeu FAIT sur glorfindel-v2-1115 (rouge 458b22459 vu 11:16, correctif 30c404d7f, scenario d2ee58dca ; after_commit PASS build 31 s, tests 3045/3045), NON fusionne dans main. Reste : sites_win non rejoue sur ce binaire (rejeu avorte, file d editeur), fiche E- de l essai de l option avec vrais gestes (sites_gesture : anneau gris puis bleu VU). S8 (D700) suivi a part. -> Docs/GDD/Systemes/08_Carte.md
- [x] {prio:65 wt:Arwen} (PERIMEE, verifie 2026-12-10 : d5e4a2452 et cf9573d79 sont ancêtres de main ; AHOLMapBounds::ClampToPlayable appelé par HOLCommandSubsystem.cpp:217, HOLProductionSubsystem.cpp:418, HOLHeroSubsystem.cpp:717 ; Script/Tests/HOLMapBoundsClamp_Test.as dans main) Bord de la carte : bornage du point de ralliement et de la bannière, fusion de essais-1520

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
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 cochée périmée (prio:65), 1 réécrite (prio:230).
- 2026-12-13 12:07 REPONSES-1158 (copie principale, docs seules) : réponse de l'utilisateur (session principale) sur prio:60, charge du Cavalier léger : A = course de 8 m, premier coup +50 %, recharge 10 s (provisoires, à régler dans un essai) = D1059 (écrite dans 07_UnitesCombatEtControle.md, après D995) ; la ligne prio:60 ne demande plus les valeurs.
- 2026-12-19 10:1x GLORFINDEL-0950 (prio:230, sans C++, branche glorfindel-reseau-0950, commits 18964727d rouge puis 4fd1fad03 correctif, non fusionnes) : ROUGE VU 10:03, le scenario sites_option (essai de l'option bSacredSites, vrais clics Jouer et liste Sites sacres) etait casse : preflight FAIL 'timeout at step 22: waitlog sacred leader 0 left'. Cause vue au journal (hol.Site.Report, 10:06) : 2 sites poses, 4 Moines dedans, mais 'taker -1 held 0' apres 14 s, aucune ligne 'Site n: slot 0 takes it' : depuis S3 (D702, 75de2c2f4) seuls le heros et les unites Holy de la table des factions prennent un site (HOLSiteSubsystem.cpp L306) ; la faction par defaut Aube a LuminousMonk en Holy (Factions.csv, Dawn_Holy_Monk) et le scenario faisait apparaitre 'Monk' (Holy des seuls Templiers). Correctif : hol.Units.Spawn ... LuminousMonk dans sites_option.txt ET sites_win.txt (meme ligne perimee) ; assertion de l'EFFET ajoutee (waitlog 'slot 0 takes it from slot -1'). VERT 10:11 : Site 0 pris au pas 89, Site 1 au pas 90, bandeau 'Victoire sacree : Vous dans 1:10' VU sur sites_option_on.png, ecran Nouvelle partie avec la liste 'Sites sacres' sur Non VU sur sites_option_box_off.png, clic reel Jouer + liste + touches Haut/Entree : verts. RESTE : (1) preflight sites_option encore FAIL (1) : sites_option.json sans mapSize (D820, ajouter mapSize Small et rejouer, non fait faute d'appels) donc PAS de fiche E- ; (2) la case grisee sur une carte sans site (HOLNewGameScreen.cpp L714 : SetIsEnabled(... && GetSiteCount(map) > 0)) et dans un salon pour un non-chef n'a AUCUN scenario : hol.UI.Shown SacredSitesDropdown ecrit ', greyed' (HOLUIOpen.cpp L222), a utiliser ; (3) la prise d'un site par de vrais gestes (selection + clic droit) reste faite par hol.Units.Spawn ; sites_win.txt corrige mais non rejoue ; (4) tache non cochee.
- GLORFINDEL-1025 2026-12-19 10:3x (glorfindel-reseau-0950, sans C++) : sites_option.json et sites_win.json recoivent mapSize Small (D820, 0fe208c46) ; preflight sites_option PASS sauf la ligne 'fichier non commite' (commite) ; sites_win REJOUE PASS (120 s, 5 PNG listes, non ouverts) ; NOUVEAUX scenarios sites_grey (carte Tutorial hors table : 'Shown SacredSitesDropdown: yes, greyed', PNG ouvert : liste Sites sacres grisee ; la liste de cartes affiche Plaine) et sites_gesture (Ctrl+A + vrai clic droit hol.Select.RightClickGround sur le site : 'Site 0: slot 0 takes it from slot -1 at step 175', PNG ouverts : Moines selectionnes au point clique, aucune marque de site visible). RESTE 230 : case grisee du salon non-chef (gestionnaire + 2 clients, non fait), PNG sites_win a ouvrir, aucune fiche E- ; prio:230 NON cochee.
- GLORFINDEL-1045 2026-12-19 10:5x (glorfindel-reseau-0950, sans C++ : manager_client.ps1 et .look seuls) : 5 PNG de sites_win OUVERTS et VUS (sites_count Victoire sacree Vous dans 1:04 ; sites_frozen en attente mais le Lancier rouge n est pas sur la capture, camera sur un bosquet, look corrige aa7181ee7 ; sites_announce60 et sites_announce10 : ligne Sites sacres en plus ; sites_won : banniere Victoire) ; case grisee du salon non-chef : manager_client -Case Lobby (Bob non-chef) ajoute hol.UI.Shown SacredSitesDropdown + verification, PASS au 2e passage (1er : FAIL sans Lobby: left, Bob perdu du salon 403 not_in_lobby apres la capture, flake hors sujet), log Shown SacredSitesDropdown: yes, greyed, PNG manager_client_lobby ouvert : Sites sacres Non grise comme Mode, Nomade, Regicide, Catastrophe (999e370e7) ; marque de site : AUCUNE dans le code (HOLSelectionMarkers ne dessine que les RelayRings, rien pour les sites) : il faut un anneau de site en C++ (lot, sur le modele de UpdateRelayRings) ; prio:230 NON cochee. Rapport Docs\Rapports\GLORFINDEL-1045.md
- 2026-12-19 11:4x GLORFINDEL-1115 (glorfindel-v2-1115, C++ lot unique, raison : liaison Slate / marqueur de selection) : anneau des sites sacres. Cause vue : AHOLSelectionMarkers ne dessinait que RelayRings (sites_gesture/sites_win : aucune marque). ROUGE 458b22459 (HeroesOfLiberty.Sites.Ring, 5 attentes en echec, vu 11:16) puis 30c404d7f : UpdateSiteRings lit AHOLPlayerState::GetSiteViews (S5, vue du joueur), AddCaptureRing / GetSlotColor partages avec les relais, hol.Select.Report ecrit Site rings:. sites_gesture rejoue : avant 2 anneaux gris sombres (owner -1), apres anneau BLEU du site tenu (owner 0), 2 PNG ouverts (d2ee58dca). after_commit PASS build 31 s, tests 3045/3045. Non fait : sites_win non rejoue (play avorte 300 s, file d editeur) ; merge main non fait (6 commits de retard, DLL perimee). Rapport Docs\Rapports\GLORFINDEL-1115.md.
- 2026-12-19 11:5x GLORFINDEL-1145 (glorfindel-v2-1115, sans C++) : le FAIL du preflight sites_gesture de GLORFINDEL-1115 n est PAS reproductible : sa sortie complete n a pas ete gardee, cause probable (non lue) = la ligne 'fichier non commite' (.look / .txt modifies puis commites en d2ee58dca) ; rejoue sur ce binaire apres commit : preflight sites_gesture PASS (31 s, avant 2 anneaux gris sombres, apres l anneau du site pris BLEU, PNG ouverts et vus), preflight sites_win PASS (109 s, 5 PNG ouverts et vus : anneaux BLEUS des 2 sites sur sites_count / announce60 / announce10, arc bleu epais au bord du bosquet sur sites_frozen, anneau gauche assombri derriere la fenetre Victoire sur sites_won) ; sites_win.look nomme l anneau (b388da408). Note : play.ps1 sites_win -Hidden ne capture AUCUN PNG (300 s puis arret) alors que preflight capture : rejouer les captures par preflight. merge main NON fait : la DLL est a jour avec le Source du worktree mais main a 30 commits d avance dont du C++ (HOLNewGameScreen, HOLFactionRulesReadLibrary) : un merge demande un build (session principale). Rapport Docs\Rapports\GLORFINDEL-1145.md
- 2026-12-19 11:5x GLORFINDEL-1145 (suite, glorfindel-v2-1115 b388da408) : fiche Retours\E-sites_gesture.md [A ESSAYER] ecrite (STATUT VU A L ECRAN en rendu cache, GESTE reel pour le clic droit, SON non entendu, branches glorfindel-v2-1115) ; session_gate -Phase Essay : 3 PASS et 1 FAIL attendu (33 fichiers de code differents de main : le worktree a 30 commits de retard dont du C++) : la commande n est a donner qu apres git merge main + Tools\build.ps1 -LiveCoding=0 -Wait par la session principale. RESTE : ce merge + build, fusion de glorfindel-v2-1115 dans main, etapes S8 a S13.
- 2026-12-19 12:16 GLORFINDEL-1210 : glorfindel-v2-1115 a recu main (merge f610f92b3, sans conflit) ; Tools\build.ps1 -LiveCoding=0 -Wait PASS (149 s), after_commit PASS 3050/3050. Reste : session_gate -Phase Essay -Essay sites_gesture puis fusion dans main (session principale). Rapport Docs\Rapports\GLORFINDEL-1210.md
