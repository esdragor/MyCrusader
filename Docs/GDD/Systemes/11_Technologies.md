[GDD](../../../GDD.md) > Technologies

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## 11. Technologies

Chaque technologie peut avoir trois conditions :

1. niveau minimum du héros ;
2. bâtiment requis ;
3. coût en ressources.

> **Exemple :** Héros niveau 3 + Grande Forge construite + 300 bois / 200 or = technologie disponible.

Cela évite le schéma : « Je monte d'âge et tout est instantanément débloqué. »

**Catégories :**

| Catégorie | Contenu |
|---|---|
| Économie | collecte, stockage, agriculture, commerce, rendement |
| Militaire | dégâts, armure, portée, vitesse, capacités (statistiques et visuel uniquement, jamais de remplacement d'unité, D38). Les unités ne se débloquent **jamais par une recherche** mais avec le palier (D180, sauf contre-ordre) |
| Infrastructure | bâtiments, défenses, production, population |
| Héros | capacités, commandement, récupération, duel |
| Faction | mécanique signature, unités spécialisées, technologies propres |

**Mécanisme de déblocage :** un palier ouvre des **bâtiments** (tronc commun + spécialisation, D07) et **débloque automatiquement ses unités**, sans recherche (D180, sauf contre-ordre). Chaque **technologie** demande un palier minimum, un bâtiment et des ressources.

**Répartition *(décision D27)* : arbre commun, technologies de faction ciblées.**

- **~70 à 80 % commun à toutes les factions :** forge (dégâts et armures par catégorie d'unités), économie (collecte, rendement), infrastructures (solidité des murs, population), siège.
- **~20 à 30 % propres à la faction :** mécanique signature (Honneur, cadavres…), unités emblématiques et variantes, **spécialisations de palier** (D07), technologies héros.
- L'identité se concentre là où elle se voit. Un joueur qui connaît une faction se repère dans les autres (pilier 1). C'est le modèle d'AoE4 : forge commune, monuments et technologies uniques.

### 11.1 Tronc commun des paliers 0 à 2 (prototype)

**Grille validée *(décision D129)*** (noms, coûts et valeurs indicatifs, à régler en test). Méthode : grille complète amendée (comme D110).

**Bâtiments et unités par palier**

| Palier | Bâtiments débloqués | Unités du socle débloquées | Emblématiques (prototype) |
|---|---|---|---|
| **0 — Fondation** | Forum, Maison, Camps de collecte (bois, pierre, or), **Moulin** *(D346)*, Ferme, **Caserne**, **Champ de tir**, Palissade, Tour de guet en bois ; *Sanctuaire* (Aube) ; *Nid élémentaire* (Dragon, D339) | Paysan / Zombie, Lancier / Hallebardier, Archer | — |
| **1 — Essor** | **Écurie**, **Forge**, Marché, **Atelier de siège**, Centre secondaire, Murs de pierre, Porte, Tour de pierre, ***Chapelle*** *(D211, D212 ; sauf Légions)* ; bâtiment des lanceurs de sorts *(D338 : Nécropole, Tour des mages, Salle des voiles, Pyrée)* ; spécialisation (D123, D126) | Homme d'armes, Arbalétrier, Cavalier léger, Bélier, **Moine** *(D134, D212 ; Chapelle)* | Chevalier Vertueux, Moine Lumineux ; Guerrier Damné, Nécromancien, Spectre Assassin *(D394, D395 : Caserne)* |
| **2 — Puissance** | **Académie** (technologies avancées), Tour renforcée ; spécialisation (D124, D127) | Cavalier lourd (hors prototype), Mangonneau | — |

Réponses aux contres garanties (D07) : le Lancier (anti-cavalerie) dès le palier 0, l'Arbalétrier (anti-armure) et l'Homme d'armes au palier 1.

**Technologies communes**

| Bâtiment | Palier 1 | Palier 2 |
|---|---|---|
| **Forge** | Lames affûtées (attaque mêlée I), Empennage (attaque à distance I), Maille (armure infanterie I), Barde (armure cavalerie I) | les mêmes en II |
| **Camps et ferme** | Haches doubles (bois), Pics de mineur (pierre et or), Charrue (nourriture), Brouette (vitesse et capacité des travailleurs) | les mêmes en II |
| **Forum** | Milice de défense (les travailleurs se défendent mieux près des centres) | Cloche d'alarme améliorée (garnison plus rapide) |
| **Académie** | — | Maçonnerie (murs et tours +PV), Vétérans (unités du socle +PV), Logistique (vitesse hors combat de l'armée) |
| **Atelier de siège** | Bélier renforcé | Munitions lourdes (dégâts du Mangonneau) |

**Technologies propres (D27 : ~20-30 %)**, hors spécialisations :

| Faction | Palier 1 | Palier 2 |
|---|---|---|
| **Aube** | *Liturgie* (gains d'Honneur +10 %) ; *Hallebardes trempées* (Hallebardier : bonus contre l'infanterie lourde accru) | *Bénédiction des armes* (Chevaliers et Hallebardiers +attaque contre le « profane » : morts-vivants et unités invoquées ou temporaires *(D316)*) ; *Vœu de pauvreté* (Moines moins chers) |
| **Légions** | *Os taillés* (Squelettes +armure) ; *Chair putride* (Zombies +PV) | *Rites funèbres* (chaque levée d'un Nécromancien soigne les Squelettes proches de ~10 % de leurs PV *(D317)*) ; *Lames empoisonnées* (Guerriers Damnés : dégâts sur la durée) |

**Où se cherchent les technologies hors grille *(décision D583)*** : *Liturgie* et *Bénédiction des armes* au Sanctuaire, *Hallebardes trempées* à la Caserne, *Vœu de pauvreté* à la Chapelle ; *Charrue* et *Brouette* à la **Ferme** (la Brouette n'est pas au Forum). Condition de niveau = **palier** seul ; une recherche paye comme une production et suit une **file de 5** par bâtiment (D283).

*Bénédiction des armes* *(D316)* vise le « profane » : morts-vivants, serviteurs relevés, illusions de l'Ombre, dragons de l'*Appel de la Couvée* ; ni les troupes de croisade ni les mercenaires templiers. **Au prototype *(décision D393)*** : une **catégorie d'armure « Profane »**, portée en plus de la catégorie normale (D345), sur le **Zombie**, le **Squelette**, le **Guerrier Damné**, les **serviteurs temporaires** et le **Champion damné** ; **pas** le Nécromancien (sorcier vivant) ni le héros ; *Bénédiction des armes* ajoute un bonus contre « Profane ». Les autres factions : en écrivant leurs unités. Elle reste surtout tournée contre les Légions (voulu au prototype). Recoupements avec les talents *(D317)* : *Os taillés* (armure) et le sceau *Os durcis* (PV) s'additionnent, *Liturgie* (tous les gains d'Honneur) et les Serments (une source chacun) aussi : cumuls voulus entre un effet général et un effet de build. *Rites funèbres* ne touche plus la durée des cadavres, qui reste à *Charnier fertile* et à l'*Autel de sang*.

### 11.2 Tronc commun du palier 3 *(décision D180)*

**Grille validée avec amendements** (noms, coûts et valeurs indicatifs, à régler en test). Principe du palier : « Finir ou renverser » (D179). Le tronc commun penche volontairement vers la défense (*Bastion*, *Fortifications*, *Levée de la garnison*) : c'est le socle de « renverser », garanti à tous ; le siège lourd et la poudre forment le socle de « finir ».

**Règle *(D180)* : aucune unité ne demande de recherche pour être débloquée** (sauf contre-ordre). Les unités du palier sont disponibles dès qu'il est atteint, dans leur bâtiment de production. La technologie « Armes à poudre » de D38 est supprimée, et avec elle la *Fonderie* (D181).

| Palier | Bâtiments débloqués | Unités du socle débloquées (automatiquement) |
|---|---|---|
| **3 — Légende** | ***Bastion*** (tour lourde, défense de fin de partie) ; spécialisation (D179) | **Trébuchet** et **Canon** (Atelier de siège) ; **Arquebusier** (Champ de tir) |

- **Légions :** pas de poudre (D59) ; le *Cracheur de bile* remplace le Canon à l'Atelier de siège, débloqué avec le palier ; l'*Ossuaire* (D60) est leur bâtiment en plus.
- **Héritiers :** *Bombarde* et *Arquebusier de la Forge* (D61) à la place du Canon et de l'Arquebusier, débloqués avec le palier.
- **Templiers *(D187)* :** poudre **maltaise** (*Arquebusier maltais*, *Canon maltais*, noms provisoires) : plus primitive que le socle, donc moins forte ; intégrée à la croisade. Justification : l'Ordre de Malte (les Hospitaliers, ordre militaire voisin) a connu la poudre à canon (sièges de Rhodes en 1480 et 1522, de Malte en 1565). Voir § 7.1.

**Technologies communes du palier 3**

| Bâtiment | Technologies |
|---|---|
| **Forge** | les quatre technologies de Forge en **III** (attaque mêlée, attaque à distance, armure infanterie, armure cavalerie) ; *Poudre raffinée* (armes à poudre +dégâts ; sans objet pour les Légions) *(D181)* |
| **Camps et ferme** | collecte et Brouette en **III** |
| **Académie** | *Fortifications* (murs, portes et Bastions +PV) ; *Balistique* (tireurs et tours tirent plus loin *(D715 : aucun tir ne rate aujourd'hui, la formule « touchent mieux les cibles en mouvement » est remplacée par la portée)*) |
| **Atelier de siège** | *Contrepoids* (Trébuchet monté et démonté plus vite) |
| **Forum** | *Levée de la garnison* (centres et Bastions garnis tirent plus de projectiles) |

Technologies propres du palier 3 : vues avec la spécialisation de chaque faction.
