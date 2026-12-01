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
