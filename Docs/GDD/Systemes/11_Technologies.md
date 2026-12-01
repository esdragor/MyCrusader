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

- **Palier 3 commun (§ 11.2, D179-D181), 2026-11-04 : dossier COMPLET, PRÊT À LANCER, RIEN codé** ; attend un worktree (l'utilisateur le prépare) ; ordre : palier forcé par commande, colonne de palier pour toutes les unités (change le jeu : Homme d'armes / Arbalétrier / Cavalier léger au palier 1), pénétration d'armure, Arquebusier, surcharge de rôle par faction, règle puis état monté / démonté du Trébuchet (bouton + automatique, portée minimale), Trébuchet, Canon, Bastion (après les Fortifications), technologies III, *Poudre raffinée* + filtre de faction, *Fortifications* / *Balistique* (portée) / *Contrepoids* / *Levée de la garnison*, IA par niveau, visuel, plafond de niveau à 9 en dernière étape (G0 à G16) ; décisions numérotées D710 à D716 au GDD ; PQ-1 à PQ-14 TOUTES tranchées ; reste les chiffres, proposés à chaque étape *(`Palier3InProgress.md`)*
- Palier 3 G5, moitié script (règle de l'engin déployable : `HOLDeployRules.as`, états, ordres, bouton, portée minimale, Contrepoids) : FAITE, `galadriel-tab` 5edaf11 (test rouge 2715441), `tests` 993/993, pas dans `main` ; valeurs proposées dans `Retours\Q-trebuchet-deploy.md` ; reste la jumelle C++ (Galadriel, 2026-11-05 soir) ; **jumelle C++ FAITE le 2026-11-11 14:32 (Elrond-24, branche tiers, test rouge 4a70e50, règle f5c30e4, `tests` 1157/1157, DANS main (fusionné avant les fusions groupées du 2026-11-13 soir)) ; **G6 étape a FAITE le 2026-11-11 14:53 (Elrond-25, branche tiers, test rouge 308c1e6, processeur 82106f0 : fragment d'état de déploiement + `UHOLDeployProcessor` lisant Decide/Apply/Advance, `tests` 1158/1158 + aiserver, DANS main (fusionné avant les fusions groupées du 2026-11-13 soir)) ; reste G6 b à f (quelle unité porte le fragment, ordres du joueur, bouton, réseau, scénario deploy)**
- Palier 3 G6 b/c (Elrond-28, branche tiers, 2026-11-11 16:34) : VERTES et commitees, tiers = 48d5b99 (cvar hol.Siege.Deployable, fragment a la naissance de la Mangonnelle, refus de tir, vitesse nulle hors Packed ; cause du rouge = harnais du test, step index) ; tests 1166/1166 + aiserver ; reste G6 d (bouton Monter/Demonter), e (replication), f (scenario) ; DANS main (fusionné avant les fusions groupées du 2026-11-13 soir)
- Palier 3 G6 e + G4 filtre Faction (ELROND-1113, branche tiers 64ac8e2, 2026-11-13 12:45) : COMPILES, tests 1202/1202 ; net ROUGE 3/3 sur un timeout 'Group 1: created' (touche Maj simulee relachee trop tot, machine chargee, a reverifier) ; G6 f : preflight deploy FAIL (la Mangonnelle reste demontee apres D), Retours\E-deploy.md LOGIQUE SEULEMENT ; DANS main depuis la fusion groupée 2026-11-13 21:23 (15bbd25) ; detail Palier3InProgress.md ; 13:58 ELROND-1113c : en partie l'engin SE MONTE (journal HOLDeployProcessor), le FAIL deploy vient du waitlog D=Pack du scenario ; bug D-pendant-marche corrige (test 9758e29, fix 27d91a4), build PASS, tests 1203/1203 ; reste : corriger deploy.txt + preflight + PNG.
- Palier 3 G6 d (Elrond-29, branche tiers, 2026-11-11 16:55) : bouton Monter / Demonter ecrit (test rouge de921d5 vu rouge ; lot vert en build et tests a l'ecriture, voir Palier3InProgress.md) ; reste e (replication), f (scenario), textes .po ; Q-palier3-deploy-button.md TRANCHEE D777 (case D, Monter / Demonter).
- Palier 3 G1 (Elrond-16, branche tiers, 2026-11-08 11:10-11:30) : les 9 rouges de tests corriges, tests 1099/1099, scenarios cavalry/monk/monk_vow forcent hol.Cheat.Tier 1, scenario unit_tiers (preflight PASS, PNG vus, touche Z), fog_trees_real retire ; fog fusionnee dans tiers (aiwave corrige) ; quick_check -Parts production,combat,aiwave,net,tests ENTIEREMENT VERT sur tiers (Elrond-18, 2026-11-08 12:25, tests 1104/1104, net 2 clients PASS x2) : tiers pret a fusionner ; HOLSiege::Check non fondu ; DANS main (journal : Palier3InProgress.md).
- Palier 3 G3 / G4 (Elrond-19, tiers, 2026-11-09 09:15-09:30) : NON FAITS, ils exigent du C++ (G3 depend de la colonne `ArmorPenetration` de G2 qui n'existe nulle part, des textes de `HOLGameNames.cpp` et de `HOLAIOrders.h` ; G4 n'a ni ligne Canon ni ligne Arquebusier a surcharger et son test d'effet est un test C++) : a faire dans un lot C++ G2+G3+G4 ; question `Retours\Q-arquebusier-valeurs.md` (valeurs + penetration contre batiment, defaut A / B) ; essais unit_stats_attack et unit_stats_attack_enemy rejoues (preflight PASS, 10 PNG vus, `E-unit_stats_attack*.md`) ; journal : Palier3InProgress.md.
- Palier 3 G2 + G3 (Elrond-20, branche tiers 4bd9dd2, 2026-11-09 16:15-16:55, C++) : G2 penetration d'armure et G3 Arquebusier FAITS (test rouge 5d53cef, correctif 868d22e, Dawn seul a854a6d), build PASS, tests 1128/1128 + production + combat verts, tables regenerees, main fusionne dans tiers, DANS main (fusionné avant les fusions groupées du 2026-11-13 soir) ; scenario arquebusier FAIT (Elrond-21, tiers af0a7a7, preflight PASS, PV 155 -> 117 vus, Retours\E-arquebusier.md [A ESSAYER]) ; G14 Arquebusier : Retours\Q-ai-arquebusier.md [A REPONDRE] (l'IA n'en produirait jamais telle quelle) ; reste : G4 (faction de substitution), jumelle C++ de G5, G14 apres la reponse ; detail Palier3InProgress.md
- Palier 3 arquebusier, note 5 du scenario (Elrond-22, branche tiers, 2026-11-10 10:05-10:25, sans C++) : note 5 ajoutee (explique le duel : 155 -> 117 -> 79 -> 41, l Homme d armes court et frappe l Arquebusier de 70 PV), build de rattrapage PASS, preflight arquebusier PASS, PNG rouverts et vus, `quick_check -Parts values` VERT ; aucun reglage touche (Q-arquebusier-valeurs a l utilisateur) ; journal ScenariosInProgress.md
- Palier 3 G4 (Elrond-23, branche tiers, 2026-11-11 13:30, C++) : FAIT cote code, tiers prete (e853945, DANS main (fusionné avant les fusions groupées du 2026-11-13 soir)) ; le mecanisme de roles par faction existe deja (colonne Faction + FilterProduces + IsUnitOpenTo) ; trou reel corrige = filtre de l IA pour une faction sans regle propre (Fire lit comme Dawn) ; test rouge 5b1abf5 vu rouge, correctif 24ab0ff, build PASS, tests 1146/1146 + aiserver + aiduel ; reste : test de substitution du Canon (G8) ; question Retours\Q-palier3-g4-roles.md TRANCHEE D779 (C : colonne Faction maintenant) ; journal Palier3InProgress.md
- Palier 3 G14 (Arwen, branche d751-root, 2026-11-09 17:3x, sans C++) : l IA prevoit l Arquebusier (part 1/7 au palier 3, Aube seule, reponse A) en script, tests verts (melange a 7 parts + filtre Legions) ; **d751-root NON FUSIONNABLE** : aucune lecture robuste de la faction du slot cote script, Data.Army.Faction reste Dawn ; reste un petit lot C++ (champ Faction dans FHOLAISummary rempli par HOLFactionRules::GetSlotFactionKey, copie dans le cerveau, test rouge IA Legions) ; enonce dans Palier3InProgress.md.

### Technologies et Moines *(GDD § 11, `TechnologiesInProgress.md`)*

- T1-T7 (table, recherche, effets, IA avec retards D648 / D657), Chapelle et Moine, « Bientôt » : dans `main`
- Reste : icônes (attendent l'art), soin du Moine vu à l'écran d'un client réel (à vérifier) ; WorkerDefence abandonnée (D600), GarrisonSpeed et le reste « Bientôt » (D601) ; armures Maille / Barde = Forge F2 CODEES et vertes dans Haldir (branche `maps`, d880439, 2026-11-09 10:25, DANS main (fusionné avant les fusions groupées du 2026-11-13 soir) : tests 1107/1107, tech_armor 3.2 et 21.6, défaut A de `Retours\Q-forge-armure.md` toujours à confirmer par l'utilisateur) ; vérifié 2026-11-09 (Haldir) : rien d'autre sans C++
- 2026-11-10 (Faramir-24, sans C++) : dossier rouvert (T9) : F2 armures option B DANS main ; Légions 0/4 technologies dans la table, armures absentes de l'IA ; question `Retours\Q-technologies-legions.md` (lieu de recherche, défaut A)

### Choix de spécialisation de palier, mécanisme commun D07/D332/D684 *(`SpecializationInProgress.md`, dans main 4851635 (2026-11-12))*

- 2026-11-12 11:56 (HALDIR-1112f, sans C++) : chapitre A2 OUVERT ; SP0 relevé (aucun code ; palier = `AHOLGameState::GetTier`) + SP1 règles pures `Script/Specialization/HOLSpecializationRules.as` FAITES (rouge 567fd50, vert 1124a13, tests 1193/1193, values PASS) ; Q-specialization (deux paliers à la fois, Forum à terre : défauts A codés) ; suivant SP2 C++ (état répliqué, RPC serveur) ; dans main 4851635 (2026-11-12)
- 2026-11-13 12:33 (HALDIR-1113b, maps, sans C++) : tests des délais 30/45/60 s durcis aux bornes exactes (pas de simulation, pas long, pause Forum, reprise après annulation, Templiers) : verts d'emblée (aucun trou), 22dbb3b, tests 1207/1207 ; suite C++ SG2 et bSitesLaidByMaps journalisée (SignalsInProgress.md, MapsInProgress.md), non codée ; DANS main (fusionné avant les fusions groupées du 2026-11-13 soir)
- 2026-11-15 13:18-13:38 ELROND-1115h (tiers, C++) : SP3 VERT : cases D/F de la grille du Forum principal (Voie A/B du palier ouvert ; en cours = N s + Annuler) -> RequestSpecialization / RequestCancelSpecialization ; test Specialization.ForumGrid vu ROUGE 13:30 (1312/1313), vert tests,net 13:38 ; Q-specialization-ui [A REPONDRE] (defaut A, cvar hol.UI.SpecializationCell=6) ; reste : libelles GDD 13 par faction (provisoires Voie A/B), Templiers 3 options, barre hors grille si Q=B, scenario specialization_button + preflight, net a 2 clients (commit a28395b, DANS main 78891c6, fusion groupee n6)
- 2026-11-15 14:12 ELROND-1115i (tiers, sans C++) : scenario specialization_button (vrai clic case D, depart puis Annuler) : rouge a392b65, scenario 76600b7, preflight PASS 14:09, E-specialization_button [A ESSAYER] ; defaut vu : texte de la case en cours deborde (besoin C++ note au journal) ; DANS main da3054c (fusion finale n7)
- 2026-11-15 14:26 ELROND-1115j (tiers, C++) : arret seance ; case specialisation en cours (2 lignes) + hol.HUD.Report : test ForumGrid etendu VU ROUGE 14:26 (1319/1320), correctif NON ecrit, RIEN commite (rouge dans l'arbre Elrond, journal SpecializationInProgress.md)
- 2026-11-16 15:03-17:2x ELROND-1116a (tiers, C++) : case specialisation en cours = '<N> s' / 'Annuler' (2 lignes), cases nommees dans hol.HUD.Report (SpecializeT1A / CancelSpecializationT1A) : 3949fd5 + 76ab50a, rouge VU 16:39 (1319/1320), vert tests 1320/1320 17:17 ; merge main 0dde5ec ; preflight specialization_button PASS 17:18, debordement corrige VU ; reste : l infobulle couvre le bas de la case (C++, non fait : arret du C++ le 2026-11-16) ; E-specialization_button [A ESSAYER] ; DANS main f782517 (FUSION-1116a).

### GDD

- **Spécialisations de palier : technologie ou bâtiment (D683, 2026-11-04)** : étiquette posée sur les 29 options de § 13.2 à § 13.6 ; coûts tranchés (technologie = le choix suffit, bâtiment = ressources comme tout bâtiment) ; **délai de déblocage D684 : 30 / 45 / 60 s selon le palier, lancé au Forum, en parallèle (barre à part), annulable avant la fin** ; les 9 commanderies des Templiers sont des technologies ; plus rien d'ouvert sur ce point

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
