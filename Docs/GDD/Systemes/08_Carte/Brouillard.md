# 8.2 Brouillard, vue et furtivité *(D381 à D383, D518, D522, D824)*

[GDD](../../../../GDD.md) > [Carte](../08_Carte.md) > Brouillard, vue et furtivité

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

Le joueur ne voit pas toute la carte. La vision dépend des unités, bâtiments, héros, tours, éclaireurs et capacités.

La reconnaissance est une ressource stratégique. Le Cercle de l'Ombre doit exceller dans cette dimension.

**Règles du brouillard** *(séance du 2026-10-23, § 22)* :

- **Carte au départ *(décision D381)*** : **noire** (inexplorée : ni terrain, ni ressources, ni bases), comme AoE2 et AoE4 ; option de partie **« Carte explorée »** cochable au lancement (terrain et ressources révélés, unités et bâtiments ennemis cachés hors de vue), pour l'entraînement, les tournois ou les parties rapides.
- **Mémoire sous le brouillard *(décision D382)*** : comme AoE, une zone explorée hors de vue garde le **terrain**, les **ressources** et les **bâtiments ennemis tels qu'au dernier coup d'œil** (« fantômes », parfois déjà détruits), sur la carte et la mini-carte ; **jamais les unités**. Une destruction hors de vue ne s'apprend qu'en retournant voir (sauf le forum, D353).
- **Vue et terrain *(décision D383)*** : la vue est un **cercle par unité** ; une unité en **hauteur voit plus loin** (bonus modéré, comme AoE4) ; la **forêt bloque la vue à travers elle** (D33) sans rendre furtives les unités qui s'y trouvent. **La furtivité vient, pour l'instant, de zones dédiées posées par la carte** *(précision de l'utilisateur)*, ni forêt ni hautes herbes : les unités qui s'y tiennent sont cachées, sauf pour un ennemi tout proche ou entré dans la zone (comme les bosquets d'AoE4). Placement symétrique (level design).
- **Protection par le réseau *(décision D518)*** : le serveur n'envoie à chaque joueur que ce que **son camp voit ou a exploré** (unités, bâtiments, ressources) ; la réplication des unités se fait **par camp** (D270 refaite), pas à tous. Un client modifié ne lit pas la carte. Les règles de jeu restent aussi côté serveur.
- **Trois modes *(décision D522)*** : **Normal** (défaut), **Carte explorée** et **Sans brouillard** (tout visible), tous trois au menu et au salon ; Sans brouillard est aussi le défaut des tests et des scénarios. *Réalisation (F8, 2026-10-31)* : le mode est le champ `fogMode` de la configuration de partie (menu « Brouillard », réglage du salon `settings.fog`, `match.json`) ; absent du fichier = Sans brouillard ; la console `hol.Fog.Mode` (0 à 2) le remplace, -1 suit la configuration.

## Décisions

**D824** (Zones de furtivité, § 8.2, D383, 2026-11-15, réponse à `Q-stealth`) : **Q1 A** : un ennemi « tout proche » (qui voit l'unité cachée) = **2 cases, 800 cm** (`hol.Stealth.RevealDistance 800`, défaut codé). **Q2 B** : **certaines cartes seulement**, celles à bosquets (par exemple une carte forestière, 2 à 4 zones symétriques) ; une carte ouverte reste sans zone (aucune carte n'en pose aujourd'hui : level design, `MapsInProgress.md`). **Q3 B** : un **bosquet d'arbres bas** distinct de la forêt **+ contour discret au sol** quand on survole ou qu'une de ses unités y entre ; ses propres unités dans la zone sont à demi transparentes. Rien n'est dessiné à ce stade. Journal : `StealthInProgress.md`.

**D887** (Furtivité, rendu de « à demi transparentes », précise D824 Q3 B ; 2026-11-22 ~22:05, réponse à `Q-stealth-rendu`, dans la conversation : « comme recommandé ») : **A, Masked + tramage**, lu dans le 5e float d'instance par les trois matériaux `M_UnitPlayerColor*`, **si la mesure de charge à 2000 unités est acceptable** ; sinon **C** (teinte / désaturation sans transparence). Aucun seuil n'est fixé : mesurer avant / après et montrer les chiffres. Écarté : B Translucent. Fiche : `Docs\Archive\Retours_2026-11-22\Q-stealth-rendu.md`.

**D520** (Brouillard — Mémoire et reconnexion, 2026-10-29, § 8.2) : **Le serveur garde, par camp, l'exploré et la liste des fantômes de bâtiments, et les renvoie à la reconnexion** (choix de l'utilisateur, conforme à la recommandation) ; le client fabrique ses fantômes quand l'acteur s'en va et les efface quand sa case revient en vue sans lui. Précise D382, D518. Écartés : l'exploré seul (carte grise sans bâtiments mémorisés), rien (reconnexion = carte noire).

**D521** (Brouillard — Cadence de la vue, 2026-10-29, § 8.2) : **Au pas fixe, seulement pour les observateurs qui changent de case** (choix de l'utilisateur, conforme à la recommandation) : un compteur par case et par camp, un disque ôté et un disque posé au changement de case, rien tant qu'un observateur reste dans sa case. Écartés : tout recalculer toutes les 0,2 s, tout reconstruire à chaque pas.

**D523** (Brouillard — Rayons de vue, 2026-10-29, § 8.2, § 8.3) : **Vue longue, façon AoE4** (choix de l'utilisateur, contre la recommandation A) : de départ, en cases de 4 m, **mêlée, Paysan et Homme d'armes 8**, **tireurs 10**, **héros 12**, **maison et camps 5**, **caserne et bâtiments de production 8**, **forum et centre secondaire 16**, chantier la moitié du fini, ruine 0 ; la vue dépasse toujours la portée d'au moins une case ; **valeurs provisoires, à régler en test** (colonne `SightRadius`, UnitStats.md). Écartés : vue plus courte façon AoE2, tableau de départ (6, 8, 9, 12).

**D525** (Brouillard — La texture chez le client, 2026-10-29, § 8.2) : **Le client calcule la texture du brouillard par la règle pure** depuis ce qu'il reçoit (observateurs de son camp, arbres des cases explorées), sans trafic (choix de l'utilisateur, conforme à la recommandation) ; un écart d'une case au bord de la vue est sans conséquence, ce que le serveur envoie restant la vérité. Précise D518. Écartés : grille envoyée par le serveur, calcul client avec empreinte de correction.

**D526** (Brouillard — Le bord de la vue, 2026-10-29, § 8.2) : **Délai de grâce d'environ 0,5 s avant de libérer l'emplacement d'une unité qui sort de la vue d'un camp** (choix de l'utilisateur, conforme à la recommandation) : l'unité reste envoyée, cachée à l'affichage, pendant ce délai ; si elle revient avant, rien ne change ; valeur à régler en test. Précise D518. Écartés : libérer tout de suite, grâce seulement pour les unités en mouvement.

**D562** (Brouillard — Le noir à l'écran, 2026-10-30, § 8.2) : **Le brouillard se dessine par un post-process** (F-Q3, choix de l'utilisateur après comparaison sur captures, conforme à la recommandation) : une texture de la grille (une valeur par case : 0 inexploré, environ 0,45 exploré, 1 en vue) du camp du joueur local, lue par la position du monde que le post-process reconstruit depuis la profondeur ; elle couvre le sol, les arbres, les rochers, les bâtiments et le ciel, aux bords doux d'une case. La même texture servira la mini-carte. Vérifié sur une scène chargée (centre, forêt, bande explorée, bord). Précise D381, D382. Écarté : un plan dédié au-dessus des objets (laisse le ciel, ne couvre pas ce qui dépasse sa hauteur).

**D518** (Brouillard — Protection par le réseau, 2026-10-29, § 8.2, § 15) : **La réplication est filtrée par camp dès le chantier du brouillard** (choix de l'utilisateur, contre la recommandation C « affichage d'abord, protection après le prototype ») : le serveur n'envoie à un client que les unités, bâtiments et ressources que **son camp voit ou a explorés** ; un client modifié ne peut plus lire la carte. Les règles de jeu restent aussi côté serveur (ordres sur cible cachée refusés, visée automatique limitée à la vue du camp). Refait la réplication des unités (D269-D270) par camp. Écartés : affichage seul (triche possible), affichage d'abord et protection après le prototype.

**D969** (Brouillard, lignes d'ordre, § 8.2 et § 15, précise D562 et D328 ; 2026-11-01, réponse écrite à FQ-L : « Dessiner les lignes d'ordre AU-DESSUS du brouillard (pas d'épaisseur/halo à régler : le grésillement vient du post-process). » ; essai `fog_orders` : « 12,5 cm, c'est tres bien mais ca gresille comme strié de noir, meme avec 25, 50 et 70, pourquoi ca peut pas etre dessiné au dessus ? ») : **les lignes d'ordre se dessinent au-dessus du brouillard.** Écartés : A (6,25 cm), B (12,5 cm sous brouillard) et C (12,5 cm partout) comme réponse au grésillement, et le halo. Essais `fog_orders` et `fog_orders_compare` validés « works » le 2026-11-01 à 17:25 ; `fog_orders` rejoué OK le 2026-11-14.

**D991** (Brouillard, bâtiment vu en mémoire ; 2026-10-30 ; connue par un journal, confirmée le 2026-12-01, `Q-ecarts-docs-1201` question 3, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **Teinte gris-bleu aux 3/5.**

**D993** (Brouillard ; 2026-11-01, essai « works » ; connue par un journal, confirmée le 2026-12-01, `Q-ecarts-docs-1201` question 3, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **Gris du brouillard à la puissance 1,6.**

## Valeurs actuelles (lues dans le code)

Constat du 2026-12-23 (lecture seule, aucun test lancé, HALDIR-0957) : **la règle D381 à D383 / D518 à D526 est codée dans ses grandes lignes** ; ce sont les valeurs de départ de D523 qui sont lues ici, pas un essai en jeu.

  - **Trois modes** (`Source/HeroesOfLiberty/Map/HOLFogMode.h:10-18`) : `Disabled` (sans brouillard, défaut de la configuration de partie `HOLMatchConfig.h:150`, des tests et des scénarios), `Explored`, `Normal` (carte noire, défaut du jeu et des menus) ; `hol.Fog.Mode` (0 à 2) remplace la configuration, une valeur hors de 0 à 2 retombe sur `Disabled` (`HOLVisionRules.cpp:22`).
  - **Grille de la vue** (`HOLVisionRules.h:26-35`) : cases carrées de **400 cm** (une case de 4 m), centrées sur l'origine ; un disque par observateur, **un compteur par case et par camp** (D521). Trois états par case : inexploré, exploré, en vue ; octets de la texture du brouillard **0 / 115 / 255** (`HOLVisionRules.h:315-317`, 115 sur 255 = environ 0,45 : le « gris exploré » de D562).
  - **Rayons de vue** (colonne `SightRadius`, en cm : `Tools/Data/UnitTypes.csv`, `Tools/Data/BuildingTypes.csv`) : mêlée, Paysan, Homme d'armes et la plupart des unités **3200 (8 cases)** ; tireurs, cavaliers légers, Mangonneau, Chevalier du Temple, Trappeur **4000 (10 cases)** ; Héros et Seigneur damné **4800 (12 cases)** ; Trébuchet **5000** (12,5 cases, hors D523). Bâtiments : Forum et Centre secondaire **6400 (16)**, maison, camps, ferme, marché **2000 (5)**, caserne et bâtiments de production **3200 (8)**, Tour de bois 4800, Tour de pierre 5600, Tour renforcée 6400, Citadelle 4000, palissade, mur et portes **800**. Ce sont les chiffres de D523 (provisoires), sauf le Trébuchet, les tours, la Citadelle et les murs que D523 ne chiffre pas.
  - **Bâtiment en chantier et en ruine** (`HOLVisionRules.cpp:32-40`) : debout = son rayon, **chantier = la moitié**, ruine = **0** (conforme à D523).
  - **Hauteur** (`HOLVisionRules.h:53-57`, `HOLVisionRules.cpp:25-29`) : bonus de **1 cm de vue par cm de hauteur, au plus 800 cm** (2 cases), provisoire ; **le sol est plat aujourd'hui**, et le rayon d'une unité est calculé avec une hauteur de 0 (`HOLVisionSubsystem.cpp:1071`) : le bonus de D383 n'a donc aucun effet en jeu pour l'instant.
  - **Forêt** (`HOLVisionRules.h:61-63`, `:222-228`) : une case compte comme forêt (bloque la vue à travers elle) dès **2 arbres** (`ForestTrees = 2` : les forêts ont 3 ou 4 arbres par case, un bosquet 1 au plus) ; couper un arbre sous ce seuil rouvre la case.
  - **Réseau** (D518, D526) : la réplication des unités est filtrée par camp ; une unité qui sort de la vue d'un camp reste envoyée, cachée à l'affichage, pendant **0,5 s** (`HOLUnitReplicationSubsystem.cpp:288-289`, 0,5 s converties en pas de simulation, 1 pas au moins) avant que son emplacement soit libéré.
  - **Rendu** : post-process `M_FogPost` (avant le flou de profondeur, `Tools/Editor/make_fog_materials.py:174`, **puissance 1,6** pour le gris, D993) ; `M_FogPostLate` (après le tone mapping, puissance 1,0, `hol.Fog.Late 1`) est gardé pour comparer seulement ; bâtiment vu en mémoire tiré vers le gris-bleu par `hol.Fog.GhostTint` (défaut **0,6**, soit les 3/5 de D991, `HOLBuilding.cpp:49`).
  - **Furtivité** (D824) : distance de révélation `hol.Stealth.RevealDistance` **800 cm** (`Script/Fog/HOLStealthRules.as:7`), filtre côté script `Script/Fog/HOLStealthFilter.as`.

### A valider

  - **Trébuchet à 5000 cm** : D523 ne le chiffre pas ; la vue (12,5 cases) dépasse celle des tireurs (10) : voulu ou reste d'une valeur provisoire ? À trancher avec la porte des machines de siège.
  - **Bonus de hauteur sans effet** : tant que le sol est plat et que la hauteur passée est 0, D383 « une unité en hauteur voit plus loin » n'est pas jouable ; à reprendre avec un relief réel.
  - **Rayons des tours, de la Citadelle, des murs** : lus dans la table, jamais décidés par une décision ; à confirmer en test de vue.
  - **Lecture à refaire** : aucun test n'a été lancé ; les chiffres viennent des tables et des constantes lues, pas d'un essai en jeu ; le mode par défaut des menus (`Normal`) est lu dans le commentaire de `HOLFogMode.h`, pas vérifié dans le menu.
## Avancement

### Brouillard de guerre *(`FogInProgress.md`)*

- F0-F9 dans `main` ; reste `-Full` et mesures de clôture, essai de l'utilisateur sur les fantômes / arbres (à vérifier), contrôle `netfogview` (coupe d'arbres vue) écrit, à jouer ; image du brouillard d'un éliminé non vue
### Furtivite (StealthInProgress.md)
- Furtivite : regle et zones de Forest posees par HALDIR-1122a ; HALDIR-1600 : table ForestGroveHalf validee (4 zones, demi-cote 22000), zones centrees sur la moyenne des departs des camps (AHOLStartSlot, sans C++), commits e10ac669 / 174e4726 (integ-162), tests a lancer par la session principale ; reste le rendu (Q-stealth-rendu)

## Tâches

- [x] {prio:244 wt:Haldir} (cartes, D824 Q-stealth Q2 = B) zones de furtivite sur Forest seulement ; HALDIR-1122a regle ZonesForMap (table ForestGroveHalf, Forest = 4 zones) ; HALDIR-1600 table validee (4 zones (6600,7700) (-6600,-7700) (7700,-5500) (-7700,5500) = demi-cote 22000, centre origine), centre = moyenne des departs des camps (AHOLStartSlot, sans C++), test rouge e10ac669 + correctif 174e4726 (integ-162) ; tests a lancer par la session principale ; reste : rendu (Q-stealth-rendu)

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-03 HALDIR-1600 (worktree Haldir, integ-162, sans C++) : zones de furtivite D824 Q2 B centrees sur les departs des camps. Table ForestGroveHalf VALIDEE : les 4 zones relevees au journal par ARWEN-1122e (6600,7700) (-6600,-7700) (7700,-5500) (-7700,5500) = table (0.30,0.35,h0.12 ; 0.35,-0.25,h0.10) au demi-cote 22000 centre origine. Correctif : ZonesAtCamps (moyenne des AHOLStartSlot, repli centre des bornes) + installateur qui lit les slots comme HOLBiomeDecorLayer.as ; AHOLStartSlot deja lisible du script (pas de C++). Test rouge e10ac669 (Test_StealthZonesCenterOnCampsNotMapCentre, bouchon centre sur bornes) puis correctif 174e4726 ; tests NON LANCES (session principale : build puis quick_check -Parts tests).
- 2026-12-23 10:0x HALDIR-0957 (haldir-v6-0935 72c354fba, sans C++) : section « Valeurs actuelles (lues dans le code) » ecrite dans la BRANCHE (copie principale non touchee hors ce journal) : trois modes et defauts, grille de 400 cm, octets 0 / 115 / 255, table des rayons de vue (unites 3200 / 4000 / 4800, batiments 800 a 6400, chantier la moitie, ruine 0), hauteur 1 pour 1 plafonnee a 800 cm MAIS sans effet (sol plat, hauteur 0 passee), foret = 2 arbres par case, grace de 0,5 s du reseau, post-process puissance 1,6, GhostTint 0,6, RevealDistance 800 ; 4 points A valider (Trebuchet a 5000, bonus de hauteur sans effet, rayons des tours et murs non decides, lecture sans essai). Aucun test lance.
