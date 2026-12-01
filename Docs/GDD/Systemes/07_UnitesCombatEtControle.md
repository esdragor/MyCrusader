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

## Avancement

### Notes de la file

- (Arwen, 2026-11-22 DOCS-1122c) furtivité : rendu = D887 (A, sinon C) ; zone à peindre ; GetLocalPlayerSlot en réseau non vérifié
- (Glorfindel, 2026-11-22 DOCS-1122c) Suivre : 2e trajet de la cible non suivi (D818 reste près de lui), doublon de « manual order ended », waitlogs finaux de follow_* à remettre

### Historique encore ouvert

- ARWEN-1127m2 (2026-11-27 17:35-18:0x, worktree Arwen, branche deploy-far-click-1127m, C++ n1 Dev UI) : hol.Mouse.Click/Hover acceptent une FRACTION du viewport (0.5 0.5) : rouge 194e680 VU 17:50 (deploy_far, timeout etape 22, clic a 0,0), correctif 909f90b (HOLUIMouse.cpp ResolveTarget, build PASS 17:54), 9b80316 scenarios deploy/arwen_pick en fraction ; deploy_far, arwen_pick, deploy rejoues VERTS (-ResX/-ResY ajoutes a play.ps1, mais viewport cache reste 1280x720) ; branche NON fusionnable telle quelle (3 cherry-picks diag de 1127m1 sans ligne Agent) ; rapport Docs\Rapports\ARWEN-1127m2.md

### Unités et héros

- **Moral (système général d'effets, D74, D125, D404, § 7.2), 2026-11-04 : dossier COMPLET ; M1 (règle pure en script, 15 tests verts, 88f54eb) et M2 côté données et script (`Effects.csv` + `make_effects.py` + table générée, 5 tests verts, 800741b) FAITES le 2026-11-05 dans le worktree Galadriel (branche galadriel-tab, DANS main (fusionné avant les fusions groupées du 2026-11-13 soir)) ; textes en / ja de M2 FAITS le soir du 2026-11-05 (net-playtest a1f0fb7, fill_po + GatherText) ; reste de M2 : chargeur C++ ; M3 suivante (C++) ; 2 questions posées (Retours/Q-Morale-MalusCap.md, Q-Morale-DuelValues.md) ; ordre : règle pure en script (cumul, plafonds, atténuation, immunité), table `Effects.csv`, copie C++ et fragment d'effets, moteur et migration de l'aura / cri / bannière de l'Aube (comportement identique, sauf les Paysans), masque d'effets réseau, pastille à côté de la barre de vie, effets du duel enfin appliqués, retrait / immunité / atténuation (points d'entrée de *Lumière sacrée* et du Moine Lumineux), commandes de développement, visuel, clôture (M1 à M11) ; décisions numérotées D704 à D709 au GDD ; MQ-1 à MQ-14 TOUTES tranchées ; reste les chiffres (plafonds ±30 %, intensités de *Triomphe* / *Démoralisé* / *Hésitation*, rayons 12 m et 6 m), proposés à chaque étape *(`MoraleInProgress.md`)*
- Cavalerie (D672, 2026-11-04) : CV-Q1 à CV-Q5 tranchées (charge oui, cheval placeholder, stats en bloc, IA à tous les niveaux, bannières) ; C1 (Écurie + Cavalier léger en données et script) FAITE et DANS `main` (fusion 9f9c591, 2026-11-04), NON compilée, NON exécutée, rien de poussé ; Glorfindel libéré ; reprise = liste des commandes de `CavalryInProgress.md` quand le build sera permis ; C2 (LOCTEXT, charge, forêt, tests C++ de la grille : C++) attend l'autorisation de builder ; bannières de l'Écurie avec le chantier visuel *(`CavalryInProgress.md`)*
- Deuxième attaque à déclencheur (charge, D345) : C2 de la cavalerie, C++
- Glissement du rang des Hommes d'armes en surnombre (D577) : dans `main`, rien à faire.

### Siège *(GDD § 6.1, `SiegeInProgress.md`)*

- S0-S8 dans `main` (Bélier, Mangonneau, Atelier de siège, IA Difficile) ; reste `aiduel` non relancé, escorte étirée de la vague (observation), icônes ; Trébuchet / Canon / conversion après le prototype

### Retours d'essai

- **Mêlée, BUG `melee-stuck-attack` (2026-11-06 14:5x, session principale, Faramir, branche `fog`, NON COMMITÉ, PAS fusionné)** : PARTIEL : 1re cause corrigée (le pas « à l'arrêt » remettait à 0 le minuteur du glissement entre amis, un soldat attendait 17 s ; `hol.Combat.RearSlideStandKeep`, le trou de 338 pas ne revient plus, 0 sur 24 passes) ; 2e cause traitée le 16:0x après l'essai de l'utilisateur (« non corrigé, début d'animation en boucle, cibles changées en frappant ») : `ZoneSkipFull` (la recherche et la zone de contrôle se contredisaient), `MeleeLock` 60 cm (règle de l'utilisateur : un soldat au cac garde sa cible jusqu'à sa mort), `StuckRetargetSeconds` 3 ; `melee_stuck` x8 : 6 rouges avant, 1 à 2 après ; reste un trou de 14 s quand aucun ennemi n'a de place libre ; **l'essai de l'utilisateur montre encore une paire de soldats bloqués côte à côte (non reproduite en headless)** ; boucle voulue : testeur FAIT 16:16 (H1 confirmée : deux amis réclament le même slot barré par d'autres amis, paire déterministe dans `melee_stuck_8`, 2/8 rouges ; détecteur `--pair` dans `melee_stuck_gaps.py`), correcteur FAIT 16:33 (`hol.Combat.ClaimedSlots` : slots réclamés par les amis de la même cible = corps virtuels ; build PASS, tests 1055/1055, `melee_stuck_8` 0/8 sur 1 lot, rien commité), testeur 2e tour FAIT 16:52 : PAS vert (`melee_stuck_8` 2/8 rouges, `melee_stuck` 1/4 ; A/B ClaimedSlots 0 : 4/4 rouges, donc le correctif améliore nettement ; reste la seconde ligne dont la place est barrée par des amis immobiles, `place 0` sans compteur de blocage), correcteur 2 FAIT 17:06 : pas de vert (essai `StuckLooseSeconds` = changer de cible : 3/8 rouges, pire, désactivé par défaut ; il faut un mécanisme physique, pas un changement de cible), diagnostiqueur FAIT 17:11 : CAUSE PROUVÉE sur 3 cas = cycle d'1 s dans `SlideAlongFriends` (le demi-tour du glissement est annulé au pas suivant par la règle GoalSide, le soldat ne marche jamais du côté ouvert) ; correcteur 3 FAIT 17:27 (`hol.Combat.RearSlideTurnCommit` 1.0, test unitaire rouge puis vert, tests 1055/1055 ; lot `melee_stuck_8` partiel 2/4 rouges, trou résiduel de #10 de 107 pas contre 120-270 avant : amélioré, PAS vert), diagnostiqueur 2 FAIT 17:35 : le trou résiduel de #10 (107 pas) est une ATTENTE LÉGITIME de seconde ligne derrière un mur d'amis qui frappent (plancher incompressible ~104 pas), pas un bug de glissement ; proposition à trancher : tolérer ce cas dans le détecteur `melee_stuck_gaps.py` (ou seuil 200 pas en 8v8) au lieu de toucher au code ; l'utilisateur a essayé `diplomacy_qground` à l'écran à 17:36 : **MÊME PROBLÈME** (deux soldats immobiles côte à côte), donc les lots `melee_stuck` (deux camps qui frappent) ne reproduisent pas sa forme ; hypothèse : cibles d'un joueur NEUTRE qui ne ripostent pas ; testeur 3 FAIT 17:50 : 0/5 passes rouges sur `diplomacy_qground_dump` (même scénario), aucun immobile > 30 pas tant qu'un ennemi vit ; hypothèse « neutres inertes » FAUSSE (ils ripostent, c'est un 6v6) ; les « deux rouges immobiles côte à côte » sont très probablement la FIN du combat (2 survivants rouges finissent leur attack-move, ~177 cm l'un de l'autre, plus aucun ennemi vivant) ; réponse de l'utilisateur : il voit la paire PENDANT le combat, neutres vivants = vrai bug non reproduit en headless ; **17:5x : l'utilisateur a joué `diplomacy_qground_dump` plusieurs fois à l'écran : « ça a l'air bon » ; ses 3 relevés (17.15, 17.16, 18.18 locale) passés au détecteur `melee_stuck_gaps.py --pair 60` : 0 rouge sur 3 ; COMMITÉ sur `fog` (Faramir) 3321d17 le 2026-11-06 sur « commite » de l'utilisateur, FUSIONNÉ dans main le 2026-11-06 sur « vas y » (main = 6a958c4, `main` fusionné dans `fog` d'abord : build PASS, tests 1056/1056), pas de push** ; (étape d'avant : il joue `diplomacy_qground_dump` à l'écran (le jeu enregistre SanityDump3 dans `HeroesOfLiberty-Faramir\Saved\Logs\HeroesOfLiberty.log`), je lis ce log ; rien commité ; reprise = « continue BUG-melee-stuck-attack » ; tests 1055/1055 ; scénario `melee_stuck` + `Tools\Tests\melee_stuck_gaps.py` ; suivant : traiter la 2e cause, puis lot vert deux fois, puis validation de l'utilisateur à l'écran *(`Retours\BUG-melee-stuck-attack.md`, `NeutralsInProgress.md`)*

## Tâches

- [ ] {prio:27 wt:libre} (C++, lot, `order-slot-1455@2284fcd`, NON dans main) UE_LOG Order.Slot + verbe `waitnear` (HOLWaitNearTests.cpp) ; rouge 2f7538b NON VU ; débloque wallslots-1520 (`wall_fine_block_slots`, non rejouable avant). **CLOTURE-1130 : COMPILÉ dans Glorfindel (wallslots-1520 le contient ; PASS, 34 s, 17:48) ; tests NON lancés, rouge 2f7538b toujours NON VU.**
  - GLORFINDEL-1106 / 1139 (2026-12-01, BILAN-1220) : wallslots-1520@970b22e, tests 2607/2608 : HeroesOfLiberty.Dev.Scenario.WaitNearHoldsWithoutUnit rouge (3e assertion, HOLWaitNearTests.cpp, no waitkey is waiting ; piste non verifiee : HOLTestHooks::PressContinueKey() en debut de test, lot C++) ; avec hol.Wall.SmoothDiagonal=1 : wall_fine_diagonal VERT (crossed=0, pose par cheat), wall_fine_block Sanity OK (Paysan #14 a 441 cm, cause non prouvee) ; wall_diag_smooth_cross a rejouer pour le yaw 45 reel.
- [ ] {prio:51 wt:libre} (C++, CLOTURE-1329) appelant du Piegeur : FAIT cote script par SAURON-1435b (e2ac834 : TryPlace / ActiveCount, ligne Trapper) ; RESTE le lot C++ : uasset regenere + cle HOLGameNames, RPC de pose + fragment/tag Mass, UHOLTrapProcessor Step/Resolve (plan : Docs\Rapports\SAURON-1435b.md), detection par eclaireurs ; et TradeOnce du marche noir (ARWEN-1329b : UHOLMarketBoardScript::TradeOnce / FHOLMarketBridgeSettings sans faction du joueur : ajouter la faction au pont puis appeler HOLMarket::FeePercentFor) ; valeurs a faire choisir (Placeholders.txt)
- [ ] {prio:129 wt:Arwen} (C++, D824 Q-stealth Q1 = A, Q3 = B) furtivite : distance 800 cm (defaut) ; aspect = bosquet d'arbres bas + contour discret au sol au survol ou quand une unite du joueur y entre, ses unites a demi transparentes ; branchement vue par camp ; `StealthInProgress.md` (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
 - [ ] (C++, Arwen, D824) filtre reseau furtivite : UHOLFogNetSubsystem (D518/D526) appelle HOLStealth::IsVisibleToCamp avec UHOLVisionSubsystem::GetCampUnitPositions (liaison faite en ARWEN-1121sc) pour ne pas envoyer au client les unites cachees ; test rouge d'abord ; apres le build de la liaison.
- [ ] {prio:131 wt:Arwen} (Arwen, 2026-11-21 soir) dessiner l opacite de furtivite : HOLInterpolatedInstancesProcessor ~l.582 (ecrire l opacite par instance) + entree d opacite du materiau M_UnitPlayerColor ; sans cela la furtivite par camp ne change rien a l ecran | D887 (2026-11-22) : A = Masked + tramage dans les 3 materiaux M_UnitPlayerColor* (editeur), mesure avant / apres a 2000 unites (machine calme) ; sinon C = teinte
- [ ] {prio:143 wt:Celeborn} (C++) [2026-11-14 11:3x CELEBORN-1114c : residu #2 NON REPRODUIT (melee_stuck x16 = 8/16, 0 FAIL #2, 0 orbite) ; #3 deterministe et #11 revenus, 8/16 contre 15/16 le 11-11 ; RearSlideMaxTurn sans cas ; 12:2x CELEBORN-1114d : PAS de regression, variance : issue fixee par le pas de simulation de l'ordre (Arwen 4/16, ancien binaire 11/16, memes echecs au cm au meme pas)] D641 : soldats qui tournent en cercle en mêlée (playtest_hero_army, neutrals, diplomacy_qground) ; rejouer sur main fusionné ; mêmes causes que les lignes ci-dessus. 2026-11-11 : RearTurnLimit écarté, résidu #2 de melee_stuck non diagnostiqué (SlideAlongFriends). (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:144 wt:Celeborn} (C++) Mouvement de groupe à la vitesse du plus lent (D617) : audit group_march instable (3 Paysans de l'IA, shakes) ; eeaab39 partiel ; `DuelInProgress.md`. (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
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
