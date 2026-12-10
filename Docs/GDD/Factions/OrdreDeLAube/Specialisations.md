# 13.2 Spécialisations de l'Aube *(D07, D690)*

[GDD](../../../../GDD.md) > [Ordre de l'Aube](../OrdreDeLAube.md) > Spécialisations de l'Aube

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Spécialisations de palier *(D07)* :**

| Palier | Choix (définitif) | Rôle |
|---|---|---|
| **1 — Essor** *(D123)* | ***Bastion de l'Aube*** *(technologie)* : murs et tours plus solides ; les **tours bénies** soignent lentement les alliés proches. Marque visible (D333, D336) : bannières de l'Aube sur les murs et les tours | **repli** : une base imprenable |
| | ***Chapelle de campagne*** *(bâtiment)* : petit bâtiment constructible loin de la base ; étend l'effet du *Sanctuaire* aux fermes proches, sert de point de ralliement et forme des Moines Lumineux | **projection** : l'Aube s'étend (répond à la vigilance de D67) |
| **2 — Puissance** *(D124)* | ***Lices de l'Aube*** *(technologie)* : Chevaliers Vertueux formés plus vite, *Défi du Chevalier* renforcé Marque visible (D336) : banderoles et barrière de joute dans la cour de la Caserne (le Chevalier Vertueux est de l'infanterie lourde). | **l'Acier** |
| | ***Monastère*** *(technologie)* : Moines Lumineux qui soignent mieux, atténuent plus fortement les malus de moral et les malédictions (D125), et dont les soins rapportent plus d'Honneur Marque visible (D336) : une cloche au fronton des Chapelles. | **la Foi** |
| **3 — Légende** *(D182)* | ***Autel du Jugement*** *(technologie)* : le pouvoir *Jugement* (D85) coûte moins d'Honneur, frappe une zone plus large et fait de gros dégâts aux bâtiments Marque visible (D336) : un autel lumineux devant le Forum. | **finir** (D179) : la lumière qui conclut |
| | ***Crypte des saints*** *(technologie)* : un second pouvoir d'Honneur au palier 3, ***Veille des saints*** *(D183)* : pendant ~10 s, aucun bâtiment de la zone (centre principal compris) ne descend sous 1 PV, et les paysans y réparent ~50 % plus vite. Zone annoncée ; ne touche jamais les unités (distinct de *Dernier Rempart*) Marque visible (D336) : des statues de saints autour du Forum. | **renverser** (D179) : tenir le temps que l'armée revienne |

Le palier 1 décide de la forme de la partie (repli ou expansion), le palier 2 de la composition de l'armée. Les deux se lisent à l'éclairage. Valeurs à régler en test.

## Décisions

**D690** (AQ-13, AQ-14, § 13.2 et § 9.5, précise D123, D683 et D684, réponses de l'utilisateur du 2026-11-04) : **spécialisations de l'Aube.** (1) **Le mécanisme du choix de palier** (D07, D332 à D334, D684) **n'existe pas dans le code** : **la première session qui en a besoin le construit** (Aube ou L9 des Légions), l'autre le reprend ; les deux dossiers décrivent l'étape. (2) ***Chapelle de campagne*** (bâtiment, D683) : **plusieurs exemplaires**, constructible loin de la base mais **pas près d'un centre ennemi** (D22), fragile ; **chaque exemplaire donne le bonus de ferme dans son rayon de 30 m**, **sans cumul avec le Sanctuaire** (une ferme couverte deux fois reçoit +15 % une fois) ; point de ralliement, forme des Moines Lumineux. Écartés : un seul exemplaire, cumul partiel. (3) Les autres choix de l'Aube sont des technologies (D683) ; le palier 3 (*Autel du Jugement*, *Crypte des saints*, *Jugement*, *Veille des saints*) est hors prototype.

**D943** (Aube, Chapelle de campagne : voie et noms, précise D690 et D123 ; `Q-voies-chapelle-0953b` : Q1 = A, Q2 = A, 2026-11-30, REPONSES-1200) : (1) **la Chapelle de campagne est la voie B** du palier 1 (le Bastion est la voie A, ordre de la table du GDD 13.2) ; (2) noms **« Field Chapel » et « 野戦礼拝堂 »**. **Déjà dans main** : `FieldChapelOption = 1` (`Script\Specialization\HOLSpecBuildingUnlock.as:9`) ; « Field Chapel » et « 野戦礼拝堂 » présents dans `Game.po` en / ja. Reste, déjà dans la ligne du lot C++ de la file (LOCTEXT de `HOLGameNames.cpp`) : la ligne `FieldChapel`, sinon le nom runtime reste celui de la table ; aucune tâche neuve.

**D944** (Aube, valeurs de la Chapelle de campagne et du Bastion, précise D690, D686 et GDD 13.2 ; `Q-aube-batiments-valeurs-1435d` : Q1 = A, Q2 = B, 2026-11-30, REPONSES-1200) : (1) **Chapelle de campagne** : 2 x 2 cases (800 x 800), **600 PV, 150 bois, 20 s** : **déjà dans main** (`BuildingTypes.csv`, ligne `FieldChapel`, vérifiée), aucune tâche ; (2) **Bastion de l'Aube** : **B**, valeurs de départ en cvar : **+25 % de PV aux murs et aux tours de l'Aube, tours bénies : 2 PV par seconde dans 15 m**, effet allumé (le bouton sort de « Bientôt », D686) ; la chaîne d'appel finit dans un .cpp (rapport `ELROND-1435d`) : tâche du lot C++, ligne `[ ]` en tête de la file.

**D960** (Aube, case V de la Chapelle de campagne, précise D943 et D690 ; même réponse que D959, 2026-11-30 vers 15:51) : **la case V (Chapelle de campagne, `FieldChapel`) est grisée tant que la voie B n'est pas choisie** (palier 1) : D943 (1) et D690 (2) faisaient de la Chapelle le bâtiment de la voie B sans dire « grisée » en toutes lettres, l'utilisateur le dit. Déjà en place dans integ-144 (ELROND-1415, `HOLCommandGridRules.as:414-418` : grisée si `FirstTierOption` n'est pas `FieldChapelOption`, la garde serveur étant dans main depuis 7914ba2) ; test de la règle : `Test_CGRFieldChapelGreyedWithoutLaneB`. Les balayages posent `FirstTierOption = FieldChapelOption` pour tester les autres règles de la grille (réglage de fixture, sans assertion affaiblie).

## Avancement

- GALADRIEL-1128d (2026-11-28 11:1x, worktree Galadriel, branche dawn-honor-sources-1127m, sans C++) : A10 Lices de l'Aube en regle pure (HOLLicesRules.as : temps de formation du Chevalier) ; rouge 2378a20 VU 2468/2470, vert 104d38c 2470/2470 ; reste = part redirigee du Defi + branchement (C++) + valeur ; detail AubeInProgress.md.

## Tâches

- [ ] {prio:39 wt:libre} (C++, D944 Q2 = B, REPONSES-1200, Aube) Bastion de l'Aube : +25 % de PV aux murs et tours de l'Aube, tours bénies 2 PV par seconde dans 15 m, en cvar, bouton hors de « Bientôt » ; la chaîne finit dans un .cpp (`Docs\Rapports\ELROND-1435d.md`) ; lot C++ ; Q1 (Chapelle 600 PV, 150 bois, 20 s) est déjà dans main.
- [ ] {prio:41 wt:libre} (script + cvar, Aube, D124 ; relevé du 2026-12-10, aucune ligne avant) Lices de l'Aube et Monastère (palier 2) sans effet en jeu : hol.Lices.Option = -1 et hol.Lices.KnightFasterPercent = 0 (Chevalier formé à la même vitesse), aucun « Défi renforcé », aucun « meilleur soin » du Monastère (seul l'Honneur par soin est réglé, D942) ; proposer les valeurs à l'utilisateur (fiche Q, D345), puis les poser (DefaultEngine.ini / HOLDawnValues.as / ValueSheet.csv) et coder Défi renforcé et soin renforcé, pour que choisir une voie du palier 2 change vraiment l'armée. Test rouge d abord.

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-03 17:5x ESSAI utilisateur : fieldchapel_cell = OK (cellule V Chapelle de campagne en fr, Field Chapel en en, ja correct) ; fiche archivee dans Docs\Archive\Retours_2026-12-03\.
- 2026-12-10 15:2x VERIF-NC-1515 (copie principale, sans build, tri des lignes NON COMPILE) : ligne ELROND-0953a close : 6312a6e, be6bea6, 7914ba2 DANS main ; les 4 Test_RpcPlaceFieldChapel* VERTS, tests 2801/2801 le 2026-12-10 13:09 (quick_tests du worktree Faramir, aube-1520 a jour de main) et 2762/2762 copie principale 2026-12-08 ; restes faits dans main : FieldChapel dans BuildingTypes.csv, regex HUD de quick_check (V=FieldChapel), LOCTEXT d486646, case grisée d79ec63 (Test_CGRFieldChapelGreyedWithoutLaneB VERT).
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 ajoutée (prio:41).
