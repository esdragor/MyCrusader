# 11.2 Tronc commun du palier 3 *(D180, D181, D187, D710, D715)*

[GDD](../../../../GDD.md) > [Technologies](../11_Technologies.md) > Tronc commun du palier 3

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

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
| **Académie** | *Fortifications* (murs, portes, tours et Bastions +PV ; exige *Maçonnerie* *(D715)*) ; *Balistique* (tireurs et tours tirent plus loin *(D715 : aucun tir ne rate aujourd'hui, la formule « touchent mieux les cibles en mouvement » est remplacée par la portée)*) |
| **Atelier de siège** | *Contrepoids* (Trébuchet monté et démonté plus vite) |
| **Forum** | *Levée de la garnison* (centres et Bastions garnis tirent plus de projectiles) |

Technologies propres du palier 3 : vues avec la spécialisation de chaque faction.

## Décisions

**D710** (PQ-1, PQ-2 et PQ-14, § 11.2 et § 17, précise D180, D181, D337 et D690, réponses de l'utilisateur du 2026-11-04) : **palier 3 commun : périmètre, plafond de niveau, ordre.** (1) Le dossier `Palier3InProgress.md` couvre le **socle commun seul** : *Bastion*, Trébuchet, Canon, Arquebusier et les technologies communes (Forge III, camps et ferme III, *Poudre raffinée*, *Fortifications*, *Balistique*, *Contrepoids*, *Levée de la garnison*) ; les variantes (*Cracheur de bile*, *Bombarde*, *Arquebusier de la Forge*, poudre maltaise, *Ossuaire*) restent aux dossiers de faction, branchées sur un **emplacement de surcharge par faction** posé ici. (2) Le palier 3 (niveau 9 du héros) est **inatteignable** aujourd'hui (niveau maximal 6, § 17) : le dossier construit tout derrière une **commande de développement qui force le palier**, et sa **dernière étape lève le plafond à 9** (table d'XP prolongée, valeurs provisoires, niveaux 7 à 9 sans capacité nouvelle : elles viennent du chantier héros). (3) Si le mécanisme du choix de palier (D690) n'existe pas à ce moment, le palier 3 s'ouvre avec le **seul tronc commun** (comme les Héritiers, D337) et la spécialisation s'y ajoutera. Écartés : palier 3 par commande seulement (invisible aux joueurs), plafond levé en première étape, Cracheur de bile dans ce dossier, dossier sans Bastion, attendre le choix de palier.

**D715** (PQ-6, PQ-7, PQ-10 et PQ-11, § 11.2, précise D180, D181 et D583, réponses de l'utilisateur du 2026-11-04) : **technologies du palier 3.** (1) ***Balistique*** = **portée des tireurs et des tours** : aucun tir ne rate aujourd'hui, la formule « touchent mieux les cibles en mouvement » est remplacée (écartés : bonus de dégâts contre cible en mouvement, tir manqué à créer). (2) ***Levée de la garnison*** = **plus de flèches par occupant** (départ +50 %, arrondi) pour le **forum, les centres secondaires et les Bastions** seulement (écartés : toutes les tours, cadence). (3) ***Fortifications*** = **la même ligne que *Maçonnerie*** : même statistique (PV des murs, portes, tours et Bastions), elle exige *Maçonnerie*, son pourcentage est le **total de la ligne** (D583) ; le Bastion compte comme une tour pour *Maçonnerie* (écartés : deux techs indépendantes, Bastion hors *Maçonnerie*). (4) ***Poudre raffinée*** est **cachée aux Légions par un filtre de faction réel** : la colonne `Faction` de `Technologies.csv` n'est lue aujourd'hui que par les tests, donc toute technologie est offerte à tous, y compris celles de l'Aube ; le filtre devient réel pour toutes (écartés : grisée chez les Légions, offerte à tous).

## Avancement

- Palier 3 : G1 à G6 et G14 avancés, suite en tâches ; autres étapes et test de substitution du Canon (G8) à vérifier dans le journal archivé
- Palier 3 G6 f : fiche `Retours\E-deploy.md` encore ouverte (tâche dans `07_UnitesCombatEtControle.md`) ; libellés Monter / Démonter et face de montage en cours (`DeployMounting` / `DeployDismounting`) localisés fr / en / ja DANS main (INTEG-180, 9d7e2fcef)
- Palier 3 G14 : origine de `Summary.Faction` TRACÉE (ARWEN-1810) : `HOLAIBrain.as:345` ← `ReadAISummary` ← `HOLAISummary.cpp:572` = `ResolveKey(GetSlotFactionKey(World, Slot))` ← `AHOLGameState` launch config (Templiers / Feu / Dragon / Ombre lus comme Aube) ; filtre `HOLAIArmy.as:311, 621`. Reste : aucun test de bout en bout config → `Summary.Faction` (aucune liaison script pour régler la faction d'un siège en monde de test : lot C++ `TYPES_A_EXPOSER`)
- Palier 3 G7-G8 (GALADRIEL-1320, branche palier3-1255, 42796bf5e) : lignes Trébuchet et Canon + 13 techniques en données, prêt à fusionner ; reste production par faction, filtre Poudre raffinée, effets, plafond héros 9 (C++)

## Tâches

- [ ] {prio:166 wt:Elrond} (C++, Elrond) Palier 3 : G6 fini cote agent, E-deploy VU À L'ÉCRAN et ESSAYÉ PAR L'UTILISATEUR : OK le 2026-12-12 (REPONSES-1322, fiche archivée Docs\Archive\Retours_2026-12-12\E-deploy.md) ; aucun agent actif ; reste = projectile du coup de siege (presentation), tranché D1060 = A (VisuelEtAnimations.md prio:97) ; tiers DANS main ; Palier3InProgress.md.
  - ELROND-1120pe 16:0x : aucune ligne Elrond sans C++ restante ; D869b : scenario deploy corrige (wait 0.3 avant deploying / packing, test deploy_timing_test.ps1 rouge 737a45a puis vert, integ-25), non rejoue ; reste rejeu cache + PNG
  - ELROND-1121a 10:56 : FAIT sans C++ (integ-25 0acd77c test rouge + 5375b7a) : deploy.txt wait 0.3 avant deploy_move_unmounting, FocusNear 3000 1500 (l. 10, 17) ; preflight deploy PASS, PNG vus ; Placeholders.txt l. 203 couvrait deja T_Unit_*.
  - ELROND-1121b 11:0x : verifie sans code : ligne garnison portrait DANS main (56c4496, 65ebacd, d3fcb3e : cadre, icones, case 7) ; F7 4c IA : HOLPlayerOrders est maintenant script (l appelant n est plus C++) mais AUCUNE tour a places en table (GarrisonSlots 0 partout) -> bloque par TowerWood F8, 4d idem ; SP3 DANS main ; aucune ligne Elrond sans essai / reponse / TowerWood / C++ ; Docs\Rapports\ELROND-1121b.md
  - ELROND-1120sa 23:0x : D869b barre de montage a 0 a 0,3 s + 2e cycle sur Montage : FWatch (horloge a l ordre), rouge c7affed, vert 5cbbf40 (integ-25) ; reste quick_check -Parts tests puis rejeu deploy ; Docs\Rapports\ELROND-1120sa.md
  - ELROND-1122a 16:3x : FAIT sans C++ (integ-25 90ff8d3) : deploy.txt waitlog phase 0 -> 1 + hits a building apres l ordre lointain, deploy.look 4 points deploy_far_* ; rouge NON vu (rejeu cache vert, montage 16 s apres l ordre) ; reste etape 9 moitie B ; Docs\Rapports\ELROND-1122a.md
  - ELROND-1122c/1122d 17:0x : FAIT sans C++ (integ-25 57082ea) : 2e Maison a (3000,-6500), marche ~2300 cm (11,5 s) prouvee par le journal, OrderGround, camera replacee avant chaque clic droit (pan exposure) ; reste : un preflight deploy final (le dernier correctif de camera n est pas rejoue), recette independante ; Docs\Rapports\ELROND-1122d.md
  - ELROND-1122b 16:4x : FAIT sans C++ (integ-25 d578f88) : etape 9 moitie B VERTE (montage tout seul a l arrivee), far_* recadre, preflight PASS 91 s ; reste far_walking/midway a re-sequencer ; Docs\Rapports\ELROND-1122b.md
- [x] {prio:167 wt:Celeborn} (C++, lot C++ groupé) Palier 3 G6 f : localiser la face de montage en cours (`HOLGameScreen.cpp:1061` `FText::FromString` `Montage…` / `Démontage…`, pas de LOCTEXT donc français dans toutes les langues) : LOCTEXT `Mounting` / `Dismounting` + .po en / ja (Mount... / Dismount...) ; la barre `[####----]` reste telle quelle ; test script sur Game.po après gather. -> Docs/GDD/Systemes/11_Technologies/Palier3.md
- [ ] {prio:168 wt:libre} (données + script, C++ pour la simulation, Palier 3, D710 (1)(2), D715 (1)(2)(3), D180, D181, D716 ; GALADRIEL-1320 13:3x FAIT sur palier3-1255 : test rouge 0460def4a puis 42796bf5e = 13 techniques de palier 3 (Technologies.csv), Trebuchet et Cannon (UnitTypes.csv), placeholders_map + Placeholders.txt, .uasset régénérés ; RESTE : production Trébuchet / Canon par faction (Produces de SiegeWorkshop : le test Légions épingle Ram + Mangonel), filtre de faction de Poudre raffinée (D715 (4)), effets des 5 techniques propres (Implemented False), plafond du héros à 9 (HOLHeroXPRules.h:32 = lot C++ TYPES_A_EXPOSER), étapes G10-G16) -> Docs/GDD/Systemes/11_Technologies/Palier3.md

## Journal

Détail daté, le plus récent en dernier.
- CELEBORN-1423 14:3x : G6 f textes .po VÉRIFIÉS sans code (Grep worktree walls-1520, Content/Localization/Game/{fr,en,ja}/Game.po l. 3728-3752 / 3777-3800) : `HOLGameScreen,Deploy` Monter / Deploy / 展開, `Pack` Démonter / Pack up / 撤収, `DeployName` Monter l'engin / Deploy the engine / 兵器を展開, `PackName` Démonter l'engin / Pack up the engine / 兵器を撤収, `DeployEffect` et `PackEffect` traduits ; clés utilisées en HOLGameScreen.cpp:1300-1304 (LOCTEXT). TROU : la face pendant le montage (ReadDeployFace, l. 1061) est `FText::FromString` `Montage\u2026` / `D\u00E9montage\u2026` : jamais traduite (en / ja voient du français) ; correctif dans un .cpp = lot C++, tâche prio 167 ci-dessus ; aucun test rouge (pas de texte .po manquant). Note : en dit Deploy / Pack up, pas Mount / Dismount (choix de traduction, non tranché ici).
- CELEBORN-1449 15:0x : G6 f fait sur walls-1520 : 3ed2e8126 (test HeroesOfLiberty.Localization.DeployFaceTranslated, lit les Game.po fr/en/ja ; rouge vu au niveau fichier : 0 occurrence de DeployMounting, pas rejoue a l'execution) puis b41136a8f (LOCTEXT DeployMounting / DeployDismounting dans HOLGameScreen.cpp ReadDeployFace, entrees .po fr/en/ja + fill_po.py : Mounting... / Dismounting... / 設置中… / 撤収中…). Archives, manifest et locres a regenerer par GatherText a l'integration (comme d'habitude). Test du .po, pas de test de la chaine rendue.
- 2026-12-09 20:2x INTEG-180 (Haldir) : G6 f DANS main, main = 9d7e2fcef (ff). Branche deploylabels-1520 depuis main : cherry-picks 0d3252703 (rouge, = 3ed2e8126) et 7033c6161 (= b41136a8f), puis 0bfe95897 (GatherText -> fill_po.py -> GatherText en -Hidden, projet de passage sans module comme ARWEN-1522 : manifest 756 -> 773 textes, 0 clé sans traduction en fr / en / ja). integrate.ps1 PASS 819 s : rouge HeroesOfLiberty.Localization.DeployFaceTranslated VU (2794/2795), verts 2795/2795, parts net,build PASS. Le glissement arrière en mêlée de walls-1520 n'est PAS venu (walls-1520 reste hors main).
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 ajoutée (prio:168).
- GALADRIEL-1320 13:3x : G7-G8 données faites sur palier3-1255 : rouge 0460def4a (technology_table_test.py : 25 problèmes, grille 32 -> 45 lignes, Trebuchet / Cannon absents de UnitTypes.csv), vert 42796bf5e (13 lignes Technologies.csv : Forge III 4, camps et ferme III 4, RefinedPowder, Fortifications (exige Masonry, 40 %), Ballistics, Counterweight, GarrisonLevy ; Trebuchet et Cannon MinTier 3, valeurs provisoires ; placeholders_map + Placeholders.txt ; regen_tables.ps1 exit 0, Technologies 45 lignes, UnitTypes). Les 8 III réutilisent des stats codées donc Implemented True (jouables) ; les 5 propres False. NON FAIT : Produces de SiegeWorkshop (legions_roster_test.py épingle Ram + Mangonel : production par faction = question de design), filtre de faction de Poudre raffinée (colonne Faction à une seule valeur), plafond 9 = C++ HOLHeroXPRules.h:32 constexpr MaxLevel = 6 (lot C++, TYPES_A_EXPOSER). Test script grep HOLCommandGrid_Test.as : aucun Trebuchet / Cannon à ajouter ; quick_check.ps1 non lancé (non demandé).
