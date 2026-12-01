[GDD](../../../GDD.md) > Unités, combat et contrôle

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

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
| **Arquebusier** *(D58, palier 3)* | tireur **lourd** de fin de partie : gros dégâts par tir, recharge lente, courte portée, cher en or | aucun bonus de catégorie, mais **ignore une partie de l'armure** de toutes les cibles  | Cavalerie légère, Cavalerie lourde, Archer (plus longue portée) |
| **Cavalier léger** | raid, harcèlement, éclairage | **tireurs** et **siège** | Lancier, Cavalier lourd |
| **Cavalier lourd** | choc, **charge** dévastatrice | infanterie légère et tireurs (bonus de charge) | Lancier, Arbalétrier |
| **Siège** | anti-bâtiments, anti-groupes | bâtiments, formations serrées | toute unité au contact, Cavalier léger |

**Lecture pour le joueur :** cavalerie → lanciers ; tireurs → cavalerie ; armure lourde → arbalétriers (ou arquebusiers, plus chers, en fin de partie) ; masse d'infanterie légère (Lanciers compris) → archers, qui restent la réponse retenue contre des Lanciers *(D553 : « Lanciers ennemis → Archer » gardé, Archer et Homme d'armes sont les deux réponses du tableau ; la contre-mesure de l'IA suit ce choix)* ; archers → hommes d'armes ou cavalerie lourde ; Lanciers massés → aussi hommes d'armes, qui gagnent à l'usure mais sans bonus.

**Pas d'unité anti-héros *(D62)* :** aucune unité n'a de bonus contre les héros, et la résistance héroïque (×0,3, D17) s'applique à toutes les troupes. L'Arbalétrier et l'Arquebusier font simplement **beaucoup de dégâts de base** : un grand nombre d'entre eux finit par blesser sérieusement un héros, même réduit à ×0,3.

**Unités emblématiques et variantes :** chacune se rattache à une catégorie d'armure et à une ligne de la matrice, avec une spécificité. Par exemple : Chevalier Vertueux = infanterie lourde à redirection de dégâts ; Spectre Assassin = unité rapide anti-tireurs ; Hallebardier = anti-cavalerie avec un bonus contre l'infanterie lourde.

**Mise en œuvre :** types de dégâts et catégories d'armure dans les fiches `UnitData` (multiplicateurs de bonus).

**Fiche de combat *(décision D345)* :** chaque attaque porte son **type** (Mêlée, Distance, Siège, Héros) et la cible retire **son armure de ce type**, 1 dégât au moins ; une unité a **une ou plusieurs catégories d'armure** (Infanterie légère, Infanterie lourde, Distance, **Infanterie à poudre**, Cavalerie, Siège, Paysan) et une attaque une **liste de bonus** qui s'additionnent pour chaque catégorie visée. Chaque unité a une **attaque contre bâtiment** (dégâts, portée, vitesse), dont elle se sert sur ordre, en attaque-déplacement après les unités et **au repos** quand un bâtiment ennemi est dans son rayon d'agressivité sans unité ennemie ; les bâtiments n'ont qu'une **armure contre la Distance (40)**. **Autour du bâtiment, une foule à la AoE4 *(décision D517)*** : chaque soldat frappe dès qu'il est à portée (D497), sans place à rejoindre, et se rapproche du mur droit devant lui en frappant ; ceux de derrière le poussent vers le mur, la foule se tasse (trois rangs) et déborde sur les côtés ; personne ne longe la foule une fois qu'il frappe. Une **deuxième attaque** à déclencheur porte la **charge** (le premier coup après une course). Valeurs : `Tools/Data/UnitTypes.csv`, lisibles dans `UnitStats.md`.

#### Moral *(décision D74)*

**Le moral est une famille d'effets, pas une jauge** (façon AoE4 / BFME).

- Aucune statistique « moral » sur les unités. Les effets de moral sont des **effets nommés et temporaires** qui modifient attaque, armure et/ou cadence : *Triomphe*, *Démoralisé* (D15), *Hésitation* (D16), les auras de commandement (D26), *Aura de terreur*, *Murmures*, *Cor de l'Héritage*, etc.
- « Moral » est une **catégorie** commune à ces effets : même affichage (icône sur l'unité), mêmes règles de cumul, même traitement par les capacités qui les atténuent.
- **Cumul (indicatif, à régler en test) :** un même effet ne se cumule pas avec lui-même (il est rafraîchi) ; des effets différents s'additionnent, dans un **plafond global** de bonus et de malus de moral.
- **Atténuation, pas de purification *(décision D125)* :** le Moine Lumineux **atténue** les effets de moral négatifs et les malédictions (intensité et/ou durée réduites) **sans les retirer**. **Seule *Lumière sacrée* les retire *(décision D404)*** : elle retire les effets de moral négatifs des unités qu'elle soigne et leur donne une **courte immunité** (indicatif : ~5 s, visible sur elles), même dans l'*Aura de terreur* ; ⚠️ **à valider en test** *(nuance de l'utilisateur)*. Le sol maudit (*Sol profané*, D115) ne se purifie pas.
- **Précisions D704 à D709** (dossier `MoraleInProgress.md`) : trois leviers en % (dégâts infligés, dégâts reçus, cadence), un plafond par levier pour les bonus et un pour les malus ; unités militaires et héros, jamais les Paysans ; bonus au propriétaire seul, malus à tous les adversaires (Neutre compris) ; atténuation en durée (effet temporaire) ou en intensité (aura), sources additionnées plafonnées à 75 %, Moine Lumineux en aura passive de courte portée ; pastille à côté de la barre de vie et masque d'effets répliqué ; table `Effects.csv`.
- **Jamais de déroute :** le moral ne fait pas fuir les unités et ne retire pas le contrôle au joueur. La peur reste un contrôle bref, encadré par D37.
- **Technique :** catégorie d'effet (tag `Effect.Morale.*`) dans le système d'effets des unités légères (D29) ; mêmes tags pour les acteurs GAS.
- Un moral de groupe à états (Exalté / Stable / Ébranlé) reste une extension possible après le prototype, si le moral paraît trop abstrait en test.

### 7.3 Contrôle

Le contrôle doit être familier.

- **Sélection :** clic, sélection multiple, sélection par cadre, double-clic / filtres éventuels.
- **Raccourcis par défaut *(décision D30, standard AoE4)*** — tous reconfigurables par le joueur :

| Action | Raccourci |
|---|---|
| Sélectionner un groupe | `chiffre` |
| Centrer la caméra sur un groupe | `chiffre` deux fois |
| Créer un groupe vide, ou y ajouter la sélection | `MAJ + chiffre` *(D453 : `CTRL + chiffre` retiré)* |
| Retirer la sélection du groupe | `CTRL + MAJ + chiffre` |
| Bâtiments militaires | `F1` : tous ceux du joueur (appuis successifs : caméra sur le suivant) *(D313)* |
| Bâtiments économiques | `F2` : tous ceux du joueur (appuis successifs : caméra sur le suivant) *(D313)* |
| Bâtiments technologiques | `F3` : tous ceux du joueur (appuis successifs : caméra sur le suivant) *(D313)* |
| Sous-groupe suivant d'un groupe de bâtiments | `Tab` (« Tous », puis par type, chaque centre principal seul) *(D313)* |
| Sélectionner le héros | `F4` (deux fois : centrer la caméra) |
| Sélectionner les paysans inactifs | `.` |
| Sélectionner toute l'armée | `CTRL + A` |
| Ordres de commande et de construction | grille `A Z E R / Q S D F / W X C V` (AZERTY ; une touche = une case du panneau de commandes) ; ordres des unités **Q** attaque-déplacement, **S** arrêt, **V** maintien ; construction du Paysan en deux touches : **A Z E R** choisissent le palier, puis une touche le bâtiment (Maison `A` `A`, Caserne `A` `Q`) *(D340)* |
| Capacités du héros | ligne dédiée de la grille |
| Défier en duel | touche dédiée dans la grille du héros |
- **Ordres :** déplacement, attaque, patrouille, maintien de position, suivre, focus, capacités.

Le joueur doit pouvoir contrôler plusieurs fronts.

## Décisions

**D643** (E-monk-soigner OK + E-monk-voeu OK, précise D634) : la commande « soigner » (clic droit d'un Moine sélectionné sur un allié blessé) fait marcher le Moine **seulement jusqu'à la portée de soin (8 m)**, jamais au contact ; il suit sa cible jusqu'à la portée si elle s'éloigne ; tout autre ordre du joueur annule le soin ; le Vœu de pauvreté fait coûter le Moine 20 % de moins (80 nourriture + 80 or).

**D672** (CV-Q1 à CV-Q5, § 7.1, § 7.3 et § 15, précise D128, D345 et D428, réponses de l'utilisateur du 2026-11-04) : **cavalerie du prototype.** (1) **Le Cavalier léger a une charge** (CV-Q1 = B, contre la recommandation « sans charge ») : la deuxième attaque à déclencheur de D345 point 6 (premier coup après X cases de course, X propre à l'unité, temps de recharge de la charge propre à l'unité) est donc à écrire pour le prototype, pas seulement pour le Cavalier lourd ; le marais l'empêche (§ 9). (2) **Le cheval est un placeholder** (CV-Q2 = A) : volume de cheval ou Mannequin agrandi, assumé, pour tester les contres ; le vrai modèle et ses animations viennent plus tard (méthode des dix échantillons). (3) **Les stats du Cavalier léger se valident en bloc** (CV-Q3) : la proposition de `CavalryInProgress.md`, retouchée à l'essai, sans choix une par une. (4) **L'IA produit de la cavalerie à tous les niveaux** (CV-Q4 : Facile, Normal, Difficile, Évolutive ; la quantité dépend du niveau). (5) **L'Écurie porte la couleur du joueur par des bannières** (CV-Q5, comme le Forum, D666). Le Cavalier lourd reste hors prototype (palier 2, D428).

**D704** (MQ-1 et MQ-2, § 7.2, précise D74, réponses de l'utilisateur du 2026-11-04) : **leviers et plafonds du moral.** Un effet de moral agit sur **trois leviers en pourcentage** : dégâts infligés, dégâts reçus, cadence d'attaque ; la vitesse de marche reste hors moral (la règle du cri, D581, reste à part). **Un plafond par levier, bonus et malus séparés** (départ : 50 % sur les dégâts reçus, valeur existante ; ±30 % sur les dégâts infligés et la cadence, à régler en test). Écartés : la vitesse comme levier de moral, deux leviers seulement, un plafond net par levier, un plafond global tous leviers confondus.

> Note de lecture (découpage des docs, D704) : plafond du bonus de dégâts infligés passé à 40 % (D771, D791), malus à 30 % ; D704 remplace le plafond global du § 7.2.

**D705** (MQ-3 et MQ-14, § 7.2, précise D74 et D115, réponses de l'utilisateur du 2026-11-04) : **cibles et camps.** Les effets de moral touchent les **unités militaires et les héros, jamais les Paysans** ; **un bonus va au propriétaire seul** (comme l'aura et le cri, pas aux alliés de la Diplomatie) ; **un malus touche tous les adversaires, le Neutre de camp compris** (D401). Écartés : héros jamais touché par un malus, Paysans compris, bonus aux alliés mutuels, malus aux joueurs adversaires seulement.

**D706** (MQ-4, MQ-10 et MQ-13, § 7.2 et § 13.2, précise D125, D108 et D404, réponses de l'utilisateur du 2026-11-04) : **atténuation.** L'atténuation réduit la **durée** d'un effet temporaire et l'**intensité** d'un effet d'aura, dans la même fraction (la moitié pour *Discipline de l'Aube*) ; plusieurs sources **s'additionnent, plafonnées à 75 %** (jamais 100 % : seule *Lumière sacrée* retire, D404). Le **Moine Lumineux atténue par une aura passive de courte portée** (départ 6 m, à régler, sans commande ; plusieurs Moines ne s'ajoutent pas). Écartés : intensité seule, durée seule (les auras non atténuées), source la plus forte seule, produit des fractions, atténuation sur les unités soignées seulement, atténuation par le *Sceau de lumière* actif.

**D707** (MQ-5 et MQ-6, § 7.2 et § 16.5, précise D74 et D29, réponses de l'utilisateur du 2026-11-04) : **affichage et réseau.** Une **pastille** (verte pour un bonus, rouge pour un malus) à côté de la barre de vie, là où elle s'affiche déjà, et la liste des effets par nom avec leur durée au bloc de sélection ; pas d'icône sur la foule non sélectionnée. Un **masque d'effets compact par unité** dans l'état réseau, pour toute unité visible (le brouillard filtre). Écartés : icône sur chaque unité toujours, teinte seule, masque pour ses unités seulement.

**D708** (MQ-7, MQ-8 et MQ-12, § 7.2, précise D74, réponses de l'utilisateur du 2026-11-04) : **migration, périmètre, données.** L'**aura, le cri et la bannière de l'Aube migrent** dans le système général, comportement identique (les Paysans ne sont plus couverts, D705). Le dossier `MoraleInProgress.md` couvre le moteur, la migration, les effets du duel, *Lumière sacrée* (retrait et immunité) et l'atténuation du Moine Lumineux ; les effets des autres factions s'ajoutent en données dans leur dossier. Les effets sont définis par une **table `Effects.csv`** et une règle pure en script avec copie C++ et test d'accord. Écartés : laisser l'existant, migrer après le prototype, mécanisme seul, tout y compris l'*Aura de terreur*, constantes en C++, déclaration en script.

> Note de lecture (découpage des docs, D708) : en partie remplacée : le C++ est la seule source (D866 Q1, plus de copie en script ni de test d'accord) ; l'aura vient des héros de l'Aube seulement (D880).

**D709** (MQ-9 et MQ-11, § 7.2 et § 10.5, précise D15, D16, D35 et D421, réponses de l'utilisateur du 2026-11-04) : **IA et duel.** L'IA **subit et applique les effets sans les lire** (la lecture du moral viendra après le prototype). Au duel, *Triomphe*, *Démoralisé* et *Hésitation* vont aux **unités et héros du camp (hors Paysans) dans un rayon autour du lieu du duel** (départ 12 m, à régler), au moment de sa fin ; *Hésitation* autour du héros qui refuse ; une unité qui arrive ensuite ne reçoit rien. Écartés : IA qui utilise *Lumière sacrée* selon le moral, IA qui lit le moral à tous les niveaux, toute l'armée du camp, une zone qui reste sur place.

**D712** (PQ-3, PQ-4 et PQ-13, § 6.1 et § 7.2, précise D23, D38 et D345, réponses de l'utilisateur du 2026-11-04) : **Trébuchet et Canon.** (1) Le **Trébuchet** a deux états, **démonté** (il marche, ne tire pas) et **monté** (il tire, ne marche pas) ; le montage est **automatique sur les ordres** (attaque hors portée : il avance, se monte, tire ; déplacement : il se démonte) **et** un **bouton manuel Monter / Démonter** permet de préparer une batterie ; pendant le changement d'état il ne fait rien et reste vulnérable ; *Contrepoids* réduit ces délais. (2) Le Trébuchet ne vise que les **bâtiments**, avec une **portée minimale** (règle nouvelle : aucune n'existe aujourd'hui). (3) Le **Canon** vise **bâtiments et unités**, courte portée, petite zone, **sans portée minimale** ; ses tirs sur les unités sont de **type Siège, comme le Mangonneau** (un héros reçoit les dégâts pleins ; type exact du Mangonneau à relire à l'étape). Écartés : montage sans bouton, absence de montage, Trébuchet et Canon sur bâtiments et unités, bâtiments seuls pour les deux, Canon de type Distance.

**D713** (PQ-5, § 7.2, précise D58 et D345, réponse de l'utilisateur du 2026-11-04) : **l'Arquebusier ignore une part de l'armure.** Une colonne de **pénétration en pourcentage** : l'armure plate de la cible est réduite de X % avant la soustraction (départ 50 %, à régler) ; catégories d'armure **Distance et Infanterie à poudre** (la catégorie existe déjà, aucune unité ne la porte encore ; le § 7.1 qui disait « Distance » seule est corrigé). Écartés : points d'armure ignorés, aucune règle de pénétration.

**D735** (Palier 3 G5, § 11 et § 9.6, réponse de l'utilisateur du 2026-11-05 soir) : **le Trébuchet se monte en 8 s, se démonte en 5 s, portée minimale 12 m, maximale 50 m ; Contrepoids raccourcit les deux délais de 25 % ; un ordre de marche donné pendant le montage annule le montage** (l'engin redevient démonté tout de suite). Écartés : l'ordre attend la fin du montage. Valeurs : `HOLDeploy::Proposed*`. Dossier : `Palier3InProgress.md`.

> Note de lecture (découpage des docs, D735) : en partie remplacée : durées 8 s et 5 s, voir D869 et la ligne « À VÉRIFIER » ; portées, Contrepoids -25 % et annulation du montage restent.

**D753** (§ 7.2 et § 11.1, Palier 3 G3, précise D713, réponse de l'utilisateur du 2026-11-09 à `Q-arquebusier-valeurs` Q1) : **les chiffres de l'Arquebusier : option A avec attaque 40 (au lieu de 30).** 70 PV, vitesse 720, **attaque 40**, intervalle 4,0 s, portée 1500 (plus courte que l'Archer et l'Arbalétrier), coût 60 N + 80 O, 25 s, population 1, **pénétration d'armure 50 %** ; catégories Distance + Infanterie à poudre, Champ de tir, palier 3. Gros coup rare, fragile, cher en or : fait pour finir un Lourd, pas pour tenir une ligne. Écartés : B (24 / 3,5 s, portée 1700, 60 N + 60 O, pénétration 40 %), C (90 PV, attaque 40, 5,0 s, 70 N + 100 O, pénétration 60 %). Ligne `Arquebusier` de `Tools\Data\UnitTypes.csv` (régénérée par `make_unit_types.py`) ; à régler à l'essai.

**D754** (§ 7.2, Palier 3 G2, précise D713, réponse du 2026-11-09 à `Q-arquebusier-valeurs` Q2) : **option B : la pénétration d'armure ne compte pas contre un bâtiment.** Elle ne vaut que contre les unités ; le coup contre un bâtiment (`GetBuildingDamage`, armure de tir 40) ignore la colonne de pénétration, derrière une constante dans `HOLConstructionRules.cpp`. Le siège reste le rôle du Bélier, du Trébuchet et du Canon. Écartée : A (50 % de l'armure de tir 40 ignorés, la poudre utile contre les murs).

**D771** (§ 7.2 et § 13.3, plafond du moral et rage nécrotique, précise D704 et D760, 2026-11-12, réponse du 2026-11-11 à `Q-legions-rage-cap`, comme recommandé) : **option A : le plafond des bonus de dégâts portés passe de 30 à 40 %** (une constante de `HOLMoraleRules.as`), pour que la rage vaille vraiment +40 % ; un Guerrier enragé sous Triomphe reste à 40 %. Cadence (30 %) et dégâts reçus (50 %) inchangés. Écartés : B (rage à +30 %), C (rage hors du moral). Dossier : `LegionsInProgress.md`.

**D777** (§ 7.2 et § 15, Palier 3 G6 d, bouton du Trébuchet, précise D712, 2026-11-12, réponse du 2026-11-11 à `Q-palier3-deploy-button`, comme recommandé) : **Q1 = A : la case « Monter / Démonter » est D** (cellule 6 du panneau des ordres, à côté de S Arrêt), visible seulement si la sélection contient un engin qui se monte ; **Q2 = A : libellés « Monter » / « Démonter »** (EN « Deploy » / « Pack up »). Écartés : case W, case de Tenir (V), « Installer » / « Replier ». Dossier : `Palier3InProgress.md`.

**D778** (§ 7.2, Palier 3 G6, état monté / démonté, précise D712, 2026-11-12, réponse du 2026-11-11 à `Q-palier3-deploy-wiring`, comme recommandé) : **Q1 = C : le réglage `hol.Siege.Deployable` porte le fragment maintenant (0 = aucune unité ne se monte), une colonne `Deployable` de `UnitTypes.csv` viendra à G7 avec le vrai Trébuchet** ; **Q2 = A : le refus de tir hors « Monté » se décide dans `HOLCombatProcessor`** (seule source de « peut tirer »), la vitesse nulle par le processeur de déploiement. Écartés : colonne tout de suite, refus de tir par le délai de coup. Dossier : `Palier3InProgress.md`.

**D791** (§ 7.2 et § 13.3, plafond du moral, précise D771, 2026-11-12, réponse du 2026-11-12) : **« Bonus seulement » : seul le plafond du BONUS de dégâts portés monte à 40 % ; le plafond du MALUS de dégâts portés reste à 30 %**. Dossier : `LegionsInProgress.md`.

**D818** (Ordres Patrouille, Suivre et focus, § 7.3, D340, 2026-11-15, réponse à `Q-patrol-follow`) : **Q1 C** : une **seule case nouvelle**, **Patrouille sur F** ; Suivre et focus n'ont pas de case : clic droit sur un allié = Suivre, clic droit sur un ennemi = attaque = focus. **Q2 B** : Suivre un **allié** = garde du corps (reste près de lui et attaque les ennemis à portée : escorte du héros ou d'un convoi) ; Suivre un **ennemi** = l'attaquer (identique à Attaque) ; focus = toute la sélection attaque UNE cible jusqu'à sa mort. La règle pure de patrouille (aller-retour A/B, attaque-déplacement à chaque trajet, fin sur ordre manuel, `HOLPatrolRules::ArriveRadius 150`) est inchangée. Journal : `OrdersPatrolInProgress.md`.

**D855** (Mêlée, marche en bloc, modifie D815 ; 2026-11-19 ~12:05, réponse de l'utilisateur à `Retours\Q-march-files.md` : « A, passe à 2 ») : la mémoire du détour autour d'un membre du même bloc passe de 8 à **2 pas** (`hol.Units.MarchMemberDetourSteps 2`, défaut codé). Raison : avec 8, les files d'un bloc en marche s'écartaient jusqu'à 174 cm (contrôle `quick_check -Parts formation`, cas `backsteps`, seuil 60 cm, rouge dans `main` ; l'estimation « environ 25 cm » de D815 était fausse) ; mesures du 2026-11-19 : 0 = 44 cm, 1 et 2 = 58 cm, 3 = 78, 4 = 97, 6 = 136, 8 = 174 (`Docs\Rapports\SWEEP-1119.md`) ; tremblement de paire avec 2 : 0 passe sur 24 (`neutrals_trace`, comme avec 8 ; 3 sur 24 avec 0). Réserve : 2 cm de marge sur le seuil des files. Options écartées : revenir à 0, garder 8 en relevant le seuil à 180 cm, garder 8 et corriger la dérive dans le processeur de marche.

**D861** (Siège, engin qui se monte et se démonte, complète la règle du montage du Palier 3 ; 2026-11-19 ~22:55, réponse de l'utilisateur à l'essai `deploy` : BUG) : un ordre donné à un engin dans le mauvais état **n'est jamais perdu** : (a) engin **démonté** + ordre d'attaque sur une cible à portée : il **se monte puis attaque** (aujourd'hui il se déplace seulement) ; (b) engin **monté** + ordre de déplacement : il **se démonte puis part de lui-même**, sans second clic (aujourd'hui il se démonte et attend un nouvel ordre). `Palier3InProgress.md`.

**D866** (Moteur de moral, complète D704-D709 ; 2026-11-20 ~12:30, réponse à `Q-moral-valeurs` : « défaut partout ») : Q1 A, le C++ est la **seule source** du moteur (M3), `HOLMoraleRules.as` devient un habillage du pont (ses 15 tests restent) ; Q2 A, centre de l'arène (Hésitation autour du héros qui refuse) ; Q3 A, bonus **additifs** ; Q4 A, la Rage nécrotique passe par le moteur (coût en PV, recharge, arrêt à 20 PV restent à part) ; Q5 A, cadence = intervalle × 100 / (100 + bonus) en entiers. Fiche : `Docs\Archive\Retours_2026-11-20\Q-moral-valeurs.md` ; `MoraleInProgress.md`.

**D869** (Montage et démontage du Mangonneau, complète D712 et D861 ; 2026-11-20 ~13:05, réponse à `E-deploy`, BUG/REGLAGE : « le démontage est instantané, comme le montage ; ça doit prendre du temps (1-2 s à chaque fois) ») : le **montage** et le **démontage** de l'engin déployable prennent chacun **1 à 2 s** et se **voient** à l'écran (le changement d'état n'est pas instantané) ; durées réglables après essai (D345). À corriger par une séance de fonctions (cause à établir : `HOLDeployRules.h:76-77` propose 8 s de montage et 5 s de démontage, donc soit la durée de l'essai était court-circuitée, soit rien ne montre le changement). Fiche : `Docs\Archive\Retours_2026-11-20\E-deploy.md` ; `Palier3InProgress.md` (G6).

**D871** (Montage et démontage du Mangonneau, affichage, complète D869 ; 2026-11-20 ~15:5x, réponse à `Q-deploy-visible`, par l'interface de choix) : « A et B puis C en plus » : **maintenant** le texte « Montage... » / « Démontage... » dans la case D (grisée) **et** la barre de progression au-dessus de l'engin (ElapsedMs / durée, lue dans le fragment, visible de tous les joueurs) ; **ensuite**, quand l'asset d'animation existera, l'animation du modèle (pliage / dépliage). Fiche : `Docs\Archive\Retours_2026-11-20\Q-deploy-visible.md` ; `Palier3InProgress.md` (G6).

**D877** (Engins de siège montables, ordre sur une cible et montage automatique, complète D712, D861 et D869 ; 2026-11-21 ~10:57, réponse à `E-deploy`, BUG, précision de l'utilisateur à 10:58 par l'interface de choix) : un engin de siège monté / démonté (tous les engins montables, pas le Mangonneau seul : **une seule règle du contrôleur de déploiement**) obéit à deux règles. **(1)** Un **clic sur une cible alors que l'engin est démonté** n'est pas un ordre de déplacement : l'engin **se met à portée** s'il ne l'est pas, **se monte** s'il ne l'est pas, puis **tire**. **(2)** À la **fin d'un ordre de déplacement**, l'engin **se monte automatiquement**. Bug constaté à l'essai : l'engin démonté marche vers la cible comme pour un déplacement. Correction : une ligne `[ ]` en tête de la section Elrond de `Auto_Journey_File.md`, test rouge du contrôleur de déploiement d'abord, faite à la prochaine séance. Fiche : `Retours\E-deploy.md` ; journal : `Palier3InProgress.md`.

**D882** (Engins de siège montables, Stop pendant la marche, complète D712 et D877 ; 2026-11-22, réponse à `Q-deploy-stop`, par l'interface de choix) : **B** : un **Stop** annule la marche et l'engin **reste démonté** ; il se monte par le bouton (D), une attaque ou la fin normale d'un déplacement (D877, inchangé). À changer : le Stop remet `bMarching` à 0 (`UHOLUnitOrderProcessor::ApplyQueuedOrders`) ; A était le comportement de fait. Écartés : A se monte sur place ; C se monte si un ennemi est à portée. Fiche : `Docs\Archive\Retours_2026-11-22\Q-deploy-stop.md`.

**D885** (Suivre, unités à soi, précise D818 ; 2026-11-22 ~22:05, réponse à `Q-follow-own-units`, dans la conversation : « comme recommandé ») : **B** : seules les unités d'un **coéquipier** peuvent être suivies ; un clic droit sur le corps d'une unité à soi reste un **déplacement** (`hol.Follow.OwnUnits` 0, défaut déjà codé, e3ee5ad). Soigner, l'attaque et le clic au sol ne changent pas. B **confirmé** par l'utilisateur (2026-11-22 soir) : l'« escorte du héros » de D818 ne vaut que pour un coéquipier. Écartés : A toute unité à soi ; C touche modificatrice. Fiche : `Docs\Archive\Retours_2026-11-22\Q-follow-own-units.md`.

**D895** (Suivre, suivi mutuel A suit B et B suit A, précise D818 et D885, cohérent avec D30 / D340 ; 2026-11-23 ~12:05, réponse à `Q-suivi-mutuel`, par l'interface de choix) : **C** : **le dernier ordre donné gagne** : donner « suivre B » à A annule le suivi de B sur A (le joueur voit B s'arrêter de suivre). Derrière `hol.Follow.MutualCancels` si besoin. Journal `OrdersPatrolInProgress.md`, ligne de file de Glorfindel (REVUE-1122 mineur 12).

**D903** (Moral, pas d'estompe d'un effet, précise D125 et D706 ; 2026-11-23 18:1x, réponse à `Q-moral-attenuation`, par l'interface de choix) : **A, pas d'estompe** : un effet de moral (Triomphe, Démoralisé, Hésitation, cri) vaut sa pleine force jusqu'à la dernière seconde, puis disparaît d'un coup ; seule l'atténuation venant d'une SOURCE (le Moine Lumineux, jusqu'à 75 %) change la force ou la durée. Effet en jeu : la pastille dit la vérité jusqu'au bout, les valeurs du GDD (-10, +10) sont celles lues à l'écran. C'est la recommandation et le défaut codé : aucun travail neuf. Journal `MoraleInProgress.md`.

**D916** (Moral, durée restante d'un effet côté client, précise le masque d'effets répliqué de S2-d ; Q-moral-duree-client = B, 2026-11-25 13:0x) : le client reçoit les **secondes de l'effet temporaire le plus long** (1 octet, 255 max, derrière le masque seulement : +8 bits sous effet, +0 sinon) ; la pastille décompte cet effet, les autres effets d'une même unité n'ont pas leur propre décompte ; la valeur n'entre pas dans `IsSameAction`. **Déjà le défaut codé** (GALADRIEL-1125md, branche morale-r1-1125m, `bEffectSecondsOnWire`, dans main b792910) : aucun travail neuf ; l'immunité en 1 bit (option C) n'est pas codée.

**D939** (Engins de siège montables, démontage pendant un ordre, complète D877 et D882 ; essai `deploy` joué par l'utilisateur = BUG, 2026-11-28 21:1x, main 7ab5ebc) : constat de l'utilisateur : « quand tu démontes alors que tu as une cible, il va se rendre à cette cible en déplacement au lieu de clear l'ancien ordre ». **Règle : démonter (bouton / touche D) efface l'ordre en cours** (attaque d'une cible comme déplacement) ; l'engin démonté **reste sur place**, sans ordre, comme après un Stop (D882) ; il repart seulement sur un nouvel ordre du joueur (D877 inchangé : clic sur une cible = se met à portée, se monte, tire). Une seule règle du contrôleur de déploiement, pour tous les engins montables. Correction : ligne `[ ]` en tête de `Auto_Journey_File.md` (test rouge d'abord : monté avec une cible, D, l'engin ne bouge plus et n'a plus d'ordre). Fiche : `Retours\E-deploy.md` ; journal : `Palier3InProgress.md`. Les autres parties de l'essai (montage, démontage, marche puis montage, clic sur la Maison, cible lointaine `deploy_far_*`) n'ont pas reçu de remarque.

**D641** (Q-sanity-boucles = A, précise D636 et D632) : un soldat sans place libre autour de sa cible **attend derrière la ligne (ou la longe d'un seul côté sans revenir sur ses pas)** au lieu de la contourner en boucle ; les contournements par l'arrière acceptés (D632) ne changent pas.

**D631** (confirme et précise D625) : armure distance **60** pour le Bélier et le Mangonneau, à plat avec minimum 1 : Archers et Arbalétriers font 1 dégât aux engins, voulu.

**D632** (L114) : le contournement des soldats bloqués derrière la ligne est gardé (plafond 600 cm, seulement s'il y a un ennemi libre au bout) et l'audit de mouvement le tolère.

> Note de lecture (découpage des docs, D632) : précisée par D641 pour un soldat sans place libre.

**D634** : Chapelle (200 bois, 3 x 3 cases, 30 s, 1 500 PV) et Moine (100 nourriture + 100 or, 80 PV, soigne 5 PV/s un allié à la fois, 8 m) aux valeurs « AoE4 » ; icônes des technologies : noms seuls tant qu'il n'y a pas d'art.

**D636** (Q-sanity-motion = A) : les petites boucles de 25 cm au front de la mêlée et l'à-coup de 7 cm en marche de groupe se corrigent dans le jeu (recherche de place du combat contre séparation des corps ; glissement vers la file), l'audit de mouvement n'est pas abaissé ; l'essai `neutrals` n'est donné qu'une fois l'audit vert 3 fois sur 3.

> Note de lecture (découpage des docs, D636) : précisée par D641.

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D735, D869) : D735 donne au Trébuchet 8 s de montage et 5 s de démontage ; D869, plus récente, dit 1 à 2 s chacun, mais son titre parle du Mangonneau, alors que D712 et le § 6.1 ne font monter et démonter que le Trébuchet. Vérifié : HOLDeployRules.h:75-77 applique D869 au profil du Trébuchet (1,5 s et 1 s), et le Mangonneau ne se déploie que comme remplaçant d'essai (hol.Siege.Deployable, 0 par défaut). À trancher : 1 à 2 s vaut-il pour le vrai Trébuchet, et le Mangonneau se monte-t-il en jeu ? Non vérifié : la fiche E-deploy et le comportement à l'écran.

- À VÉRIFIER (découpage des docs, rien changé ; D778, D869, D877) : Mangonneau montable ou simple porteur d'essai : le § 6.1 et D712 ne montent que le Trébuchet, et D778 laisse hol.Siege.Deployable à 0 (aucune unité ne se monte ; HOLDeployProcessor.cpp dit que le Mangonneau remplace l'engin pour l'essai), alors que D869 et D877 parlent du Mangonneau comme d'un engin montable : aucun texte ne dit s'il le sera dans le vrai jeu. Vérifié : décisions, valeur par défaut du réglage, absence de colonne Deployable dans UnitTypes.csv.

### Notes de la file

- (Arwen, 2026-11-22 DOCS-1122c) furtivité : rendu = D887 (A, sinon C) ; zone à peindre ; GetLocalPlayerSlot en réseau non vérifié
- (Glorfindel, 2026-11-22 DOCS-1122c) Suivre : 2e trajet de la cible non suivi (D818 reste près de lui), doublon de « manual order ended », waitlogs finaux de follow_* à remettre

### Historique encore ouvert

- ARWEN-1127m2 (2026-11-27 17:35-18:0x, worktree Arwen, branche deploy-far-click-1127m, C++ n1 Dev UI) : hol.Mouse.Click/Hover acceptent une FRACTION du viewport (0.5 0.5) : rouge 194e680 VU 17:50 (deploy_far, timeout etape 22, clic a 0,0), correctif 909f90b (HOLUIMouse.cpp ResolveTarget, build PASS 17:54), 9b80316 scenarios deploy/arwen_pick en fraction ; deploy_far, arwen_pick, deploy rejoues VERTS (-ResX/-ResY ajoutes a play.ps1, mais viewport cache reste 1280x720) ; branche NON fusionnable telle quelle (3 cherry-picks diag de 1127m1 sans ligne Agent) ; rapport Docs\Rapports\ARWEN-1127m2.md

### Unités et héros

- Moral : M1 et M2 dans main ; suite dans les tâches S2 de `SocleDesFactions.md`, M3 à M11 à comparer au journal archivé ; chiffres (plafonds, intensités, rayons) à régler à chaque étape
- Cavalerie : C1 dans main ; C2 (charge D345, LOCTEXT, forêt) à vérifier, charge non trouvée dans le code de combat ; bannières de l'Écurie avec le chantier visuel

### Siège *(GDD § 6.1, `SiegeInProgress.md`)*

- S0-S8 dans `main` (Bélier, Mangonneau, Atelier de siège, IA Difficile) ; reste `aiduel` non relancé, escorte étirée de la vague (observation), icônes ; Trébuchet / Canon / conversion après le prototype

### Retours d'essai

- Mêlée, `melee-stuck-attack` : corrigé, validé par l'utilisateur et fusionné (6a958c4) ; à trancher : `melee_stuck_gaps.py` doit-il tolérer l'attente légitime de la seconde ligne ? ; les résidus sont en tâche

## Tâches

- [ ] {prio:27 wt:libre} (C++, lot, `order-slot-1455@2284fcd`, NON dans main) UE_LOG Order.Slot + verbe `waitnear` (HOLWaitNearTests.cpp) ; rouge 2f7538b NON VU ; débloque wallslots-1520 (`wall_fine_block_slots`, non rejouable avant). **CLOTURE-1130 : COMPILÉ dans Glorfindel (wallslots-1520 le contient ; PASS, 34 s, 17:48) ; tests NON lancés, rouge 2f7538b toujours NON VU.**
  - GLORFINDEL-1106 / 1139 (2026-12-01, BILAN-1220) : wallslots-1520@970b22e, tests 2607/2608 : HeroesOfLiberty.Dev.Scenario.WaitNearHoldsWithoutUnit rouge (3e assertion, HOLWaitNearTests.cpp, no waitkey is waiting ; piste non verifiee : HOLTestHooks::PressContinueKey() en debut de test, lot C++) ; avec hol.Wall.SmoothDiagonal=1 : wall_fine_diagonal VERT (crossed=0, pose par cheat), wall_fine_block Sanity OK (Paysan #14 a 441 cm, cause non prouvee) ; wall_diag_smooth_cross a rejouer pour le yaw 45 reel.
- [ ] {prio:51 wt:libre} (C++, CLOTURE-1329) appelant du Piegeur : FAIT cote script par SAURON-1435b (e2ac834 : TryPlace / ActiveCount, ligne Trapper) ; RESTE le lot C++ : uasset regenere + cle HOLGameNames, RPC de pose + fragment/tag Mass, UHOLTrapProcessor Step/Resolve (plan : Docs\Rapports\SAURON-1435b.md), detection par eclaireurs ; et TradeOnce du marche noir (ARWEN-1329b : UHOLMarketBoardScript::TradeOnce / FHOLMarketBridgeSettings sans faction du joueur : ajouter la faction au pont puis appeler HOLMarket::FeePercentFor) ; valeurs a faire choisir (Placeholders.txt)
- [ ] {prio:129 wt:Arwen} (C++, D824 Q-stealth Q1 = A, Q3 = B) furtivite : distance 800 cm (defaut) ; aspect = bosquet d'arbres bas + contour discret au sol au survol ou quand une unite du joueur y entre, ses unites a demi transparentes ; branchement vue par camp ; `StealthInProgress.md` (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
 - [ ] (C++, Arwen, D824) filtre reseau furtivite : UHOLFogNetSubsystem (D518/D526) appelle HOLStealth::IsVisibleToCamp avec UHOLVisionSubsystem::GetCampUnitPositions (liaison faite en ARWEN-1121sc) pour ne pas envoyer au client les unites cachees ; test rouge d'abord ; apres le build de la liaison.
- [ ] {prio:131 wt:Arwen} (Arwen, 2026-11-21 soir) dessiner l opacite de furtivite : HOLInterpolatedInstancesProcessor ~l.582 (ecrire l opacite par instance) + entree d opacite du materiau M_UnitPlayerColor ; sans cela la furtivite par camp ne change rien a l ecran | D887 (2026-11-22) : A = Masked + tramage dans les 3 materiaux M_UnitPlayerColor* (editeur), mesure avant / apres a 2000 unites (machine calme) ; sinon C = teinte
- [ ] {prio:142 wt:Celeborn} (C++, lot, CELEBORN-1139 2026-12-01) `melee_stuck`, résidu #2 REPRODUIT (2 FAIL sur 7 passes ; la tâche suivante dit encore « non reproduit ») : `SlideAlongFriends` inverse la marche après un changement de cible (`HOLSimulationProcessors.cpp:463 / 972 / 1433`) ; test rouge d'abord ; passes 8 à 16 à jouer ; `melee_stuck_8`, `_8_cs0`, `_alloff`, `_nofix` et `_off` : waitlog périmé « attack-move to »
- [ ] {prio:143 wt:Celeborn} (C++) [2026-11-14 11:3x CELEBORN-1114c : residu #2 NON REPRODUIT (melee_stuck x16 = 8/16, 0 FAIL #2, 0 orbite) ; #3 deterministe et #11 revenus, 8/16 contre 15/16 le 11-11 ; RearSlideMaxTurn sans cas ; 12:2x CELEBORN-1114d : PAS de regression, variance : issue fixee par le pas de simulation de l'ordre (Arwen 4/16, ancien binaire 11/16, memes echecs au cm au meme pas)] D641 : soldats qui tournent en cercle en mêlée (playtest_hero_army, neutrals, diplomacy_qground) ; rejouer sur main fusionné ; mêmes causes que les lignes ci-dessus. 2026-11-11 : RearTurnLimit écarté, résidu #2 de melee_stuck non diagnostiqué (SlideAlongFriends). (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [x] {prio:144 wt:Celeborn} (C++) Mouvement de groupe à la vitesse du plus lent (D617) : audit group_march instable (3 Paysans de l'IA, shakes) ; eeaab39 partiel ; `DuelInProgress.md`. (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque) ; PÉRIMÉE : `group_march` 10/10 vert le 2026-12-01 (Docs\Rapports\CELEBORN-1106.md)
- [B] {prio:145 wt:Celeborn} (sans C++) Supprimer les scénarios de repro neutrals_d3, nv1, nv2, nv3, nvpb0, nvpw1, neutrals_trace quand la mêlée est close (`-Parts net` 2 fois).
- [ ] {prio:152 wt:Elrond} BUG D877 moitié A TOUJOURS EN ÉCHEC en jeu (RECETTE-1121se, main 1276d54) : engin démonté + clic sur cible lointaine = il marche mais ne se monte pas et ne tire pas (aucune ligne « Deploy: ») ; cc7c56e/ef6cbf2 ne couvrent que la marche coupée ; ajouter au scénario deploy une assertion et un point .look pour le cas lointain (deploy_far_*), puis diagnostic. Moitié B (montage auto en fin de déplacement) PASS au journal. Détail : Docs\Rapports\RECETTE-1121se.md | DOCS-1122c : 90ff8d3, d578f88, 57082ea (scénario deploy) DANS integ-50 ; RECETTE-1122a : LOGIQUE SEULEMENT (geste interne), journal = phase 0 -> 1 11,55 s après l'ordre lointain puis coups, far_end DOUTEUX (aucun PNG d'un coup sur la 2e Maison) ; E-deploy reste PAS PRÊT ; ligne non cochée
  - [ ] (C++, D882, réponse 2026-11-22) Stop pendant la marche : l'engin RESTE démonté : ELROND-1122e 824693a tests écrits (non compilés), aucun correctif (ApplyCombatOrder:3200 remet déjà bMarching = 0) ; si le test passe, ligne périmée ; Palier3InProgress.md | DOCS-1122c : [x] retiré, 824693a (et mutation 8c1e094, branche mut-d882) PAS dans integ-50 (merge-base), non compilé, tests non lancés ; à cocher après intégration + tests verts
  - ELROND-1122h 17:5x : FAIT NON COMPILE (integ-25 70f77dd bouchon + 0c8d5eb vrai) : hol.Select.RightClickGround X Y (HOLPlayerController.cpp, ScriptRightClickAt : HandleOrder puis HandleOrderCompleted) ; rouge = scenario 'waitlog Scripted right click' (pas de test C++ sans viewport) ; reste : build, puis basculer deploy et order_lines_blocks. Rapport Docs\Rapports\ELROND-1122h.md
  - ELROND-1122i 18:0x : FAIT (integ-25, sans C++) : deploy.txt et order_lines_blocks.txt en hol.Select.RightClickGround, preflight PASS x2, PNG vus, clics reels sur leur cible ; E-deploy PAS PRET / GESTE interne, E-order_lines_blocks GESTE reel. Rapport Docs\Rapports\ELROND-1122i.md
  - ELROND-1121c 11:0x : F8 donnees FAIT sans C++ (integ-25 84add13 test script rouge + 482e26b ligne TowerWood en fin de BuildingTypes.csv + uasset regenere), NON LANCE ; debloque F7 4c/4d (AI garnison, script) ; reste lot C++ F8 (tir) ; Q-towerwood.md
- [~] {prio:175 wt:Elrond} (sans C++, suite E4b, ELROND-1124sa) `E-deploy` : ARWEN-1329a (scenarios-real-1329) : selection de l engin au vrai glisser de boite (hol.Mouse.Drag) et lecture des PV de la Maison au vrai clic (hol.Mouse.Click) ; test rouge 2173c57 VU 14:09 (3 lignes internes) puis 330e062 ; preflight PASS 91 s, PNG vus ; reste interne : camera (hol.Camera.FocusNear) et mise en place ; fiche E-deploy a mettre a jour par la recette 16:30
- [ ] {prio:179 wt:Faramir} (C++ de HUD existant, D886, Q-heal-mark-couche-2 = A) tracer le « + / ++ » de soin dans `AHOLGameHUD::DrawHUD` au lieu de `DrawDebugString` (HOLHealEffectSubsystem.cpp:41, HOLGameHUD.cpp:215-261) ; rouge d'abord ; puis retirer le contournement de Tools\Scenarios\talents_heal.txt
  - (FARAMIR-1122a/b 2026-11-22) D881 : scenario talents_heal_nocheat 0e328e9 (PNG sans contournement) ; mesure 1122b : le ++ garde sa couleur exacte (255,215,60) = defaut de COUCHE (DrawDebugString -> SDebugCanvas au-dessus de l'interface), pas de translucidite : fond opaque inutile ; question Retours\Q-heal-mark-couche-2.md [A REPONDRE] ; ligne laissee [ ].
- [ ] {prio:213 wt:Glorfindel} (C++ pour le Gather partagé, cadence en script ; REVUE-1122 gênant 2, NON corrigé) Suivi : un Move à CHAQUE Tick et par suiveur + un `Gather` complet et un `LoadSynchronous`/`FindRow` par suiveur et par image (HOLPlayerController.cpp fin de Tick `NativeStep` ; Script/Orders/HOLFollowBridge.as `Step` ; HOLFollowOrders.as `Step` ; Source/HeroesOfLiberty/Presentation/HOLUnitScriptLibrary.cpp:34-62 `GetEnemiesNear`, `GetAttackRange`) ; coût non mesuré (follow_crowd) ; correctif : 4 à 5 Hz, Move seulement si la cible a bougé de plus de FollowDistance, un Gather par pas
- [ ] {prio:214 wt:Glorfindel} (C++ ; REVUE-1122 genant 3 : 2e2e0d5 dans integ-53 5a920a1 = 8 appels NativeManualOrder, AUCUN test rouge ; RECETTE-1122e : la recolte arrete le suivi mais ce chemin passait deja par OrderAt, donc 2e2e0d5 NON PROUVE seul ; reste : preuve par un ordre qui ne passe pas par OrderAt (construction par bouton) ; main NON avance) Suivi : les ordres hors des cinq `Request*` accrochés ne mettent pas fin au suivi (HOLPlayerController.cpp : RequestGatherUnits :3202, RequestBuildUnits :3479, RequestPlaceBuilding :3403, RequestDropOffUnits :3497, RequestGarrisonUnits :3514, RequestAttackBuilding :4815, ToggleDeploy :3047, capacités de héros ; HOLFollowRules.as) : un ordre de construction par bouton est écrasé par le Move du suivi ; correctif : `NativeManualOrder` à un point commun de la porte du sous-système de commandes
- [ ] {prio:215 wt:Glorfindel} (C++ ; REVUE-1122 gênant 4, SUPPOSÉ, à vérifier en réseau, NON corrigé) Suivi sur un client réseau : Script/Orders/HOLFollowBridge.as `Step` pose Move/Attack dans le sous-système de commandes LOCAL, sans RPC (HOLCommandScriptLibrary.cpp:64-66, 139-146 ; les autres ordres passent par `HOLRpcScriptRoute_Haldir1117n::Route*`) ; l'exécution de la file côté client n'a pas été lue ; à confirmer par une partie à deux machines (solo et hôte en écoute fonctionnent)
- [ ] {prio:216 wt:Glorfindel} (C++ ; REVUE-1122 gênant 5, NON corrigé) Soin : clic droit sur une unité de la sélection avec un Moine dans la sélection devient un ordre de soin (HOLPlayerController.cpp:~1497-1508 : `FindAllyAt(ViewportFraction, TConstArrayView<uint32>())` n'exclut pas la sélection, `bSkipOwn` faux ; même branche prioritaire sur dépôt, garnison, Suivi) ; correctif : sélection en `Excluded` pour le soin, trancher l'ordre Soin / Suivi
- [ ] {prio:217 wt:Glorfindel} (C++ pour 6 à 9, sans C++ pour 10 à 12 ; REVUE-1122 mineurs, NON corrigés) 6 HOLFollowBridge.cpp:10-27 `FindScriptClass` relance `TObjectIterator<UClass>` à chaque appel sans classe script ; 7 Maj + clic droit : `OrderAt` ignore `bShift` pour le suivi ; 8 `PickFollowAt` avec hol.Follow.OwnUnits 0 saute l'unité à soi et prend le coéquipier derrière ; 9 HOLUnitScriptLibrary.cpp:44-60 `GetEnemiesNear` sans filtre de vision (supposé) ; 10 commentaires périmés (HOLStealthOpacityApply.as « 20 fois par seconde », HOLFollowOrders.as « NOT COMPILED », HOLTopBar.as) ; 11 CORRIGE ARWEN-1123e (4665852, rouge bca056d) ; 12 EN QUESTION Retours\Q-suivi-mutuel.md (design, non corrige) ; (ancien texte) 11 HOLGameScreenScript.as `SetBannerRect` à chaque Refresh ; 12 suivi mutuel A/B : personne n'avance
- [ ] {prio:219 wt:Glorfindel} (C++, D818 Q-patrol-follow = 1 C + 2 B) Patrouille sur la case F seule ; Suivre = clic droit sur un allie (garde du corps : attaque a portee), clic droit sur un ennemi = attaque = focus ; branchement de la ligne B5 ci-dessous ; `OrdersPatrolInProgress.md` (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
  - [ ] (C++, GLORFINDEL-1122d 2026-11-22 17:0x, cause du rouge de follow_short, ability-columns) clic droit sur un allie : HOLPlayerController::FindTargetAt (HOLPlayerController.cpp:1177-1187) appelle GatherPickCandidates avec bHostileOnly=true (:1184, filtre :1100) : UnderId vaut 0 pour un allie ou un Paysan a soi, donc les branches Soigner (:1440-1445) et Suivre (:1459-1461, NativeRightClickOnUnit :1465) exigent !AreHostile sur un id qui ne peut etre que hostile : jamais atteintes (le pont n'est jamais appele). A faire dans le lot C++ : un FindAllyAt (ou FindTargetAt avec bHostileOnly=false pour ces deux branches) ; puis rejouer follow_short (positions absolues deja en place, 4 hommes a (-14800,2500), Paysan a (-14800,4500), clic a 14 cm). Rapport Docs\Rapports\GLORFINDEL-1122d.md
    - [ ] (C++, GLORFINDEL-1122g 2026-11-22 17:2x, ability-columns cd6b099 test rouge + e3ee5ad, NON COMPILE) cvar hol.Follow.OwnUnits (defaut 0) : build du lot C++ puis quick_check -Parts tests (HeroesOfLiberty.Movement.FollowOwnUnits rouge puis vert) et rejouer follow_short (cvar 1) / follow_crowd (cvar 0) ; valeur a changer selon Retours\Q-follow-own-units.md. Rapport Docs\Rapports\GLORFINDEL-1122g.md | DOCS-1122c : cd6b099, e3ee5ad PAS dans integ-50 ; Q-follow-own-units [À RÉPONDRE] | D885 (2026-11-22) : B = défaut 0 gardé, rien à changer ; e3ee5ad DANS main 96cff65
     - [ ] (GLORFINDEL-1122h 2026-11-22 17:32, ability-columns e3ee5ad, scenarios seuls) rejeu follow_short / follow_crowd sur le build 17:25 : suivi vu, deplacement garde (cvar 0), soin par clic prouve ; reste : cas unite non blessee (spawn APRES hol.Cheat.Wound). Rapport Docs\Rapports\GLORFINDEL-1122h.md | DOCS-1122c : [x] retiré, e3ee5ad PAS dans integ-50 (ability-columns, integ-51 en cours) ; rejeu vu dans le worktree Glorfindel seulement
      - FAIT (GLORFINDEL-1128d 2026-11-28 11:08, ai-gather-spin-1127m 97cb031, scenarios seuls) : preflight PASS et rejeu de follow_short (vrai clic droit hol.Select.RightClickGround, GESTE reel) et de follow_crowd, 10 PNG vus ; json mapSize Small, x +1590 (carte generee), pan exposure corrige. Rapport Docs\Rapports\GLORFINDEL-1128d.md
      - FAIT (GLORFINDEL-1122j 2026-11-22 17:56, ability-columns, scenarios seuls) : 2e trajet suivi, ligne unique de fin, soin d une unite saine prouves ; reste : cible morte (suivi termine sans erreur), non fait. Rapport Docs\Rapports\GLORFINDEL-1122j.md
      - FAIT (GLORFINDEL-1122k 2026-11-22 18:40, ability-columns, scenarios seuls) : follow_short.look walk2 -> second_leg, follow_crowd heal_done apres guerison de #22 ; NON REJOUE ; reste : rejeu apres 18:50 (preflight follow_short, follow_crowd) puis bascule au vrai clic apres integ-52
    - FAIT NON COMPILE (GLORFINDEL-1122e 17:0x, ability-columns) : FindAllyAt + PickAllyAt, rouge 2e8af0b, vert 6494b40 ; reste : build (lot C++), quick_check -Parts tests (HeroesOfLiberty.Movement.AllyPicking), rejouer follow_short. Rapport Docs\Rapports\GLORFINDEL-1122e.md
- [ ] {prio:231 wt:Glorfindel} (B5, GLORFINDEL-1115c 2026-11-15 10:28, sans C++) Ordres Patrouille et Suivre : regle pure de patrouille VERTE (HOLPatrolRules.as, rouge 85550d5, vert 3a636ce, tests 1272/1272, net-playtest) ; Q-patrol-follow REPONDU (1 C, 2 B : D818) ; reste (C++ apres reponse) : EHOLOrderKind::Patrol, case de grille, relance de l'attaque-deplacement a chaque trajet, fin sur ordre manuel, scenario patrol a geste reel ; puis regles Suivre et focus ; `OrdersPatrolInProgress.md`. (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:232 wt:Glorfindel} (Suivre, morceau 2, C++) ennemi à portée d'une unité : liaison HOLUnitScript::FindEnemyInRange(World, UnitId, OutEnemyId) (portée du type, HOLCombat, ennemi vivant le plus proche) ; test script rouge d'abord, appelé par HOLFollowOrders::Step (bEnemyInRange / EnemyId)
- [ ] {prio:233 wt:Glorfindel} (Suivre, morceau 3) « pas d'ordre » : lecture pour savoir si l'unité n'a aucun ordre en cours (file vide, Activity Idle), pour que Step ne reprenne pas la main sur un ordre manuel ; OnManualOrder appelé par le chemin des ordres du joueur
- [ ] {prio:234 wt:Glorfindel} (Suivre, morceau 4, C++ HOLPlayerController) clic droit sur une unité : appeler HOLFollowOrders::Begin (allié = garde du corps, ennemi = attaque) et Step à chaque pas d'ordre ; relecture seule (L20-2), un build dans le lot C++
- [ ] {prio:235 wt:Glorfindel} C++ : appelant de HOLFollowOrders::StepUnit à chaque pas de l'ordre Suivre (aucun appelant : StepBodyguard/StepUnit sans effet en jeu) + source de bPlayerOrderActive
- [ ] {prio:236 wt:Glorfindel} (Glorfindel, 2026-11-21 soir) C++ : reecrire en C++ les tests du pont de Suivre (HOLFollowBridgeTests.cpp, modele HOLSignalGroundMarkTests.cpp : clic droit allie, NativeManualOrder, Request*) ; les tests script ont ete retires d integ-47 (ad9fc7e, BlueprintOverride non appelables) : le pont de Suivre est SANS test
- [ ] {prio:237 wt:Glorfindel} (Glorfindel, 2026-11-21 soir) chantier / ferme / source : un clic droit qui ne passe pas par le bloc Own (clic sur chantier, ferme, source) ne coupe pas le suivi ; couper le suivi sur ces chemins d ordre aussi
- [ ] {prio:238 wt:Glorfindel} (Glorfindel, 2026-11-21 soir, C++) pont de Suivre : instance NewObject<UHOLFollowBridge>(Controller) au lieu du CDO (UHOLFollowBridge::Get() renvoie le CDO : 19 727 erreurs AS 'requires WorldContext' dans quick_check build, integ-47), puis reintegrer la serie ability-columns (2136ad3, 7aa7efa, 43d5866...) avec un scenario court avant l'integration (L22-5)
  - 2026-11-22 GLORFINDEL-1122a : ligne 137 (pont de Suivre instance) ECRITE sur ability-columns, NON COMPILE : 6aee2a7 bouchon GetFor + test rouge HeroesOfLiberty.Follow.BridgeIsAnInstanceOfTheController, cf625af correctif (NewObject<UHOLFollowBridge>(Controller, classe script) dans AHOLPlayerController::FollowBridge). A compiler puis lancer ce test. | DOCS-1122c : 6aee2a7, cf625af PAS dans integ-50 (ability-columns, integ-51 en cours)
- [?] {prio:302 wt:libre} Arwen n2 (ARWEN-1122c, integ-37, NON COMPILE) : liaison HOLStealthOwnUnits (7314bed rouge, 4ee4116 vert) ; reste : build, HeroesOfLiberty.Stealth.OwnUnits, chargement des .as, essai en zone Forest | DOCS-1122c : 7314bed, 4ee4116 (1122c), 7a5f4f8, e6c76c9 (1122d), 4b8d822, fd1440f (1122e : scénario stealth_zones, 2 lignes StealthOwn vues, LOGIQUE SEULEMENT) PAS dans integ-50 ; reste : intégrer, build, HeroesOfLiberty.Stealth.OwnUnits, 3 tests script non lancés
- [ ] {prio:305 wt:libre} (SAURON-0953b 2026-11-30, Piegeur) bTrapRevealed (HOLCombatFrag, ecrit par UHOLTrapProcessor) n'est lu par AUCUN code du brouillard / de la visibilite : la revelation du piege ne se voit pas encore ; ET le nom du Piegeur manque en en / ja (Content/Localization/Game/{en,ja}/Game.po, fill_po.py).

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [CavalryInProgress.md](../../../Docs/Archive/Journaux/CavalryInProgress.md).
Ancien journal (archivé tel quel) : [MoraleInProgress.md](../../../Docs/Archive/Journaux/MoraleInProgress.md).
Ancien journal (archivé tel quel) : [OrdersPatrolInProgress.md](../../../Docs/Archive/Journaux/OrdersPatrolInProgress.md).
Ancien journal (archivé tel quel) : [SiegeInProgress.md](../../../Docs/Archive/Journaux/SiegeInProgress.md).
Ancien journal (archivé tel quel) : [StealthInProgress.md](../../../Docs/Archive/Journaux/StealthInProgress.md).
Ancien journal (archivé tel quel) : [UnitStatsInProgress.md](../../../Docs/Archive/Journaux/UnitStatsInProgress.md).
