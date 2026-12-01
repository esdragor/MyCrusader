[GDD](../../../GDD.md) > Orientation technique

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

> **Sous-documents** : [Bâtiments et construction](16_OrientationTechnique/BatimentsEtConstruction.md) ; [Déplacement et contournement](16_OrientationTechnique/DeplacementEtContournement.md) ; [Récolte des Paysans](16_OrientationTechnique/RecolteDesPaysans.md) ; [Armée et combat](16_OrientationTechnique/ArmeeEtCombat.md) ; [Héros dans la simulation](16_OrientationTechnique/HerosDansLaSimulation.md) ; [Cœur de la simulation et réseau](16_OrientationTechnique/SimulationEtReseau.md) ; [Rendu](16_OrientationTechnique/RenduDesUnites.md).

## 16. Orientation technique

**Version du moteur *(décision D214)* : Unreal Engine 5.8** (dernière version d'Unreal 5). Le projet, créé en 5.4, est migré avant le premier chantier de code.

### 16.1 Unreal Engine + Gameplay Ability System

Architecture conceptuelle :
`HÉROS → Ability Sets RTS → Ability Sets Duel → Attributes → Gameplay Effects → Gameplay Tags`

**Exemples de Gameplay Tags :**

```
Hero.State.Alive        Hero.State.Dead        Hero.State.Respawning
Hero.Mode.RTS           Hero.Mode.Duel
Hero.Duel.InProgress    Hero.Duel.Protected
Civ.Tier.1              Civ.Tier.2             Civ.Tier.3
Army.Commanded
Faction.OrderOfDawn     Faction.BlackLegions
Event.Volcano.Active
```

**Niveau et paliers *(décision D34)* :**

- Le **niveau** et l'**XP** du héros sont des **données de la simulation** (`Level`, `XP`), pas des attributs GAS *(D535, qui révise D34)*. Les capacités et effets qui dépendent du niveau les lisent, par exemple via une `CurveTable` indexée sur `Level`.
- Seuls les **3 paliers de civilisation** devaient être des tags GAS (`Civ.Tier.1` à `Civ.Tier.3`) ; ces tags sont abandonnés *(D1022)*, un palier ouvert ne se referme jamais.
- Les tags de palier sont portés par le **joueur / la civilisation**, pas par le héros. Ils restent valides pendant sa mort (D06).
- Les conditions de bâtiment et de technologie testent le palier (par exemple : « requiert le palier 2 »), sans tag GAS *(D1022)*.

**Gameplay Effects :** bonus d'attaque, bonus d'armure, moral, ralentissement, malédiction, aura, récupération, dégâts de zone.

**Gameplay Cues :** duel, montée de niveau, mort, résurrection, éruption, zones élémentaires.

### 16.2 World State Manager

Système global qui gère les événements de carte : planifier, télégraphier, déclencher, appliquer les modifications, restaurer les zones temporaires, communiquer avec les systèmes de gameplay.

Exemple : `WorldEvent.Volcano` — états `Dormant → Warning → Eruption → Aftermath → Recovery`.

### 16.3 Données pilotées

Unités, technologies, héros et bâtiments sont pilotés par des données plutôt que codés individuellement.

Fiches : `HeroData`, `UnitData`, `BuildingData`, `TechnologyData`, `FactionData`, `WorldEventData`.

Avantages : équilibrage, tests, ajout de contenu, prototypage des factions.

### 16.4 Réseau, simulation et IA *(décision D29)*

Le multijoueur jusqu'à 8 joueurs, humains et IA mélangés, est une cible dès la conception (D01).

**Modèle retenu : client-serveur, avec des unités légères.**

- **Le serveur fait autorité.** C'est un **serveur dédié** dès M2.5 *(D231)* : un processus séparé, sans rendu, dont tous les joueurs sont les clients, celui qui lance la partie compris ; il peut tourner sur le PC d'un joueur. L'IA tourne sur le serveur, ce qui facilite les emplacements IA et la reprise d'un joueur déconnecté (fenêtre de reconnexion, D71, § 14.4).
- **Serveurs sur le PC de l'utilisateur *(D499 à D502, D511 à D513)*** : un **gestionnaire de salons** (C#, .NET 8, HTTP, démarré avec Windows) tient les salons et lance **un serveur neuf par partie**, qui donne à chacun l'emplacement de son nom et s'éteint une fois vide ; **quatre parties au plus** à la fois, c'est le plafond des essais, pas une limite trouvée (mesuré, D502) ; le débit montant, ~2,5 Mbit/s par partie à 8 au pire, ne limite rien. Même version obligatoire, contrôlée par le gestionnaire et par le serveur ; un serveur par version publiée, les parties en cours finissent sur la leur. Le serveur refuse les triches (sauf `-HOLCheats`) et décide de la pause (D513). Les amis joignent le PC par le **kit du lanceur** (redirection de ports, DuckDNS, clé d'accès), qui installe et met à jour le jeu (D475 à D482) ; accueil illustré, fr / en / ja, zone de notification et mises à jour en arrière-plan (D912 à D914).
- **Unités ordinaires = entités légères**, pas des `ACharacter` :
  - simulées sur le serveur, avec une **architecture hybride *(D215)*** : **Mass** pour le cœur (stockage des entités, traitements multicœurs, suivi de chemin sur le navmesh, évitement, représentation en instances avec niveaux de détail, StateTree pour les comportements) et une **couche RTS maison** (ordres de groupe et formations, combat, réplication compacte via Iris, brouillard de guerre). Garde-fou : un essai d'environ deux jours ouvre le chantier (2 000 entités en mouvement sur le navmesh, affichées en instances) ; si Mass résiste trop, repli sur un gestionnaire maison orienté données ;
  - répliquées sous forme compacte (positions et états compressés), interpolées côté client ;
  - affichées en **instances** avec des animations optimisées : **squelettes instanciés** animés par le GPU, en chemin classique, tranché sur mesure le 2026-10-14 *(D235)* ; les textures d'animation étaient le repli de l'essai *(D232)*.
- **Bâtiments et engins de siège = acteurs classiques, sans GAS** *(D1022)*, car peu nombreux. Le **héros** est une **unité de la simulation**, aura et effets des capacités compris ; le duel aura sa propre question (GAS possible alors) *(D535)*.
- **Le brouillard de guerre est appliqué par le serveur**, qui n'envoie à chaque client que ce qu'il voit. Cela protège contre la triche « maphack » et réduit la bande passante.
- **Cible de performance *(D190)* : au minimum 2 000 unités simultanées**, comme marge de sécurité *(exigence de l'utilisateur)*. Le pire cas de population est de ~1 400 (8 × 175, D03), auquel s'ajoutent les unités hors population (croisades jusqu'à ~48, contingent maltais compris, D189 ; serviteurs, Squelettes temporaires, invocations, troupes de *Sortie*). Cette valeur ne sera jamais atteinte en partie : c'est une sécurité.
- **Stress tests *(D190)* :** une **batterie de tests de charge** accompagnera tout le développement pour garantir ce plancher (à concevoir le moment venu).

**Conséquence sur le code :** l'ancien code hérité d'un autre projet (`AUnitBase : ACharacter` avec un `AAIController` par unité, et ses Blueprints) a été **supprimé le 2026-10-07**. Le système d'unités légères part de zéro ; les ordres de déplacement, la sélection et le combat de base seront construits dessus.

L'IA joue avec les mêmes règles et les mêmes informations qu'un joueur (brouillard de guerre compris), sauf dans les niveaux de difficulté explicitement « tricheurs ».

### 16.5 Navigation sur plusieurs niveaux

Les remparts praticables (D24) imposent une navigation à deux niveaux : le sol et le chemin de ronde des murs de pierre.

- Les segments de mur portent une **surface de navigation** sur leur sommet, reliée au sol par des liens de navigation (escaliers dans les tours et les portes).
- Cette navigation est **mise à jour dynamiquement** à la construction et à la destruction de chaque segment.
- Elle doit fonctionner avec les **unités légères** (D29), pas seulement avec les `ACharacter` d'Unreal.
- C'est un chantier technique prioritaire du prototype, à valider tôt : performance avec ~1 400 unités et des murs étendus.

### 16.6 Premier chantier : unités légères *(D214 à D218, plan validé)*

Principe : la **simulation** fait autorité (serveur) et reste séparée de la **présentation** (ce que voit le client, interpolé). Les ordres passent toujours par une file de commandes, même en solo.

**Fréquence *(D217)* :** la simulation (Mass et couche RTS) tourne à **pas fixe de 20 Hz**, indépendamment des images par seconde de l'hôte ; le client interpole à la fréquence de l'écran. **Pilotage *(D219)* :** les processeurs de simulation sont retirés des phases automatiques de Mass et lancés par l'accumulateur (0 à N pas par image) ; les processeurs de présentation tournent à chaque image et interpolent. **Cadence des processeurs *(D220)* :** un processeur peut tourner moins souvent que le pas fixe (liste `ThrottledProcessors` et intervalle dans la configuration) ; les deux solveurs d'évitement des agents en profitent — marche et arrêt tournent un pas sur six (3,33 Hz) — et la distance de détection des obstacles des unités légères est ramenée de 400 à 250 cm, ce qui ramène le pas fixe de 11 à 2-3 ms à 2 000 unités et tient le seuil de D218. Les états sont envoyés à 10 Hz *(D274, budget mesuré à M2.5)*. La fréquence est un réglage de configuration.

| Étape | Contenu | Stress test |
|---|---|---|
| **M0** | Migration en 5.8 (D214), modules et plugins, carte de test, nettoyage de `BattleMap` | |
| **M1** | Essai Mass (~2 jours, D215), puis cœur de la simulation : entités, identifiants stables, apparition et disparition, `UnitData`. Essai fait le 2026-10-11 : seuils tenus sur S1 et S2 après D220. Plan du cœur (D221 et suivants) : proposé question par question ; S2 passe aux ordres de M1 (D229, requalifié) | S1 : 2 000 unités immobiles |
| **M2** | Rendu : instances par type, couleur par joueur (D233), animations (squelettes instanciés à l'essai, textures d'animation en repli, D232), interpolation. Fait le 2026-10-14 : squelettes instanciés en chemin classique (D235), seuils tenus sur S1 et S2 dans les deux vues (moteur 5.8.3, D231) | S2 : 2 000 unités en marche |
| **M2.5** | Tranche réseau (D216) : réplication des positions et états via Iris, serveur dédié + 2 clients (D231). Fait le 2026-10-14 : envoi au seuil de 35 cm, 10 mises à jour par seconde (D274), S5 tenu à 30,3 Ko/s par client, partie à 2 clients dans la vérification rapide (D275), essais de l'utilisateur sur `Plain` et S5 validés | S5 : bande passante à 2 000 unités en mouvement |
| **M3** | Déplacement : chemins sur le navmesh, ordres de groupe et formations, évitement. Fait en J4 le 2026-10-15, sauf les formations (M4) : chemin par paquet en couloir partagé (D286), arrivée en tas serré (D287), arrêtée ou pleine vitesse, aucun corps traversé, contournement avant de bousculer (D290, D292, D293) ; S2 rendu exigeant par les chemins et tenu à 2,7 ms (D302) | S2 |
| **M4** | Sélection, ordres de déplacement et d'attaque, groupes de contrôle. Fait en J7 le 2026-10-25 : groupes de contrôle (D453), formation en rangs et marche en files (D453, D464), attaque, attaque-déplacement, arrêt, maintien de position (D454), lignes de la file d'ordres (D328) | |
| **M5** | Combat de base : cible, mêlée, tir, dégâts et armure, mort, cadavres (D86). Fait en J7 le 2026-10-25, sauf les cadavres objets de jeu (D86, avec les Légions) : processeur maison (D454), ligne de front (D465), flèches (D457 à D462), réseau du combat (D455), corps au sol chez le client (D463) ; S3 ~5,6 ms et S4 ~5,9 ms (seuil des batailles, D342) | S3 : 1 000 contre 1 000 en mêlée ; S4 : armées mixtes, en tiers (D466) |
| **M6** | Réseau complet : ordres, interpolation, 8 clients. **Prêt pour l'essai à plusieurs le 2026-10-28** (D499 à D514) : gestionnaire de salons, liste Multijoueur, salon, spectateur, statistiques, déconnexion et retour, version unique, triches refusées, pause limitée (D513, à coder) ; S5 à 8 clients mesuré à ~31 Ko/s par client (R8c). Reste l'essai à plusieurs PC avec des amis (E5, E6) | S5 à 8 clients |
| **M7** | Brouillard de guerre appliqué par le serveur | |
| **M8** | Remparts : navigation sur deux niveaux (§ 16.5) | S6 : siège avec murs étendus |

**Ordre d'avancement après M2 *(D252)*** — le tableau ci-dessus reste la liste des systèmes et de leurs stress tests ; l'ordre suit le **parcours du joueur**, chaque étape étant jouable : **J1** emplacement de départ et caméra RTS ; **J2** centre principal par joueur, sélection ; **M2.5** réseau ; **J3** panneau du bâtiment et production d'un Paysan ; **J4** ordres de déplacement et chemins (M3) ; **J5** récolte et ressources ; puis construction, armée et combat (M4, M5). Toute action du joueur passe par la file de commandes, donc par le serveur.

**Parcours J1 : arrivée dans la partie et caméra *(D253 à D257, fait le 2026-10-13)*** — le joueur arrive à son **emplacement de départ** et déplace une **caméra RTS façon AoE4** : sans rotation, plongée fixe de 55°, 35 m de haut au départ, zoom à la molette de 15 à 70 m par crans de 5 m, déplacement aux **flèches**, au **bord de l'écran** et en **glissant au clic molette**, vitesse proportionnelle à la hauteur (~40 m/s à 35 m), point visé **borné aux limites de la carte** *(D254)*. La caméra est **locale, sans pion** : le contrôleur de partie la fait apparaître chez le joueur seul et rien n'est envoyé au serveur quand elle bouge ; ses actions passent par Enhanced Input (contexte `IMC_Game`) *(D255)*. Une carte de partie se reconnaît à ses **acteurs posés** : emplacements de départ numérotés (dérivés du `PlayerStart` d'Unreal) et limites de la carte ; la première, **Plaine** (`/Game/Maps/Plain`, faite par script), a 8 emplacements sur un cercle de 150 m dans un ordre qui écarte les premiers et des limites de 400 m ; une carte sans emplacement (`StressTest`, `BattleMap`) garde le pion par défaut *(D256)*. Dans Réglages > Commandes, **vitesse de la caméra** et **défilement au bord** agissent ; le remappage des touches viendra quand les étapes auront ajouté leurs actions *(D253)*. Vérifié par des tests d'automatisation, un bout en bout par script à 2 et 8 joueurs et un essai de l'utilisateur, qui a validé les valeurs sur des repères d'échelle (soldats de 1,8 m, petite maison) posés à côté de l'emplacement 0 jusqu'au centre principal de J2 *(D257)*.

**[Bâtiments et construction](16_OrientationTechnique/BatimentsEtConstruction.md)** : parcours J2 (centre principal et sélection), J3 (production d'un Paysan, HUD) et J6 (pose, chantier, camps)

**[Déplacement et contournement](16_OrientationTechnique/DeplacementEtContournement.md)** : parcours J4 (ordres et chemins), évitement, chantiers déplacement et rochers ; la marche en formation de J7 est dans « Armée et combat »

**[Récolte des Paysans](16_OrientationTechnique/RecolteDesPaysans.md)** : parcours J5 : le bois (J5a), les quatre ressources (J5b), les animations et la charge visible (J5c)

**[Armée et combat](16_OrientationTechnique/ArmeeEtCombat.md)** : parcours J7 : soldats, groupes de contrôle, formations, mêlée, tir et ligne de front

**[Héros dans la simulation](16_OrientationTechnique/HerosDansLaSimulation.md)** : parcours J8 : modèle technique, XP et niveaux, retour, capacités

**[Cœur de la simulation et réseau](16_OrientationTechnique/SimulationEtReseau.md)** : types et identifiants des unités, naissances et destructions, empreinte de partie (M1) ; réplication et affichage chez le client (M2.5)

**[Rendu](16_OrientationTechnique/RenduDesUnites.md)** : animation des unités, couleurs des joueurs, vues de mesure (M2) ; ombres, matériaux et effets

**Seuils des stress tests *(D218, niveau exigeant)*** — machine de référence : le poste de développement (Ryzen 7 5700X, RTX 5060 Ti, 64 Go) ; scénarios S1 à S7 à 2 000 unités (S7 : 2 000 Paysans en récolte, D299) :

| Mesure | Seuil |
|---|---|
| Simulation serveur (tick de 50 ms) | ≤ 3 ms en moyenne ; **≤ 6,5 ms** pour les batailles S3 et S4 *(D586 ; 6 avant, D342)* |
| Rendu client (1080p, qualité haute, 2 000 unités à l'écran) | ≥ 144 i/s en moyenne (1 % bas suivi, sans seuil) |
| Bande passante par client | ≤ 34 Ko/s *(D450 ; 32 avant)* |
| Envoi du serveur (8 clients, D231) | ≤ ~272 Ko/s *(D450)* |
| Mémoire | mesurée et suivie, sans seuil |

Un seuil dépassé bloque l'étape. Un seuil ne se révise que par une décision consignée au journal, jamais en silence. Valeurs indicatives, à régler en test.

À partir de M2.5, une vérification à 2 clients doit passer à la fin de chaque étape. Les stress tests se lancent par une commande console sur une carte dédiée ; ils mesurent le temps de simulation par tick, les images par seconde, la bande passante par client et la mémoire. Héros, bâtiments et passerelle avec GAS viennent après M8.

**Scénarios d'essai *(D341)*** — chaque essai demandé à l'utilisateur vient avec son **scénario**, qui ouvre le jeu directement dans la situation à essayer (soldats, ennemis, bâtiments, ressources) au lieu de la monter à la main. Un scénario est un fichier d'étapes `Tools/Scenarios/<nom>.txt` (les étapes des contrôles scriptés : commandes console et attentes ; `note` écrit ce qu'il faut essayer) et, s'il le faut, une configuration de partie `<nom>.json` (carte, emplacements ; sans elle, un joueur humain sur Plain). `Tools/Scenarios/play.ps1 <nom>` ouvre le jeu dans le scénario ; en partie, `hol.Scenario <nom>` recharge la carte et le rejoue. Un **panneau du scénario** (en haut au centre, développement seulement) dit « en préparation », « prêt » ou l'erreur, avec les notes. Une étape qui n'arrive pas arrête le scénario sans fermer le jeu (contrairement aux contrôles scriptés). Les ennemis ne font que ce que le scénario leur ordonne au départ : pas d'IA.

**Échelle de la carte *(D344)*** — une **case** de la grille des bâtiments vaut **4 m** ; les emprises sont des nombres entiers de cases (forum 4 × 4 = 16 m, caserne 3 × 3 = 12 m, maison et camps 2 × 2 = 8 m). La **plus grande carte** fait **220 × 220 cases (880 m)**, centrée sur l'origine ; les positions des unités voyagent sur 13 bits au pas de 11 cm (±450 m). La carte d'essai `Plain` fait 100 × 100 cases (400 m).

**Chantier tailles de carte *(D490 à D496, fait le 2026-10-27)*** — Plaine existe en cinq fichiers, `Plain_Small` à `Plain_Huge`, faits par `Tools/Editor/create_match_map.py`, la recette de Plaine.
- **Table des tailles** : en C++ (`FHOLMapSizeRules`), avec sa copie lisible `Tools/Data/MapSizes.csv`, vérifiée par un test.
- **Configuration de partie** : version 3, qui porte la taille, le tirage des places et « Équipes ensemble ». Le serveur et chaque client calculent les places à partir de la configuration de lancement.
- **Salon** : le chef choisit la taille. Un nouveau salon s'ouvre en Grande (8 places). Une taille plus petite ferme des places et fait remonter les joueurs ; elle est refusée si les joueurs assis n'y tiennent pas. La liste des salons montre « Plaine — Petite ».
- **Carte d'essai** : l'ancienne `Plain` (400 m, 8 places fixes) reste celle des scénarios et des contrôles, mais n'est plus ni au menu ni au salon (D494).
- **Garde-fous** : partie « sizes » de la vérification rapide (une partie par taille), cas « menu sizes », scénarios `map_size_small`, `map_size_large` et `map_size_huge`. Le chantier a été validé par l'essai de l'utilisateur.

## Décisions

**D267** (Technique — Vitesse des vérifications, 2026-10-13, § 16.6) : **Un script unique et des niveaux** (choix de l'utilisateur, conforme à la recommandation, après « les tests prennent énormément de temps ») : `Tools/Tests/quick_check.ps1` lance les **tests d'automatisation en parallèle** d'un **seul lancement du jeu** qui enchaîne le menu en français, anglais et japonais (langue changée en direct), la liste déroulante de D266, puis une partie à 2 et à 8 joueurs avec les contrôles de caméra de D257 ; chaque étape part **dès que la précédente est finie** (enchaîneur `hol.Test.Run` : attentes sur un événement — ligne de journal, carte chargée, fin des fondus de l'interface, fichier de capture écrit — et jamais sur un délai fixe), et chaque capture est vérifiée (écran affiché au moment de la prendre). Mesuré : **~30 s** au lieu de ~5 min. **Niveaux** : ce script à chaque étape ; S1 et S2 courts seulement quand on touche aux unités, à la simulation ou au rendu, et à la clôture d'une étape ; l'essai de l'utilisateur à la clôture. Remplace `capture_screens.ps1` et `check_camera.ps1`. Écartés : **niveaux seuls** (démarrages et attentes fixes gardés) et **éditeur gardé ouvert pour les tests** (à fermer à chaque compilation, contraire à la règle de cohabitation).

> Note de lecture (découpage des docs, D267) : « Ce script à chaque étape » et les ~30 s sont remplacés par D327 : version courte par défaut, seulement les parties touchées au commit (`-Parts`), `-Full` aux clôtures de chapitre ; l'enchaînement menu en trois langues puis parties à 2 et à 8 joueurs est désormais celui de `-Full`.

**D586** (Technique — Seuil des batailles S3 et S4 relevé à 6,5 ms, 2026-11-01, § 16.6) : **PQ1 = A** (réponse de l'utilisateur, conforme à la recommandation) : avec un héros par camp dans la bataille, le seuil de S3 et S4 passe de ≤ 6 à **≤ 6,5 ms** de simulation serveur par tick (mesuré après le correctif du bloc de marche, `0defad4` : S3 6,30 ms, S4 6,37 ms ; environ 0,2 ms viennent du héros, de rayon 72 cm contre 60, qui agrandit les cases de la grille de séparation) ; le seuil dit « une bataille de 2 000 unités avec ses deux héros ». **S2 reste à 3 ms** (3,25 mesuré contre 3,15 pour l'ancienne version de référence rejouée le même jour : la machine est plus lente de 0,2 à 0,45 ms qu'aux mesures des 24 et 25 octobre, ce n'est pas le code ; à remesurer machine froide). Écartés : B (retirer le coût du héros de la grille : un gain de 0,2 ms contre toutes les empreintes de bataille S3, S4 et des duels à refaire, à garder si le jeu devient lent avec le héros) ; C (garder le rouge). Précise D342. Journal : `JourneyInProgress.md` (mesures S2-S4), `Docs/Mesures_2026-10-31.md`.

**D1022** (Technique : abandonner GAS pour les bâtiments, les engins de siège et les tags de palier, précise D29, D34, D260, D535 ; 2026-12-01, `Q-ecarts-docs-1201` question 32, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : oui pour les bâtiments, les engins et les tags de palier ; rien ne change pour les joueurs, les documents suivent le code, et la question du duel reste ouverte (D535). Recommandation suivie : A, parce que ces trois parties fonctionnent sans GAS et que D535 réserve au duel sa propre question.

## Avancement

### Performance

- Revue de performance : P1 (registre de bâtiments) et P2 (cache du terrain de la mini-carte) commités (fe5dca4) ; mesures S1 / S2 avant / après non faites ; P3-P5 en réserve *(`PerformanceInProgress.md`)*
- Performance : gain du Soin en veille non mesuré ; tableau des unités construit même sans Moine (~0,1 ms par pas) ; pointe du pas à 6 en réserve ; PS-Q1 à PS-Q3 à trancher

### Moteur

- Moteur propre HeroesOfLiberty `C:\UE\UE_5.8_HOL` (avec cible Server) ; AS_3 appartient à ProjectShiva (ne pas l'écraser) ; serveur dédié cuit de nouveau ; `C:\UE\Src` nettoyé le 2026-11-14 (seul reste `HZ\Engine\Plugins\Angelscript`, lecture seule) *(`NetPlaytestInProgress.md`)*
- Angelscript au fil des chantiers : le neuf en script *(D839 ; étape 5 de la migration close, D857 ; D483 et D484 à relire, voir `Docs/Sujets/MigrationAngelscript.md`)*

## Tâches

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [PerfSpikeInProgress.md](../../../Docs/Archive/Journaux/PerfSpikeInProgress.md).
Ancien journal (archivé tel quel) : [PerformanceInProgress.md](../../../Docs/Archive/Journaux/PerformanceInProgress.md).

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E41, D29, D34, D260, D535) : QUESTION POSÉE. D535 retire GAS au héros, le laisse possible pour le duel et dit que les tags de palier « se décideront avec les paliers » ; D569 décide ensuite que le palier vient du niveau du héros, sans parler des tags. Aucun texte trouvé n'abandonne GAS pour les bâtiments et les engins de siège (D29, D260) ni les tags `Civ.Tier.*` (D34). Le jeu s'en passe : palier calculé (`HOLGameState.cpp:323-332`), Bélier et Mangonneau dans la table des unités (`UnitTypes.csv:14-15`), et ni `Civ.Tier`, ni module `GameplayAbilities` dans le projet (`GameplayTags` n'apparaît que dans `HeroesOfLibertyUI.Build.cs:26`).
