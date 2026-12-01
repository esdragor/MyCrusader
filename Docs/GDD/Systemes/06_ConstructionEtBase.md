[GDD](../../../GDD.md) > Construction et base

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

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

**Production militaire *(décision D128)* : un bâtiment par catégorie, façon AoE4.** ***Caserne*** (Lancier ou Hallebardier, Homme d'armes), ***Champ de tir*** (Archer, Arbalétrier), ***Écurie*** (cavaliers), ***Atelier de siège*** (Bélier, Mangonneau…). Les unités emblématiques sortent du bâtiment de leur catégorie ou d'un bâtiment propre à la faction. **Lanceurs de sorts et soutiens *(décision D338)* :** sans catégorie commune, ils sortent d'un **bâtiment propre à chaque faction** (palier 1 ; noms provisoires) : ***Nécropole*** (Légions : Nécromancien), ***Tour des mages*** (Dragon : Mage Élémentaire), ***Salle des voiles*** (Ombre : Illusionniste), ***Pyrée*** (Héritiers : Prêtre de la Flamme, d'après les temples du feu perses). L'Aube et les Templiers n'en ont pas besoin : leurs soutiens sortent de la Chapelle (D212, D334). L'***Abomination*** (Légions, *Fosse de suture*) sort de l'**Atelier de siège**, comme le Cracheur de bile. L'éclairage lit la composition (voir trois écuries, c'est voir venir la cavalerie, D07), la production se fait en parallèle, et raser un bâtiment militaire a un effet réel. *Prototype :* il peut commencer avec un bâtiment militaire unique (§ 17), à condition que les données (`BuildingData`) soient conçues pour ce découpage dès le départ.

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

**Remparts praticables *(décision D24)*, dès le prototype :**

- Les unités montent sur les **murs de pierre** par les tours et les portes, s'y déplacent et tirent avec le bonus de hauteur. Les **murs de bois** ne sont pas praticables.
- Les unités sur un rempart sont la cible prioritaire du siège. La destruction d'un segment de mur fait tomber les unités qui s'y trouvent, avec des dégâts.
- L'IA doit savoir garnir ses remparts en défense et les cibler en attaque.
- Les échelles, les douves et l'huile bouillante, façon Stronghold, restent **hors périmètre** pour l'instant.

Conséquence technique : navigation sur plusieurs niveaux (§ 16.5).

## Avancement

### Notes de la file

- (Celeborn, 2026-11-22 DOCS-1122c) D884 : processeur de tir de bâtiment, colonnes sans lecteur
- S3-a CELEBORN-1123f : tower_wood.txt/.look/.json sur integ-41, preflight PASS, LOGIQUE SEULEMENT (fleche non vue, cadrage a refaire)
  - FARAMIR-1435f (2026-11-29 16:55, aube-faramir-1435 5f20891, sans C++) : messages de refus Renforts + Renforts aguerris faits (rouge edfe81e, vert 2567/2567) ; RESTE : TalentHasEffect(9,1) C++, rendu de la colonne

### Historique encore ouvert

- ARWEN-1435a (2026-11-29 14:45-15:0x, worktree Arwen, branche essais-1435 depuis main 0159b14, sans C++ : aucun .cpp touche, scenario + fiches) : wall_gate_replace joue avec les VRAIES touches A,D puis A,C (19d5140, vert au 1er run 14:48, journal Key pressed A/D/A/C, gate retires 4 pieces, Bois 20161>20151>20159, 4 PNG vus) ; la touche de la Porte est C, pas Q (HOLGameScreen.cpp:224) ; fiche Retours\E-wall_gate_replace.md creee ; tri des fiches [A ESSAYER] 8 -> 6 : art_editor_menus, wall_fine_block (STATUT LOGIQUE SEULEMENT) et art_gallery (branche hors main) passes [LOGIQUE SEULEMENT] ; deploy : deja au geste reel (1329a, dans main), reste interne = camera FocusNear + mise en place, fiche inchangee ; preflight wall_gate_replace relance 14:54 en file d'editeur (4 en file) : resultat non lu ; reste : preflight PASS a lire, fiche E-deploy rejeu sur main 0159b14
- CELEBORN-1128a (2026-11-28 10:2x, worktree HeroesOfLiberty-Celeborn, branche legions-pit-rules-1127m, sans C++) : D917 regle de diagonale des murs en script (Script\Buildings\HOLWallDiagonalRules.as : pieces tournees 45 degres, 1 m x 1,41 m, prix d une ligne droite de meme longueur, cvar hol.Wall.SmoothDiagonal 0 par defaut) : rouge 89a981f VU 10:20 (tests 2457/2462), correctif e0a3481 VERT VU 10:25 (tests 2462/2462) ; scenario wall_fine_diagonal + sonde hol.Wall.DiagonalProbe ecrits (scenario non rejoue) ; RESTE : C++ (empreinte tournee, navmesh, collision, apercu) a lire cette regle (Elrond) ; journal FortificationsInProgress.md.
- CELEBORN-0932a/b (2026-11-29 10:15, worktree HeroesOfLiberty-Celeborn, branche wall-diag-0932, C++, build PASS, tests 2517/2517) : D938 : CheckPlacement sur boites orientees FAIT (rouge 0670b84 VU 10:10, correctif 6149298) ; reste fantome client, navmesh a mesurer, piece tournee, apercu (FortificationsInProgress.md).
  - CELEBORN-0932c (2026-11-29 10:42, wall-diag-0932, C++) : D938 fantome client avec yaw : rouge d5076a2 (GhostYaw) VU 10:34 (2522/2523), correctif adadeec (CheckPlacementHere transmet Yaw, UpdatePlacementGhost passe GhostYawNow) mais GhostYaw RESTE ROUGE 10:41 : le TEST est faux (espacement calcule sur GetBodySize alors que Gather lit GetOrientedFootprint = empreinte du type) ; a faire : Along = Size.X + 1 dans HOLBuildingTests.cpp, relancer after_commit ; autres lecteurs de GetBodyBounds gardes en bornes ; wall_fine_diagonal non rejoue. Journal : FortificationsInProgress.md.
  - CELEBORN-0932d (2026-11-29 10:55, wall-diag-0932, C++) : GhostYaw VERT : test corrige (Along = Size.X + 1, comparaison a GetOrientedFootprint, a49f019 + 9ba3713), after_commit PASS build 126 s, tests 2523/2523 (10:50) ; wall_fine_diagonal -Hidden rejoue 10:51, PNG _line et _after ouverts : diagonale continue, WALLFINE crossed=0 ; geste interne, LOGIQUE SEULEMENT ; branche prete, a integrer. Rapport Docs\Rapports\CELEBORN-0932d.md.
- ELROND-1128e : porte tracee en ligne garde le mur a la pose (7cfdb32 rouge VU, 628ef4d, tests 2485/2485) ; reste : mur en fantome (C++), scenario ligne a aligner ; gate-refund-credit-1126m3 prete
- ELROND-1329a (2026-11-28 13:58, worktree HeroesOfLiberty-Elrond, branche wall-subdiv-1329 depuis main, sans C++) : D935 File:85 FAIT cote script : hol.Wall.SubDivision 1 -> 4 par defaut (rouge 22a5119 VU 13:44, correctif 24eadfb, tests 2487/2487) ; reste : scenarios wall_line_long / wall_line_skip / wall_gate_replace(_y) a revoir a 4, C++ GetWallSubDivision repli 1, File:86 D938 diagonale non commencee ; journal FortificationsInProgress.md
 - ELROND-1329b (2026-11-28 14:14, wall-subdiv-1329 ccf299c, C++ repli 1 -> 4, build PASS) : rejeu SubDivision 4 : wall_line_long VERT, wall_line_skip VERT (LOGIQUE SEULEMENT), wall_gate_replace ROUGE (builder sans case libre autour de la porte, log FindSpot ajoute), wall_gate_replace_y retire 0 piece (escalier diagonal) ; RESTE : FindSpot porte, recadrer y/skip, File:86 D938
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

- R0-R6 dans `main` ; reste la vérification en vrai réseau à 2 clients, essai `relays_map` à rejouer sur les cartes de `maps`, RQ3 (IA des relais : défaut B provisoire) (à vérifier)

### Centres secondaires D384 *(`SecondaryCentersInProgress.md`, dans main 4851635 (2026-11-12))*

- Centres secondaires : SC0 et SC1 dans main, valeurs D879 codées ; SC2 (données, éditeur) à vérifier ; SC3 (C++) en tâche

## Tâches

- [ ] {prio:37 wt:libre} (C++ si le nom vient de `HOLGameNames.cpp:130`, D955, REPONSES-1200, Forum) renommer le bâtiment `MainCentre` « Forum » en fr, en et 町の中心 en ja (l'identifiant ne change pas) : `BuildingTypes.csv` `DisplayName`, `Game.po` (1 « Centre principal » / « Main Center » / 本拠地), les 6 msgid avec forum à relire, autres occurrences des 3 anciens noms (textes, données, GDD, tests de noms) ; GatherText sans perdre les clés Trapper ; vérification à l'écran en fr, en, ja. **FUSION-144 : le travail d'integ-144 sur ce point est dans main e98de7a ; à relire point par point avant de cocher.**
- [ ] {prio:45 wt:libre} (sans C++, D940, REPONSES-1200, Murs) intégrer `wall-smooth-default-1435d` (`hol.Wall.SmoothDiagonal` = 1 ; 46e1b5a, 0bdbe9d, b16d1ae) : build, `quick_check` tests, `session_gate -Phase Merge` ; rejouer `wall_fine_block` et `wall_fine_diagonal` avec le défaut à 1 ; l'arrêt du Paysan #14 reste sans cause prouvée. **DOCS-1452 2026-11-30 14:5x : la partie « intégrer » est FAITE (`wall-smooth-default-1435d@abc4d16` dans main 4834db6, integ-142 PASS : tests 2585/2585, net et build PASS, aucun build car sans C++) ; RESTE ouvert : rejeu de `wall_fine_block` / `wall_fine_diagonal` avec le défaut à 1 et la cause du Paysan #14 (non prouvée) ; ligne NON cochée.** **GLORFINDEL-1139 2026-12-01 11:50 : REJEU FAIT (wall_fine_diagonal crossed=0 ; wall_fine_block Sanity OK) ; RESTE : cause du Paysan #14 (441 cm du but, non prouvee) et yaw 45 reel (wall_diag_smooth_cross) ; ligne NON cochee.**
- [ ] {prio:65 wt:libre} (sans C++, scenario) wall_gate_replace : le geste de porte reste a rejouer a la main (touche Q) ; ca46076 a retire le waitlog de coordonnees exactes pour la derniere piece de palissade (elle suit la camera) ; RECETTE-1126m.md
- [ ] {prio:66 wt:libre} (CELEBORN-1128a 2026-11-28 : REGLE SCRIPT FAITE (HOLWallDiagonalRules.as, rouge 89a981f VU 10:20, correctif commit suivant, scenario wall_fine_diagonal) ; RESTE = C++ seul : piece tournee, empreinte, navmesh, collision, apercu) (D917, Q-mur-diagonale = B, 2026-11-25 13:0x, C++ au lot de la séance) mur en diagonale lisse : pièces tournées à 45 degrés (1 m x 1,41 m), même coût qu'une ligne droite de même longueur ; orientation par pièce, empreinte non alignée sur la grille, obstacle navmesh tourné, collision, aperçu ; le défaut A (`hol.Wall.DiagonalFill 1`, FillDiagonalGaps) reste jusqu'à ce que B soit en jeu ; mesurer avec `wall_fine_diagonal` si la fente de coin est franchie. Journal : FortificationsInProgress.md.
  - CELEBORN-1128c 2026-11-28 11:12 : wall_fine_diagonal VERT (ligne finie par cheat, crossed=0, sans mur 1) ; RESTE : wall_fine_block preflight FAIL (sanity : Paysans du camp contre la ligne A finie) ; C++ : FindSpot du batisseur pour une diagonale ; script : ServerPlaceWallLine doit remplir les coins (PlanFromRequestFine).
  - CELEBORN-1128e 2026-11-28 11:37 : tests 2462/2462 PASS ; wall_fine_hand + wall_fine_diagonal VERTS ; wall_fine_block Sanity FAIL = detour du Paysan #1 autour de la ligne A (pas de bug vu) ; RESTE : PNG sans mur visible (rendu des pieces 1 m hors ecran ?), Q-wall-fine-plan-1128 (defaut B) ; 1128d : CAUSE vue, FindSpot ignore les fondations (80e75ef)
- [ ] {prio:70 wt:libre} (D906, D907, 2a/2b, 2026-11-24, réponses à Q-grille-fine-structure : A d'abord puis bascule vers B si G9 dépasse un seuil ; A jusqu'à G5 puis réglage d'après G9) G9 : fixer le seuil de bascule A->B et le réglage PV/durée par sous-case d'après la mesure (PLAN-GRILLE-FINE-1124) ; journal FortificationsInProgress.md
- [~] {prio:134 wt:Celeborn} (CELEBORN-1435a 2026-11-29 14:5x, PAS CLOS : defaut 4 EN JEU (CVar HOLWallLineRules.as:15 = 4, repli C++ HOLConstructionRules.cpp:70-73 = 4, tests 22a5119 / 24eadfb / ccf299c), pose, glisser, fantome et fondation au pas fin ; RESTE le CORPS des pieces FINIES (collision, navmesh) qui lit encore l empreinte de 4 m : HOLBuilding.cpp:464-467 et :1151, lot C++ D938 point 1 du journal FortificationsInProgress.md) (D935, PRIORITAIRE, C++ probable : `hol.Wall.SubDivision` 1 -> 4 en jeu ; relire `FortificationsInProgress.md` G1-G8 / D898 / D910 pour ce qui reste) subdivision des cases en 4 (sous-cases de 1 m, 4 x 4 par case de 4 m) mise en jeu pour de bon : défaut 4, pose, glisser, fantôme, fondation, empreinte, navmesh, tout au pas fin ; PRÉALABLE de tout le chantier porte/palissade (D921, D932, porte orientée, porte tracée en ligne gate-refund-credit-1126m3@628ef4d), suspendu par D935 ; test rouge d'abord
- [ ] {prio:135 wt:Celeborn} (D938, Q-wall-fine-plan-1128 = B, 2026-11-28, À FAIRE LE PLUS TÔT POSSIBLE) diagonale lisse : pièces tournées à 45 degrés (D917), serveur inchangé (ligne nue) ; C++ : pièce tournée, empreinte, navmesh, collision, aperçu ; voir la ligne D917 plus bas (HOLWallDiagonalRules.as déjà fait) ; `wall_fine_diagonal` (OK logique, non testable à la main)
- [~] {prio:136 wt:Celeborn} (CELEBORN-0932a/b, 2026-11-29, wall-diag-0932 : 6149298, build PASS, tests 2517/2517, rouge 0670b84 VU 10:10) D938 : empreinte orientee (0932a) + CheckPlacement sur boites orientees, GetOrientedFootprint/GetOrientedBody, serveur passe Order.Yaw (0932b) ; RESTE : fantome client (HOLPlayerController.cpp:3402 sans yaw), autres lecteurs de GetBodyBounds, navmesh a mesurer, piece tournee, apercu, rejeu wall_fine_diagonal || CELEBORN-1435a 2026-11-29 : RESTE MIS A JOUR : fantome client FAIT (0932c/e), serveur qui pose les pieces tournees FAIT (0932f), rejeu wall_fine_diagonal VU crossed=0 ; reste = lot C++ de 2 points (corps des pieces fines, longueur 1,41 m des pieces tournees) puis defaut hol.Wall.SmoothDiagonal 1 : plan exact dans FortificationsInProgress.md (CELEBORN-1435a)
  - CELEBORN-1435c 2026-11-29 15:5x (walls-1435 48ce788, sans C++) : D938 point 1-2 VERIFIE EN JEU : after_commit PASS 2543/2543, wall_diag_smooth sans fentes, wall_diag_smooth_cross crossed=0 (31 pieces tournees finies) ; RESTE points 3, 5.
  - [ ] (C++, lot de la seance, CELEBORN-0953b 2026-11-30 10:3x, wall_fine_block : CAUSE non vue, NON corrige) journal de la place de formation : ajouter UN UE_LOG a HOLUnitOrderProcessor.cpp:1762 (`MoveOrder.Slot = SlotOfUnit[Unit] != INDEX_NONE ? Slots[SlotOfUnit[Unit]] : Order.Target`) : unite, index de slot, Slots[i] et Order.Target, par ordre de deplacement ; + verbe de scenario `waitnear x y rayon` dans HOLTestSequence.cpp (n existe pas : seuls wait/waitclock/waitlog/waitunits/waitidle/waitkey, ligne 146) pour attendre sans dormir qu une unite soit pres du but. Ce qu on sait (0953a, but (-17100,-1200)) : Paysan #14 finit Idle en (-16880,-1281) a 234 cm du but (1435e mesurait 438 cm : le point d arret varie d un rejeu a l autre) ; le Heros du slot 0 (#6) finit Idle en (-17058,-1358) a 160 cm du but alors que l ordre ne vise que le Paysan : hypothese a verifier avec le journal, le Heros du slot 0 et les Paysans partagent peut-etre le meme ordre Move (hol.Units.Move -17100 -1200 1 = slot 1 ?) ou la meme place de formation. Une fois la ligne lue : test rouge puis correctif (regle 3g de brief_commun.md).
    - CELEBORN-1035 2026-11-30 10:50 : prix des murs vu a la lecture = correct (39 = ceil(31 x 5 x 25 %), D915, part par rang HOLConstructionSubsystem.cpp:534-539), rien a corriger ; wall_fine_block rejoue : Paysan #14 233,5 cm du but, Heros slot 0 164,5 cm (stable, 234 / 160 avant) ; RESTE = la ligne C++ ci-dessus (journal Order.Slot)
    - CELEBORN-1100 2026-11-30 11:26 : wall_fine_hand rejoue (10/10 finies, fondation 100 cm) ; RESTE = wall_diag_smooth_cross_drag (2 glissers, 567e66c) : frames 8 avant ClickUnit, relancer preflight, sonde offset -8100, puis E-wall_diag_smooth_cross.md
- [ ] {prio:141 wt:Celeborn} (sans C++, suite E3c, CELEBORN-1124sa, 2026-11-24 soir) G10 portes (`GateReplaces`) après G6 || CELEBORN-1125mb/mc : regle GateCells / GateReplacedCells, rouge 4ba5ec2, correctif a99f9ad ; RESTE empreinte orientee (C++, D917) seulement : SubDivision=4 (cb854ad), Placeholders (ligne retiree CELEBORN-1127m2) et deduction de prix (D915, 2b402fd) sont FAITS
- [B] {prio:148 wt:Elrond} (SUSPENDU D935 jusqu'à la subdivision en 4 ; C++ probable, D932, BUG de l'essai wall_gate_replace joué le 2026-11-28) porte sur un mur : ne plus détruire le mur (ruine) ; fantôme de mur -> remplacé par le fantôme de porte ; mur construit -> fantôme de porte par-dessus, pièces retirées SANS ruine au début du chantier + crédit D921 ; test rouge d'abord ; Retours\E-wall_gate_replace.md
   - ELROND-1128d 2026-11-28 11:58 : D932 REJOUE VERT (tests 2461/2461, wall_gate_replace + _y PNG ouverts, mur garde jusqu'au 1er travail, sans ruine, credit D921) ; bug de sens de la porte a SubDivision 1 corrige (ac0f6f3 rouge VU, 900a4f1) ; reste : mur en fantome, porte tracee en ligne (retire encore a la pose), SubDivision 4 ; branche gate-refund-credit-1126m3 prete
  - ELROND-1128e 2026-11-28 12:22 : porte tracee en ligne garde le mur a la pose (rouge 7cfdb32 VU, correctif 628ef4d, tests 2485/2485, build 12:05 PASS) ; reste : retrait au 1er travail non vu en scenario (coordonnees PlaceLine), mur en fantome (C++), branche gate-refund-credit-1126m3 prete
- [ ] {prio:163 wt:Elrond} (C++) F7 lots 3-4 (journal FortificationsInProgress.md) : 3a-3e et 4b DANS main ; ELROND-1115g 12:5x : 4c regle pure de l'IA VERTE non branchee (9e010ac, tiers, Q-garrison-ia REPONDU A + A (D811)) ; suivant : appelant C++ de l'IA (apres TowerWood F8 ou sur la tour de test), 4a apres Q-garrison-ui, 4d apres TowerWood (worktree Elrond, tiers) (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:174 wt:Elrond} (Elrond, 2026-11-21 soir) C++ : tir de batiment (tour de bois) : lot C++ decrit dans Docs\Rapports\ELROND-1121sg.md (colonnes d attaque BuildingTypes.csv + processeur de tir), Q-towerwood-tir REPONDUE = A (D884, 2026-11-22) : 5 degats, 1.625 s, portee 3000, tire meme vide ; fleches par occupant a confirmer a part | DOCS-1122c : colonnes d'attaque FAITES : 010dddd, 62f0b13, 6656131 (BuildingTypes.uasset régénéré ; 1.625 et 3000 relus dans le binaire, 5 non relu) DANS integ-50, tests 2083/2083, main non avancé ; reste réel : processeur de tir (C++, HOLCombatProcessor), aucun lecteur des colonnes ; flèches par occupant à confirmer
- [B] {prio:243 wt:Haldir} (D883, réponse 2026-11-22) Centre secondaire : case cloche d'alarme (W) en plus du Paysan, quand ses garnisons (D384) sont jouables ; SecondaryCentersInProgress.md
- [ ] {prio:248 wt:Haldir} (C++, Haldir) Centres secondaires SC3 : type de bâtiment propre au centre secondaire (la zone anti-rush de `HOLConstructionSubsystem.cpp:100` ne doit pas s'y appliquer, D22) ; 104 emplois de `MainCentre` à classer « forum principal seul » / « tout centre » ; `SecondaryCentersInProgress.md`. (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:249 wt:Haldir} (C++, Fortifications F8/F12, relevé § 6.2 du 2026-11-12) Bonus de hauteur des tireurs (D23, D693) absent du combat : seule la vue a un bonus de hauteur (D383, `Source/HeroesOfLiberty/Map/HOLVisionRules.cpp:27`) ; valeur (+ dégâts et/ou + portée) à proposer à l'étape F12. (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:250 wt:Haldir} (C++, Fortifications F7/F8/F10) Aucune tour, garnison ni mur dans `Tools/Data/BuildingTypes.csv` (14 lignes, de `MainCentre` à `Forge`) : la tour et le rempart qui portent le bonus de hauteur (D693) n'existent pas encore ; seule la règle d'accès aux remparts d'un allié existe (`HOLDiplomacy::CanLeaveRampart`, D374). (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:251 wt:Haldir} (C++ de navigation, Fortifications F12, § 16.5) Remparts praticables (D24) absents : chemin de ronde, montée par tour ou porte, cible prioritaire du siège, chute des occupants avec dégâts ; aucune navigation sur deux niveaux. (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:252 wt:Haldir} (script, Fortifications F14) L'IA ne garnit pas les remparts en défense et ne les vise pas en attaque (§ 6.2) : à faire après F12.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [FortificationsInProgress.md](../../../Docs/Archive/Journaux/FortificationsInProgress.md).
Ancien journal (archivé tel quel) : [RelaysInProgress.md](../../../Docs/Archive/Journaux/RelaysInProgress.md).
Ancien journal (archivé tel quel) : [SecondaryCentersInProgress.md](../../../Docs/Archive/Journaux/SecondaryCentersInProgress.md).
Ancien journal (archivé tel quel) : [TileSizeInProgress.md](../../../Docs/Archive/Journaux/TileSizeInProgress.md).
