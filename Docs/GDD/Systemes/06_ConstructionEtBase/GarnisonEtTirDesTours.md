# 6 Garnison et tir des tours *(D693, D793, D813, D878, D884, D899)*

[GDD](../../../../GDD.md) > [Construction et base](../06_ConstructionEtBase.md) > Garnison et tir des tours

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- Les règles sont dans les décisions ci-dessous.

## Décisions

**D693** (FQ-6 à FQ-8, § 6.2, § 14.1 et § 16.5, précise D23, D351 et D365, réponses de l'utilisateur du 2026-11-04) : **garnison, bâtiment qui tire, hauteur.** (1) **Aucune garnison n'existe aujourd'hui** (ni forum, ni Paysans, ni Roi) : **ce dossier crée une étape générale de garnison** (entrer et sortir, places par bâtiment, éjection à la destruction, **pas de garnison chez un allié**, D374) qui sert d'abord aux tours ; le forum (D351), les Paysans et le Roi (D365) la reprennent au chantier victoire. Écartés : tours seulement, dossier à part. (2) **Un bâtiment peut tirer** (cible, portée, cadence, projectile) : n'existe pas non plus. (3) **Bonus de hauteur (D23) pour la tour et le rempart seulement** : les tireurs en garnison ou sur le chemin de ronde gagnent des dégâts et/ou de la portée ; **le relief du terrain (collines, falaises) reste hors prototype** (M-Q2 de `SiegeInProgress.md`). Écartés : bonus sur le relief, aucun bonus.

**D793** (§ 6 Fortifications, garnison des tours F7, D693, 2026-11-14, réponse du 2026-11-14 à `Q-garrison`) : **Q1 = A** (Tour de guet 3 places, Tour de pierre 5, Tour renforcée 8 ; occupants à l'abri, ni ciblés ni touchés tant que la tour tient, éjectés vivants à sa destruction) ; **Q2 = B** (tout entre sauf le siège, cavalerie comprise ; Paysans et Roi restent traités au chantier victoire, D351 et D365). Écartés : Q1 B (5/10/15), Q1 C (occupants non protégés), Q2 A (sans cavalerie), Q2 C (tireurs à pied seuls). Réglage : `hol.Garrison.Cavalry 1` (défaut codé jusqu'ici 0). Journal : `FortificationsInProgress.md` (F7), règle pure `Script\Garrison\HOLGarrisonRules.as` (branche tiers).

**D812** (Garnison, soin, F7, D693, 2026-11-15, réponse à `Q-garrison-soin`) : **A** : une unité en garnison est « hors terrain » et **n'est ni soignée ni soigneuse** ; elle reprend ses soins en sortant (`hol.Garrison.HealInside 0`, défaut codé). On ne recharge pas une garnison avec des Moines au pied de la tour ; un Moine garni ne sert à rien. Une régénération propre à la garnison (style AoE2) reste possible plus tard comme technologie. Journal : `FortificationsInProgress.md`.

**D813** (Garnison, interface et clic droit, F7, D693, D793, 2026-11-15, réponse à `Q-garrison-ui`) : **Q1 C** : **case de grille « Sortir tous »** (touche, comme les autres ordres) **ET portraits cliquables** des occupants dans le cadre du bâtiment (un clic sur un portrait fait sortir cette unité), avec le compteur « 2 / 5 » ; on y voit le héros et plus tard le Roi (D365), comme AoE4. **Q2 A** : un clic droit d'unités sur un bâtiment à la fois dépôt et garnison (le forum plus tard, D351) **dépose d'abord** (les porteurs déposent, les autres marchent jusqu'au point) ; on garnit par le bouton (ou Alt + clic droit, à confirmer) ; `hol.Garrison.RightClickEnters`. Journal : `FortificationsInProgress.md`.

**D874** (Garnison, portrait d'un occupant dans le cadre du bâtiment, complète D813 ; 2026-11-20 ~15:5x, réponse à `Q-garrison-portrait`, par l'interface de choix) : **A** : le bouton d'un occupant de garnison montre l'**icône du type d'unité** (comme la file de production) ; clic = « cette unité sort ». Une icône manquante est une ligne de `Placeholders.txt`. Demande une lecture client du type par identifiant (lot C++ de Glorfindel), puis le branchement dans `HOLGarrisonFrame.as` (Elrond). Fiche : `Docs\Archive\Retours_2026-11-20\Q-garrison-portrait.md`.

**D876** (Garnison, case « Sortir tous » de la grille d'un bâtiment garni, complète D813 Q1 C ; 2026-11-20 ~16:1x, réponse à `Q-garrison-cell`, par l'interface de choix) : **A** : la case **« Sortir tous »** d'un bâtiment garni est la **case 7, touche F** (ligne 2, dernière colonne ; libre sur tous les bâtiments sauf le Forum Templier, qui n'a pas de garnison au GDD actuel). Valeur déjà codée par défaut sur `ability-columns` (d3fcb3e : `const int UngarrisonAllCell = 7;` dans `Script\Player\HOLCommandGridRules.as`, lue par `GetUngarrisonAllCell()`) : rien à changer dans le code. Fiche : `Docs\Archive\Retours_2026-11-20\Q-garrison-cell.md`.

**D878** (Tour de guet en bois TowerWood, ligne de la table, complète D691, D693, D694 et D793 ; 2026-11-21 14:09, réponse à `Q-towerwood`, par l'interface de choix) : **A** : empreinte 2 x 2 cases (800 x 800), hauteur 800, **800 PV, 100 bois, 20 s de construction**, vision 4800, case 7 de la grille du palier 0, catégorie Militaire, 3 places de garnison. Valeur déjà codée par défaut dans la ligne `TowerWood` de `Tools\Data\BuildingTypes.csv` (482e26b, branche integ-25) : rien à changer dans le code. Portée de tir, dégâts et cadence restent réglés à part (colonnes d'attaque, C++ de F8). Fiche : `Docs\Archive\Retours_2026-11-21\Q-towerwood.md`.

**D884** (Tour de guet en bois TowerWood, tir, complète D878 ; 2026-11-22, réponse à `Q-towerwood-tir`, par l'interface de choix) : **A** : par flèche, **5 dégâts, cadence 1,625 s, portée 3000** ; la tour **tire même vide**. Valeurs de départ dans `BuildingTypes.csv` (colonnes d'attaque à créer avec le tir de bâtiment, lot C++ de F8). Le nombre de flèches par occupant (proposé : 1 + 1 par occupant) reste **à confirmer à part**. Écartés : B tir si garnie seulement ; C 8 dégâts, 2 s, 3500. Fiche : `Docs\Archive\Retours_2026-11-22\Q-towerwood-tir.md`.

**D899** (Fortifications, tour de guet en bois garnie, volée de flèches, complète D884 et D878 ; 2026-11-23 17:00, essai `ai_garrison`, réponse `OK` avec un doute, dans la conversation, mot pour mot « ai_garrison : OK mais je crois que la tour ne tirait qu'une fleche et pas (1 + nombre d'occupants) * fleche ») : **règle confirmée par l'utilisateur** : la volée d'une tour garnie est de **(1 + nombre d'occupants) flèches** (une flèche à vide, une de plus par occupant). Ce que le GDD disait déjà : D884, « Le nombre de flèches par occupant (proposé : 1 + 1 par occupant) reste **à confirmer à part** » ; la formule n'était donc que proposée, elle est confirmée ici ; D884 fixe par flèche 5 dégâts, cadence 1,625 s, portée 3000, la tour tirant même vide ; D715 (§ 11.2, *Levée de la garnison*) parle de « plus de flèches par occupant (départ +50 %, arrondi) » pour le forum, les centres secondaires et les Bastions seulement. **Constat de l'utilisateur, à vérifier (bug probable)** : à l'essai `ai_garrison` (3 occupants dans la tour), il croit que la tour ne tirait qu'UNE flèche ; l'attendu est donc 4 flèches par volée. La cause n'est pas écrite ici (relecture du code : VERDICT-1123pa). Ce que la réponse ne dit pas : si la règle vaut aussi pour les autres bâtiments garnis (forum, Bastions) sous le seul nom « (1 + occupants) » : non tranché. Journal `FortificationsInProgress.md`.

## Avancement

- (Celeborn, 2026-11-22 DOCS-1122c) D884 : processeur de tir de bâtiment, colonnes sans lecteur

## Tâches

- [ ] {prio:163 wt:Elrond} (C++) F7 lots 3-4 (journal FortificationsInProgress.md) : 3a-3e et 4b DANS main ; ELROND-1115g 12:5x : 4c regle pure de l'IA VERTE non branchee (9e010ac, tiers, Q-garrison-ia REPONDU A + A (D811)) ; suivant : appelant C++ de l'IA (apres TowerWood F8 ou sur la tour de test), 4a apres Q-garrison-ui, 4d apres TowerWood (worktree Elrond, tiers) (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:174 wt:Elrond} (Elrond, 2026-11-21 soir) C++ : tir de batiment (tour de bois) : lot C++ decrit dans Docs\Rapports\ELROND-1121sg.md (colonnes d attaque BuildingTypes.csv + processeur de tir), Q-towerwood-tir REPONDUE = A (D884, 2026-11-22) : 5 degats, 1.625 s, portee 3000, tire meme vide ; fleches par occupant a confirmer a part | DOCS-1122c : colonnes d'attaque FAITES : 010dddd, 62f0b13, 6656131 (BuildingTypes.uasset régénéré ; 1.625 et 3000 relus dans le binaire, 5 non relu) DANS integ-50, tests 2083/2083, main non avancé ; reste réel : processeur de tir (C++, HOLCombatProcessor), aucun lecteur des colonnes ; flèches par occupant à confirmer

## Journal

Détail daté, le plus récent en dernier.
