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

## Décisions

**D695** (FQ-13, § 11.1, précise D129 et D601, réponse de l'utilisateur du 2026-11-04) : **Forge et Académie : tout brancher.** Les deux bâtiments **et leurs six effets** : *Maille* (armure d'infanterie) et *Barde* (armure de cavalerie), que la simulation ne lit pas encore ; *Maçonnerie* (PV des murs et tours), *Vétérans* (PV des unités du socle) et *Logistique* (vitesse hors combat de l'armée), sans consommateur aujourd'hui ; les quatre attaques de Forge marchent déjà et deviennent recherchables avec la Forge. Écartés : bâtiments et attaques seulement, avec *Maçonnerie* seule.

**D710** (PQ-1, PQ-2 et PQ-14, § 11.2 et § 17, précise D180, D181, D337 et D690, réponses de l'utilisateur du 2026-11-04) : **palier 3 commun : périmètre, plafond de niveau, ordre.** (1) Le dossier `Palier3InProgress.md` couvre le **socle commun seul** : *Bastion*, Trébuchet, Canon, Arquebusier et les technologies communes (Forge III, camps et ferme III, *Poudre raffinée*, *Fortifications*, *Balistique*, *Contrepoids*, *Levée de la garnison*) ; les variantes (*Cracheur de bile*, *Bombarde*, *Arquebusier de la Forge*, poudre maltaise, *Ossuaire*) restent aux dossiers de faction, branchées sur un **emplacement de surcharge par faction** posé ici. (2) Le palier 3 (niveau 9 du héros) est **inatteignable** aujourd'hui (niveau maximal 6, § 17) : le dossier construit tout derrière une **commande de développement qui force le palier**, et sa **dernière étape lève le plafond à 9** (table d'XP prolongée, valeurs provisoires, niveaux 7 à 9 sans capacité nouvelle : elles viennent du chantier héros). (3) Si le mécanisme du choix de palier (D690) n'existe pas à ce moment, le palier 3 s'ouvre avec le **seul tronc commun** (comme les Héritiers, D337) et la spécialisation s'y ajoutera. Écartés : palier 3 par commande seulement (invisible aux joueurs), plafond levé en première étape, Cracheur de bile dans ce dossier, dossier sans Bastion, attendre le choix de palier.

**D711** (PQ-9, § 7.1 et § 11.1, précise D180, réponse de l'utilisateur du 2026-11-04) : **le palier d'une unité devient une colonne.** Seuls les engins ont aujourd'hui un palier de déblocage (vérifié dans le code) : l'**Homme d'armes**, l'**Arbalétrier** et le **Cavalier léger** sont produits dès le palier 0, alors que le § 11.1 les place au palier 1. Une colonne **`MinTier`** de `UnitTypes.csv` et **une seule règle de déblocage** (celle des engins, généralisée) s'appliquent à **toutes les unités** ; **conséquence assumée** : ces trois unités attendent le palier 1, comme le dit le § 11.1 ; tests, scénarios et IA concernés sont repris en première étape du dossier. Écartés : colonne appliquée aux seules nouvelles unités (écart gardé comme dette), filtre codé du palier 3 seulement.

**D715** (PQ-6, PQ-7, PQ-10 et PQ-11, § 11.2, précise D180, D181 et D583, réponses de l'utilisateur du 2026-11-04) : **technologies du palier 3.** (1) ***Balistique*** = **portée des tireurs et des tours** : aucun tir ne rate aujourd'hui, la formule « touchent mieux les cibles en mouvement » est remplacée (écartés : bonus de dégâts contre cible en mouvement, tir manqué à créer). (2) ***Levée de la garnison*** = **plus de flèches par occupant** (départ +50 %, arrondi) pour le **forum, les centres secondaires et les Bastions** seulement (écartés : toutes les tours, cadence). (3) ***Fortifications*** = **la même ligne que *Maçonnerie*** : même statistique (PV des murs, portes, tours et Bastions), elle exige *Maçonnerie*, son pourcentage est le **total de la ligne** (D583) ; le Bastion compte comme une tour pour *Maçonnerie* (écartés : deux techs indépendantes, Bastion hors *Maçonnerie*). (4) ***Poudre raffinée*** est **cachée aux Légions par un filtre de faction réel** : la colonne `Faction` de `Technologies.csv` n'est lue aujourd'hui que par les tests, donc toute technologie est offerte à tous, y compris celles de l'Aube ; le filtre devient réel pour toutes (écartés : grisée chez les Légions, offerte à tous).

**D745** (§ 11.1, Palier 3 G1 / D711, réponse du 2026-11-08) : **« fais G1 » : la colonne `MinTier` s'applique à toutes les unités ; Homme d'armes, Arbalétrier, Cavalier léger (et Moine) attendent le palier 1.** Branche `tiers` (en cours : `quick_check` `aiwave` rouge antérieur à G1, voir `SiegeInProgress.md`).

**D755** (§ 11.1, Forge F2, précise D695, réponse du 2026-11-09 à `Q-forge-armure` Q1) : **option B : *Maille* couvre toute l'infanterie à pied sauf le Paysan et les héros, tireurs « Distance » compris** (Lancier, Homme d'armes, Moine, Arquebusier, Archer, Arbalétrier) ; ***Barde* = la catégorie Cavalerie** (légère et lourde). Le bonus s'ajoute à l'armure de mêlée et de distance. Table `ForgeArmorCategories` : passer de A à B (une ligne de table) + test. Écartées : A (sans les tireurs « Distance », le défaut codé jusque-là), C (Maille réduit la mêlée seule).

**D756** (§ 11.1, Forge F2, précise D695 et D755, réponse du 2026-11-09, Q11) : **sens des valeurs de la table (I = 10, II = 20) : option A, un pourcentage de coup retiré après l'armure plate, minimum 1, plafond 90 %.** Ce n'est donc pas un point d'armure plate supplémentaire.

**D823** (Spécialisation de palier, SP3, D332, D684, 2026-11-15, réponse à `Q-specialization-ui`) : **B** : un **bouton permanent à l'emplacement de faction** (D201, près du portrait du héros) qui s'allume quand un palier est ouvert et ouvre un petit panneau des deux options ; le compte à rebours en barre sous ce bouton (D684) ; visible sans sélectionner le Forum. Les cases **D (Voie A) et F (Voie B)** de la grille du Forum restent comme **raccourci** (`hol.UI.SpecializationCell`). **Ce n'est pas le défaut codé** (A seul) : un panneau neuf à faire. Journal : `SpecializationInProgress.md`.

**D856** (Technologies, rangée de recherche de la grille de commandes ; 2026-11-19 ~18:20, réponse de l'utilisateur dans la conversation à `Retours\Q-forge-technologies.md` : « A pour la Forge ») : la rangée de recherche d'un bâtiment (cases W X C V) montre **une case par LIGNE de technologies**, pas une case par technologie. Une ligne = une technologie et ses niveaux suivants (chaînés par la colonne `Requires` de `Technologies.csv` : I, puis II, puis III au palier 3, § 11.2) ; les lignes sont dans l'ordre de la table. Chaque case montre le **prochain niveau à rechercher** de sa ligne (le I, puis le II une fois le I recherché, etc. ; les conditions de palier, de coût et de file restent celles de la technologie montrée) ; une ligne dont tous les niveaux sont recherchés garde sa case, marquée faite. Forge : W = attaque de mêlée (Lames affûtées), X = attaque à distance (Empennage), C = armure d'infanterie (Maille), V = armure de cavalerie (Barde). Raison : avec une case par technologie la Forge avait 8 technologies (4 lignes en I et II) pour 4 cases, et Maille I / II et Barde I / II n'avaient aucune case (défaut ancien, trouvé par le test `Test_CGSWResearchRowFits` le 2026-11-19 ; pas dû à la migration). Options écartées : deux rangées de 4 (une case par technologie, pas de place pour le niveau III), laisser tel quel jusqu'au chantier Technologies. Codée en script et dans `main` le 2026-11-19 ; essai `forge_lignes` (Forge 4 cases, Ferme 2, Camp de bûcherons 1) joué par l'utilisateur ~20:10 : OK.

**D905** (Spécialisation, libellés du bouton permanent de spécialisation, précise D823 ; 2026-11-23 18:1x, réponse à `Q-sp3-libelles`, par l'interface de choix) : **B** (et non le défaut codé A) : avant le choix, le bouton dit **`Spécialisation : à choisir`** ; après, une ligne **`Spécialisation : Voie A (palier 1)`** (accent correct, **texte neuf FR / EN / JA dans la table de textes**). Les noms de voies du GDD § 13 par faction se branchent ensuite à la place de « Voie A » (le libellé provisoire reste jusque-là, ligne `Placeholders.txt`). Effet en jeu : le joueur lit l'état sans deviner. Suite : ligne `[ ]` du socle (`HOLSpecializationSlot.as`, `HOLGameScreenScript.as`, table de textes). Journal `SpecializationInProgress.md`.

**D599** (Technologies — File : le II après le I, une seule file avec les unités, 2026-11-01, § 11.1) : **T-Q7 = A, T-Q8 = A** (réponses de l'utilisateur, conformes aux recommandations ; actuel) : **un niveau II ne se met pas en file tant que le I n'est pas fait** (règle d'AoE4 ; aucun coût pris d'avance, rien à défaire si on annule : on revient lancer le II) ; **une recherche passe par la même file que les unités du bâtiment** (T-Q6) et la retient pendant sa durée (*Hallebardes trempées*, 30 s, retient les Lanciers derrière elle ; *Milice de défense* aurait retenu les Paysans) : une vraie décision, chercher quand la Caserne est calme. À revoir seulement si l'essai montre le blocage pénible. Écartés : accepter le II dès que le I est en file (annulation en cascade) ; une recherche à part, en parallèle de la file (seconde barre à répliquer). Précise D583. Journal : `TechnologiesInProgress.md`.

> Note de lecture (découpage des docs, D599) : Précisée par D856 pour l'affichage : une case par ligne de technologies. L'exemple de la *Milice de défense* est périmé (D600).

**D600** (Technologies — La Milice de défense est abandonnée, 2026-11-01, § 11.1) : **T-Q9** (réponse de l'utilisateur : « On oublie ») : **la *Milice de défense* (Centre principal, palier 1) est abandonnée** : plus d'effet « les travailleurs se défendent mieux près des centres » à coder (`WorkerDefence`), plus de case. Les options proposées (moins de dégâts près des Centres, plus de dégâts, plus de PV) ne sont pas retenues. Précise D583 et D129 ; le GDD § 11.1 et `Tools/Data/Technologies.csv` perdent la ligne. Journal : `TechnologiesInProgress.md`.

**D601** (Technologies — Les technologies sans effet sont grisées « Bientôt », 2026-11-01, § 11.1) : **T-Q10 = B, T-Q11 = B** (réponses de l'utilisateur, conformes aux recommandations) : une technologie jouable dont l'effet n'est pas codé **reste dans la grille mais grisée, avec la mention « Bientôt »** (une colonne `Implemented` dans la table `Technologies.csv`, lue par `IsPlayable` et `CheckResearch`) ; elle s'ouvre une à une quand son effet arrive. Cas actuels : la *Cloche d'alarme améliorée* (Centre principal, palier 2, « garnison plus rapide » : il n'y a pas de garnison) et *Hallebardes trempées* (Caserne, sans effet), puis toute technologie dont le mécanisme manque. Le joueur voit ce qui viendra sans rien gaspiller. Écartés : les laisser achetables sans effet ; les retirer des cellules ; lire la Cloche autrement (rappel plus rapide). Précise D583. Journal : `TechnologiesInProgress.md`.

> Note de lecture (découpage des docs, D601) : Partie périmée : « il n'y a pas de garnison » (des bâtiments ont maintenant des places de garnison, D878) ; la *Cloche d'alarme améliorée* reste grisée (`Technologies.csv`, `Implemented` = False).

## Avancement

### Notes de la file

- SP3 voie choisie affichee en permanence (ELROND-1123pi, integ-25, 13fe16a rouge puis bebce63) : texte « Voie A du palier N » + libelle « Specialisation » PROVISOIRES, Retours\Q-sp3-libelles.md [À RÉPONDRE]. RÉPONSE 18:1x : B (D905), ligne [ ] du socle
- 2026-11-16 17:2x ELROND-1116a : texte de la case en cours ('<N> s' / 'Annuler') + noms hol.HUD.Report VERTS (3949fd5, 76ab50a, tiers, merge main 0dde5ec, branche prete) ; preflight specialization_button PASS, debordement corrige VU ; reste : infobulle qui couvre le bas de la case (C++), libelles GDD 13, net a 2 clients ; E-specialization_button [A ESSAYER]

### Historique encore ouvert

- ELROND-1435c (2026-11-29 16:07-16:1x, worktree Elrond, branche voies-1435 creee depuis main c6a68e7, AUCUN commit, sans C++) : ordre 6 (voies) : lignes 110, 66(b), 115 de la file deja faites dans main (ReadView + Forum complet client = HOLSpecializationRead::IsForumCompleteForSlot, bouton Templiers sans jauge, libelles D905) ; reste = C++ (66a secondes depuis coup, 115 infobulle) ou Q-voies-effets-valeurs-1329c ; rien a rougir en script. Rapport Docs\Rapports\ELROND-1435c.md.
- ELROND-1435e (2026-11-29 16:46, voies-1435 0388f68, branche prete) : Chapelle de campagne : ligne FieldChapel (BuildGridSlot -1, hors grille jusqu'au choix de voie) + Gather.FieldChapel rouge VU 16:38 (5f32cca) puis vert 2553/2553 (0388f68) ; reste : deblocage par la voie, Bastion (Q2)
- ELROND-1110 (2026-11-30 11:17-11:29, voies-1110 cfb15c8, depuis voies-1435, sans C++, branche prete) : scenario fieldchapel_cell preflight PASS, VU a l ecran : cellule V page I = Chapelle de campagne, nom reste francais en en et ja (LOCTEXT FieldChapel manquant) ; 2 lignes de lot C++ ajoutees a la File ; Retours/E-fieldchapel_cell.md (LOGIQUE SEULEMENT). Rapport Docs/Rapports/ELROND-1110.md
- GALADRIEL-1110 (2026-11-30 11:29, raise-0953, sans C++) : tests 2580/2580 dont Test_TowerIsResearchedFromTheDoneList VERT vu ; Technologies.uasset regenere (c2af81b) ; reste : LOCTEXT, effet C++, RaiseTimeMs

### Unités et héros

- Palier 3 : G1 à G6 et G14 avancés, suite en tâches ; autres étapes et test de substitution du Canon (G8) à vérifier dans le journal archivé
- Palier 3 G6 f : fiche `Retours\E-deploy.md` encore ouverte (tâche dans `07_UnitesCombatEtControle.md`) ; textes .po de Monter / Démonter à vérifier
- Palier 3 G14 : faction du siège pour l'Arquebusier de l'IA à vérifier (le cerveau lit maintenant `State.GetSlotFaction`)

### Technologies et Moines *(GDD § 11, `TechnologiesInProgress.md`)*

- Reste : icônes (attendent l'art), soin du Moine vu à l'écran d'un client réel (à vérifier) ; WorkerDefence abandonnée (D600), GarrisonSpeed et le reste « Bientôt » (D601) ; armures Maille / Barde = Forge F2 CODEES et vertes dans Haldir (branche `maps`, d880439, 2026-11-09 10:25, DANS main (fusionné avant les fusions groupées du 2026-11-13 soir) : tests 1107/1107, tech_armor 3.2 et 21.6, défaut A de `Retours\Q-forge-armure.md` toujours à confirmer par l'utilisateur) ; vérifié 2026-11-09 (Haldir) : rien d'autre sans C++
- Technologies : recherche des armures par l'IA à vérifier (absente le 2026-11-10)

### Choix de spécialisation de palier, mécanisme commun D07/D332/D684 *(`SpecializationInProgress.md`, dans main 4851635 (2026-11-12))*

- Spécialisation : libellés par faction, 3 options des Templiers et passage réseau à 2 clients à vérifier
- Spécialisation : l'infobulle couvre le bas de la case (C++), à vérifier ; voir la tâche SP3

## Tâches

- [ ] {prio:24 wt:libre} (C++, lot, `voies-cpp-1455@eb56b7d`, NON dans main) liaison `BindDamageRule` jamais appelée et entrées Mass absentes ; rouge 206d369 (2 tests C++ SpecEffects.*) NON VU ; effets sous `hol.Spec.Effects.Enabled` = 0 : à compiler et tester dans le lot. Valeurs de départ = D962 (option A, REPONSES-2-1130, à ajuster en partie) ; dépend aussi du script : fonction `DamageRule` composant les règles de `HOLSpecEffects.as` + point d'appel au démarrage + entrées Mass (sorti de la ligne, engagé depuis N s, distance au Maréchal). **CLOTURE-1130 : COMPILÉ dans Sauron (PASS, 53 s, 17:50) ; tests NON lancés, rouge 206d369 toujours NON VU.**
  - SAURON-1106 (2026-12-01, BILAN-1220) : rouge des 2 tests SpecEffects.* VU 11:27 (2607/2609 par retrait temporaire du crochet, rien a commiter) ; T2 BindDamageRule bloquee : le script ne voit pas UHOLSpecEffectsLibrary (No matching signatures, meme avec IsActive en BlueprintCallable), quick_check tombe a 0/0, cause a trouver ; brouillons Sauron\Docs\SAURON-1106_draft ; vert de HEAD jamais vu ; Sauron SAUTE par la synchro de cloture (1 fichier suivi non commite).
- [ ] {prio:46 wt:libre} (D941, REPONSES-1200, Voies) effets de combat des voies Fer / Foi / Pierre : proposer la liste complète des valeurs de départ (charge, contre les engagés, taille du contingent, rayon ; exemples +15 % / +20 %), une cvar par valeur, une règle script par effet + test rouge (script d'abord ; C++ seulement pour un effet par entité et par pas) ; GDD D133 l.1772-1779.
- [?] {prio:128 wt:Arwen} (Arwen, ARWEN-1125mh, spec-voie-1125m) D902 : WIP d43fc39 DANS main, ancetre de 5c6259f (tests 2335/2335 le 2026-11-26 11:56) ; ARWEN-1128a 2026-11-28 : spec_voie_queue preflight PASS 10:15 ; quick_check et regen_tables NON rejoues le 11-28 (a lancer par la session principale pour cocher)
- [ ] {prio:157 wt:Elrond} (D823 Q-specialization-ui = B) SP3 : bouton permanent a l'emplacement de faction (D201) ; ARWEN-1123c/1123d (integ-37) : REGLES + WIDGET FAITS en script (UI\HOLSpecializationSlot.as, bouton/panneau/barre dans BuildFactionSlot/RefreshFactionSlot de HOLGameScreenScript.as, clic -> ServerStartSpecialization/ServerCancelSpecialization, lecture unique HOLSpecializationSlot::ReadView VIDE tant que AHOLPlayerState::GetSpecialization n'est pas UFUNCTION) ; RESTE : liaison C++ (lot groupe ELROND-1123d, ligne 30 (b)) pour remplir ReadView (vue, palier de faction, Forum complet), scenario specialization_slot (hol.Cheat.Specialization + hol.Mouse.Click, preflight) apres la liaison ; bouton cache avec le panneau de faction (faction sans jauge)
  - SP3 lecture reelle (ELROND-1123pd, integ-25, 58107c2 rouge 2143/2144 puis 203e977 vert) : ReadView(Controller, Slot) lit GetSpecialization + GetTier + GetSlotFaction ; bForumComplete = true provisoire (TYPES_A_EXPOSER) ; RESTE : scenario specialization_slot
  - ELROND-1435a 15:0x (spec-voie-1435, rouge cc8c533 VU 15:04 2542/2543, correctif e765f11) : ReadView rempli en jeu (specialization_slot preflight PASS, 3 PNG vus) ; bug « bouton cache hors Aube » corrige (SlotHasButton) ; RESTE : scenario Templiers a rejouer
  - ELROND-1435c 16:1x (voies-1435 depuis main c6a68e7, sans commit) : lignes 110 et 66(b) FAITES (ReadView lit GetSpecialization + GetTier + GetSlotFaction + IsForumCompleteForSlot, HOLSpecializationSlot.as:85-110 ; tests HOLSpecializationSlot_Test.as:182 ; scenarios specialization_slot et specialization_slot_templars) : a cocher [x] par la session principale ; ligne 115 : reste C++ (infobulle sur le bas de la case) et net a 2 clients ; 66(a) = C++ (AHOLBuilding sans lecteur de coups) ; effets Templiers = Q-voies-effets-valeurs-1329c ; effets Aube Bastion / Chapelle de campagne / Autel du Jugement / Crypte des saints (Veille des saints) : aucun code script, valeurs GDD 13.2 a regler en test (non sur la file).
  - ELROND-1435d 16:1x (voies-1435 c6a68e7, sans commit, sans code) : ordre 4 Aube : Bastion / Chapelle de campagne / Autel du Jugement / Crypte des saints, AUCUN ne se code en script seul (chaine : HOLGatherProcessor.cpp:380 pour la ferme de la Chapelle, aucun appel de soin ou de PV de batiment cote script, Jugement et Veille = HOLDawnPowers hors perimetre) ; Q posee : Retours\Q-aube-batiments-valeurs-1435d.md (ligne FieldChapel + valeurs du Bastion, defaut A) ; lot C++ a ecrire : voir Docs\Rapports\ELROND-1435d.md
- [ ] {prio:164 wt:Elrond} (C++) SP3 bouton de specialisation du Forum (SpecializationInProgress.md) : ELROND-1115h SP3 VERT (a28395b, DANS main 78891c6) ; ELROND-1115i scenario specialization_button preflight PASS (76600b7, E-specialization_button [A ESSAYER]) ; suivant : texte de la case en cours qui deborde (C++), libelles GDD 13, net a 2 clients (worktree Elrond, tiers) ; essai specialization_button joue par l'utilisateur 2026-11-16 : OK (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:166 wt:Elrond} (C++, Elrond) Palier 3 : G6 fini cote agent, E-deploy [À ESSAYER] VU À L'ÉCRAN ; aucun agent actif ; reste = decision du projectile du coup de siege (presentation) + essai E-deploy par l'utilisateur ; tiers DANS main ; Palier3InProgress.md.
  - ELROND-1120pe 16:0x : aucune ligne Elrond sans C++ restante ; D869b : scenario deploy corrige (wait 0.3 avant deploying / packing, test deploy_timing_test.ps1 rouge 737a45a puis vert, integ-25), non rejoue ; reste rejeu cache + PNG
  - ELROND-1121a 10:56 : FAIT sans C++ (integ-25 0acd77c test rouge + 5375b7a) : deploy.txt wait 0.3 avant deploy_move_unmounting, FocusNear 3000 1500 (l. 10, 17) ; preflight deploy PASS, PNG vus ; Placeholders.txt l. 203 couvrait deja T_Unit_*.
  - ELROND-1121b 11:0x : verifie sans code : ligne garnison portrait DANS main (56c4496, 65ebacd, d3fcb3e : cadre, icones, case 7) ; F7 4c IA : HOLPlayerOrders est maintenant script (l appelant n est plus C++) mais AUCUNE tour a places en table (GarrisonSlots 0 partout) -> bloque par TowerWood F8, 4d idem ; SP3 DANS main ; aucune ligne Elrond sans essai / reponse / TowerWood / C++ ; Docs\Rapports\ELROND-1121b.md
  - ELROND-1120sa 23:0x : D869b barre de montage a 0 a 0,3 s + 2e cycle sur Montage : FWatch (horloge a l ordre), rouge c7affed, vert 5cbbf40 (integ-25) ; reste quick_check -Parts tests puis rejeu deploy ; Docs\Rapports\ELROND-1120sa.md
  - ELROND-1122a 16:3x : FAIT sans C++ (integ-25 90ff8d3) : deploy.txt waitlog phase 0 -> 1 + hits a building apres l ordre lointain, deploy.look 4 points deploy_far_* ; rouge NON vu (rejeu cache vert, montage 16 s apres l ordre) ; reste etape 9 moitie B ; Docs\Rapports\ELROND-1122a.md
  - ELROND-1122c/1122d 17:0x : FAIT sans C++ (integ-25 57082ea) : 2e Maison a (3000,-6500), marche ~2300 cm (11,5 s) prouvee par le journal, OrderGround, camera replacee avant chaque clic droit (pan exposure) ; reste : un preflight deploy final (le dernier correctif de camera n est pas rejoue), recette independante ; Docs\Rapports\ELROND-1122d.md
  - ELROND-1122b 16:4x : FAIT sans C++ (integ-25 d578f88) : etape 9 moitie B VERTE (montage tout seul a l arrivee), far_* recadre, preflight PASS 91 s ; reste far_walking/midway a re-sequencer ; Docs\Rapports\ELROND-1122b.md
- [?] {prio:229 wt:Glorfindel} (C++, dire à l'utilisateur AVANT) Palier 3 G1 : points d'appel de MinTier (production, grille, IA) ; Homme d'armes, Arbalétrier, Cavalier léger au palier 1 ; `Palier3InProgress.md`.
- [ ] {prio:306 wt:libre} (avec C++, lot, HALDIR-0953c, voies-1435 dans main) griser la case V (Chapelle de campagne) sans la voie B du palier 1 : champ voie dans FHOLGridContextView (HOLCommandGrid.h) + remplissage C++ + regle script GetAgeBuilding (HOLCommandGridRules.as:402) ; LOCTEXT FieldChapel dans HOLGameNames.cpp ; l'IA ne pose pas la Chapelle (decision de design, Q-voies-chapelle-0953b sans reponse : defaut code applique)

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [Palier3InProgress.md](../../../Docs/Archive/Journaux/Palier3InProgress.md).
Ancien journal (archivé tel quel) : [SpecializationInProgress.md](../../../Docs/Archive/Journaux/SpecializationInProgress.md).
Ancien journal (archivé tel quel) : [TechnologiesInProgress.md](../../../Docs/Archive/Journaux/TechnologiesInProgress.md).
