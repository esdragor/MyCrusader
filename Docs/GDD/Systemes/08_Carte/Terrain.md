# 8.1 Effets de terrain *(D33, D796, D810, D844)*

[GDD](../../../../GDD.md) > [Carte](../08_Carte.md) > Effets de terrain

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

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

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D33, D810, D844) : Gué hors de la carte Les Gués : le tableau du § 8.1 (D33) dit « ralentissement » et « défense réduite » ; D810, D841 et D844 ne donnent que les 120 % de dégâts reçus, sans valeur de ralentissement ni suppression écrite, et le code (HOLTerrainRules.cpp) ne ralentit que le marais (la forêt est à 100 %) ; à trancher : le ralentissement au gué est-il abandonné ou reste-t-il à chiffrer ?
### Forêt et gué, reste de D33 (chapitre B4) *(`ForestFordInProgress.md`, worktree Haldir, branche `maps`, DANS main depuis la fusion groupée 2026-11-13 21:23 (15bbd25) : règle pure F1 `InForest` dans `Script/Terrain/HOLTerrainRules.as`)*

- Forêt et gué : D810 tranché, branchement F4 / F5 en tâche ; F2 (couvert en forêt contre les tirs, lu par le combat) à vérifier

## Tâches

- [ ] {prio:207 wt:Galadriel} (C++, D810 Q-forest-ford = A + A) branchement F4 / F5 : zone peinte, cavalerie 80 %, siege 70 % en foret, degats recus 120 % sur un gue (HOLTerrainRules.as aux valeurs A) ; `TerrainForestFordInProgress.md` (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)

## Journal

Détail daté, le plus récent en dernier.
