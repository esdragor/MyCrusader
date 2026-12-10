[GDD](../../../GDD.md) > Victoire, modes et momentum

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

> **Sous-documents** : [Règles et niveaux de l'IA](14_VictoireModesEtMomentum/ReglesIA.md) ; [Combat et défense de l'IA](14_VictoireModesEtMomentum/CombatIA.md) ; [Diplomatie](14_VictoireModesEtMomentum/Diplomatie.md) ; [Sites sacrés](14_VictoireModesEtMomentum/SitesSacres.md) ; [Nomade](14_VictoireModesEtMomentum/Nomade.md) ; [Déconnexion](14_VictoireModesEtMomentum/Deconnexion.md).

## 14. Victoire, modes et momentum

### 14.1 Conditions de victoire

- **Mode standard *(décision D347)* : le forum à vies** *(règle de l'utilisateur)*. Le centre principal (le forum) a des **vies**, selon le palier (D349).
  - **Nombre de vies *(décision D349)*** : **1 vie de base, plus 1 par palier** : **2 vies au palier 0**, 3 au palier 1, 4 au palier 2, **5 au palier 3**. Pour gagner sur un rush, il faut faire tomber le forum puis tenir la ruine (D348) contre tout le village. ⚠️ Vigilance : les paliers suivent le niveau du héros, donc celui qui prend du retard en XP a aussi moins de vies (avance du leader accentuée, à surveiller en test).
  - **Vies et paliers *(décision D350)*** : monter de palier **ajoute une vie**, les vies perdues restent perdues (**vies restantes = 2 + palier − chutes**, palier 0 à 3 : 2, 3, 4, 5 vies comme D349 ; *formule corrigée en V2, elle s'écrivait « 1 + palier − chutes », ce qui donnait 1 vie au palier 0*). **Palier pendant la ruine *(décision D364)*** : la vie s'ajoute **tout de suite**, le forum **reste en ruine** (pas de relève, pas de vie en attente) ; l'attaquant doit simplement prendre une vie de plus.
  - **Forum à terre *(décision D351)*** : en ruine et en reconstruction, il **ne produit plus, ne sert plus de dépôt, ne tire plus et n'a plus de garnison**. Il garde : **la réapparition du héros, qui peut réapparaître à la ruine** pour la contester (dernier carré) ; **la base de population** (la production des autres bâtiments n'est pas bloquée) ; **les zones anti-construction (D22) et anti-duel (D18)** (sinon l'attaquant bâtit des tours sur la ruine). Il retrouve tout une fois reconstruit.
  - **Rythme *(décision D352)*** *(indicatif, à régler en test)* : ruine **~30 s** ; reconstruction **~120 s seule** ; **chaque Paysan qui aide l'accélère, sans plafond** *(nuance de l'utilisateur : 40 Paysans mobilisés, c'est une économie qui flanche)* ; tenir la ruine **~60 s** (D348). Le compte de D348 court **dès la chute**, ruine comprise ; fondations rasées = reconstruction repartie de zéro ; le forum revient avec **tous ses PV**.
  - Quand il tombe à 0 PV, il **perd une vie** et devient une **ruine** : les Paysans en garnison sont **obligés de sortir**.
  - La ruine reste ainsi **~30 s** (D352), puis le forum **se reconstruit lentement, tout seul**. Les **Paysans peuvent aider** à le reconstruire, plus vite.
  - **Pendant sa reconstruction, il est incassable.**
  - **Tenir la ruine *(décision D348)*** : la reconstruction **s'arrête tant que des ennemis sont près de la ruine** (le forum reste incassable). Si l'attaquant **tient la zone ~60 s sans être contesté** (D352), il **rase les fondations** : le défenseur **perd une vie de plus** et le cycle recommence. **Une seule unité du défenseur dans la zone gèle le compte** ; les Paysans qui reconstruisent contestent aussi. Motif : l'armée qui a gagné n'attend pas devant un chantier incassable (remarque de l'utilisateur) ; la fin de partie devient une bataille sur la ruine. Rayon et durée à régler en test.
  - **À 0 vie, le joueur a perdu.**
  - **[Combat et défense de l'IA](14_VictoireModesEtMomentum/CombatIA.md)** : ce que l'IA fait des vies du forum, de la ruine, de son armée, de ses vagues, de ses Paysans menacés et de son Roi
  - Motif : un rush réussi ne gagne pas la partie (centre détruit = défaite écartée : « tu rush, tu as gagné ») et bâtir des forums ne rend pas immortel (défaite à la perte de tous les centres écartée : « 20 forums, tu meurs jamais »). Seul le forum principal compte. Écartés aussi : sursis à compte à rebours, conquête façon AoE2, prise du forum, deux couronnes, monuments de palier.
  - **Visibilité *(décision D353, nuance de l'utilisateur)*** : **l'information est publique, le spectacle suit la vision.**
    - **Les vies de chaque forum sont publiques** : affichées dans le HUD pour tous.
    - **Qui voit le forum** (soi, ses alliés qui partagent sa vision, l'allié de celui qui rase, tout joueur qui en a la vision) : **message + pack d'alerte majeure complet** (D202 : bandeau, héraut, ping sur la mini-carte) et **anneau visible** du compte « tenir la ruine ».
    - **Qui ne le voit pas** (l'ennemi, surtout) : **seulement un message** (« tel joueur se fait pousser » : forum tombé, fondations rasées) ; **ni ping sur la mini-carte, ni anneau, ni rien d'autre**.
    - L'IA reçoit exactement les mêmes informations que le joueur à sa place.
  - **Régicide *(décision D355)*** : **les deux conditions comptent** : Roi mort **ou** forum à 0 vie = défaite (comme AoE2 : Régicide ajoute une condition sans retirer celle du standard). **Roi en garnison *(décision D365)*** : comme AoE2, le Roi entre dans **tout bâtiment à garnison** (forum, tours, Bastions, Citadelles templières) ; il est **éjecté** quand le bâtiment est détruit, et à la chute du forum avec les Paysans (D351).
- **Abandon *(décision D356)*** : un bouton **« Abandonner »**, utilisable **à tout moment** (avec confirmation), donne la **défaite immédiate**, dans **tous les formats** (1v1, équipes, chacun pour soi). Ce que deviennent les unités et bâtiments de celui qui part : voir « Le vaincu » (D358).
- **Équipes et chacun pour soi *(décision D357)*** : **équipes verrouillées au lancement** ; une équipe gagne quand **tous ses adversaires ont perdu** ; un joueur éliminé devient **spectateur** (vision de son équipe, discussion avec ses alliés) ; en chacun pour soi, le **dernier debout** gagne. La diplomatie a son propre mode (*Diplomatie*, § 14.3).
  - **Le spectateur *(décision D376)*** : **en équipe**, D357 tient (vision de son équipe, discussion avec ses coéquipiers : il les conseille sans rien leur apprendre qu'ils ne voient ; si toute l'équipe est tombée, il voit toute la carte, D646) ; **en chacun pour soi et en *Diplomatie***, il **voit toute la carte** mais **ne parle qu'aux autres spectateurs** (pas de renseignement d'un ancien allié, pas de vengeance par l'information).
  - **Ce que partagent des alliés *(décision D371)*** : **vision** d'office ; **portes** alliées ouvertes ; **soins, auras et effets « alliés »** sur les unités de l'allié (Moine, *Bannière*, *Dernier Rempart*…) ; **pas de garnison chez un allié** *(D374, révise D371)*, mais ses **remparts praticables** (D24) sont ouverts. Vaut pour les équipes du standard et les alliés de *Diplomatie* (sauf la vision, réglée à part dans ce mode, § 14.3). **Tributs** (D372) : depuis un Marché, taxés ~30 %, annoncés au seul joueur qui les reçoit *(D667)* (§ 5.5).
- **Le vaincu *(décision D358)*** : à sa défaite (abandon, forum à 0 vie, Roi mort), **tout s'effondre sur place** : ses unités **meurent** (elles laissent des **cadavres**, utiles aux Légions, D65), ses bâtiments tombent en **ruines inertes** ; son héros et son Roi disparaissent ; ses ressources sont perdues.
- **À l'écran *(décisions D361 à D363, fait en V1 le 2026-10-23)*** : Échap (sans sélection) ou le bouton « Menu » ouvrent le menu en jeu (Reprendre, Abandonner avec confirmation ; la partie ne s'arrête pas, sauf par le bouton « Pause » du menu, D513) ; à la défaite ou à la fin, un **bandeau « Victoire » / « Défaite »** par-dessus la partie (« Continuer à regarder », « Quitter vers le menu ») ; le vaincu devient **spectateur** (ne commande plus rien ; son menu propose « Quitter vers le menu ») ; l'effondrement passe par les chemins du combat (corps 30 s, décombres 10 s).
- **Le forum à vies à l'écran *(décisions D417 à D420, fait en V2 le 2026-10-23)*** : à 0 PV, le forum principal devient des **décombres à sa taille** (~30 s), puis prend **l'aspect d'un chantier**, sans aspect propre (il suivra le vrai chantier) ; sa grille de commandes est cachée, sa file **remboursée** en entier, son ralliement gardé (D419). Les Paysans le reconstruisent **comme un chantier** (clic droit, courbe de D312 : 1 Paysan = autant que la reconstruction seule ; 0 → 120 s, 1 → 60 s, 5 → ~32 s, 10 → ~23 s, 40 → ~11 s) ; pendant la ruine ils attendent autour, debout (D418). Le bloc de sélection d'un forum principal montre « Vies », « En ruine — N s » ou « Reconstruction — N % » (bâtisseurs au seul propriétaire), et un **tableau des joueurs** en haut à droite donne à tous le nom, les vies et l'état du forum de chacun, « Vaincu » grisé (D420). Tenir la ruine (D348) et les messages (D353) viennent ensuite (V3, V4).
- **Tenir la ruine en jeu *(décisions D434 à D438, fait en V3 le 2026-10-23)*** : la zone fait **~12 m autour du bord** du forum à terre (D434) ; elle se compte **par équipe** sur les unités vivantes : un adversaire du défenseur (Neutre compris, D401) tient, une unité du défenseur ou d'un allié conteste ; bâtiments et corps ne comptent pas (D435). Ennemis seuls : le compte avance et la reconstruction est gelée ; contesté : figé ; personne : il **redescend d'environ 2 s par seconde** (D436). À 60 s, fondations rasées : **nouvelle chute complète** (une vie de moins, décombres ~30 s, reconstruction de zéro, compte à 0), la dernière vie donnant la défaite (D437). À l'écran : **anneau au sol** au bord de la zone, rempli à la couleur de celui qui tient, gris foncé et figé quand c'est contesté, rouge assombri quand il recule ; « Tenue — N s » / « Contestée — N s » au bloc de sélection et au tableau des joueurs (D438).
- **Les messages de la ruine *(décisions D445 à D449, fait en V4 le 2026-10-24)*** : chute du forum, début de la tenue de sa ruine, fondations rasées et défaite donnent un **message à tous** dans un **fil à droite**, sous le tableau des joueurs (~8 s par ligne, noms à la couleur du joueur, sans son). Pour **son camp** (soi et ses alliés), c'est aussi une **alerte majeure** : bandeau bref en haut au centre, son court provisoire, clic qui centre la caméra sur le forum ; jamais pour sa propre perte (le bandeau de fin suffit). Le ping sur la mini-carte et le héraut viendront avec eux (D202).
- **Le Régicide en jeu *(décisions D470 à D474, fait en V5 le 2026-10-25)*** : avec l'option, chaque emplacement reçoit au départ un **Roi** près de son forum principal : 250 PV, vitesse d'un Homme d'armes *(D563)*, 50 d'attaque, hors population, **jamais soigné**, **sans attaque contre les bâtiments** ; il **riposte** mais ne prend jamais de cible de lui-même (grille « Arrêt » seule) ; une **grosse couronne d'or** flotte au-dessus de lui. Sa mort donne « Le Roi de … est mort » à tous, puis la défaite (D355). La garnison du Roi (D365) et son départ en Nomade (D207) viendront avec la garnison et le Nomade.
- **Autres conditions, dans les autres modes (§ 14.3) :** reliques, domination territoriale, scénario.

**Une seule voie de victoire en standard *(décision D359)*** : le forum. L'économie, le territoire et les technologies y mènent **indirectement** (ils donnent l'armée qui fait tomber le forum et tient la ruine) ; pas d'« objectif de la carte » ni de merveille en standard ; les objectifs de carte vont aux modes Domination et Scénario, et à l'option de partie *Sites sacrés* (§ 14.3).

**Parties longues *(décision D360)*** : **aucune règle de plus** (ni limite de temps, ni usure). Le siège perce les murs, la ruine se tient en ~60 s (D348) et les vies montent au plus à 5. À surveiller : la durée des parties en test.

Le duel de héros n'est jamais l'unique condition de victoire du mode standard. Un joueur doit pouvoir gagner grâce à son économie, son armée, son contrôle territorial, ses technologies, sa stratégie.

### 14.2 Snowball et comeback

Le jeu permet un avantage cumulatif sans transformer chaque avantage en victoire automatique.

Le but est **Avantage → pression → possibilité de victoire**, et non **Avantage → partie terminée**.

**Leviers de retour :** défense, fortifications, technologies spécialisées, contre-composition, raid économique, événement de carte, récupération du héros, contrôle d'une ressource stratégique, attaque d'une expansion ennemie.

### 14.3 Modes de jeu

| Mode | Description |
|---|---|
| **Standard** | 1v1, équipes ou chacun pour soi, jusqu'à 8 joueurs ; une seule voie : faire perdre au forum adverse toutes ses vies (D347, D359) |
| Domination | contrôle de points pendant une durée |
| Reliques | capturer et protéger des reliques |
| Catastrophe | événements mondiaux plus fréquents |
| Scénario | objectifs narratifs |
| ***Diplomatie*** *(D357, nom provisoire ; prototype entre humains, IA seules contre tous : D366, D367)* | chacun pour soi avec **diplomatie en cours de partie** (alliances et ruptures annoncées à tous) et **victoire alliée** façon AoE2 : si les survivants sont tous alliés entre eux, ils gagnent ensemble, à condition qu'au moins un joueur ait été vaincu (D373) |
| ***Battlefield*** *(D416, nom provisoire, après le prototype)* | un **salon** où chaque joueur **choisit son armée**, puis tous **apparaissent avec** sur la carte : pour des **batailles** pures ou des **essais** |

Les modes secondaires seront développés après validation du mode standard.

**Modes et options *(décision D204)* :** le mode **Standard** reçoit des **options de partie** *(choix de l'utilisateur)* :

- **[Nomade](14_VictoireModesEtMomentum/Nomade.md)** : option de partie, départ sans forum : place des groupes, premier forum, défaite avant ce forum, population et IA
- **Régicide *(D206)*** (façon AoE2) : au début de la partie, un **Roi** apparaît près du centre principal. C'est une **unité, pas le héros** : elle **ne coûte pas de population** et a **50 d'attaque** *(D470)* (elle peut se défendre, mais pas attaquer un bâtiment, D471). **Si le Roi meurt, le joueur a perdu.** Le héros, le duel et la résurrection suivent les règles normales.
  - **Garnison *(D365)*** : le Roi entre dans tout bâtiment à garnison, comme dans AoE2 ; éjecté quand le bâtiment est détruit. L'IA le replie vers le bâtiment sûr le plus proche.
  - **Immunités *(décision D368)*** : le Roi n'est **jamais converti, retourné ni relevé** (comme les héros, D37, D57, D63), *Serment de l'Ombre* compris ; aucune faction n'a de raccourci vers la victoire en Régicide. PV et vitesse : 250 PV *(D470)*, vitesse d'un Homme d'armes *(D563)*.
- **Catastrophe** : événements mondiaux plus fréquents (dépend du système d'événements, D28).
- **Carte explorée *(D381, D389)*** : terrain et ressources révélés au départ (la carte est noire par défaut, § 8.2). **Au prototype *(D389)*** : utile aussi aux essais et aux scénarios d'essai (D341).
- **[Sites sacrés](14_VictoireModesEtMomentum/SitesSacres.md)** : option de partie, une deuxième voie de victoire : prise, or, compte, annonces, IA et place sur les cartes

***Battlefield* *(décision D416, nom provisoire, après le prototype)*** : un **salon** où chacun **compose son armée** (faction, unités, héros) avant le lancement ; la partie s'ouvre avec ces armées **déjà sur la carte**. Usage : se livrer des **batailles** sans passer par l'économie, ou **essayer** une composition, un contre, un héros. C'est un mode du **menu**, ouvert aux joueurs, à ne pas confondre avec les **scénarios d'essai** (D341), fichiers de développement. À préciser quand on le concevra : budget de l'armée (points, population ou libre), bâtiments et économie (aucun ou optionnels), condition de victoire (dernière armée debout par défaut), placement de départ.

**Domination, Reliques et Scénario** sont repoussés **après la création du prototype**. ***Diplomatie* entre dans le prototype, entre humains seulement *(décision D366)*** : règles et interface (postures, rupture, partage de vision, tributs, annonce à tous, victoire alliée ; D369 à D374) ; ~~l'IA diplomatique vient après le prototype~~ (révisé par D433). **Les IA *(décision D367, rendue définitive par D433)*** : chaque IA est **seule contre tous**, au prototype **et après** ; elle reste **Ennemie** envers tous, quelle que soit la posture qu'on prend envers elle (en V2, elle refusera toute proposition) ; la victoire alliée oblige donc à éliminer les IA. **Les trois options sont dans le prototype *(D205)*.**

**[Diplomatie](14_VictoireModesEtMomentum/Diplomatie.md)** : règles du mode (postures, propositions, rupture, partage, tributs, victoire alliée) et combat avec un Neutre

### 14.4 Cible joueurs et formats *(décision D01)*

**Conçu pour le multijoueur, prototypé en solo et à plusieurs (D499 à D514).**

- Les règles sont pensées dès le départ pour le **1v1 compétitif** : symétrie, lisibilité, pas d'aléatoire injuste. Le 1v1 sert de référence d'équilibrage.
- **[Règles et niveaux de l'IA](14_VictoireModesEtMomentum/ReglesIA.md)** : « IA de premier ordre », prototype contre une IA et à plusieurs, niveaux, difficulté évolutive, salon, vue, économie, technologies, talents et fortifications
- **Cartes jusqu'à 8 joueurs**, dans n'importe quel mélange d'humains et d'IA : 1v1, équipes (2v2 à 4v4, équipes asymétriques), chacun pour soi.
- **Chaque emplacement peut être tenu par un humain ou une IA.**
- **[Déconnexion](14_VictoireModesEtMomentum/Deconnexion.md)** : fenêtre de reconnexion, IA qui tient la place, fin de la fenêtre et retour du joueur

**Conséquences de design :**

- **Population et performance.** 8 joueurs × population maximale = nombre total d'unités simulées. Avec 175 par joueur (D03), cela fait environ 1 400 unités dans le pire cas.
- **Duels en partie à plusieurs.** Plusieurs duels peuvent avoir lieu en même temps. Aucune intervention extérieure n'est possible : le duel est protégé et il n'y a pas de 2 contre 1 (D18).
- **Événements mondiaux.** Ils restent équitables sur des cartes de 2 à 8 positions de départ grâce à des sites neutres et symétriques (D28).
- **Cartes.** Chaque carte existe en **tailles nommées**, de Petite (2 joueurs) à Grande et Immense (8), et les places de départ sont tirées au hasard, alliés côte à côte par défaut (D490 à D492, § 8.5). Chaque carte est **équitable entre ses places**, mais elle **décide où sont ses ressources**, dans les bases comme ailleurs (D493). Les ressources contestées entre voisins sont le choix de Plaine, plus une règle commune.

## Décisions

**D646** (Q-spectateur-equipe-eliminee = A, § 14, précise D357 et D376) : un joueur éliminé dont **l'équipe entière est tombée** (partie à 3 équipes ou plus qui continue) voit **toute la carte** et non la vue vide de son équipe ; tant qu'un équipier vit, il garde la vue de l'équipe. Le chat spectateur reste isolé (D376 : pas de fuite). **Le code actuel (vue de l'équipe même vide) est à changer** (`HOLVisionRules::GetViewerCamp` et `GetReceivedCamps`, indicateur « équipe entière vaincue »).

**D563** (Le Roi à la vitesse d'un Homme d'armes, 2026-10-30, § 14.1, § 14.3) : **Le Roi passe de 777 à 697 cm/s** (celle de l'Homme d'armes et du Paladin-Commandant, animation 4,15), donc plus lent que le Lancier : l'infanterie peut le rattraper (réponse de l'utilisateur à l'essai `ai_regicide` : « 697 oui »). **Révise D470** (« vitesse d'un Lancier »). `UnitTypes.csv`, table et `UnitStats.md` régénérés.

**D362** (Victoire (V1) — Fin de partie à l'écran, 2026-10-23, § 14.1) : **Bandeau « Victoire » / « Défaite » par-dessus la partie**, qui continue derrière (choix de l'utilisateur, conforme à la recommandation) : boutons **« Continuer à regarder »** (« Continuer » pour le gagnant) et **« Quitter vers le menu »** ; statistiques plus tard. Un bandeau fermé ne revient que si le résultat change (défaite puis victoire de l'équipe). **Nuance de l'essai** : le menu en jeu d'un spectateur ou d'une partie finie propose **« Quitter vers le menu »** à la place d'« Abandonner », sans confirmation. Écartés : écran de fin opaque, simple message.

> Note de lecture (découpage des docs, D362) : Précisée : les statistiques existent (D508) ; après une partie de salon, le bandeau et le menu proposent « Retour au salon » et « Quitter vers la liste » (D506).

**D417** (Victoire — Le forum à terre à l'écran, 2026-10-23, § 14.1) : **Décombres puis chantier** (choix de l'utilisateur, conforme à la recommandation ; V2-Q1) : à 0 PV, le forum principal montre des **décombres à sa taille** pendant la ruine (~30 s), inerte et incassable, sélectionnable, son empreinte gardée ; puis il prend **l'aspect d'un chantier normal, quel qu'il soit** (précision de l'utilisateur : la montée du sol est provisoire ; le forum n'a pas d'aspect propre et suivra le vrai chantier) ; reconstruit, il revient avec tous ses PV (à 0 jusque-là). Sa grille de commandes est cachée. Écartés : forum noirci (mal lisible de loin), fondation au sol (confondue avec un bâtiment pas commencé).

**D418** (Victoire — Les Paysans à la reconstruction, 2026-10-23, § 14.1) : **Comme un chantier** (choix de l'utilisateur, conforme à la recommandation ; V2-Q2) : clic droit d'un Paysan sur son forum à terre (ou ralliement posé dessus) ; ils s'ajoutent à la reconstruction seule par la courbe de D312, **1 Paysan = autant que la reconstruction seule** (0 → 120 s, 1 → 60 s, 5 → ~32 s, 10 → ~23 s, 40 → ~11 s), sans plafond (D352) ; pendant les ~30 s de décombres, ils attendent autour, **debout sans frapper** ; un Paysan qui finit un chantier voisin (20 m) peut s'y rendre ; reconstruit, ils reprennent la suite de fin de chantier. Écartés : +25 % linéaire par Paysan (autre règle que les chantiers), aide dès la chute (ruine raccourcie, contraire à V3).

**D435** (Victoire — Qui tient, qui conteste, 2026-10-23, § 14.1) : **Par équipe** (choix de l'utilisateur, conforme à la recommandation ; V3-Q2) : toute unité vivante d'un adversaire du défenseur tient (Neutre compris, D401 ; au prototype, Neutre = emplacement fermé en attendant les postures de D369) ; toute unité du défenseur ou d'un allié conteste ; bâtiments et corps ne comptent pas ; l'anneau prend la couleur de l'attaquant le plus nombreux. Écartés : le défenseur seul conteste, bâtiments compris. Précise D348.

> Note de lecture (découpage des docs, D435) : Partie périmée : « au prototype, Neutre = emplacement fermé » : les postures de Diplomatie existent (D369, D645, D768) ; un Neutre tient la ruine comme un adversaire (D401).

**D445** (Victoire — Les messages de la ruine, 2026-10-24, § 14.1, § 15) : **Chute, tenue, rasé, vaincu** (choix de l'utilisateur, conforme à la recommandation ; V4-Q1 ; applique D353) : un message à tous quand un forum principal tombe, quand un adversaire commence à tenir sa ruine (une fois par attaquant tant que le compte n'est pas revenu à 0), quand ses fondations sont rasées, quand un joueur est vaincu (toute raison). Écartés : reconstruit et contesté en plus (trop bavard en bataille), chute et rasé seulement.

**D447** (Victoire — Qui reçoit l'alerte majeure, 2026-10-24, § 14.1, § 15) : **Son camp seulement** (choix de l'utilisateur, conforme à la recommandation ; V4-Q3) : sans brouillard, « qui voit le forum » (D353) se lit « soi et ses alliés » ; eux ont en plus un **bandeau** en haut au centre (~4 s), un **son court** et le **clic qui centre la caméra** sur le forum touché (bandeau ou ligne du fil) ; les autres, la ligne du fil seule ; à revoir avec le brouillard. **Pas d'alerte pour sa propre perte** (sa défaite, la chute ou le rasé de son forum à 0 vie : le bandeau de fin suffit) ; deux alertes rapprochées s'enchaînent (1,5 s au moins chacune, un seul son). Écartés : alerte pour tous, alerte plus tard avec la mini-carte.

> Note de lecture (découpage des docs, D447) : Partie périmée : « Son camp seulement » valait sans brouillard ; avec le brouillard, D353 s'applique : l'alerte de la chute, de la tenue et du rasé va aussi à qui voit le forum, et celle de la tenue aux alliés de l'attaquant (`HOLForumMessages.cpp`).

**D1020** (Sites sacrés : l'option fait-elle partie du prototype, précise D359, D697, D822 ; 2026-12-01, `Q-ecarts-docs-1201` question 30, option C) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **C** : elle reste cochable comme option en essai, hors du prototype ; les joueurs peuvent l'essayer, mais l'IA ignore les sites jusqu'après le prototype. Recommandation suivie : C, parce que la case est éteinte par défaut et l'option déjà jouable entre humains : rien n'est retiré, et l'IA des sites ne retarde pas le prototype.

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D353) : anneau « tenir la ruine » : D353 ne le montre qu'à qui a la vision du forum ; la partie lue du code (`AHOLSelectionMarkers::UpdateForumRings`) n'a pas de filtre par la vision. Non vérifié : si le brouillard ou la réplication le cache ailleurs, et ce que voit un client distant (essai en jeu).

### Fin de partie et paliers

- Conditions de victoire restantes : Nomade (D354, D207), garnison du Roi (D365, avec la garnison) ; vies par palier et paliers P1-P5 dans `main` ; `net` (3 vies chez le client 2) non rejoué (à vérifier) *(`VictoryInProgress.md`)*
- SAURON-1218 (integfix-2050, sans C++, 2026-12-10 12:3x) : Roi en garnison (D365), regle script KindKing de HOLGarrisonRules.as : rouge 13919ad1 vu 12:32 (tests 2795/2796), correctif en cours ; reste l'alimentation par le serveur (C++ HOLGarrison::KindOf ne passe pas encore bKing)

## Tâches
- [ ] {prio:54 wt:libre} (vérification puis C++ si besoin, Victoire, D353, D518 ; relevé du 2026-12-10) anneau « tenir la ruine » : vérifier par un essai à 2 clients qu'un ennemi sans vision du forum ne le voit pas (AHOLSelectionMarkers::UpdateForumRings, HOLSelectionMarkers.cpp:1095-1124, ne teste pas la vision ; la non-réplication D518 le cache peut-être déjà) ; s'il se voit : filtrer par la vue du camp local, test rouge d abord.
- [ ] {prio:52 wt:libre} (C++, lot de la séance, D365 Roi en garnison) HOLGarrison::KindOf (Source/HeroesOfLiberty/Buildings/HOLGarrisonRules.h) doit renvoyer KindKing (5) pour l'unité dont HOLIsKing (HOLUnitTypes.h:63) est vrai, sinon la règle script KindMayEnter(KindKing) (SAURON-1218) ne sert pas ; puis l'éjection à la chute du forum (D351) et le repli de l'IA vers le bâtiment sûr (D365) ; test C++ ou scénario d'abord

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [DiplomacyInProgress.md](../../../Docs/Archive/Journaux/DiplomacyInProgress.md).
Ancien journal (archivé tel quel) : [DisconnectInProgress.md](../../../Docs/Archive/Journaux/DisconnectInProgress.md).
Ancien journal (archivé tel quel) : [NomadInProgress.md](../../../Docs/Archive/Journaux/NomadInProgress.md).
Ancien journal (archivé tel quel) : [VictoryInProgress.md](../../../Docs/Archive/Journaux/VictoryInProgress.md).

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E36, D402, D816) : RÉGLÉ. Réponse exacte de l'utilisateur du 2026-11-13 (`Docs/Archive/Retours_2026-11-13_soir_2/Q-nomad-forum.md`, ligne « Reponse » : « Q1 A (150 bois + 400 pierre, le prix du centre secondaire D783) ; Q2 B (le bouton de spécialisation reste ÉTEINT tant qu'aucun forum n'est achevé) »), et le code la suit (lu, pas joué) : stock et prix viennent de `HOLSecondaryCentre::Cost()` (150 / 400, `HOLSecondaryCentreRules.as:15-16` ; `HOLSpecializationBoardScript.as:211` et `:220` ; `HeroesOfLibertyGameModeBase.cpp:352`, `:366`, `:446`, `:639` ; `HOLBuildingTypes.cpp:114-116`). Le bouton et le serveur lisent le même « forum achevé » (`HOLSpecializationSlot.as:97` et `:135`, `HOLSpecializationRules.as:132` et `:165`, `HOLPlayerController.cpp:4025` et `:4917`, posé par `HOLBuildProcessor.cpp:1014`) ; il reste seulement à donner un numéro à ces deux réponses.
- 2026-12-01, vérification d'un écart entre les textes et le jeu (E37, D359, D697, D822) : QUESTION POSÉE. D359 (2026-10-22) dit « à envisager après le prototype » ; l'utilisateur a ensuite répondu à toutes les règles (D697 à D703, D734, D740, D741, D747, D748, D757, D822), mais ni un numéro ni une citation datée ne dit que l'option entre dans le prototype, et le § 17 de `GDD.md` ne la cite pas ; le dossier ouvert le 2026-11-04 répète « option après le prototype » (`Docs/Archive/Journaux/SacredSitesInProgress.md`). Dans le code, les joueurs peuvent déjà la cocher : case de « Nouvelle partie » (`HOLNewGameScreen.as:247-248`, `:393-402`), éteinte par défaut (`HOLMatchConfig.h:183`), permise sur toutes les cartes (`NumSites` = 2, `HOLMapRules.h:43` ; `HOLNewGameScreen.cpp:710`), et les sites s'activent si la case est cochée et si la carte en contient (`HOLSiteSubsystem.cpp:106-109`) ; aucun fichier de `Script/AI` ni de `Source/HeroesOfLiberty/AI` ne s'occupe des sites, alors que D702 le demande pour Normal et Difficile. Non vérifié : les sites réellement posés dans les fichiers des cartes, une partie jouée.
- 2026-12-10 12:3x SAURON-1218 (integfix-2050, sans C++) : relevé ReleveGDD_2026-11-15 périmé, chaque ligne hors exclusions a déjà son code (A1-A4, B1-B6, C1 alertes mineures, tribut, chat, snowball = principe sans règle) ; reste trouvé = D365 Roi en garnison : HOLGarrison::KindKing + KindMayEnter renvoie vrai quel que soient les 3 réglages (Script/Garrison/HOLGarrisonRules.as) ; test Test_GarrisonKingEntersWhateverTheSettings (HOLGarrisonRules_Test.as), rouge 13919ad1 vu 12:32 (2795/2796), correctif ensuite ; le C++ n'envoie pas encore bKing : voir tâche prio:52.
- 2026-12-10 doutes du relevé suivi / code tranchés par l'utilisateur (« comme recommandé ») : ligne prio:54 de vérification ajoutée (anneau de ruine et brouillard).
