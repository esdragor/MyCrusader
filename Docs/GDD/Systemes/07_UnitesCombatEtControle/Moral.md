# 7.2 Moral *(D74, D704)*

[GDD](../../../../GDD.md) > [Unités, combat et contrôle](../07_UnitesCombatEtControle.md) > Moral

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Le moral est une famille d'effets, pas une jauge** (façon AoE4 / BFME).

- Aucune statistique « moral » sur les unités. Les effets de moral sont des **effets nommés et temporaires** qui modifient attaque, armure et/ou cadence : *Triomphe*, *Démoralisé* (D15), *Hésitation* (D16), les auras de commandement (D26), *Aura de terreur*, *Murmures*, *Cor de l'Héritage*, etc.
- « Moral » est une **catégorie** commune à ces effets : même affichage (pastille à côté de la barre de vie, D707), mêmes règles de cumul, même traitement par les capacités qui les atténuent.
- **Cumul (indicatif, à régler en test) :** un même effet ne se cumule pas avec lui-même (il est rafraîchi) ; des effets différents s'additionnent, dans un **plafond par levier**, bonus et malus séparés *(D704)*.
- **Atténuation, pas de purification *(décision D125)* :** le Moine Lumineux **atténue** les effets de moral négatifs et les malédictions (intensité et/ou durée réduites) **sans les retirer**. **Seule *Lumière sacrée* les retire *(décision D404)*** : elle retire les effets de moral négatifs des unités qu'elle soigne et leur donne une **courte immunité** (indicatif : ~5 s, visible sur elles), même dans l'*Aura de terreur* ; ⚠️ **à valider en test** *(nuance de l'utilisateur)*. Le sol maudit (*Sol profané*, D115) ne se purifie pas.
- **Précisions D704 à D709** (dossier `MoraleInProgress.md`) : trois leviers en % (dégâts infligés, dégâts reçus, cadence), un plafond par levier pour les bonus et un pour les malus ; unités militaires et héros, jamais les Paysans ; bonus au propriétaire seul, malus à tous les adversaires (Neutre compris) ; atténuation en durée (effet temporaire) ou en intensité (aura), sources additionnées plafonnées à 75 %, Moine Lumineux en aura passive de courte portée ; pastille à côté de la barre de vie et masque d'effets répliqué ; table `Effects.csv`.
- **Jamais de déroute :** le moral ne fait pas fuir les unités et ne retire pas le contrôle au joueur. La peur reste un contrôle bref, encadré par D37.
- **Technique :** catégorie d'effet (tag `Effect.Morale.*`) dans le système d'effets des unités légères (D29) ; mêmes tags pour les acteurs GAS.
- Un moral de groupe à états (Exalté / Stable / Ébranlé) reste une extension possible après le prototype, si le moral paraît trop abstrait en test.

## Décisions

**D704** (MQ-1 et MQ-2, § 7.2, précise D74, réponses de l'utilisateur du 2026-11-04) : **leviers et plafonds du moral.** Un effet de moral agit sur **trois leviers en pourcentage** : dégâts infligés, dégâts reçus, cadence d'attaque ; la vitesse de marche reste hors moral (la règle du cri, D581, reste à part). **Un plafond par levier, bonus et malus séparés** (départ : 50 % sur les dégâts reçus, valeur existante ; ±30 % sur les dégâts infligés et la cadence, à régler en test). Écartés : la vitesse comme levier de moral, deux leviers seulement, un plafond net par levier, un plafond global tous leviers confondus.

> Note de lecture (découpage des docs, D704) : plafond du bonus de dégâts infligés passé à 40 % (D771, D791), malus à 30 % ; D704 remplace le plafond global de l'ancien texte du § 7.2.

**D705** (MQ-3 et MQ-14, § 7.2, précise D74 et D115, réponses de l'utilisateur du 2026-11-04) : **cibles et camps.** Les effets de moral touchent les **unités militaires et les héros, jamais les Paysans** ; **un bonus va au propriétaire seul** (comme l'aura et le cri, pas aux alliés de la Diplomatie) ; **un malus touche tous les adversaires, le Neutre de camp compris** (D401). Écartés : héros jamais touché par un malus, Paysans compris, bonus aux alliés mutuels, malus aux joueurs adversaires seulement.

**D706** (MQ-4, MQ-10 et MQ-13, § 7.2 et § 13.2, précise D125, D108 et D404, réponses de l'utilisateur du 2026-11-04) : **atténuation.** L'atténuation réduit la **durée** d'un effet temporaire et l'**intensité** d'un effet d'aura, dans la même fraction (la moitié pour *Discipline de l'Aube*) ; plusieurs sources **s'additionnent, plafonnées à 75 %** (jamais 100 % : seule *Lumière sacrée* retire, D404). Le **Moine Lumineux atténue par une aura passive de courte portée** (départ 6 m, à régler, sans commande ; plusieurs Moines ne s'ajoutent pas). Écartés : intensité seule, durée seule (les auras non atténuées), source la plus forte seule, produit des fractions, atténuation sur les unités soignées seulement, atténuation par le *Sceau de lumière* actif.

**D707** (MQ-5 et MQ-6, § 7.2 et § 16.5, précise D74 et D29, réponses de l'utilisateur du 2026-11-04) : **affichage et réseau.** Une **pastille** (verte pour un bonus, rouge pour un malus) à côté de la barre de vie, là où elle s'affiche déjà, et la liste des effets par nom avec leur durée au bloc de sélection ; pas d'icône sur la foule non sélectionnée. Un **masque d'effets compact par unité** dans l'état réseau, pour toute unité visible (le brouillard filtre). Écartés : icône sur chaque unité toujours, teinte seule, masque pour ses unités seulement.

**D708** (MQ-7, MQ-8 et MQ-12, § 7.2, précise D74, réponses de l'utilisateur du 2026-11-04) : **migration, périmètre, données.** L'**aura, le cri et la bannière de l'Aube migrent** dans le système général, comportement identique (les Paysans ne sont plus couverts, D705). Le dossier `MoraleInProgress.md` couvre le moteur, la migration, les effets du duel, *Lumière sacrée* (retrait et immunité) et l'atténuation du Moine Lumineux ; les effets des autres factions s'ajoutent en données dans leur dossier. Les effets sont définis par une **table `Effects.csv`** et une règle pure en script avec copie C++ et test d'accord. Écartés : laisser l'existant, migrer après le prototype, mécanisme seul, tout y compris l'*Aura de terreur*, constantes en C++, déclaration en script.

> Note de lecture (découpage des docs, D708) : en partie remplacée : le C++ est la seule source (D866 Q1, plus de copie en script ni de test d'accord) ; l'aura vient des héros de l'Aube seulement (D880).

**D709** (MQ-9 et MQ-11, § 7.2 et § 10.5, précise D15, D16, D35 et D421, réponses de l'utilisateur du 2026-11-04) : **IA et duel.** L'IA **subit et applique les effets sans les lire** (la lecture du moral viendra après le prototype). Au duel, *Triomphe*, *Démoralisé* et *Hésitation* vont aux **unités et héros du camp (hors Paysans) dans un rayon autour du lieu du duel** (départ 12 m, à régler), au moment de sa fin ; *Hésitation* autour du héros qui refuse ; une unité qui arrive ensuite ne reçoit rien. Écartés : IA qui utilise *Lumière sacrée* selon le moral, IA qui lit le moral à tous les niveaux, toute l'armée du camp, une zone qui reste sur place.

**D771** (§ 7.2 et § 13.3, plafond du moral et rage nécrotique, précise D704 et D760, 2026-11-12, réponse du 2026-11-11 à `Q-legions-rage-cap`, comme recommandé) : **option A : le plafond des bonus de dégâts portés passe de 30 à 40 %** (une constante de `HOLMoraleRules.as`), pour que la rage vaille vraiment +40 % ; un Guerrier enragé sous Triomphe reste à 40 %. Cadence (30 %) et dégâts reçus (50 %) inchangés. Écartés : B (rage à +30 %), C (rage hors du moral). Dossier : `LegionsInProgress.md`.

**D791** (§ 7.2 et § 13.3, plafond du moral, précise D771, 2026-11-12, réponse du 2026-11-12) : **« Bonus seulement » : seul le plafond du BONUS de dégâts portés monte à 40 % ; le plafond du MALUS de dégâts portés reste à 30 %**. Dossier : `LegionsInProgress.md`.

**D866** (Moteur de moral, complète D704-D709 ; 2026-11-20 ~12:30, réponse à `Q-moral-valeurs` : « défaut partout ») : Q1 A, le C++ est la **seule source** du moteur (M3), `HOLMoraleRules.as` devient un habillage du pont (ses 15 tests restent) ; Q2 A, centre de l'arène (Hésitation autour du héros qui refuse) ; Q3 A, bonus **additifs** ; Q4 A, la Rage nécrotique passe par le moteur (coût en PV, recharge, arrêt à 20 PV restent à part) ; Q5 A, cadence = intervalle × 100 / (100 + bonus) en entiers. Fiche : `Docs\Archive\Retours_2026-11-20\Q-moral-valeurs.md` ; `MoraleInProgress.md`.

**D903** (Moral, pas d'estompe d'un effet, précise D125 et D706 ; 2026-11-23 18:1x, réponse à `Q-moral-attenuation`, par l'interface de choix) : **A, pas d'estompe** : un effet de moral (Triomphe, Démoralisé, Hésitation, cri) vaut sa pleine force jusqu'à la dernière seconde, puis disparaît d'un coup ; seule l'atténuation venant d'une SOURCE (le Moine Lumineux, jusqu'à 75 %) change la force ou la durée. Effet en jeu : la pastille dit la vérité jusqu'au bout, les valeurs du GDD (-10, +10) sont celles lues à l'écran. C'est la recommandation et le défaut codé : aucun travail neuf. Journal `MoraleInProgress.md`.

**D916** (Moral, durée restante d'un effet côté client, précise le masque d'effets répliqué de S2-d ; Q-moral-duree-client = B, 2026-11-25 13:0x) : le client reçoit les **secondes de l'effet temporaire le plus long** (1 octet, 255 max, derrière le masque seulement : +8 bits sous effet, +0 sinon) ; la pastille décompte cet effet, les autres effets d'une même unité n'ont pas leur propre décompte ; la valeur n'entre pas dans `IsSameAction`. **Déjà le défaut codé** (GALADRIEL-1125md, branche morale-r1-1125m, `bEffectSecondsOnWire`, dans main b792910) : aucun travail neuf ; l'immunité en 1 bit (option C) n'est pas codée.

**D992** (Moral du duel ; 2026-11-05, `Q-Morale-DuelValues` ; connue par un journal, confirmée le 2026-12-01, `Q-ecarts-docs-1201` question 3, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **Triomphe +10 / +10, Démoralisé -10 / -10, Hésitation -5.**

**D994** (Aura et Bannière : pour les coéquipiers aussi, précise D371, D705 ; 2026-12-01, `Q-ecarts-docs-1201` question 4, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : propriétaire seul, dans tous les modes. Rien ne change en jeu. Recommandation suivie : A, parce que c'est la décision la plus récente et le jeu actuel.

## Avancement
- FARAMIR-0957 (2026-12-23 10:0x, faramir-v6-0935 f26d502b8, sans C++) : section « Valeurs actuelles (lues dans le code) » ecrite dans la branche : moteur 100 % C++ (HOLMoraleRules, processeur Mass, Effects.csv 8 lignes), plafonds et valeurs du GDD conformes ; ecarts a valider : bonus de heros aussi aux coequipiers et allies (D994 dit proprietaire seul), source d attenuation du Moine Lumineux absente (seule hol.Morale.Attenuate par camp), Lumiere sacree a la pose seulement, pastille dans le bloc de selection seulement ; a integrer

- Moral : M1 et M2 dans main ; suite dans les tâches S2 de `SocleDesFactions.md`, M3 à M11 à comparer au journal archivé ; chiffres (plafonds, intensités, rayons) à régler à chaque étape

## Tâches
- [ ] {prio:115 wt:libre} (C++ Mass + données, Moral, D706 ; relevé du 2026-12-10, aucune ligne avant) Atténuation par le Moine Lumineux : aura passive de 6 m, sans commande, plusieurs Moines non cumulés, qui atténue les malus de moral des unités du camp dans son rayon (durée des effets temporaires, intensité des auras, sources additionnées plafonnées à 75 %). Aujourd'hui seule la commande de développement hol.Morale.Attenuate le fait, et pour tout le camp. Test rouge d abord.
- [ ] {prio:344 wt:libre} (docs + decision, Moral, D704 / D706 / D707 / D994, FARAMIR-0957 2026-12-23) trancher les 7 points « A valider » de la section « Valeurs actuelles » de ce document (bonus de heros aux coequipiers et allies, voie de la source d attenuation du Moine Lumineux, Lumiere sacree a la pose, pastille hors du bloc de selection, 4 effets au plus, malus du duel sur le seul camp perdant, marche de la malediction) ; puis lot C++ des ecarts retenus.

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 ajoutée (prio:115).
- 2026-12-23 10:0x FARAMIR-0957 (faramir-v6-0935 f26d502b8, docs, sans C++, rouge sans objet) : chapitre non commence choisi = Moral.md (domaine pris dans Domaines_pris.md 09:58 ; git log --all --grep Moral.md vide). Lu : HOLMoraleRules.h/.cpp (plafonds 40/30 infligés, 50/50 recus, 30/30 cadence ; 4 effets ; 75 % d attenuation ; immunite 5 s), Effects.csv (8 lignes), HOLMoraleProcessor.cpp (cibles, auras, Paysans exclus, coequipiers et allies atteints), HOLUnitSubsystem.cpp (rage, malediction), HOLFactionPowerServer.as (Lumiere sacree), HOLMoraleView.as (pastille). Reste : 7 points a valider (tache prio:344).
