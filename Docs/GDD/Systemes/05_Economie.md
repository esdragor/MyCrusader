[GDD](../../../GDD.md) > Économie

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## 5. Économie

### 5.1 Ressources

Quatre ressources de base. Valeurs, taux de collecte et coûts restent à équilibrer.

| Ressource | Utilisation | Sources | Note de design |
|---|---|---|---|
| **Nourriture** | unités, croissance économique, technologies agricoles, certaines unités spécialisées | animaux, fermes, chasse, pêche, ressources naturelles | — |
| **Bois** | bâtiments, fermes, archers, machines, infrastructures | forêts, améliorations économiques | — |
| **Pierre** | fortifications, bâtiments avancés, centres secondaires, murs, défenses | — | ressource **contestable** pour créer des points de tension |
| **Or** | unités avancées, technologies, héros / capacités selon faction, unités élites | — | devient progressivement la ressource stratégique majeure |

**La ferme *(décision D390)* : inépuisable, comme AoE4.** **Un Paysan** par ferme ; coût en bois ; posée librement, de préférence près d'un **moulin** (dépôt de nourriture, D346) ou d'un forum ; collecte **plus lente** que les baies ou la chasse mais **sans fin**, rien à ressemer : la nourriture du milieu et de la fin de partie. Le *Sanctuaire* de l'Aube (D67) augmente le rendement des fermes dans son rayon. **Taille 2 × 2 cases, 75 bois, 7,5 s *(D557)*, 0,55 /s, traversable *(décision D527, valeurs provisoires à régler en test)*.**

### 5.2 Ressources spéciales

Le jeu n'utilise pas, par défaut, de ressource spéciale propre à chaque faction.

Les factions peuvent disposer de mécaniques uniques, de règles particulières ou d'effets liés au territoire, aux cadavres, aux éléments, à l'honneur, à l'information, etc., sans transformer systématiquement ces mécaniques en ressources supplémentaires.

Une ressource spéciale n'est ajoutée que si elle crée une décision stratégique claire et apporte une identité impossible à obtenir autrement.

### 5.3 Population

La population représente la capacité économique et militaire maximale du joueur. Elle comprend les travailleurs, les unités militaires, les unités spéciales et éventuellement certaines entités propres à une faction.

Le joueur arbitre en permanence : **plus de travailleurs = meilleure économie** ; **plus d'armée = plus de puissance immédiate**.

**Augmentation de la population *(décision D83)* : des maisons, façon AoE.**

- Le centre principal et les centres secondaires donnent une **base** de population.
- Chaque emplacement commence avec **5 Paysans** devant son centre *(décision D528)*.
- La **maison**, petit bâtiment en bois, ajoute **~ +10** de population (valeurs indicatives, à régler en test), jusqu'au plafond de 175.
- Arbitrage bois / population ; les maisons sont des cibles de raid et peuvent servir d'obstacles autour de la base. Une faction pourra plus tard avoir sa propre version de la maison.

Règle spéciale des Héritiers du Feu : une unité d'élite coûte environ 2 places de population.

**Population maximale *(décision D03)* : 175 par joueur.**

**Population pleine *(décision D391)* : bloqué, comme une production.** Une unité qui arrive sans file mais compte dans la population (Squelette levé par le Nécromancien, D86 ; escouade de *Renforts de l'Aube*) **n'arrive pas** quand la place manque : capacité ou pouvoir **grisé** avec « population pleine » ; *Renforts de l'Aube* exige la place de **toute** l'escouade (pas de renfort partiel). Les Légions choisissent qui garder et qui sacrifier pour faire place aux Squelettes.

Répartition indicative en milieu et fin de partie (à valider en test) :

| | Places de population |
|---|---|
| Travailleurs (économie standard) | ~ 70 à 90 |
| Armée | ~ 85 à 105 |
| Armée des Héritiers du Feu (unités à 2 places) | ~ 45 à 50 unités |

Pire cas sur une carte à 8 joueurs : **environ 1 400 unités simulées** (population seule). **Plancher de sécurité *(D190)* : le jeu doit tenir au minimum 2 000 unités**, même si cette valeur ne sera jamais atteinte en partie (§ 16.4).

### 5.4 Expansion

Le joueur possède une base principale et peut développer des expansions pour :

- sécuriser de nouvelles ressources ;
- contrôler des positions stratégiques ;
- augmenter la production ;
- créer des points de projection militaire ;
- obtenir de nouvelles zones de construction.

Une expansion comporte un risque : plus elle est éloignée, plus elle est difficile à défendre.

**Le centre secondaire *(décision D384)* : un vrai forum de plus, comme le centre-ville d'AoE4.** Débloqué au palier 1 (§ 11.1), coûteux (surtout en pierre) : il **produit des Paysans**, sert de **dépôt de toutes les ressources**, a une **garnison et tire**, donne une base de population et un lieu de réapparition du héros (§ 5.3, § 9.8). Pas de plafond : le **boom** (plusieurs centres pour produire plus de Paysans) est un pari économique que le rush punit. Il n'a **pas de vies** et ne protège jamais de la défaite : seul le forum principal compte (D347) ; pas de zone anti-construction autour de lui (D22 : seulement le centre principal). ⚠️ À surveiller en test : le boom ne doit pas devenir systématiquement optimal.

Le joueur choisit entre investir dans sa base, prendre une expansion, investir dans l'armée ou accélérer sa technologie. Aucune option ne doit être systématiquement optimale.

### 5.5 Marché *(décision D70)*

**Un marché commun à toutes les factions**, façon AoE.

- Bâtiment économique standard : achat et vente de **toutes les ressources** (nourriture, bois, pierre) contre de l'or.
- **Taux évolutifs et communs *(D84)* :** un seul cours par ressource, **partagé par tous les joueurs, alliés comme ennemis**. Plus une ressource est vendue (par n'importe qui), moins elle rapporte ; plus elle est achetée, plus elle coûte. Les taux reviennent lentement à l'équilibre.
- **Rôle :** convertir un surplus en ce qui manque, quelle que soit la ressource. Le cours commun crée une interaction indirecte : vider le marché d'une ressource la rend plus chère pour l'adversaire.
- **Au prototype *(D84)* :** oui, pour régler les taux avant d'y ajouter le *marché noir* du Cercle.
- **Prix et réglages *(décision D582)* :** prix de base **nourriture 80, bois 80, pierre 120, or 100** ; taxe **30 %** (l'écart entre ce que rend une vente et ce que coûte un achat) ; le cours bouge de **3 points par lot de 100** ; retour à l'équilibre d'**1 point toutes les 10 s** ; bornes **20 à 300**. Valeurs de table, à régler au premier essai.
- **Cercle de l'Ombre :** meilleur taux, grâce au *marché noir* (D69, § 13.5).
- **Tributs *(décision D372)*** : un Marché permet de **donner des ressources à n'importe quel joueur** (allié ou non), depuis le tableau des postures ; don **taxé d'environ 30 %** (indicatif, à régler en test ; technologies de réduction possibles plus tard, façon *Coinage* / *Banking* d'AoE2) ; un tribut n'est **pas annoncé à tous** : seul le joueur qui le reçoit est informé *(D622, D667)*.
- C'est un bâtiment à protéger et à cibler. Seule l'IA Difficile s'en sert *(D605)*.

## Décisions

**D879** (Centre secondaire, durée de construction et PV, complète D384 et D783 ; 2026-11-21 14:09, réponse à `Q-secondary-centre`, par l'interface de choix) : **A** : comme le forum, **150 s pour un bâtisseur, 2400 PV** (emprise 16 m x 16 m, case 1 de l'onglet II, Paysan seulement, provisoires modifiables dans le CSV). Valeur déjà codée par défaut dans la ligne `SecondaryCentre` de `Tools\Data\BuildingTypes.csv` (4599ab8, branche wall-line) : rien à changer dans le code. Fiche : `Docs\Archive\Retours_2026-11-21\Q-secondary-centre.md`.

**D883** (Centre secondaire, grille de commandes, précise D384 et D879 ; 2026-11-22, réponse à `Q-secondary-centre-grid`, par l'interface de choix) : **A pour le prototype, B ensuite** : le Centre secondaire fini propose le **Paysan seul** (valeur déjà codée, ligne `SecondaryCentre` de `BuildingTypes.csv`, rien à changer) ; la **cloche d'alarme (W)** s'ajoute quand les garnisons du centre secondaire sont jouables ; la montée de palier reste au forum principal. Écarté : C mêmes commandes que le forum. Fiche : `Docs\Archive\Retours_2026-11-22\Q-secondary-centre-grid.md`.

**D936** (Paysans, détour vers une source du bosquet, précise le défaut `hol.Gather.ShortestSpot 1` ; Q-gather-detour-1128 = B pour l'IA seulement et A pour le joueur, 2026-11-28 12:4x) : quand la meilleure place libre d'une source coûte trop de marche (seuil à régler, ex. 1,5 x la distance droite), le Paysan **de l'IA** prend la source voisine du même massif dont la place libre coûte le moins ; le Paysan envoyé par le **joueur** garde l'arbre désigné (règle A actuelle, aucun changement). Réglage `hol.Gather.SwitchSource` (0 = A partout). C++ dans `HOLGatherProcessor.cpp` (lot C++ de la séance suivante).

**D667** (TB-Q1, § 5.5 et § 14.3, amende D372, réponse de l'utilisateur du 2026-11-01) : **un tribut n'est PAS annoncé à tous** : seul le joueur qui le reçoit est informé (alerte ou message pour lui seul, avec ce qui arrive après la taxe, par exemple « Joueur 1 vous a offert 70 or (taxe 30) », son léger) ; ni l'envoyeur ni les autres joueurs ne voient d'annonce. Une confirmation locale de l'ordre pour l'envoyeur n'est pas tranchée : à coder seulement si elle est triviale.

> Note de lecture (découpage des docs, D667) : même règle que D622 (journal des décisions) ; « annoncé à tous » (D372) est périmé. D671 (2) et (3) complète : taxe écrite une fois dans le panneau, tribut de toutes les ressources.

**D668** (TB-Q2 = A, § 5.5 et § 14.3, précise D372, réponse de l'utilisateur du 2026-11-02) : **l'IA ne donne jamais de tribut**, à aucun niveau ; si un joueur lui en envoie un, elle le prend sans réagir. Aucun code.

**D781** (§ 5 et § 15, cases du Marché, 2026-11-12, réglage du 2026-11-11 sur l'essai `market`) : **la case Acheter affiche « +X » suivi du logo de la ressource, sans « 100 or = X » ; la case Vendre affiche « +X » suivi du logo de l'or, sans « 100 = X or »**. Dossier : `MarketInProgress.md`.

**D783** (§ 5.4, centre secondaire, chiffre D384, 2026-11-12, réponse du 2026-11-12 à `Q-secondary-centers`) : **Q1 B : un centre secondaire coûte 150 bois + 400 pierre** (presque tout en pierre : sans camp de mineurs, pas de centre ; la pierre devient le goulot de l'expansion) ; **Q2 A : il donne 10 de population, comme le forum principal**. Écartés : Q1 A (300 + 300, recommandé et codé par défaut, à changer), C (200 + 250) ; Q2 B (5), C (0). Dossier : `SecondaryCentersInProgress.md`.

> Note de lecture (découpage des docs, D783) : valeurs valables, complétées par D879 (durée, PV) et D883 (grille de commandes) ; « codé par défaut, à changer » (300 + 300) est périmé : `BuildingTypes.csv` et `HOLSecondaryCentreRules.as` ont 150 bois, 400 pierre et 10 de population.

**D829** (Production et population, D202, D804, 2026-11-16, BUG de l'utilisateur sur l'essai alert_population) : la population se vérifie à la FIN de la production, pas à la mise en file : on peut mettre en file Paysans et soldats même à population pleine ; une unité qui atteint 100 % vérifie la population avant de sortir ; s'il n'y a pas de place, elle RESTE à 100 % sans sortir, la file indique « population maximale » (et l'alerte « Population pleine » entre dans le fil), et elle sort dès qu'une place se libère. Constat de l'utilisateur : la ligne « Population pleine » n'est jamais apparue dans le fil pendant l'essai.

> Note de lecture (découpage des docs, D829) : remplace, dans D282 (journal des décisions), « la population est vérifiée au début de chaque production (pleine, la file attend) » ; l'alerte « Population pleine » est précisée par D833 (15 s et son court). Le constat final est celui de l'essai d'avant la correction.

**D627** (TB-Q2) : l'IA ne donne jamais de tribut (elle prend celui qu'on lui envoie sans réagir).

> Note de lecture (découpage des docs, D627) : même règle que D668 (TB-Q2 = A).

**D346** (Économie — Le moulin, 2026-10-22, § 13, § 17) : **Le moulin est le camp de la nourriture, façon AoE4** (demande de l'utilisateur, option conforme à la recommandation) : **dépôt de nourriture** (baies pour l'instant, fermes plus tard posées autour), **2 × 2 cases (8 m)**, **100 bois, 25 s**, 1 000 PV, **palier 0**, catégorie économie, case **R** de la grille du Paysan (`A` `R`) ; il se comporte comme les camps de D312 : fini, ses bâtisseurs récoltent la source de nourriture la plus proche à 25 m, ralliement sur un moulin → récolte. Pas encore de ferme (étape suivante, avec le marché, D310). Écartés : moulin et ferme dans la même étape (nouvelle sorte de source, plus gros) ; moulin qui produit seul sans Paysans (contraire à D83). Précise D83 et le § 17.

> Note de lecture (découpage des docs, D346) : Partie périmée : la construction dure 12,5 s au lieu de 25 s (D557, `BuildingTypes.csv`) ; « Pas encore de ferme » : la ferme existe (D390, D527).

**D485** (Technique — Déposer par un clic droit sur un dépôt, 2026-10-27, § 16.6) : **Clic droit sur un dépôt = aller y décharger, puis inactif** (demande de l'utilisateur, façon AoE4 : « bois et camp de bûcheron ») : des Paysans sélectionnés, clic droit sur un bâtiment **à soi, fini, qui reçoit des ressources** (forum, camps, moulin, D296) : ceux qui **portent une ressource qu'il accepte** vont à **ce bâtiment-là** (pas au plus proche), y déchargent (stock, « +N » de D298), puis **restent inactifs** devant lui (choix de l'utilisateur, **contre la recommandation** : retour à sa source s'il récoltait, sinon source de cette ressource à 25 m du bâtiment, sinon inactif) ; ceux qui ne portent rien qu'il accepte, et les soldats, y marchent comme avant (le point du sol cliqué). Le client ne connaît pas la charge de chaque unité (D303) : **le tri se fait chez le serveur**. Un chantier à soi garde la priorité (aider à bâtir, D312), un bâtiment ennemi l'attaque (D345.2b). **Maj** (choix de l'utilisateur, **contre la recommandation** « comme sans Maj ») : le dépôt se met **en file** à la fin de la file d'un Paysan (avec chantiers et sources, D311), comme une source ; à son tour, il y va s'il porte une ressource acceptée, sinon il passe à la suite ; les soldats y marchent en file. Bâtiment perdu en route (détruit, plus à soi) : le dépôt le plus proche qui accepte sa charge. Ligne de file (D328) : bleue, comme la récolte. Écartés : retour à la source après le dépôt (recommandation) ; Maj sans effet.

**D527** (Économie — La ferme : taille, valeurs, règles, 2026-10-26, § 5.1) : **2 × 2 cases (8 m), comme le moulin** (réponse de l'utilisateur : « la taille qu'il faut pour en avoir 8 autour d'un moulin » : 8 fermes font un carré de 6 × 6 cases autour de lui, chacune le touche ; en 3 × 3, 6 au plus) ; **75 bois, 15 s de construction, 0,55 nourriture/s** (environ 80 % des baies) ; **un Paysan par ferme** (D390) ; **la ferme se traverse** (ni corps ni trou dans le navmesh, comme AoE4) : toute unité y marche et s'y arrête, les autres bâtiments y restent refusés ; case **W** du palier 0, rangée 3 (exception à « une rangée par catégorie », IA1.2-Q1 = A, recommandation). Détruite : décombres, son Paysan va à une ferme libre voisine ou devient inactif ; un second Paysan sur une ferme prise va à la ferme libre la plus proche, sinon il attend devant ; les bâtisseurs d'un moulin prennent les baies d'abord, puis une ferme libre (IA1.2-Q2 à Q6 = recommandations). **Valeurs provisoires, à régler en test.** Fait le 2026-10-27, essai `farms` validé (« tout marche parfaitement »). Précise D390. Écartés : ferme en 3 × 3 (6 autour d'un moulin), ferme à second Paysan.

> Note de lecture (découpage des docs, D527) : la durée de construction de 15 s est périmée : 7,5 s depuis D557 (durées divisées par 2).

**D604** (Marché — Coût et taille, 2026-11-01, § 5.5) : **MK-Q2 = A** (réponse de l'utilisateur, conforme à la recommandation) : le **Marché** coûte **150 bois**, fait **3 × 3 cases (12 m)**, se bâtit en **20 s** par un Paysan, **1 500 PV**, comme la Caserne ; construit par les Paysans au palier II (case A de la page II). Valeurs de table, à régler à l'essai. Écartés : B (175 bois, 25 s) ; C (100 bois, 2 × 2 cases, 15 s). Précise D582. Journal : `MarketInProgress.md`.

> Note de lecture (découpage des docs, D604) : « Palier II » désigne la page II de la grille, donc le palier 1 (Essor) du § 11.1 (`Age` = 1 dans `BuildingTypes.csv`).

**D606** (Marché — Le cours de l'achat bouge de 3 points par lot de 100 or, 2026-11-01, § 5.5) : **MK-Q4 = A** (réponse de l'utilisateur, conforme à la recommandation ; valeur actuelle) : à l'achat, le cours monte de **3 points par lot de 100 or**, quelle que soit la ressource ; une seule règle de pas pour tout le Marché, comme à la vente (3 points par lot de 100 de ressource). L'achat se fait par lots de 100 OR (« 100 or = 96 nourriture »), la vente par lots de 100 de ressource. Valeur de table. Écartés : B (pas proportionnel aux unités reçues) ; C (2 points par lot à l'achat). Précise D582. Journal : `MarketInProgress.md`.

> Note de lecture (découpage des docs, D606) : « 100 or = 96 nourriture » explique le lot ; le texte des cases suit D781.

## Avancement

### Historique encore ouvert

- FARAMIR-1125 (2026-11-30 11:31-11:40, renforts-1035 b65c807, sans C++ ni build) : faute 援军 inexistante (tous les Game.po, fill_po.py et docs sont deja en 援軍 U+8ECD ; aucun caractere simplifie dans les lignes ja) ; GatherText lance sans arreter aucun processus (147 s), Game.locres en/fr/ja recompiles ; renforts_column rejoue en en et ja, nom VU a l'ecran ; b65c807 hors de main, GatherText refait dans main (a337445, FARAMIR-1415) ; rapport Docs\Rapports\FARAMIR-1125.md
- ARWEN-1121 (2026-12-03 11:25, essais-1520 e17dae74, sans code) : renforts_column rejoue (PNG du 09:52) : les 4 PNG OUVERTS et vus, cylindre dore visible aux images called et pulse (base seule, haut hors ecran), absent a after (Population 7 / 10), la case porte maintenant le nom « Renforts de l'Aube » (plus la cle brute) ; fiche Retours\E-renforts_column.md : branches aube-cpp-0953 et renforts-1035 PASS, geste interne donc LOGIQUE SEULEMENT, gate Essay 1 FAIL (code different de main : merge main + build avant la commande).
- GLORFINDEL-1435a/b (2026-11-29 15:38, worktree Glorfindel, gather-follow-1435, script seul) : Suivi 4,5 Hz + Move seulement si la cible a bouge (ligne 157) ; rouge 219aea0 VU, vert 12ce654 after_commit PASS 2546/2546 ; scenarios ai_tower_sw0/sw1 0861c2a ; lignes 17+156 mesure N>=16 et follow_crowd NON FAITES (non concluant) ; dans main. Rapports GLORFINDEL-1435a.md / 1435b.md
  - GLORFINDEL-1035 (2026-11-30 10:57, follow-0953 4813ed1 + 5e2851c, scenarios seuls, sans C++) : Suivi cible mobile ~26 Move/s pour 20 suiveurs (cout en ms NON MESURE, horloge murale a exposer) ; ai_tower_sw0/sw1 cadre juste (la tour est un bloc du moteur), ab_matrix N=8 non lance. Rapport Docs\Rapports\GLORFINDEL-1035.md
  - GLORFINDEL-1120 (2026-11-30 11:3x, follow-0953 a0993d6 rouge + 34f0c5a correctif, script seul, sans C++) : limite des 300 cm corrigee (Move renvoye apres 14 pas ~3 s si l'unite est encore loin) ; rouge vu ensuite (GLORFINDEL-1415) ; sw1 2e essai absent = non conclu ; dans main. Rapport Docs\Rapports\GLORFINDEL-1120.md
  - GLORFINDEL-1415 (follow-0953, script seul) : ROUGE VU a0993d6 (2585/2586 14:34, avec 34f0c5a retire) ; avec 34f0c5a un AUTRE test rouge (BarelyMovingAllyQueuesOneMove, 3 Move au lieu de 1 sur 30 pas) ; corrige 2442882 (13 pas) ; VERT VU 14:48 : tests 2586/2586 ; 2442882 dans main. Tache 2 (zigzag recolte) DEJA FAITE dans main (RoundTripSpot + GetReturnPoint, rouge a40f36e / 74731bd), aucun code neuf ; Order.Slot + waitnear non faits (temps). Rapport Docs\Rapports\GLORFINDEL-1415.md
   - GLORFINDEL-1455 (order-slot-1455, C++, DANS main, COMPILÉ) : 2f7538b (HOLWaitNearTests.cpp, rouge jamais vu) + 1fd9e29 (UE_LOG Order.Slot derrière hol.Orders.LogSlots, verbe waitnear x y rayon) ; HeroesOfLiberty.Dev.Scenario.WaitNearHoldsWithoutUnit VERT (2801/2801 2026-12-10) ; reste : mesure wall_fine_block avec les deux outils (ligne GLORFINDEL-1520). Détail : Docs\Rapports\GLORFINDEL-1455.md
    - GLORFINDEL-1106 (wallslots-1520 36a962b, test C++ seulement) : rouge VU 11:14 2607/2608 (Map.Steppe, fuite du run de WaitNearHoldsWithoutUnit), 36a962b corrige Steppe mais after_commit FAIL 2607/2608 (WaitNearHoldsWithoutUnit, waitkey d'un autre run dans le meme affichage) ; suite : PressContinueKey avant le Run ; T2 rejeu murs non fait
  - GLORFINDEL-1520 (wallslots-1520 785c294, sans C++) : scenario wall_fine_block_slots prepare (waitnear + hol.Orders.LogSlots), NON REJOUE avant le lot C++

### Marché et tributs *(GDD § 5.5, D372, `MarketInProgress.md`)*

- Reste : icône d'or (« 100 [icône or] -> X », avec les icônes de ressources), MK-Q4 (pas du cours à l'achat)

## Tâches

- [ ] {prio:52 wt:libre} (CLOTURE-0932 2026-11-29 : GetReturnPoint gather-zig-0932@73f442a DANS main par integ-132, gain marginal 7/28 -> 6/30 retours > 2x la ligne droite, la ligne RESTE ouverte) (PLAN ECRIT GLORFINDEL-0932a 2026-11-29 : cause = chiffrage aller seul de FindSourceSpot, plan dans Docs\Rapports\ETAPE0-0932.md ; reste le lot C++ : test rouge + correctif) (instrumenter d'abord, L29-3, CLOTURE-1329 d'apres GLORFINDEL-1329a) Gather zig source 75 : ai_tower -Hidden donne encore des 'Gather zig' (source 75, unit 26) = detour hors changement de source, cause non vue ; ajouter les journaux (un par hypothese), rejouer, lire la ligne qui nomme la cause, puis test rouge et correctif ; hol.Gather.SwitchSource / SwitchRatio 1.5 derriere cvar
  - GLORFINDEL-0932e 2026-11-29 12:4x (gather-zig-0932, C++ lot unique) : GetReturnPoint commune (WalkToDeposit + FindSourceSpot) ; rouge a40f36e VU 12:35 (2539/2540, nearest priced point 102 cm from the sent one), vert ade159f (after_commit PASS 2540/2540) ; rejeu ai_tower -Hidden : retours > 2x la droite 6 places sur 30 (avant 7 sur 28), restes = geometrie du bosquet, prix = marche ; dans main avec 25114a7 (RoundTripSpot remis). Rapport Docs\Rapports\GLORFINDEL-0932e.md
  - GLORFINDEL-1035 2026-11-30 10:57 (follow-0953 5e2851c, scenarios seuls) : sw0 / sw1 rejoues, cadre juste (tour = bloc du moteur, position -800 / -1200 variable), zig N=1 sw0 11 lignes max 813 cm / sw1 9 lignes max 342 cm ; reste : ab_matrix N=8 puis fermer. Rapport Docs\Rapports\GLORFINDEL-1035.md
  - GLORFINDEL-1120 (2026-11-30 11:3x, follow-0953 34f0c5a, script seul) : limite des 300 cm corrigee en script (MoveIsNeeded, renvoi apres 14 pas), test rouge a0993d6 vu ensuite (GLORFINDEL-1415, 2585/2586 ; vert 2586/2586 avec 2442882) ; sw1 2e essai absent : non conclu.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [MarketInProgress.md](../../../Docs/Archive/Journaux/MarketInProgress.md).

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E16, D606, D671, D781) : RÉGLÉ. Les trois points sont tranchés et codés. D606 : Step = 3 (Tools/Data/Market.csv:2, lu par HOLMarketRules.cpp:16, appliqué par HOLMarketRules.as:177, 201 et 234). D781 : « +X » et le repère de la ressource reçue (HOLGameScreen.cpp:1238, Widgets/HOLGridCell.cpp:262-264). D671 : quatre boutons de tribut (HOLDiplomacyPanel.as:117) dont la ressource part avec la demande (HOLGameScreenScript.as:988-993) jusqu'à ServerTribute (HOLRpcPlayer.as:1595-1605). Il ne reste que les vraies icônes de ressources : un carré de couleur les remplace, déjà noté dans Placeholders.txt:160 ; la ligne « Reste » peut donc être remplacée par ce seul point. Jeu non lancé ; les valeurs du fichier .uasset n'ont pas été relues.
- 2026-12-10 15:2x VERIF-NC-1515 (copie principale, sans build, tri des lignes NON COMPILE) : GLORFINDEL-1455 n'est plus NON COMPILE : 2f7538b, 1fd9e29 DANS main ; HeroesOfLiberty.Dev.Scenario.WaitNearHoldsWithoutUnit VERT, tests 2801/2801 le 2026-12-10 13:09 (quick_tests du worktree Faramir, aube-1520 a jour de main) et 2762/2762 copie principale 2026-12-08 ; rouge jamais vu.
- 2026-12-19 11:5x SAURON-1145 (worktree Sauron, branche sauron-v2-1145 depuis main 07403f250, sans C++ : chaine HOLDiplomacyPanel.as -> HOLRpcPlayer.as ServerTribute -> HOLTribute::Settle script, premier .cpp = HOLProductionSubsystem.cpp ApplyTribute qui appelle le script) : prio:260 non prise (regeneration des cartes = editeur seul : un UnrealEditor tourne, pid 412 depuis 11:44) ; prio:261/264 attendent artiste / son A4, prio:262/265 hors séance ; aucune ligne A FAIRE d EtapeDefini.md hors C++ / hors essai trouvée libre (les 1res sont déjà dans main ou en lot C++), donc la ligne Reste de ce chapitre : 'tribut à toutes les ressources' était deja FAIT (quatre boutons, ServerTribute, Settle ; ligne 162) : retirée de l Avancement. Test caractérisation f6079c0dc (Test_TributeSettleMovesOnlyTheGivenResource : chaque ressource ne bouge que son bien, 100 -> 70) : vert attendu, rouge impossible (régle déjà là), NON LANCE (pas de quick_check en agent) : lancer quick_check -Parts tests sur sauron-v2-1145.
- 2026-12-19 12:14 SAURON-1210 (sauron-v2-1145 @ f6079c0dc, sans C++) : quick_check -Parts tests lance dans le worktree Sauron : Test_TributeSettleMovesOnlyTheGivenResource COMPILE et VERT (11:10:37 UTC log, Result=Success) ; aucun correctif. 1er lancement = 0/0 : HOLDamnedLordAbilities_Test.as (autre agent) appelle HOLFactionRulesRead::CarriesHeroAbilities(3 args) absent du binaire perime (dll 10:25 < HOLPlayerController.cpp 11:45) ; 2e lancement avec ce seul fichier ecarte le temps du lancement (restaure, git propre) : 3043/3045, les 2 rouges (Test_FactionTablesRealFiles Factions.csv 2 problemes, Test_HeroBlockOfTheDamnedLordHasNoCryNoBanner 3 attendu / 1) viennent du binaire perime (ancien C++ lisant la nouvelle table) : a revoir apres Tools\build.ps1 -LiveCoding=0 -Wait de la session principale.
