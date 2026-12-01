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
