[GDD](../../../GDD.md) > Construction et base

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

> **Sous-documents** : [Fortifications](06_ConstructionEtBase/Fortifications.md) ; [Garnison et tir des tours](06_ConstructionEtBase/GarnisonEtTirDesTours.md).

## 6. Construction et base

**Construction libre, façon AoE / Stronghold *(décision D22)*.**

- On construit partout sur le terrain constructible où l'on a la **vision**, murs et portes compris.
- **Règle anti-rush :** aucune construction dans un rayon autour d'un **centre principal ennemi** (rayon à régler en test).
- Les règles propres à certains bâtiments restent possibles (bâtiment de pêche près de l'eau, mine sur un gisement…).
- Le **territoire** (XP de territoire, D05) se mesure aux **points stratégiques et centres secondaires contrôlés**, pas à une zone de construction. Points stratégiques au prototype : les **relais** neutres (D388, § 9.4).

| Catégorie | Exemples |
|---|---|
| **Économiques** | structures de collecte, stockage, fermes, améliorations économiques |
| **Militaires** | casernes, stands de tir, écuries, ateliers de siège, bâtiments de production spécialisés |
| **Technologiques** | forge, académie, structures magiques, bâtiments propres aux factions |
| **Défensifs** | murs, portes, tours, bastions, garnisons, défenses spécialisées |
| **Centraux** | centre principal, centres secondaires, structures majeures |

Les bâtiments ont des rôles lisibles et participent directement à la progression technologique.

**Production militaire *(décision D128)* : un bâtiment par catégorie, façon AoE4.** ***Caserne*** (Lancier ou Hallebardier, Homme d'armes), ***Champ de tir*** (Archer, Arbalétrier), ***Écurie*** (cavaliers), ***Atelier de siège*** (Bélier, Mangonneau…). Les unités emblématiques sortent du bâtiment de leur catégorie ou d'un bâtiment propre à la faction. **Lanceurs de sorts et soutiens *(décision D338)* :** sans catégorie commune, ils sortent d'un **bâtiment propre à chaque faction** (palier 1 ; noms provisoires) : ***Nécropole*** (Légions : Nécromancien), ***Tour des mages*** (Dragon : Mage Élémentaire), ***Salle des voiles*** (Ombre : Illusionniste), ***Pyrée*** (Héritiers : Prêtre de la Flamme, d'après les temples du feu perses). L'Aube et les Templiers n'en ont pas besoin : leurs soutiens sortent de la Chapelle (D212, D334). L'***Abomination*** (Légions, *Fosse de suture*) sort de l'**Atelier de siège**, comme le Cracheur de bile. L'éclairage lit la composition (voir trois écuries, c'est voir venir la cavalerie, D07), la production se fait en parallèle, et raser un bâtiment militaire a un effet réel. *Prototype :* le Champ de tir est créé et l'Archer y passe *(D487)* ; les données (`BuildingData`) doivent être conçues pour ce découpage dès le départ.

La base doit être plus qu'un amas de bâtiments : défense, production, économie, projection. Certaines factions doivent être meilleures en défense que d'autres.

### 6.1 Siège *(décision D23)*

**Siège léger, façon AoE4 réduit.** Les héros ne rasent pas les bâtiments (D17), et la victoire standard passe par la destruction du centre principal : le siège est donc indispensable pour finir une partie.

| Engin | Palier | Rôle | Vulnérable à |
|---|---|---|---|
| **Bélier** | 1 | bâtiments et portes | corps à corps |
| **Mangonneau / Catapulte** | 2 | groupes et murs, longue portée | Cavalier léger, corps à corps |
| **Trébuchet** | 3 | fortifications de loin ; doit être monté et démonté *(D712 : bâtiments seuls, portée minimale, montage automatique sur les ordres et bouton manuel)* | Cavalier léger, corps à corps |
| **Canon** *(D38)* | 3 (débloqué avec le palier, D180) | courte portée, gros dégâts, plus mobile que le Trébuchet *(D712 : bâtiments et unités, petite zone, sans portée minimale)* | Cavalier léger, corps à corps |
| *Cracheur de bile* *(D59, Légions Noires, à la place du Canon)* | 3 | projectile d'acide : dégâts à l'impact, puis **flaque d'acide** qui inflige des dégâts sur la durée pendant un court temps | Cavalier léger, corps à corps |

- **Poudre (D38) :** le Canon s'ajoute aux autres engins, il ne remplace rien. Variante des Héritiers du Feu : la *Bombarde*. Les Légions Noires n'ont pas de poudre : leur variante est le *Cracheur de bile* (D59, § 13.3).

- **Murs, portes et tours sont solides** : percer une base fortifiée demande du siège.
- **Arbitrage économique :** le bois et l'or du siège ne vont pas dans l'armée.
- Le Cavalier léger est le contre naturel du siège (§ 7.2).

### 6.2 Bonus de hauteur *(décision D23)*

**Les unités à distance qui tirent depuis une position plus haute que leur cible reçoivent un bonus** : colline, falaise, tour, rempart. Valeur indicative à régler en test : + dégâts et/ou + portée.

**[Fortifications](06_ConstructionEtBase/Fortifications.md)** : remparts praticables *(D24)*, murs, palissades et portes (pose en ligne, grille fine, diagonale, prix), Bastion ; aussi ce qui touche une fortification *(D692)*, les trois tours et la réparation de tous les bâtiments *(D694)*.

## Décisions

**D955** (Nom du bâtiment principal, précise D948 ; réponse de l'utilisateur, 2026-11-30 vers 13:00, REPONSES-1200) : **« Forum » partout, un seul nom au lieu de deux** : français **Forum**, anglais **Forum**, japonais **町の中心** (le texte du jeu dit déjà «町の中心 » pour « forum » : `Game.po` ja l.1533, 2352, 2359). L'**identifiant `MainCentre` ne change pas** (données, scripts, tests). Vérifié : aujourd'hui le nom est « Centre principal » (en « Main Center », ja « 本拠地 », `HOLGameNames.cpp:130`, `BuildingTypes.csv` `DisplayName`), et `Game.po` contient 6 msgid avec « forum » (par exemple « Votre forum est tombé », « Le forum de {0} est tombé », « Aucun forum pour revenir », « Forum de {0} tombé ») et 1 « Centre principal ». **Vocabulaire du GDD** : le GDD dit déjà « le centre principal (le forum) » (l.1875) ; la **correction est un simple alignement de nom** : le terme du bâtiment devient « Forum », « centre principal » reste l'ancien synonyme (le « centre secondaire » garde son nom, D384) ; à balayer dans la tâche, sans effacer l'historique des décisions. **Tâche** (ligne `[ ]` en tête de la file) : changer le nom du bâtiment (données, `HOLGameNames.cpp` = lot C++ s'il porte le nom), chercher les autres occurrences des trois anciens noms (textes, données, GDD, tests de noms), GatherText sans perdre les clés Trapper, vérification à l'écran en fr, en et ja.

**D487** (Bâtiments — Le Champ de tir dès le prototype, 2026-10-26, § 5, § 11.1) : **Le Champ de tir est créé maintenant et l'Archer y passe** (AR-Q2 = B, choix de l'utilisateur contre la recommandation « Caserne, touche R ») ; **double de la Caserne, comme dans AoE4** (AR-Q2a, A) : 3 × 3 cases, hauteur 600, 1500 PV, 40 d'armure distance, **150 Bois**, **40 s**, file de 5, militaire, palier 0, sans prérequis ; grille du Paysan **S** (à droite de la Caserne sur Q) ; production **A Archer, Z Arbalétrier** ; la Caserne garde **A Lancier, Z Homme d'armes**. **Forme provisoire propre** (AR-Q2b, A) : abri bas de pierre sur un côté (toit à la couleur du joueur) et **3 cibles de paille** debout dans la cour (rond à la couleur du joueur), en pièces simples du moteur ; colonne « forme » dans `BuildingTypes.csv` pour les bâtiments suivants (défaut : bloc et tour de D261). Écartés : la Caserne sur R, un faux palier, Caserne exigée, plus petit et moins cher, la même forme plus basse, un vrai maillage modelé. Applique D128 au prototype.

> Note de lecture (découpage des docs, D487) : Partie périmée : la construction dure 20 s au lieu de 40 s (D557, `BuildingTypes.csv`). L'Homme d'armes et l'Arbalétrier attendent le palier 1 (D711, D745) ; d'autres unités sortent depuis de ces deux bâtiments (colonne `Produces`).

**D557** (Technique — Durées de construction divisées par 2, 2026-10-30, § 16.6) : **Les bâtiments se construisent en deux fois moins de temps** (demande de l'utilisateur) : maison **10 s**, camps de bûcherons et de mineurs et moulin **12,5 s**, caserne et champ de tir **20 s**, ferme **7,5 s**, pour un seul bâtisseur ; la courbe N^0,63 de D312 et la reconstruction du forum (D418) ne changent pas. La marge de maisons de l'IA, déduite de la durée de la maison, passe de 2 à 1 place par producteur (D487). Précise D311, D312, D346 et D487, dont les durées citées (20, 25 et 40 s) sont celles d'avant.

**D614** (Siège — Le Bélier frappe les bâtiments, le Mangonneau les groupes, 2026-11-01, § 6.1, § 7.2) : **SQ1 = B** (réponse de l'utilisateur, conforme à la recommandation) : le **Bélier frappe les bâtiments seulement** (il ne peut pas viser une unité : il faut l'escorter) ; le **Mangonneau fait des dégâts de zone (petit rayon) sur les unités** et un seul coup sur un bâtiment (« anti-groupes » de la matrice § 7.2, protégé derrière les tireurs). Il faut une règle de tir allié (pas de dégâts aux alliés), testée. Écartés : A (Mangonneau sans zone) ; C (le Bélier frappe aussi les unités au contact). Précise D23 et D77. Journal : `SiegeInProgress.md`.

**D615** (Siège — Chiffres de départ et Atelier de siège, 2026-11-01, § 6.1) : **SQ2 = A** (réponse de l'utilisateur, conforme à la recommandation) : valeurs de départ **provisoires**, posées dans les tables (`UnitTypes.csv`, `BuildingTypes.csv`), jamais dans le code, à régler à l'essai. **Bélier** : 400 PV, 220 cm/s, 60 de dégâts de siège toutes les 2,5 s au contact, 150 bois + 75 or, 3 places de population. **Mangonneau** : 200 PV, 180 cm/s, 45 de dégâts de siège toutes les 5 s à 3 000 cm, zone de 250 cm, 200 bois + 150 or, 4 places. **Atelier de siège** : 3 × 3 cases comme la Caserne, 175 bois, 25 s, 1 500 PV, âge 1. En jeu : un Bélier rase une Maison en ~25 s et la Caserne en ~1 min 5 s ; huit Lanciers le tuent en quelques secondes. Écartés : d'autres ordres de grandeur ; attendre le chantier des stats (D345). Précise D77. Journal : `SiegeInProgress.md`.

> Note de lecture (découpage des docs, D615) : Complétée par D625 et D631 (armure de 60 contre la distance pour les deux engins).

**D1001** (La mêlée abîme-t-elle le Mur de pierre, précise D692, D892 ; 2026-12-01, `Q-ecarts-docs-1201` question 11, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : D692 s'applique et D892 ne fixe que les chiffres : seul le siège abîme la pierre. Sans Bélier ni Mangonneau, un mur fermé arrête toute armée ; les engins deviennent indispensables. Recommandation suivie : A, parce que D692 rend exprès le Bélier et le Mangonneau indispensables, et que la fiche de D892 demandait des chiffres.

## Avancement

### Notes de la file

- S3-a CELEBORN-1123f : tower_wood.txt/.look/.json sur integ-41, preflight PASS, LOGIQUE SEULEMENT (fleche non vue, cadrage a refaire)
  - FARAMIR-1435f (2026-11-29 16:55, aube-faramir-1435 5f20891, sans C++) : messages de refus Renforts + Renforts aguerris faits (rouge edfe81e, vert 2567/2567) ; RESTE : TalentHasEffect(9,1) C++, rendu de la colonne

### Historique encore ouvert

- ARWEN-1435a (2026-11-29 14:45-15:0x, worktree Arwen, branche essais-1435 depuis main 0159b14, sans C++ : aucun .cpp touche, scenario + fiches) : wall_gate_replace joue avec les VRAIES touches A,D puis A,C (19d5140, vert au 1er run 14:48, journal Key pressed A/D/A/C, gate retires 4 pieces, Bois 20161>20151>20159, 4 PNG vus) ; la touche de la Porte est C, pas Q (HOLGameScreen.cpp:224) ; fiche Retours\E-wall_gate_replace.md creee ; tri des fiches [A ESSAYER] 8 -> 6 : art_editor_menus, wall_fine_block (STATUT LOGIQUE SEULEMENT) et art_gallery (branche hors main) passes [LOGIQUE SEULEMENT] ; deploy : deja au geste reel (1329a, dans main), reste interne = camera FocusNear + mise en place, fiche inchangee ; preflight wall_gate_replace relance 14:54 en file d'editeur (4 en file) : resultat non lu ; reste : preflight PASS a lire, fiche E-deploy rejeu sur main 0159b14
- ELROND-1329d (2026-11-28 14:56, wall-subdiv-1329 0189f59, C++ FindSpot 3e passe fee494b, merge main fait) : wall_gate_replace_y VERT (rouge f6b8d46 VU, 'retires 4 palisade pieces') et wall_line_skip VERT (Maison sur le trace, PNG vus) ; les 4 scenarios murs VERTS ; reste D938 diagonale lisse, gate-refund-credit-1126m3 non touchee ; after_commit en cours
 - INTEG-1126m (2026-11-26 11:29-12:06, Haldir, integ-100 abandonnee) puis INTEG-1126m2/m3 (integ-100b, worktree Arwen, 6 verts) : FUSIONNEE dans main 77b857a a 14:14 (build PASS, tests 2339/2339 a 14:10 apres merge main, parts net,build PASS, session_gate Merge sans FAIL, D888 : locale, jamais de push) ; voir Docs\Rapports\INTEG-1126m2.md et INTEG-1126m3.md
 - INTEG-1126m4 (2026-11-26 15:38-16:14, Faramir, integ-101) : FUSIONNEE dans main 45e2b80 (local D888, sans push) : gate-refund-1126m2, gate-refund-credit-1126m3, wall-footprint-1125m, morale-look-fix-1125m ; build PASS (C++), tests 2353/2353, net,build PASS apres merge main (art-listen) ; gate Merge sans FAIL ; rapport Docs\Rapports\INTEG-1126m4.md
  - INTEG-1126m5 (2026-11-26 16:15-16:40, Galadriel, integ-102) : FAIL, NON fusionnee dans main : integ-102 = main + orbit-block-1126m3 + arwen-1126m7 + integ-101 (ca46076) ; build PASS, tests 2354/2354, mais 8 REGRESSIONS build (camp, cut, gap, farm, hero dawn, dropoff, dropoffshift, dropoffmove) reproduites au 2e passage ; integ-100b (main) avait net,build PASS : cause = freinage FinalLeg d'orbit-block-1126m3 (HOLSimulationProcessors.cpp, ArrivalSpeed). Rapport Docs\Rapports\INTEG-1126m5.md
  - INTEG-1127m2 (2026-11-27 18:40-18:46, Haldir, integ-112) : FUSIONNEE dans main f796fdd (avance rapide locale D888, sans push) : loc-last-1127ar + art-atelier2-1127ar ; build PASS, tests 2374/2374 apres merge main (18:44), gate_test 153/0 avant, session_gate Merge sans FAIL ; rapport Docs\Rapports\INTEG-1127m2.md
  - INTEG-1127m4 (2026-11-27 19:38-19:55, Haldir) : integ-113 (9520091) puis integ-114 (080a216) FUSIONNEES dans main (avance rapide locale D888, sans push) ; integ-114 = 5 verts (crusade-next-1127m8 en conflit, retiree) ; build PASS, tests 2449/2449, net,build PASS
  - INTEG-1126m6 (2026-11-26 16:42-16:55, Faramir, integ-102b, sans C++) : FUSIONNEE dans main 5dbaae1 (avance rapide, local D888, sans push) : main + arwen-1126m7 (ceeffd1, clic Mangonneau 640,360) + integ-101 (ca46076, wall_gate_replace) + cherry-pick c38428d (alert_population), SANS orbit-block-1126m3 ; scenarios seulement ; build PASS, tests 2353/2353, net,build PASS (0 REGRESSION), gate Merge sans FAIL ; reste : orbit-block-1126m3 a corriger (8 regressions build, INTEG-1126m5) ; rapport Docs\Rapports\INTEG-1126m6.md

### Unités et héros

- Fortifications F1 à F15 : ordre et état dans le journal archivé ; à vérifier : F1 (LOCTEXT, PlannedBuildings, maillage de la Forge), F7 4a (bouton / liste), 4c (IA qui garnit, `HOLAIGarrison` présent dans main) et 4d (scénario) ; le reste est en tâches

### Relais neutres et centres secondaires *(`RelaysInProgress.md`)*

- R0-R6 dans `main` ; reste la vérification en vrai réseau à 2 clients, essai `relays_map` à rejouer sur les cartes de `maps` (à vérifier) ; RQ3 tranchée : B (D589)

### Centres secondaires D384 *(`SecondaryCentersInProgress.md`, dans main 4851635 (2026-11-12))*

- Centres secondaires : SC0 et SC1 dans main, valeurs D879 codées ; SC2 (données) VÉRIFIÉ À LA LECTURE par SAURON-1007 (2026-12-10 10:2x, integfix-2050) : ligne SecondaryCentre de BuildingTypes.csv = règles (150 bois + 400 pierre, pop 10, âge 1, 4 ressources, emprise et vue du forum, 2400 PV, 150 s), nom et table .uasset régénérés ensemble (c88914765), case 1 de la page II sans collision ; test d'accord HOLSecondaryCentreTable_Test.as non lancé en exécution (voir after_commit au Journal) ; SC3 (C++) en tâche

## Tâches

- [ ] {prio:60 wt:Elrond} (C++ lot FAIT ELROND-1329 2026-12-11, templiers-1520 af5da0b40 : colonne MeleeDamagePercent StoneWall 0 / bois 50, rouge VU 14:04 2809/2811, vert 2811/2811 ; RESTE (ELROND-1447 : rouge VU 15:00 scenario melee_stone_wall c7c451044 sur templiers-1520, correctif = lot C++ plan au Journal du 2026-12-11 15:03, HOLCombatProcessor.cpp:2634-2685 et :2904) : reponses Retours\Q-bois-melee-reduite.md (50 %) et Q-melee-sur-pierre.md (choix de cible IA / ordres : l unite ecarte le mur de pierre, non code), puis fusion de templiers-1520 : git merge main + build) Mur de pierre / bois de D692 / D1001 : degats calcules par coup. -> Docs/GDD/Systemes/06_ConstructionEtBase.md
- [x] {prio:37 wt:libre} (C++ si le nom vient de `HOLGameNames.cpp:130`, D955, REPONSES-1200, Forum) renommer le bâtiment `MainCentre` « Forum » en fr, en et 町の中心 en ja (l'identifiant ne change pas) : `BuildingTypes.csv` `DisplayName`, `Game.po` (1 « Centre principal » / « Main Center » / 本拠地), les 6 msgid avec forum à relire, autres occurrences des 3 anciens noms (textes, données, GDD, tests de noms) ; GatherText sans perdre les clés Trapper ; vérification à l'écran en fr, en, ja. **FUSION-144 : le travail d'integ-144 sur ce point est dans main e98de7a ; à relire point par point avant de cocher.** VU A L ECRAN (GALADRIEL-1800 2026-12-02 18:0x, scenario forum_name 9eeb153c sur legions-int-2206, preflight PASS, 3 PNG lus) : bloc de selection du Forum = Forum en fr, Forum en en, 町の中心 en ja. RESTE cosmetique : Placeholders.txt (explicatif), commentaire HOLGameScreen.h:74, 2 libelles de Tools/Audio/make_audio_compare.py.
- [B] {prio:243 wt:Haldir} (D883, réponse 2026-11-22) Centre secondaire : case cloche d'alarme (W) en plus du Paysan, quand ses garnisons (D384) sont jouables ; SecondaryCentersInProgress.md
- [x] {prio:248 wt:Haldir} (PERIMEE, verifie 2026-12-10 : type SecondaryCentre HOLBuildingTypes.h:327 + IsCentre :334, anti-rush sur MainCentre seul HOLConstructionSubsystem.cpp:197-203, emplois classes f85b3c0e5 + tests HOLBuildingTests.cpp:1024/1041, HOLSecondaryCentreAll_Test.as, HOLCentreFallback_Test.as, dans main) Centres secondaires SC3 : type propre, zone anti-rush, 104 emplois de MainCentre classés.
- [~] {prio:249 wt:Haldir} (script FAIT + appel C++, Fortifications F8/F12) Bonus de hauteur des tireurs (D23, D693) : regle HOLRampart::HeightDamage / HeightRange en script sur ramparts-1120 (HALDIR-1030, f60ea585f + 000095283, NON COMPILE, rouge NON VU, defaut +20 pour cent degats +10 pour cent portee, Retours\Q-bonus-hauteur-tireurs.md) ; RESTE C++ : HOLCombatRules GetDamage et la portee doivent l appeler. -> Docs/GDD/Systemes/06_ConstructionEtBase.md
- [ ] {prio:250 wt:Haldir} (C++, Fortifications F7/F8/F10 ; relu 2026-12-10) `Tools/Data/BuildingTypes.csv` a TowerWood, Palisade, PalisadeGate et StoneWall ; manquent la Tour de pierre et la Tour renforcée (portent le bonus de hauteur D693 et l accès au rempart) : création suivie par prio:241 de Fortifications.md ; seule la règle d accès aux remparts d un allié existe (`HOLDiplomacy::CanLeaveRampart`, D374). (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [FortificationsInProgress.md](../../../Docs/Archive/Journaux/FortificationsInProgress.md).
Ancien journal (archivé tel quel) : [RelaysInProgress.md](../../../Docs/Archive/Journaux/RelaysInProgress.md).
Ancien journal (archivé tel quel) : [SecondaryCentersInProgress.md](../../../Docs/Archive/Journaux/SecondaryCentersInProgress.md).
Ancien journal (archivé tel quel) : [TileSizeInProgress.md](../../../Docs/Archive/Journaux/TileSizeInProgress.md).

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E17, D884, D899) : RÉGLÉ. D899 (utilisateur, 2026-11-23) confirme 1 flèche + 1 par occupant, et le jeu suit : HOLCombatProcessor.cpp:847-851 fait le calcul, les lignes 865-999 lisent les quatre colonnes d'attaque et tirent, et la ligne 1634 les appelle à chaque pas. Le constat « une seule flèche » datait d'avant 565b88a (VERDICT-1123pa : la fonction rendait alors 1) ; après ce correctif, RECETTE-1123pd.md:15 a lu en jeu trois volées de « arrow 1 of 4 » à « arrow 4 of 4 » avec 3 occupants. Sont donc périmés : la priorité 174 pour le tir et les flèches, la note DOCS-1122c, et dans la priorité 250 l'absence de tour, de garnison et de mur (TowerWood a 3 places, et Palisade, PalisadeGate et StoneWall existent, BuildingTypes.csv:17-20) ; manquent encore la Tour de pierre, la Tour renforcée, le rempart et le bonus de hauteur. Non vérifié : l'aspect des 4 flèches, qui partent du même point et étaient superposées ; aucun rejeu aujourd'hui.
- 2026-12-01, vérification d'un écart entre les textes et le jeu (E18, D692, D892) : QUESTION POSÉE. D692 réserve les dégâts sur la pierre au siège ; D892 a retenu l'option A de Q-mur alors que l'option C proposait justement cette règle, présentée comme non branchée : rien ne dit si l'utilisateur écartait D692 ou confirmait seulement les chiffres. Dans le jeu, la mêlée et le siège font tous leurs dégâts à tous les bâtiments et un tir en fait au moins 1 : GetBuildingDamage ne retire que l'armure contre le tir (HOLConstructionRules.cpp:422-426), appelé par DamageBuilding (HOLConstructionSubsystem.cpp:676-686) depuis HOLCombatProcessor.cpp:1655 et 2850 ; aucune colonne ne donne la famille d'attaque. Par calcul, hors approche, 10 Hommes d'armes (20 dégâts toutes les 2,1 s) abattent un pan de 1200 PV en 6 salves, soit environ 11 à 13 s. Pour le bois, la partie de D692 (mêlée réduite, aucun dégât de tir) n'est pas codée non plus et n'a pas de tâche ; Q-palissade la disait « à brancher ». Dégâts non mesurés en jeu.
- 2026-12-02 18:0x GALADRIEL-1800 (legions-int-2206, sans C++) : prio:37 Forum VU A L ECRAN, scenario forum_name (9eeb153c : .txt, .look, .json), preflight PASS, 3 PNG lus (bloc de selection = Forum / Forum / 町の中心) ; ligne cochee ; reste cosmetique : Placeholders.txt, HOLGameScreen.h:74, make_audio_compare.py.
- 2026-12-02 20:15 ENREG : essai utilisateur forum_name = « OK » (prio:37 Forum, vu en jeu fr/en/ja) ; ligne prio:37 déjà cochée ; fiche Retours\E-forum_name.md validée et archivée dans Docs\Archive\Retours_2026-12-02\ (main f8a7e39b).
- 2026-12-10 10:2x SAURON-1007 (integfix-2050, sans C++ : chaine UngarrisonAllLabel -> HOLGarrisonFrame.as, aucun .cpp) : (1) SAURON-0943 fd38ba2d7 + 20ff49165 (bouton Sortir tous localise) : garrison_label_localized_test.ps1 7/7 PASS relu, cle HOLGameScreen,UngarrisonAllName presente en fr/en/ja, un seul appelant du libelle (HOLGarrisonFrame.as:57) deja mis a jour ; after_commit.ps1 PASS 10:22 (build 364 s, tests 2795/2795, integfix-2050 @ 20ff49165), 0943 validee. (2) Centres secondaires SC2 donnees VERIFIE A LA LECTURE, aucun defaut trouve donc aucun test rouge ni correctif : CSV et Content/Buildings/BuildingTypes.uasset regeneres ensemble (c88914765, SecondaryCentre dans les deux), Cost 0/150/400/0, pop 10, Age 1, 4 ressources, emprise 1600 et vue 6400 identiques au forum, 2400 PV, 150 s (D879) ; case 1 de la page II (Age 1) libre (LumberCamp = page I) ; HOLSecondaryCentreTable_Test.as (2 tests) lit CSV vs HOLSecondaryCentreRules.as, son resultat vient de after_commit. Placeholders.txt : mesh du forum provisoire a verifier par l'agent suivant (non touche).
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 cochée périmée (prio:248).
- 2026-12-11 15:03 ELROND-1447 (templiers-1520 c7c451044, scenario seul, sans C++) Q-melee-sur-pierre, chaine d'appel : AUCUN choix en script (Script\AI ne contient ni mur ni batiment ; HOLPlayerOrders.as non appele par le jeu) ; tout est C++ : (1) choix auto HOLCombatProcessor.cpp:2649-2685 (boucle de candidats 2666-2676 : sauter Step.Building dont Row->MeleeDamagePercent<=0 quand Constants.BuildingAttackType est Melee ou Hero, siege et distance gardent le mur) ; (2) cible deja prise ou ordonnee :2634-2648 (meme test -> HOLOrderChain::EndBuildingTarget + Combat.bAttacking=false, l'ordre du joueur se termine, sa file continue) ; (3) filet :2904-2915 (Dealt==0 sur ce type -> meme fin) ; test de regle C++ : un helper HOLConstruction::IsUnhurtBy(AttackType, MeleeDamagePercent) a cote de GetBuildingDamage (HOLConstructionRules.cpp:437) + cas dans HOLCombatTests.cpp:1356. ROUGE VU 15:00 : scenario melee_stone_wall (4 Lanciers en attaque-deplacement, mur de pierre ennemi sur le chemin, maison derriere) : 363 lignes 'hits a building for 0', 0 coup reel, waitnear de la maison hors delai au pas 21. Vert attendu apres le lot C++ : play.ps1 melee_stone_wall -Hidden -Root <worktree> sort sans FAILED et ecrit 'Test mark: ELROND-1447 melee-stone-wall: PASS'.
