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

**La ferme *(décision D390)* : inépuisable, comme AoE4.** **Un Paysan** par ferme ; coût en bois ; posée librement, de préférence près d'un **moulin** (dépôt de nourriture, D346) ou d'un forum ; collecte **plus lente** que les baies ou la chasse mais **sans fin**, rien à ressemer : la nourriture du milieu et de la fin de partie. Le *Sanctuaire* de l'Aube (D67) augmente le rendement des fermes dans son rayon. **Taille 2 × 2 cases, 75 bois, 15 s, 0,55 /s, traversable *(décision D527, valeurs provisoires à régler en test)*.**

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
- **Tributs *(décision D372)*** : un Marché permet de **donner des ressources à n'importe quel joueur** (allié ou non), depuis le tableau des postures ; don **taxé d'environ 30 %** (indicatif, à régler en test ; technologies de réduction possibles plus tard, façon *Coinage* / *Banking* d'AoE2) ; chaque tribut est **annoncé à tous**.
- C'est un bâtiment à protéger et à cibler. L'IA doit savoir s'en servir.
