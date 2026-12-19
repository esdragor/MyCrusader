# 8.1 Effets de terrain *(D33, D796, D810, D844)*

[GDD](../../../../GDD.md) > [Carte](../08_Carte.md) > Effets de terrain

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Acquis :** la hauteur modifie le combat. Les tireurs placés plus haut que leur cible reçoivent un bonus (§ 6.2, D23).

**Effets de terrain *(décision D33)* : peu de règles, mais fortes et lisibles.**

| Terrain | Effet |
|---|---|
| **Forêt** | bloque la vision (embuscades) ; ne ralentit personne *(D844)* ; **pas de couvert** (supprimé, D796) |
| **Marais** | ralentit tout le monde ; **empêche la charge** de la cavalerie lourde |
| **Gué / rivière** | passage étroit, sans ralentissement *(D1014)* ; défense réduite pour les unités dans l'eau *(écart sur la carte Les Gués, D496 : eau infranchissable hors des gués, gués sans ralentissement, pont large, § 8.5)* |
| **Route** | vitesse augmentée |
| **Hauteur** | bonus des unités à distance (D23) |
| **Zones sacrées / corrompues** | bonus pour la faction alignée, léger malus pour la faction opposée ; **sur les cartes compétitives, créées uniquement par des capacités de faction** (D40) |

- ~~**Couvert en forêt**~~ : **supprimé (D796, 2026-11-14)** : la forêt ne réduit pas les dégâts à distance ; le point de vigilance sur l'Archer de l'Aube tombe avec lui.
- **Marais anti-charge :** il ne doit pas annuler entièrement une faction à cavalerie lourde sur une carte riche en marais.
- **Valeurs :** à régler en test, avec des modificateurs modérés. La règle doit se *sentir* sans décider seule d'une bataille.

## Décisions

**D796** (§ 8.1 Effets de terrain, retire une partie de D33, 2026-11-14, réponse du 2026-11-14 à `Q-forest-cover`, hors des options proposées) : **on supprime le couvert des forêts : la forêt ne réduit PAS les dégâts à distance reçus** (ni zone peinte, ni arbres proches, ni pourcentage : Q1 et Q2 deviennent sans objet). La forêt garde ses autres effets : elle **bloque la vue à travers elle** sans rendre furtif (D383) et **ralentit la cavalerie et le siège** (pas encore codé, valeur à fixer). Conséquence : la règle pure du couvert (`HOLTerrain::InForest`, `DamagePercentAt`, `ScaledDamage`, zone `Forest`, arbres, cvars `hol.Terrain.ForestByTrees` et `hol.Terrain.ForestRangedPercent`, F1 de `ForestFordInProgress.md`) et l'étape F2 (lecture par le combat) n'ont plus de raison d'être. Journal : `ForestFordInProgress.md`.

> Note de lecture (découpage des docs, D796) : en partie remplacée : le ralentissement de la cavalerie et du siège, gardé ici, est supprimé par D844 ; restent la suppression du couvert et la vue bloquée.

**D810** (Forêt lente et gué, § 8.1, reste de D33, 2026-11-15, réponse à `Q-forest-ford`) : **Q1 A** : « être en forêt » (et « sur un gué ») = une **zone peinte par la carte**, comme le marais et la route ; une clairière laissée par les bûcherons reste lente tant que la zone n'est pas repeinte (le couvert est supprimé, D796). **Q2 A** : **cavalerie 80 %** de la vitesse en forêt, **siège 70 %**, **dégâts reçus 120 %** sur un gué (défend comme à 83 %) ; l'infanterie n'est pas ralentie. Sur *Les Gués* (D496) la défense réduite est gardée (défaut codé, non contredit). Valeurs dans `FHOLTerrainSettings` (`HOLTerrainRules.as`) ; branchement C++ du mouvement et du combat à faire. Journal : `TerrainForestFordInProgress.md`.

> Note de lecture (découpage des docs, D810) : en partie remplacée par D844 (plus de 80 % ni 70 % en forêt) ; restent les zones peintes et les 120 % de dégâts reçus sur un gué.

**D841** (Terrain, `Q-terrain-regles-sans-appelant`, 2026-11-17 09:3x, réponse de l'utilisateur) : option **A**. On **branche D810** : le mouvement et le combat lisent les règles de forêt (F4 : cavalerie 80 %, engins 70 %), de gué (F5 : 120 % de dégâts reçus) et d'arrêt de charge en marais ; les règles et leurs tests restent. Le branchement touche le pas Mass (C++) : une tâche à part, avec build, chantier `TerrainForestFordInProgress.md`.

> Note de lecture (découpage des docs, D841) : en partie remplacée par D844 (F4 n'est plus lu) ; restent le gué F5 et l'arrêt de charge en marais.

**D844** (Terrain, forêt, `Q-terrain-formation`, modifie D810 et D841, 2026-11-17 ~15:3x, réponse de l'utilisateur « on enlève le ralentissement en forêt ») : **la forêt (F4) ne ralentit plus personne** (ni la cavalerie 80 %, ni le siège 70 %, isolés ou en bloc de formation) ; la question du bloc mixte disparaît. Le **gué F5 garde ses 120 % de dégâts reçus** (D810 Q2) et le **marais** (arrêt de charge, vitesse) reste. Le branchement de D841 ne lit donc plus F4 ; le code de F4 est à retirer ou neutraliser dans `HOLTerrainRules.as` / `FHOLTerrainSettings` (tâche à part).

**D1014** (Sur une future carte, un gué doit-il aussi ralentir les unités, précise D33, D810, D844 ; 2026-12-01, `Q-ecarts-docs-1201` question 24, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : pas de ralentissement au gué, sur aucune carte ; il reste un passage étroit où l'on reçoit 120 % des dégâts, partout pareil. Recommandation suivie : A, parce que le passage étroit et les 120 % de dégâts suffisent à rendre la traversée risquée, avec la même règle partout.

## Avancement

### Forêt et gué, reste de D33 (chapitre B4) *(`ForestFordInProgress.md`, worktree Haldir, branche `maps`, DANS main depuis la fusion groupée 2026-11-13 21:23 (15bbd25) : règle pure F1 `InForest` dans `Script/Terrain/HOLTerrainRules.as`)*

- Forêt et gué : F5 (gué 120 %) et vitesse de zone branchés dans le Mass (D810, D841) ; F4 supprimé par D844 ; F2 supprimé par D796 (plus de couvert en forêt : aucune règle ni lecture dans Source ni Script, vérifié HALDIR-1801 2026-12-19)
- Les Gués : zones Ford (type 4) codées dans fords.py zones() (HALDIR-1400, branche haldir-libre-1920, e794a1200) ; reste la régénération de la carte Fords (éditeur) puis la fusion

## Tâches

- [x] {prio:207 wt:Galadriel} (GALADRIEL-1157 2026-12-07, sans C++) branchement F4 / F5 : DEJA FAIT, rien a coder : F5 (gue 120 %) lu par le combat (HOLCombatProcessor.cpp:795 GetFordDamageTakenPercentAt, commit 046d758f) et vitesse de zone lue par le pas Mass (HOLUnitOrderProcessor.cpp:171) ; F4 (cavalerie 80 %, siege 70 %) SUPPRIME par D844 (HOLTerrainRules.as = enveloppes de la regle C++, forets a 100 testees par Test_TerrainForestSlowsNobody) : l'enonce est perime, y toucher casserait D844
- [x] {prio:209 wt:libre} (HALDIR-1400 2026-12-18, sans C++, branche haldir-libre-1920, 25db9851a rouge + e794a1200 correctif) Les Gués : zones Ford (type 4) peintes sur chaque gué dans Tools/Editor/maps/fords.py (fonction zones() : 7 disques de rayon 250 cm par gué, pas de 300 cm, aucun sur les ponts), test Tools/Tests/fords_zones_test.py (rouge vu 14:01 : 0 zone sur 5 tailles, vert 14:02). RESTE : régénérer la carte Fords par l'éditeur (session principale, file de build vide) puis fusionner la branche. Effet en jeu : une unité sur un gué reçoit 120 % des dégâts.

## Journal

Détail daté, le plus récent en dernier.

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E30, D33, D810, D844) : QUESTION POSÉE. D33 prévoit un ralentissement au gué, sauf sur Les Gués (D496), mais aucune décision lue ne le chiffre ni ne le supprime : Q-forest-ford (Docs/Archive/Retours_2026-11-15), D810, D841 et D844 ne fixent que les 120 % de dégâts reçus. Dans le code, aucune zone Ford ne change la vitesse (HOLTerrainRules.cpp:13-30 et 69-74). Parmi les recettes, seule fords.py pose des gués, et cette carte est exemptée du ralentissement : aucun joueur n'est touché aujourd'hui. La zone Ford qui manque sur Les Gués est traitée dans E27.
- 2026-12-07 (GALADRIEL-1157, sans C++) : tâche prio:207 vérifiée, déjà faite : F5 lu par le combat (HOLCombatProcessor.cpp:795, 046d758f), vitesse de zone par le pas Mass (HOLUnitOrderProcessor.cpp:171) ; F4 80 % / 70 % retiré par D844 (forêt à 100, Test_TerrainForestSlowsNobody). Aucun code ni test rouge écrit : en réécrire 80 / 70 contredirait D844. Reste : couvert F2 à vérifier (autre tâche).
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 ajoutée (prio:209).
- 2026-12-18 (HALDIR-1400, sans C++ : fords.py et le test sont du Python d'éditeur, aucun .cpp dans la chaîne ; common.make_map lit module.zones(recipe) puis spawn_zones, HOLPlacedTerrainZone kind 4 = HOLTerrain::Ford) : prio:209 faite sur haldir-libre-1920. Rouge 25db9851a (Tools/Tests/fords_zones_test.py : chaque point de la traversée de chaque gué doit être dans une zone kind 4, aucun sur un pont ni au milieu de l'eau ; 0 zone, FAIL sur Small/Medium/Normal/Large/Huge, vu 14:01), correctif e794a1200 (zones() : 7 disques de rayon FORD_WIDTH/2 par gué, pas FORD_ZONE_STEP = 300 cm, ZONE_COLORS = couleur du lit du gué ; 14 / 28 / 42 / 56 / 56 zones, PASS 14:02 ; volcano_site_test Fords et ground_hues_test restent PASS). Reste : régénérer la carte Fords (éditeur, seul, file de build vide, -Multiprocess) puis fusionner ; le test n'est pas branché dans quick_check (autonome comme ground_hues_test.py : python -I Tools\Tests\fords_zones_test.py).
- 2026-12-19 17:53 HALDIR-1801 (branche haldir-v1-1800 vide, sans C++, docs seules) : prio:60 recettes de cartes : rien de faisable sans editeur (les Petites ElDorado / Crown : 668e74647, 8e2268f32, 7f91b2f69 ABSENTS de main, a rejouer apres la fusion de integfix-2050 ; reste de prio:4, 245, 258 = editeur seul, 247 / 257 = C++). Etape 6 : ligne F2 de l Avancement (couvert en forêt, a verifier) = SANS OBJET depuis D796 : git grep (ForestRangedPercent, ForestByTrees, DamagePercentAt, ScaledDamage, InForest) ne trouve dans Source ni Script que ForestSpeedPercent (vitesse, D844) et le commentaire de HOLTerrainRules_Test.as:30 ; ligne reecrite. Aucun test ni code ajoute.
- 2026-12-19 18:10 HALDIR-1801 (suite, branche haldir-v1-1800, 78b9efeb8 + merge main 09a5ccf16, sans C++) : Python de cartes rejoue sur la tete (ambience, camp_sites, crown, decor_rocks, fords_zones, glade_budget, glade_style, ground_hues, grove_speed, map_table, relay_middle, ridge_spawn, sites_clear, spawn_sites, stealth_materials_regen, volcano_site : PASS). ROUGE VU 18:09 : site_count_accord_test.py exit 1 (ValueError int('true')) : e69361c85 a insere BiomeKey apres DisplayName, NumSites passe de la position 5 a 6 ; correctif 78b9efeb8 (position lue dans l en-tete HOLMapRules.h, ligne 'Plain at 3' construite depuis la vraie table), PASS 8 cartes, auto-test mord. NON LU : sites_layer_per_map_test.py n a pas fini en 14 min (arrete par moi, pid 40600). A INTEGRER : haldir-v1-1800.
