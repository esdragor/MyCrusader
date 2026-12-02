[GDD](../../../GDD.md) > Unités, combat et contrôle

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

> **Sous-documents** : [Moral](07_UnitesCombatEtControle/Moral.md) ; [Engins de siège, montage et armure](07_UnitesCombatEtControle/EnginsDeSiege.md) ; [Mêlée et marche en bloc](07_UnitesCombatEtControle/MeleeEtMarcheEnBloc.md) ; [Contrôle et ordres](07_UnitesCombatEtControle/ControleEtOrdres.md).

## 7. Unités, combat et contrôle

### 7.1 Unités

Les unités sont individuelles et contrôlées directement, dans l'esprit des RTS classiques.

Chaque unité possède au minimum : rôle, coût, population, temps de production, points de vie, attaque, défense, vitesse, portée éventuelle, type de dégâts, type d'armure, capacités, contres, améliorations.

#### Socle commun et variantes rares *(décision D20)*

**Toutes les factions partagent un socle d'unités commun.** L'identité vient des unités emblématiques (§ 13) et de **quelques variantes rares**, pas d'une refonte générale du socle.

**Socle commun** (noms et rôles provisoires) :

| Rôle | Unité commune | Catégorie d'armure |
|---|---|---|
| Travailleur | Paysan | Paysan *(D345)* |
| Anti-cavalerie | Lancier | infanterie légère |
| Infanterie lourde | Homme d'armes | infanterie lourde + **Lourd** *(D428)* |
| Tireur léger | Archer | distance |
| Tireur anti-armure | Arbalétrier | distance |
| Tireur à poudre *(palier 3, D38)* | Arquebusier | infanterie à poudre *(D345)* |
| Cavalerie légère | Cavalier léger | cavalerie *(D345 : une seule catégorie)* |
| Cavalerie lourde | Cavalier lourd | cavalerie + **Lourd** *(D345, D428)* |
| Siège | Bélier, Mangonneau, Trébuchet, Canon (§ 6.1) | siège |
| Soigneur *(D134)* | Moine | infanterie légère |

Les détails des contres sont au § 7.2 (D21).

**Catégorie transverse « Lourd » *(décision D428)*, comme l'étiquette *Heavy* d'AoE4** : elle s'ajoute aux catégories des unités en armure lourde (Homme d'armes, Cavalier lourd, emblématiques en armure comme le Chevalier Vertueux ou le Guerrier Damné ; à décider unité par unité au chantier des stats). **L'Arbalétrier a un seul bonus, contre Lourd** ; le Lancier garde son bonus contre toute la Cavalerie, l'Archer le sien contre l'Infanterie légère. Toute nouvelle unité en armure devient une cible de l'Arbalétrier en recevant l'étiquette.

**Moine *(décision D134)* : soigneur commun, façon AoE4.** Toutes les factions disposent d'un soigneur qui **soigne en combat** (**palier 1**, Moine Lumineux compris ; *D212 : aucun soin au palier 0, sauf *Lumière sacrée*, D213*). Il ne convertit pas : la conversion reste propre au Cercle de l'Ombre (D44, D63).
- **Exception à la règle des variantes :** pour ce rôle seulement, **plusieurs factions** peuvent remplacer le Moine par une unité différente (à la manière des éléphants guérisseurs des Tughlaq dans AoE4).
- **Ordre de l'Aube :** le **Moine Lumineux** (emblématique) tient lieu de variante (soin + atténuation, D125). Avec le Hallebardier, l'Aube atteint 2 variantes, le maximum.
- **Templiers :** Moine commun ; le *Frère infirmier* (D133, soin hors combat) le complète.
- **Autres factions *(D210)* :** **Légions Noires : aucun soigneur** ; elles ne soignent pas, elles recyclent (Squelettes, *Sacrifice*), et leurs unités sont moins chères (D66). **Enfants du Dragon et Cercle de l'Ombre :** Moine commun, apparence propre à la faction. **Héritiers du Feu :** Moine commun en **version élite** (règle ×2) ; le Prêtre de la Flamme reste un soutien qui bénit et protège, sans soin direct.
- **Bâtiment de production *(D211)* : une *Chapelle* commune** (nom provisoire, à distinguer de la *Chapelle de campagne* de l'Aube), comme le Monastère d'AoE4 : elle produit le soigneur et accueille une ou deux technologies de soin ; apparence propre à chaque faction ; **absente chez les Légions** (D210). **Palier 1** *(D212, après correction d'un malentendu sur le numérotage des paliers)* ; le Moine Lumineux de l'Aube sort aussi de la Chapelle de l'Aube. Vigilance : le soin généralisé allonge les combats.

**Poudre *(décision D38)* : commune à toutes les factions, sauf contre-ordre, au palier 3.**

- Le **palier 3** débloque automatiquement deux nouvelles unités du socle *(D180 : la technologie « Armes à poudre » est supprimée, aucune unité ne demande de recherche)* : l'**Arquebusier** (tireur, catégories d'armure Distance et Infanterie à poudre, D345 et D713) et le **Canon** (siège, § 6.1). Elles s'ajoutent à l'Arbalétrier et aux engins existants.
- **Exceptions de faction** (règle des variantes ci-dessous) :
  - **Légions Noires :** pas de poudre *(D59)*. À la place du Canon : le ***Cracheur de bile***, engin de siège à acide (§ 6.1). Pas d'équivalent de l'Arquebusier ; en compensation, un bâtiment propre en plus au palier 3 : l'***Ossuaire*** (D60, § 13.3).
  - **Templiers *(D187)* :** poudre **maltaise** *(nuance de l'utilisateur ; justification : l'Ordre de Malte, ordre militaire voisin, a connu la poudre)* : *Arquebusier maltais* et *Canon maltais* (noms provisoires), **version plus primitive que le socle**, donc moins forte ; ils **s'intègrent aussi à la croisade**. **Statut *(D188)* : un écart de statistiques, pas une variante** (comme la règle d'élite des Héritiers, D39) : unités du socle aux statistiques plus basses, **moins chères**, avec nom et visuel propres, sans capacité en plus. La règle des variantes est respectée.
  - **Héritiers du Feu :** *Bombarde* à la place du Canon, et l'***Arquebusier de la Forge*** (nom temporaire, D61) à la place de l'Arquebusier : il **tire plus vite et plus loin**. Ce sont leurs deux variantes du socle. ⚠️ Vigilance : l'Archer ne le dépasse plus en portée ; il reste vulnérable à la cavalerie, et la règle d'élite (coût ×2) limite leur nombre.
- **Place de l'Arquebusier *(D58)* :** tireur lourd de fin de partie, façon Handcannoneer d'AoE4 (§ 7.2). L'Arbalétrier reste le spécialiste rentable contre l'armure lourde ; l'Arquebusier est la puissance brute chère. Aucun des deux n'est une unité anti-héros (D62).

**Amélioration et déblocage *(décision D38)* : une unité n'est jamais remplacée en cours de partie.**

- Une amélioration (technologie, palier) ne change une unité **qu'en statistiques et en visuel** : elle garde son nom, son rôle et ses capacités de base.
- La nouveauté passe par le **déblocage de nouvelles unités**, qui s'ajoutent aux anciennes. Exemple : l'Arquebusier s'ajoute à l'Arbalétrier, il ne le remplace pas.
- Les variantes rares ci-dessous ne sont pas concernées : ce sont des choix de composition de la faction, présents dès le début de la partie.

**Règle des variantes : l'exception, jamais la généralité.**

- Pour un rôle donné, **une seule faction (deux au maximum)** remplace l'unité commune par une variante.
- Chaque faction a **une ou deux variantes au maximum** dans tout son socle.
- Une variante garde le rôle de l'unité commune, mais ajoute une **spécificité nette**.

**Exemples :**

- **Légions Noires — Zombie** à la place du Paysan *(D66)* : moins cher, **sans nourriture**, **collecte plus lente**, 1 place de population. Ce n'est pas un handicap de population : **les unités des Légions coûtent moins cher**, donc la faction a besoin de moins de revenu, et donc de moins de travailleurs.
- **Légions Noires — *Cracheur de bile*** à la place du Canon *(D59)* : leur seconde variante (2 au maximum respecté). Le rôle « Canon » a ainsi deux variantes : *Bombarde* (Héritiers) et *Cracheur de bile* (Légions).
- **Templiers — [Frère convers](../Factions/Templiers/FrereConvers.md)** à la place du Paysan *(D91)*. Le rôle « Travailleur » a ainsi deux variantes (Zombie, Frère convers), le maximum de D20.
- **Ordre de l'Aube — Hallebardier** à la place du Lancier *(D79)* : anti-cavalerie avec, en plus, une efficacité contre l'infanterie lourde, mais plus cher. Un « mur de piques » qui tient la ligne, fidèle à l'identité défensive de l'Aube ; son coût ralentit l'armée de l'Aube en compensation.

**Unités emblématiques :** les 3 unités décrites pour chaque faction au § 13 **s'ajoutent** au socle commun. Exceptionnellement, l'une d'elles peut tenir lieu de variante d'un rôle (par exemple, l'Archer de l'Aube à la place de l'Archer).

**Héritiers du Feu :** leur règle d'élite (≈ ×2 en coût, population et efficacité) s'applique **à tout leur socle**. C'est une exception de faction assumée, pas une variante unité par unité.

### 7.2 Combat

Le combat repose sur : composition, positionnement, contre-unités, terrain, focus fire, capacités, commandement du héros.

**Principe :** aucune unité standard ne doit être universellement supérieure. Toutes les compositions doivent avoir des réponses.

#### Matrice de contres *(décision D21 — modèle AoE4)*

Les contres reposent sur des **bonus de dégâts par catégorie d'armure**, comme dans AoE4. Il n'y a pas de cycle strict : chaque unité a une cible privilégiée et des ennemis naturels.

| Unité | Identité | Bonus de dégâts contre | Vulnérable à |
|---|---|---|---|
| **Lancier** | anti-cavalerie bon marché | **toute la cavalerie** | Archer, Homme d'armes |
| **Homme d'armes** | infanterie lourde, **tank** : pas de bonus, une forte armure | — (gagne à l'usure contre Lanciers et Archers) | **Arbalétrier** |
| **Archer** | tireur léger de masse | **infanterie légère** (Lancier…, pas le Paysan, D345) et **infanterie à poudre** (Arquebusier, D345) | Cavalerie légère, Cavalerie lourde ; peu efficace contre les armures |
| **Arbalétrier** | tireur anti-armure | **armures lourdes** (catégorie Lourd, D428 : Homme d'armes, Cavalerie lourde) | Cavalerie légère, Cavalerie lourde |
| **Arquebusier** *(D58, palier 3)* | tireur **lourd** de fin de partie : gros dégâts par tir, recharge lente, courte portée, cher en or | aucun bonus de catégorie, mais **ignore une partie de l'armure** de toutes les unités, pas des bâtiments *(D754)*  | Cavalerie légère, Cavalerie lourde, Archer (plus longue portée) |
| **Cavalier léger** | raid, harcèlement, éclairage | **tireurs** et **siège** | Lancier, Cavalier lourd |
| **Cavalier lourd** | choc, **charge** dévastatrice | infanterie légère et tireurs (bonus de charge) | Lancier, Arbalétrier |
| **Siège** | anti-bâtiments, anti-groupes | bâtiments, formations serrées | toute unité au contact, Cavalier léger |

**Lecture pour le joueur :** cavalerie → lanciers ; tireurs → cavalerie ; armure lourde → arbalétriers (ou arquebusiers, plus chers, en fin de partie) ; masse d'infanterie légère (Lanciers compris) → archers, qui restent la réponse retenue contre des Lanciers *(D553 : « Lanciers ennemis → Archer » gardé, Archer et Homme d'armes sont les deux réponses du tableau ; la contre-mesure de l'IA suit ce choix)* ; archers → hommes d'armes ou cavalerie lourde ; Lanciers massés → aussi hommes d'armes, qui gagnent à l'usure mais sans bonus.

**Pas d'unité anti-héros *(D62)* :** aucune unité n'a de bonus contre les héros, et la résistance héroïque (×0,3, D17) s'applique à toutes les troupes. L'Arbalétrier et l'Arquebusier font simplement **beaucoup de dégâts de base** : un grand nombre d'entre eux finit par blesser sérieusement un héros, même réduit à ×0,3.

**Unités emblématiques et variantes :** chacune se rattache à une catégorie d'armure et à une ligne de la matrice, avec une spécificité. Par exemple : Chevalier Vertueux = infanterie lourde à redirection de dégâts ; Spectre Assassin = unité rapide anti-tireurs ; Hallebardier = anti-cavalerie avec un bonus contre l'infanterie lourde.

**Mise en œuvre :** types de dégâts et catégories d'armure dans les fiches `UnitData` (multiplicateurs de bonus).

**Fiche de combat *(décision D345)* :** chaque attaque porte son **type** (Mêlée, Distance, Siège, Héros) et la cible retire **son armure de ce type**, 1 dégât au moins ; une unité a **une ou plusieurs catégories d'armure** (Infanterie légère, Infanterie lourde, Distance, **Infanterie à poudre**, Cavalerie, Siège, Paysan) et une attaque une **liste de bonus** qui s'additionnent pour chaque catégorie visée. Chaque unité a une **attaque contre bâtiment** (dégâts, portée, vitesse), dont elle se sert sur ordre, en attaque-déplacement après les unités et **au repos** quand un bâtiment ennemi est dans son rayon d'agressivité sans unité ennemie ; les bâtiments n'ont qu'une **armure contre la Distance (40)**. **Autour du bâtiment, une foule à la AoE4 *(décision D517)*** : chaque soldat frappe dès qu'il est à portée (D497), sans place à rejoindre, et se rapproche du mur droit devant lui en frappant ; ceux de derrière le poussent vers le mur, la foule se tasse (trois rangs) et déborde sur les côtés ; personne ne longe la foule une fois qu'il frappe. Une **deuxième attaque** à déclencheur porte la **charge** (le premier coup après une course). Valeurs : `Tools/Data/UnitTypes.csv`, lisibles dans `UnitStats.md`.

#### Moral *(décision D74)*

**[Moral](07_UnitesCombatEtControle/Moral.md)** : effets nommés et temporaires, leviers et plafonds, cibles, atténuation, affichage, moral au duel

### 7.3 Contrôle

**[Contrôle et ordres](07_UnitesCombatEtControle/ControleEtOrdres.md)** : sélection, raccourcis par défaut, ordres, dont Patrouille et Suivre

## Décisions

**D643** (E-monk-soigner OK + E-monk-voeu OK, précise D634) : la commande « soigner » (clic droit d'un Moine sélectionné sur un allié blessé) fait marcher le Moine **seulement jusqu'à la portée de soin (8 m)**, jamais au contact ; il suit sa cible jusqu'à la portée si elle s'éloigne ; tout autre ordre du joueur annule le soin ; le Vœu de pauvreté fait coûter le Moine 20 % de moins (80 nourriture + 80 or).

**D672** (CV-Q1 à CV-Q5, § 7.1, § 7.3 et § 15, précise D128, D345 et D428, réponses de l'utilisateur du 2026-11-04) : **cavalerie du prototype.** (1) **Le Cavalier léger a une charge** (CV-Q1 = B, contre la recommandation « sans charge ») : la deuxième attaque à déclencheur de D345 point 6 (premier coup après X cases de course, X propre à l'unité, temps de recharge de la charge propre à l'unité) est donc à écrire pour le prototype, pas seulement pour le Cavalier lourd ; le marais l'empêche (§ 9). (2) **Le cheval est un placeholder** (CV-Q2 = A) : volume de cheval ou Mannequin agrandi, assumé, pour tester les contres ; le vrai modèle et ses animations viennent plus tard (méthode des dix échantillons). (3) **Les stats du Cavalier léger se valident en bloc** (CV-Q3) : la proposition de `CavalryInProgress.md`, retouchée à l'essai, sans choix une par une. (4) **L'IA produit de la cavalerie à tous les niveaux** (CV-Q4 : Facile, Normal, Difficile, Évolutive ; la quantité dépend du niveau). (5) **L'Écurie porte la couleur du joueur par des bannières** (CV-Q5, comme le Forum, D666). Le Cavalier lourd reste hors prototype (palier 2, D428).

**D713** (PQ-5, § 7.2, précise D58 et D345, réponse de l'utilisateur du 2026-11-04) : **l'Arquebusier ignore une part de l'armure.** Une colonne de **pénétration en pourcentage** : l'armure plate de la cible est réduite de X % avant la soustraction (départ 50 %, à régler) ; catégories d'armure **Distance et Infanterie à poudre** (la catégorie existe déjà, aucune unité ne la porte encore ; le § 7.1 qui disait « Distance » seule est corrigé). Écartés : points d'armure ignorés, aucune règle de pénétration.

**D753** (§ 7.2 et § 11.1, Palier 3 G3, précise D713, réponse de l'utilisateur du 2026-11-09 à `Q-arquebusier-valeurs` Q1) : **les chiffres de l'Arquebusier : option A avec attaque 40 (au lieu de 30).** 70 PV, vitesse 720, **attaque 40**, intervalle 4,0 s, portée 1500 (plus courte que l'Archer et l'Arbalétrier), coût 60 N + 80 O, 25 s, population 1, **pénétration d'armure 50 %** ; catégories Distance + Infanterie à poudre, Champ de tir, palier 3. Gros coup rare, fragile, cher en or : fait pour finir un Lourd, pas pour tenir une ligne. Écartés : B (24 / 3,5 s, portée 1700, 60 N + 60 O, pénétration 40 %), C (90 PV, attaque 40, 5,0 s, 70 N + 100 O, pénétration 60 %). Ligne `Arquebusier` de `Tools\Data\UnitTypes.csv` (régénérée par `make_unit_types.py`) ; à régler à l'essai.

**D754** (§ 7.2, Palier 3 G2, précise D713, réponse du 2026-11-09 à `Q-arquebusier-valeurs` Q2) : **option B : la pénétration d'armure ne compte pas contre un bâtiment.** Elle ne vaut que contre les unités ; le coup contre un bâtiment (`GetBuildingDamage`, armure de tir 40) ignore la colonne de pénétration, derrière une constante dans `HOLConstructionRules.cpp`. Le siège reste le rôle du Bélier, du Trébuchet et du Canon. Écartée : A (50 % de l'armure de tir 40 ignorés, la poudre utile contre les murs).

**D634** : Chapelle (200 bois, 3 x 3 cases, 30 s, 1 500 PV) et Moine (100 nourriture + 100 or, 80 PV, soigne 5 PV/s un allié à la fois, 8 m) aux valeurs « AoE4 » ; icônes des technologies : noms seuls tant qu'il n'y a pas d'art.

**D489** (Combat — Le carreau en vol, 2026-10-26, § 7.2) : **Vrai carreau** (AR-Q5, A) : maillage propre `SM_Bolt` (35 cm, pointe carrée, deux empennes), **même vitesse (37,5 m/s) et même léger arc que la flèche** ; maillage du projectile par type d'unité (colonne de `UnitTypes.csv`), choisi par le client d'après le type du tireur, rien de plus sur le réseau. Écartés : vitesse et arc propres, la flèche de l'Archer.

> Note de lecture (découpage des docs, D489) : La colonne de UnitTypes.csv est périmée : le projectile d'un type vit dans son DA_Art (D924, D925) ; le reste vaut toujours.

**D345** (Combat — Types d'attaque, armures, bâtiments et deuxième attaque, 2026-10-22, § 7.2, § 6.1, § 9.1 bis, § 16.6) : **Fiche de combat complète** (demande de l'utilisateur : tableau des stats de chaque unité, valeurs choisies une par une dans `UnitStatsInProgress.md` ; vitesses et portées **en cases**, qui suivent la case de D344 ; tableau lisible `UnitStats.md` produit depuis `Tools/Data/UnitTypes.csv`). (1) **Chaque attaque porte son type** : Mêlée, Distance, Siège ou Héros, écrit dans la table ; la cible retire **son armure de ce type** (quatre armures : CaC, Distance, Siège, Héros), 1 au moins. Écartés : type déduit de l'unité, type déduit de la cible. (2) **Héros** : ses attaques et les dégâts de ses compétences sont de type Héros, la cible retire son armure Héros ; des troupes vers un héros, dégâts normaux puis ×0,3 (D17), **sauf une attaque de type Siège** (le type porte l'exception de D17 ; les tours, plus tard, auront une attaque de Siège ou s'y ajouteront). Écartés : compétences hors armure Héros, armure Héros en pourcentage. (3) **Attaque contre bâtiment** propre à chaque unité (dégâts, portée, vitesse ; torche au contact, l'Archer tire) ; une unité frappe un bâtiment **sur ordre, en attaque-déplacement après les unités, et au repos** quand un bâtiment ennemi est dans son rayon d'agressivité sans unité ennemie (choix de l'utilisateur, **contre la recommandation** « jamais au repos », AoE4) ; une unité ennemie qui arrive lui fait lâcher le bâtiment ; le Paysan (rayon 0) seulement sur ordre. (4) **Bâtiments : une seule armure, contre la Distance, 40 partout** (`BuildingTypes.csv`) : un tir de moins de 41 ne fait qu'1 dégât ; pas d'armure contre la torche, le siège ni les héros, la solidité se règle par les points de vie et l'attaque contre bâtiment des unités. (5) **Catégories d'armure : de 1 à autant qu'on veut par unité**, et une attaque a une **liste de bonus** qui **s'additionnent** pour chaque catégorie visée de la cible (choix de l'utilisateur, **contre la recommandation** d'une catégorie par unité) ; nouvelle catégorie **Infanterie à poudre** (l'Arquebusier : Distance et Infanterie à poudre). (6) **Deuxième attaque** (dégâts, bonus, type, portée, vitesse) avec un **déclencheur** ; le premier est la **Charge** : le premier coup sur une cible après au moins X cases de course est porté par la deuxième attaque, sa vitesse est le temps de recharge (X par unité, avec la cavalerie). Écartés : selon la distance de la cible, deux attaques à la fois. (7) **Le Paysan reste dans la seule catégorie Paysan** (choix de l'utilisateur, contre la recommandation de l'ajouter à l'Infanterie légère) : l'Archer n'a pas son bonus contre lui. Catégories : Piquier Infanterie légère, Homme d'armes Infanterie lourde, Archer Distance. Valeurs retenues (extrait) : Homme d'armes attaque 12, armure Héros 2 ; Archer +5 contre l'Infanterie légère et +5 contre l'Infanterie à poudre ; mêlée à 0,29 case ; attaque contre bâtiment 10 (Paysan, 1 case, 2,1 s), 20 (Piquier, Homme d'armes), celle de son tir pour l'Archer ; armures Siège et Héros à 0 ailleurs ; pas de deuxième attaque pour l'infanterie. L'Infanterie légère reste l'unité des stress tests, en mètres. (8) *Précisé pour le code (D345.2, choix de l'utilisateur)* : un bâtiment à 0 PV est **détruit et laisse des décombres ~10 s** qui ne bloquent pas le passage (contre la recommandation « détruit net ») ; sa **file de production est remboursée en entier** ; un **chantier détruit rend la part non bâtie** du coût, et **l'annulation suit la même règle** (remplace « à moitié » de D311 ; une fondation nue, invisible à l'ennemi, rend tout et ne laisse pas de décombres) ; toute attaque fait au moins 1 dégât à un bâtiment ; barre de vie sur le seul bâtiment sélectionné ; en attendant les conditions de victoire (D347 : forum à vies, ruine qui se reconstruit), le centre principal est détruit comme les autres et la partie continue. (9) *Précisé à l'essai de D345.2b* : une unité qui frappe un bâtiment le lâche pour un ennemi entré **dans son propre rayon d'agressivité** (choix de l'utilisateur : pas de rayon mesuré depuis le bâtiment ni d'appel à l'aide ; un Archer à 20 m peut donc continuer de tirer pendant que sa mêlée se bat au pied du mur) ; la mêlée s'approche à 1,5 m du mur ; barre de vie d'un bâtiment sélectionné **ou frappé dans les 5 dernières secondes**. (10) *Précisé à l'essai de Maj (choix de l'utilisateur)* : la priorité aux unités ennemies ne vaut que pour l'**attaque-déplacement** et le bâtiment pris **au repos** ; un bâtiment attaqué **sur ordre direct** (clic droit, avec ou sans Maj) est frappé **jusqu'à sa chute**, sans lâcher ni riposte ; **Maj + clic droit** met l'attaque d'un bâtiment en file (ligne rouge), et tous les bâtiments en file doivent tomber.

> Note de lecture (découpage des docs, D345) : Partie périmée : la torche « au contact » et l'approche de la mêlée à 1,5 m du mur sont remplacées par une portée de 1 case (D497) et par la foule qui avance vers le mur (D517) ; l'armure de 40 partout et « au moins 1 dégât » à tout bâtiment ne valent plus pour les murs, portes et tours (D692) ; l'Homme d'armes porte aussi Lourd (D428), et la catégorie Profane s'ajoute (D393) ; la charge vient aussi avec le Cavalier léger (D672) ; l'Arquebusier ignore une part de l'armure, sauf contre un bâtiment (D713, D754) ; « le centre principal est détruit comme les autres et la partie continue » est remplacé par le forum à vies (D347) ; les valeurs à jour sont dans Tools/Data/UnitTypes.csv.

**D995** (Charge du Cavalier léger : quelles valeurs, précise D672 ; 2026-12-01, `Q-ecarts-docs-1201` question 5, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : la session propose des valeurs de départ, à régler dans un essai. Recommandation suivie : A, parce que les valeurs se règlent mieux en jouant.

**D996** (Touche F : Patrouille ou Malédiction du Nécromancien, précise D818, D951, D964 ; 2026-12-01, `Q-ecarts-docs-1201` question 6, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : la Patrouille garde F et la Malédiction passe sur X ; F ferait toujours la même chose, mais les joueurs des Légions changent une habitude. Recommandation suivie : A, parce qu'un ordre commun à toutes les unités doit garder la même touche, et que la Patrouille n'est pas encore branchée : seule la case de la Malédiction est à changer (GetNecroCurseCell), avec les textes et tests qui citent F.

**D997** (Touche Q avec un Chevalier Vertueux : Défi ou attaque-déplacement, précise D340, D923 ; 2026-12-01, `Q-ecarts-docs-1201` question 7, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : le Défi passe sur W et Q reste toujours l'attaque-déplacement ; le Défi change de touche. Recommandation suivie : A, parce que l'attaque-déplacement est un ordre de base de l'armée et doit garder sa touche ; la case du Défi se change à un seul endroit (GetKnightChallengeCell), puis les textes et tests qui citent Q.

**D1030** (Déplacement en formation, place d'un traînard ; `Q-queued-straggler-place` = A, 2026-12-02 00:02, réponse de l'utilisateur dans la conversation : « A ») : **A, garder** : un traînard mis en file prend la dernière rangée de la formation, même à quelques mètres du clic. C'est le comportement actuel : rien à changer dans le code.

## Avancement

### Notes de la file

- (Arwen, 2026-11-22 DOCS-1122c) furtivité : rendu = D887 (A, sinon C) ; zone à peindre ; GetLocalPlayerSlot en réseau non vérifié

### Historique encore ouvert

- ARWEN-1127m2 (2026-11-27 17:35-18:0x, worktree Arwen, branche deploy-far-click-1127m, C++ n1 Dev UI) : hol.Mouse.Click/Hover acceptent une FRACTION du viewport (0.5 0.5) : rouge 194e680 VU 17:50 (deploy_far, timeout etape 22, clic a 0,0), correctif 909f90b (HOLUIMouse.cpp ResolveTarget, build PASS 17:54), 9b80316 scenarios deploy/arwen_pick en fraction ; deploy_far, arwen_pick, deploy rejoues VERTS (-ResX/-ResY ajoutes a play.ps1, mais viewport cache reste 1280x720) ; branche NON fusionnable telle quelle (3 cherry-picks diag de 1127m1 sans ligne Agent) ; rapport Docs\Rapports\ARWEN-1127m2.md

### Unités et héros

- Cavalerie : C1 dans main ; C2 (charge D345, LOCTEXT, forêt) à vérifier, charge non trouvée dans le code de combat ; bannières de l'Écurie avec le chantier visuel

### Siège *(GDD § 6.1, `SiegeInProgress.md`)*

- S0-S8 dans `main` (Bélier, Mangonneau, Atelier de siège, IA Difficile) ; reste `aiduel` non relancé, escorte étirée de la vague (observation), icônes ; Trébuchet / Canon / conversion après le prototype

## Tâches

- [x] {prio:45 wt:Faramir} (script, sans C++, Aube, D997 ; `Q-ecarts-docs-1201` question 7) Défi du Chevalier de Q à W (`GetKnightChallengeCell`), FAIT FARAMIR-1818 aube-1520 : rouge 1da4153e VU 18:38, correctif 559c6243, after_commit PASS 2618/2618 ; Q reste l'attaque-déplacement. Reste (lot C++, commentaire seul) : HOLCommandGrid.h:54 dit encore « cell 4: key Q »
- [x] {prio:45 wt:Galadriel} (script, sans C++, Légions, D996 ; `Q-ecarts-docs-1201` question 6) Malédiction du Nécromancien de F à X (`GetNecroCurseCell`), F reste à la Patrouille ; textes fr / en / ja et tests qui citent F, et les tâches 18 et 41 qui disent « case F ». Test rouge d'abord. FAIT 2026-12-01 22:32 GALADRIEL-2210 (branche legions-int-2206, non fusionnee) : rouge 9fbd1805 VU 2628/2629 (22:24), correctif 254148c1 VERT 2629/2629 (22:32) ; GetNecroCurseCell 7 -> 9, scenario legions_necro_curse en X ; aucun texte genere ne cite F (Game.po non touche) ; E-necro_curse non rejoue.
- [ ] {prio:27 wt:libre} (C++, lot, `order-slot-1455@2284fcd`, DANS main : ancetre verifie 2026-12-02, 0a-FILE-1051) UE_LOG Order.Slot + verbe `waitnear` (HOLWaitNearTests.cpp) ; rouge 2f7538b NON VU ; débloque wallslots-1520 (`wall_fine_block_slots`, non rejouable avant). **CLOTURE-1130 : COMPILÉ dans Glorfindel (wallslots-1520 le contient ; PASS, 34 s, 17:48) ; tests NON lancés, rouge 2f7538b toujours NON VU.**
  - GLORFINDEL-1106 / 1139 (2026-12-01, BILAN-1220) : wallslots-1520@970b22e, tests 2607/2608 : HeroesOfLiberty.Dev.Scenario.WaitNearHoldsWithoutUnit rouge (3e assertion, HOLWaitNearTests.cpp, no waitkey is waiting ; piste non verifiee : HOLTestHooks::PressContinueKey() en debut de test, lot C++) ; avec hol.Wall.SmoothDiagonal=1 : wall_fine_diagonal VERT (crossed=0, pose par cheat), wall_fine_block Sanity OK (Paysan #14 a 441 cm, cause non prouvee) ; wall_diag_smooth_cross a rejouer pour le yaw 45 reel.
  - GLORFINDEL-2210 (2026-12-01 22:30, wallslots-1520@6874f9ee) : CAUSE du Paysan #14 VUE : 'Order.Slot reassigned: unit #14 Order.Slot place (-16903, -916), block march place (-16663, -1259), up index 6, straggler 1' (traînard en file, derniere rangee, ARRIVE a sa place de marche a 438 cm du clic, pas bloque) ; aucun code de correctif ; question de jeu Retours\Q-queued-straggler-place.md (defaut : garder) ; reste : rien a corriger sans reponse.
- [ ] {prio:51 wt:libre} (C++, CLOTURE-1329) appelant du Piegeur : FAIT cote script par SAURON-1435b (e2ac834 : TryPlace / ActiveCount, ligne Trapper) ; RESTE le lot C++ : uasset regenere + cle HOLGameNames, RPC de pose + fragment/tag Mass, UHOLTrapProcessor Step/Resolve (plan : Docs\Rapports\SAURON-1435b.md), detection par eclaireurs ; et TradeOnce du marche noir (ARWEN-1329b : UHOLMarketBoardScript::TradeOnce / FHOLMarketBridgeSettings sans faction du joueur : ajouter la faction au pont puis appeler HOLMarket::FeePercentFor) ; valeurs a faire choisir (Placeholders.txt)
- [ ] {prio:129 wt:Arwen} (C++, D824 Q-stealth Q1 = A, Q3 = B) furtivite : distance 800 cm (defaut) ; aspect = bosquet d'arbres bas + contour discret au sol au survol ou quand une unite du joueur y entre, ses unites a demi transparentes ; branchement vue par camp ; `StealthInProgress.md` (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
 - [ ] (C++, Arwen, D824) filtre reseau furtivite : UHOLFogNetSubsystem (D518/D526) appelle HOLStealth::IsVisibleToCamp avec UHOLVisionSubsystem::GetCampUnitPositions (liaison faite en ARWEN-1121sc) pour ne pas envoyer au client les unites cachees ; test rouge d'abord ; apres le build de la liaison.
- [ ] {prio:131 wt:Arwen} (Arwen, 2026-11-21 soir) dessiner l opacite de furtivite : HOLInterpolatedInstancesProcessor ~l.582 (ecrire l opacite par instance) + entree d opacite du materiau M_UnitPlayerColor ; sans cela la furtivite par camp ne change rien a l ecran | D887 (2026-11-22) : A = Masked + tramage dans les 3 materiaux M_UnitPlayerColor* (editeur), mesure avant / apres a 2000 unites (machine calme) ; sinon C = teinte
- [x] {prio:179 wt:Sauron} (sans C++, scénario, D886, Q-heal-mark-couche-2 = A) retirer le contournement de Tools\Scenarios\talents_heal.txt (l. 35-38 : soigner à 100 % avant d'ouvrir la fenêtre) ; tracé dans `AHOLGameHUD::DrawHUD` FAIT, dans main (HOLGameHUD.cpp:225-254, test `Monk.HealMark`, rouge 3e27ec4 vu, correctif 46e744b) FAIT (SAURON-2240, 41ac2d5e sur voies-cpp-1455) : contournement retire de talents_heal.txt ; binaire a jour (Get-StaleBinaryProblem vide, 46e744b ancetre de la branche) ; rejeu cache : talents_heal_cell.png sans ++ par-dessus la fenetre, talents_heal_boosted.png avec ++ dore ; la marque active a l instant exact de la capture cell n est pas prouvee par le journal.
  - (FARAMIR-1122a/b 2026-11-22) D881 : scenario talents_heal_nocheat 0e328e9 (PNG sans contournement) ; mesure 1122b : le ++ garde sa couleur exacte (255,215,60) = defaut de COUCHE (DrawDebugString -> SDebugCanvas au-dessus de l'interface), pas de translucidite : fond opaque inutile ; question Retours\Q-heal-mark-couche-2.md [A REPONDRE] ; ligne laissee [ ].
- [?] {prio:302 wt:libre} Arwen n2 (ARWEN-1122c, integ-37, NON COMPILE) : liaison HOLStealthOwnUnits (7314bed rouge, 4ee4116 vert) ; reste : build, HeroesOfLiberty.Stealth.OwnUnits, chargement des .as, essai en zone Forest | DOCS-1122c : 7314bed, 4ee4116 (1122c), 7a5f4f8, e6c76c9 (1122d), 4b8d822, fd1440f (1122e : scénario stealth_zones, 2 lignes StealthOwn vues, LOGIQUE SEULEMENT) DANS main (6 hash ancetres verifies 2026-12-02, 0a-FILE-1051) ; reste : build, HeroesOfLiberty.Stealth.OwnUnits, 3 tests script non lancés
- [ ] {prio:305 wt:libre} (SAURON-0953b 2026-11-30, Piegeur) bTrapRevealed (HOLCombatFrag, ecrit par UHOLTrapProcessor) n'est lu par AUCUN code du brouillard / de la visibilite : la revelation du piege ne se voit pas encore ; ET le nom du Piegeur manque en en / ja (Content/Localization/Game/{en,ja}/Game.po, fill_po.py).

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [CavalryInProgress.md](../../../Docs/Archive/Journaux/CavalryInProgress.md).
Ancien journal (archivé tel quel) : [MoraleInProgress.md](../../../Docs/Archive/Journaux/MoraleInProgress.md).
Ancien journal (archivé tel quel) : [OrdersPatrolInProgress.md](../../../Docs/Archive/Journaux/OrdersPatrolInProgress.md).
Ancien journal (archivé tel quel) : [SiegeInProgress.md](../../../Docs/Archive/Journaux/SiegeInProgress.md).
Ancien journal (archivé tel quel) : [StealthInProgress.md](../../../Docs/Archive/Journaux/StealthInProgress.md).
Ancien journal (archivé tel quel) : [UnitStatsInProgress.md](../../../Docs/Archive/Journaux/UnitStatsInProgress.md).

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E22, D74, D708, D866) : RÉGLÉ. Pour le moral, la technique est tranchée par des décisions plus récentes que D74 : D708 (effets définis par Tools/Data/Effects.csv) et D866 Q1 (moteur C++ seule source) ; le jeu suit (Effects.csv, HOLMoraleRules.cpp, HOLMoraleProcessor.cpp, lecture par HOLCombatProcessor.cpp:788-789), et aucun AbilitySystem, GameplayAbility ni GameplayEffect n'a été trouvé dans Source, Script et Config. La phrase « tag Effect.Morale.* » (Moral.md:17) est donc périmée pour les unités de la simulation, sans effet pour les joueurs ; seul le bout « mêmes tags pour les acteurs GAS » dépend de la question générale sur GAS (16_OrientationTechnique.md:155), à ne pas poser une deuxième fois ici.
- 2026-12-01, vérification d'un écart entre les textes et le jeu (E23, D818, D951, D964) : QUESTION POSÉE. Conflit réel, pas encore visible en jeu : D818 (réponse de l'utilisateur du 2026-11-15) met la Patrouille sur F, et la Malédiction est sur la case F (HOLCommandGridRules.as:58-61 et 249). D964 (2026-12-01) accepte « comme recommandé » une option qui dit « UN lancer (case F) », mais ni Q-curses-1435b ni Q-necro-ralentissement-1106 (Docs/Archive) ne parlent de la Patrouille. Aujourd'hui la Patrouille n'a que sa règle pure (Script/Orders/HOLPatrolRules.as) et aucune case ; une fois branchée dans les ordres, un seul Nécromancien dans la sélection suffirait à lui prendre F (HOLCommandGrid.cpp:122, HOLCommandGridKeys.as PressKey). Lu dans le code, non essayé en jeu.
- 2026-12-01, vérification d'un écart entre les textes et le jeu (E24, D340, D923) : QUESTION POSÉE. Conflit réel dans le code : l'attaque-déplacement et le Défi sont tous deux sur la case 4 = Q (HOLCommandGridRules.as:22, 52-55, 244 et 319), et PressKey choisit le Défi (HOLCommandGridKeys.as). Le contexte est vrai dès qu'UN Chevalier Vertueux est sélectionné (HOLCommandGrid.cpp:121) : dans une armée mêlée, Q n'arme donc plus l'attaque-déplacement pour personne. L'utilisateur a choisi la case 4 puis Q (Q-chevalier-defi-bouton, 2026-11-25 ; Q-chevalier-defi-touche = A, 2026-11-28), mais ces fiches ne disent pas que Q est déjà l'attaque-déplacement de D340 ; la première dit même « jamais en conflit » en ne comparant qu'aux autres capacités. L'ordre reste proposé dans son panneau ; non essayé en jeu.
- 2026-12-01 17:48 GLORFINDEL-1726 : WaitNearHoldsWithoutUnit : rouge 2607/2608 NON reproduit, apres merge de main wallslots-1520@4757d49d (log WaitNearDiag, test inchange) after_commit = PASS build 109 s, tests 2614/2614 ; le test passe (WaitingForKey vide a la frame 0, jamais rempli) ; cause du rouge du 11:xx NON VUE (piste PressContinueKey non appliquee, aucune preuve). wall_fine_block_slots rejoue (play.ps1 -Hidden, 88 s) : ligne Order.Slot du Paysan IA #14 : 'unit #14 of slot -1, group index 1, slot place (-16903, -916) from the formation, order target (-17100, -1200)' (place de formation a ~340 cm de la cible, cote est du mur x -17450, aucun blocage montre ; waitnear passe, #14 tue au pas 501 par le Heros) : CAUSE du Paysan #14 : non vue.
- 2026-12-01 18:4x FARAMIR-1818 (aube-1520, sans C++) : Défi du Chevalier de Q à W (D997). Chaîne : GetKnightChallengeCell (HOLCommandGridRules.as:52) -> GetCommand (:244) -> PressKey (HOLCommandGridKeys.as:51) -> table de touches GridKeys par rang de case (HOLGameScreen.cpp:224, W = case 8, déjà là) : aucun C++ à changer. Rouge 1da4153e (Test_CGAKnightChallengeOnW) VU 18:38 : FAIL tests 2617/2618 ; correctif 559c6243 (case 4 -> 8, commentaires, scénario knight_defi.txt/.look : touche W) ; after_commit PASS build 6 s, tests 2618/2618. Game.po fr/en/ja : aucun libellé ne cite Q, inchangés. Lot C++ : seul le commentaire de HOLCommandGrid.h:54 cite encore Q (aucun test rouge, commentaire).
- 2026-12-01 22:30 GLORFINDEL-2210 : diagnostic Order.Slot, instrumentation 6874f9ee (2 UE_LOG StartBlockMarch sous hol.Orders.LogSlots + waitnear 4e argument id d'unite), after_commit PASS build 44 s, tests 2624/2624 ; rejeu wall_fine_block_slots (-Hidden, 86 s) : CAUSE: Order.Slot reassigned: unit #14 Order.Slot place (-16903, -916), block march place (-16663, -1259), up index 6, straggler 1 ; Paysan #14 = traînard 'queued behind it' (1822 cm du bloc), rangee du fond (HOLUnitOrderProcessor.h:215), Idle en (-16663, -1259) = arrive, 438 cm du clic ; places finales toutes distinctes ; TACHE 2 non faite (aucun defaut prouve, comportement documente) ; Q-queued-straggler-place.md ; rapport Docs\Rapports\GLORFINDEL-2210.md ; non rejoue : waitnear avec id.
- 2026-12-02 00:02 : `Q-queued-straggler-place` RÉPONDUE par l'utilisateur (A, garder) = D1030 ; aucun code à changer, fiche archivée.
- 2026-12-01 22:58 GLORFINDEL-2240 (wallslots-1520@571c273e rouge puis @01584ac0, sans C++ : chaine waitnear -> HOLTestSequence.cpp:365 verbe de scenario, aucun .cpp a changer) : 4e argument de waitnear EXERCE. Rouge VU 22:48 (waitnear -17100 -1200 150 14 : timeout au pas 47, #14 deja mort, alors que le Heros IA #12 est within=1 sur 48 lignes WaitNearUnit : le verbe attend l'unite NOMMEE, pas la plus proche). Vert 22:51 puis play.ps1 -Hidden 22:57 (53,7 s, quit seul) : waitnear -17100 -1200 450 14 place juste apres l'ordre, ligne qui prouve l'effet : 'WaitNearUnit: unit #14 Peasant owner=1 pos=(-17291, -1593) distance=437 cm radius=450 within=1' (avant : 240 lignes #14 within=0, distance 967 cm). Rayon 450 = 437 cm du journal de 2210 (place de marche en bloc du traînard (-16663, -1260)). PNG ouverts : ils montrent le Paysan batisseur selectionne, pas #14 : LOGIQUE SEULEMENT.
- 2026-12-01 22:59 (SAURON-2240, D886) : contournement de talents_heal retire (41ac2d5e) ; rejeu cache play.ps1 talents_heal -Hidden -Root Sauron : cell = fenetre sans ++ par-dessus (heals journalises des 21:51:51 UTC), boosted = ++ dore visible. Rejeu sans quit : arrete par -TimeoutSec 240 (scenario sans quit).
