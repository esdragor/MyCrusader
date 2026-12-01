[GDD](../../../GDD.md) > Événements mondiaux

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## 12. Événements mondiaux

### 12.1 Exemple : le volcan

| Étape | Contenu |
|---|---|
| **Télégraphie** | grondements, fumée, fissures, température, alertes visuelles et sonores |
| **Préparation** | évacuer, déplacer les travailleurs, abandonner une position, renforcer une autre zone, attaquer pendant que l'adversaire évacue |
| **Éruption** | lave, feu, destruction, zone dangereuse, routes coupées |
| **Après** | terrain modifié, nouvelles ressources éventuelles, nouvelles routes, zone temporairement inaccessible |

**Règles du volcan au prototype** *(séance du 2026-10-23, § 22)* :

- **L'éruption : des coulées qui avancent *(décision D377)*.** Dès l'alerte (60 à 90 s, D28), les **tracés des coulées** sont dessinés au sol, du cratère vers la plaine, visibles de tous. À l'éruption, la lave **avance le long de ces tracés** à la vitesse d'un **Homme d'armes moins 30 %, ~490 cm/s** *(décision D575, réglable en test)* et **détruit tout ce qu'elle touche** : unités, bâtiments, héros (résurrection normale, § 9.8 ; jamais un héros en duel, § 10.2). Puis elle s'arrête et refroidit (l'après : question 3). On peut fuir une coulée ; une armée engagée sur un tracé doit décrocher, et l'on peut y attirer l'ennemi. Technique : la lave est un obstacle qui grandit (comme un bâtiment posé petit à petit).
- **L'enjeu du site *(décision D378)*** : la règle, ce sont des **gisements riches** (or, pierre) **sur les pentes**, en partie sur les tracés : une expansion là-bas rapporte plus, mais doit être évacuée et parfois perdue à chaque éruption. Le **placement** (sur l'axe le plus court entre les bases, hauteur, passage) relève du **level design**, carte par carte *(précision de l'utilisateur)* : à varier pour que le volcan ne devienne pas **la** carte à chaque partie.
- **L'après *(décision D379)*** : la coulée arrêtée **refroidit** et reste **infranchissable ~2 à 3 min**, puis devient un **sol de basalte praticable**, trace visible jusqu'à la fin de la partie, où **apparaît un gisement neuf** (or ou pierre, **le long de la coulée, position, type et taille un peu aléatoires tirés de la graine, D649**) : la course aux nouvelles ressources suit la catastrophe. La lave **ne détruit pas les gisements** (seulement unités et bâtiments) ; ~~direction des coulées potentiellement aléatoire~~ **les directions ne sont pas tirées au hasard : un tracé droit vers chaque base, D644** *(la nuance du 2026-11-02 « directions aléatoires » est remplacée)*, toujours dessinés au sol dès l'alerte (D377). ⚠️ Vigilance : un tirage qui vise toujours le même joueur serait injuste (§ 12.2 : ne pas décider du vainqueur) ; tirage à équilibrer entre les côtés. **Tirage libre, équité par tracés symétriques *(décision D573)* ; tracés visibles de tous dès l'alerte, même sous le brouillard *(décision D574)*.** Durées et quantités indicatives, à régler en test.
- **Le réveil volontaire *(décision D380)*, au prototype** : tenir un **autel ancien** près du cratère **~60 s** réveille le volcan plus tôt (D28) ; l'autel se tient **comme la ruine** (D348 : une unité adverse dans la zone gèle le compte) ; alerte de 60 à 90 s **inchangée** ; **direction tirée** comme d'habitude (D379), jamais choisie. À tester plus tard si le réveil paraît trop fade : laisser celui qui réveille **choisir la direction** parmi celles du site, annoncée à tous dès l'alerte.
- **Réarmement *(décision D400)*** : chaque site **se réarme** : après l'éruption et le refroidissement, il se repose (indicatif : 6 à 8 min) puis rouvre une fenêtre de déclenchement ; son **autel se rallume** au réarmement ; un réveil volontaire **consomme** la fenêtre prévue (le cycle repart de l'éruption provoquée). Une carte à 1 ou 2 volcans tient ainsi les 3 à 4 éruptions de Catastrophe (D208).
- **L'IA et le volcan *(décision D427)*** : **opportuniste**. Elle **évacue les tracés dès l'alerte** ; s'installe **sur les pentes** quand la prochaine fenêtre d'éruption est loin et repart à l'alerte ; court au **gisement neuf** une fois la lave refroidie ; **conteste l'autel** quand l'adversaire le tient et **le tient elle-même quand ça l'arrange** (l'adversaire a une expansion ou une armée sur les pentes, ses propres positions sont loin des tracés possibles). Selon le niveau : en Difficile, elle attire l'armée ennemie sur un tracé juste avant l'éruption ; en Facile, elle évacue tard. Jamais de réveil sans raison (la direction est tirée, D379).
- **Seulement avec l'option Catastrophe *(décision D398)*** : en standard, un volcan **n'entre jamais en éruption**, même sur une carte qui en a un ; l'option Catastrophe le réveille (D208). Contrepartie *(remarque de l'utilisateur)* : **Catastrophe ne se joue que sur les cartes qui ont des sites d'événement** (volcaniques, tant que le volcan est le seul événement) ; un événement plus simple à placer partout (le séisme, par exemple, reporté par D209) élargira plus tard le choix des cartes. **Le volcan endormi *(décision D399)*** : en standard, le site **reste, sans danger** : ses **gisements riches** sont là (une zone riche à disputer), **pas d'autel** ; c'est du level design.

### 12.2 Principes

Les événements doivent :

- être lisibles ;
- être prévisibles suffisamment tôt pour permettre de réagir (préavis de 60 à 90 s, D28) ;
- créer un contre-jeu ;
- être stratégiquement exploitables ;
- ne pas décider aléatoirement du vainqueur.

Le joueur doit pouvoir dire « J'ai perdu cette position parce que j'ai mal anticipé le volcan », et non « J'ai perdu parce que le jeu a choisi de détruire ma base ».

### 12.2 bis Déclenchement et placement *(décision D28)*

**Programmés par la carte, et déclenchables par les joueurs.**

- **Sites d'événement définis par la carte**, sur des **zones neutres et symétriques**, jamais sur une base de départ. L'équité est garantie sur les cartes de 2 à 8 joueurs.
- **Fenêtre de déclenchement** propre à chaque site (exemple : éruption entre la 14e et la 18e minute).
- **Préavis visible de tous** : 60 à 90 s de phase d'alerte (état `Warning` du World State Manager).
- **Fréquence :** 1 à 2 événements majeurs par partie (§ 4). **Au prototype *(D398)*** : aucun événement en standard ; le volcan n'entre en éruption qu'avec l'option Catastrophe.
- **Déclenchement volontaire :** certains sites peuvent être réveillés plus tôt par un joueur qui remplit un **objectif** (par exemple, contrôler un autel ancien pendant 60 s). Le préavis reste obligatoire, même dans ce cas.
- Les Enfants du Dragon pourraient avoir un accès privilégié à ces déclenchements (climat, éléments).

**Calendrier : ~~les événements mondiaux arrivent après le prototype~~** → *révisé par D205* : l'option **Catastrophe** entre dans le prototype, donc le **système d'événements mondiaux et le volcan** (§ 12.1, seul événement défini) aussi. Les autres événements (§ 12.3) restent pour après. **Option Catastrophe au prototype *(D208)* : le volcan seul, sur plus de sites** : 3 à 4 éruptions par partie, sur plusieurs sites volcaniques, fenêtres de déclenchement plus précoces ; **préavis inchangé** (60 à 90 s) : plus fréquent ne veut jamais dire moins prévisible (§ 12.2). Le prototype se concentre sur le socle RTS, le héros, le duel et les fortifications. L'architecture (World State Manager, § 16.2) est tout de même prévue dès le départ, pour accueillir les événements sans refonte.

### 12.3 Événements futurs

~~Volcan, tempête, séisme, inondation, incendie, invasion de monstres, ouverture d'une faille, apparition d'une créature, corruption magique, changement temporaire du climat.~~

**Choix et ordre après le prototype *(décision D209)* : quatre événements contrastés.** Le volcan est au prototype (D205, D208).

1. **Inondation** : lente ; coupe les routes basses et noie les champs, sans rien détruire. L'opposé du volcan.
2. **Invasion de monstres** : vagues neutres qui attaquent tout le monde près d'un site ; s'appuie sur les camps neutres (D32) ; la défense devient un enjeu commun.
3. **Ouverture d'une faille** : une **opportunité** (gisement rare ou passage nouveau à disputer) : on se bat pour quelque chose, pas contre la carte.
4. **Tempête** : sur une zone, portée des tireurs et vitesse réduites ; **aucune vision retirée**.

- **Reportés :** séisme, incendie, apparition d'une créature, changement temporaire du climat.
- **Retirée :** corruption magique (contraire à D40 : pas de zone corrompue posée par la carte en compétitif).
- Tous suivent le § 12.2 et D28 (sites neutres et symétriques, préavis de 60 à 90 s).

## Décisions

**D638** (E-volcan-autel OK, libellés du HUD de l'autel) : la ligne d'autel montre **le pourcentage sans décompte en secondes** (« Autel ancien : tenu 33 % » ; « disputé (33 %) ») ; le compte à rebours de l'éruption (« Volcan : éruption dans m:ss ») reste.

**D639** (Q-ia-autel-escouade = Autre, précise D427) : l'IA envoie à l'autel **un effectif qui dépend de la situation, pas une escouade fixe** : une grosse armée adverse sur l'autel signale un camp adverse dégarni (l'IA ne s'y jette pas, elle peut contre-attaquer ou renforcer), peu d'adversaires sur l'autel : elle en envoie plus qu'eux pour gagner ; « un minimum stratégique », réévalué sans va-et-vient ; seuils provisoires dans VolcanoInProgress.md. **D640** (Q-ia-autel-tenir = C, précise D427) : l'IA **tient l'autel libre elle-même aux trois niveaux** (un soldat libre sur 4, Facile moins, quand le tracé possible le plus proche de ses positions est à plus de 40 m et qu'aucun adversaire n'est dans la zone) ; inerte tant que les cartes n'ont pas de site de volcan (V4b).

> Note de lecture (découpage des docs, D639) : précisée le 2026-11-02 par deux réponses de l'utilisateur sans numéro D (`Docs/Archive/Journaux/VolcanoInProgress.md`) : Q-ia-autel-diversion = B, l'IA Difficile contre-attaque tout de suite devant une grosse armée adverse sur l'autel (`hol.AI.AltarStrikeBack`) ; Q-ia-autel-distance = A, les 40 m se comptent depuis les bâtiments de l'IA.

**D644** (Q-volcan-site-trace = A, § 12 Volcan, précise D573 et D607, **remplace** la réponse partielle « directions aléatoires » du 2026-11-02) : le site du volcan est le **cratère au milieu de la carte** avec **un tracé droit vers chaque base** (2 joueurs : 2 tracés ; 8 joueurs : 8), de longueur **0,5 de la distance milieu-base**. **Le tirage aléatoire des directions n'est pas voulu** (`HOL_VOLCANO_AIM` reste `bases`, `HOL_VOLCANO_REACH` 0,5) ; l'équité reste celle des tracés symétriques (D573).

**D647** (Q-volcan-autel-relais = B, § 12 Volcan, précise D573 et D626/D637) : quand la carte porte un volcan, **le relais du milieu est déplacé à au moins 24 m du centre** (comme El Dorado), pour ne plus superposer le relais et l'autel du cratère : deux enjeux distincts, l'armée doit se partager ou choisir. **Les relais des cartes sont à régénérer, chaque carte gardant sa symétrie.**

> Note de lecture (découpage des docs, D647) : en partie précisée par D658 : « chaque carte gardant sa symétrie » ne vaut plus pour le relais du milieu (exempt de la symétrie à 180°, les deux paires de relais la gardent) ; reste le relais du milieu à au moins 24 m du centre.

**D649** (Q-volcan-gisement-neuf, § 12 Volcan, précise D379, **remplace** l'option A du milieu à 2 500 fixe) : à la fin du refroidissement, le **gisement neuf apparaît le long de la coulée à une position un peu aléatoire** (tirée de la graine), de **type or ou pierre** et de **taille aléatoire** (petit ou grand, « donne de tout »), tirés de la graine de l'éruption : rejouable et identique pour tous les clients.

**D658** (D647 appliquée, § 12 Volcan et § 8 Cartes, rapport de Haldir du 2026-11-03, code `far_middle` de `Tools/Editor/maps/common.py`, **confirmée par l'utilisateur le 2026-11-04, telle quelle**) : sur une carte à volcan, le relais du milieu est à 24 / 32 / 44 / 56 m du centre selon la taille, **hors de la zone de l'autel et hors du couloir de lave** quand la place existe ; à 2 places il est **en travers de l'axe, du côté opposé à l'autel**, à égale distance des deux bases ; **le milieu est exempt de la symétrie à 180°** (les deux paires de relais la gardent). El Dorado, la Couronne et les Gués Petite gardent leur propre règle (26 à 108 m, déjà >= 24 m). Le test `relay_middle_test.py` signale encore le relais du milieu SUR une coulée à El Dorado Petite et Normale, aux Gués Petite et à la Couronne Petite et Normale (recettes non touchées) : à décider.

**D659** (D649 appliquée, § 12 Volcan, rapport d'Arwen du 2026-11-03, **valeurs provisoires à confirmer**) : le gisement neuf du refroidissement est tiré de la graine : place entre 30 % et 70 % de la longueur de la coulée (`FreshDepositAlongMin/Max` 0,3 / 0,7), type or ou pierre à 50 % chacun, taille petite (500) ou grande (5 000) à 50 % chacune (lignes `GoldVeinSmall/Big` et `StoneVeinSmall/Big`). Le site du volcan est répliqué au client (`VolcanoViews`, V9a) ; V9b (traces au sol de l'alerte) et V9c (lave, basalte, sons) restent à faire.

> Note de lecture (découpage des docs, D659) : en partie périmée : les tailles 500 (petite) et 5 000 (grande) sont celles des lignes de SourceTypes.csv, passées à 2 000 et 4 000 le 2026-11-05 (réponse Q-Maps-Budget = B, sans numéro D ; montants « À VÉRIFIER » avec D674 dans 08_Carte.md) ; restent la place entre 30 % et 70 %, les tirages à 50 % et les quatre types de filon.

**D626** (relais des cartes, R2) : **4 relais fixes + un par joueur** (un par paire de places voisines pour l'anneau ; les 4 fixes en croix autour du milieu, emplacement provisoire à confirmer à l'essai `relays_map`).

> Note de lecture (découpage des docs, D626) : en partie remplacée par D637 : 5 relais fixes au lieu de 4, étalés sur la carte et plus en croix ; l'anneau d'un relais par paire de places voisines reste.

**D628** (Volcan V5) : couloir de lave de **16 m** (demi-largeur 800 cm).

**D629** : la lave détruit un Forum principal comme tout bâtiment (ruine, une vie perdue).

**D635** (D380) : tenir l'autel du volcan **lance l'alerte tout de suite**.

**D637** (E-relays-carte, précise D626) : les relais fixes **ne sont plus en croix** : leurs positions sont **étalées sur toute la carte** (un au centre, une paire en coins opposés, une paire à mi-hauteur sur les côtés, symétrie de 180° ; image de l'utilisateur du 2026-11-02 15:3x), avec une part de hasard tirée une fois par carte (graine de la carte, donc stables d'une partie à l'autre), équilibrées par rapport aux places de départ ; **5 relais fixes** (le centre + 2 paires symétriques ; Q-relais-nombre = A, précise D626 qui disait 4), plus l'anneau d'un relais par paire de places voisines (7 relais à 2 joueurs, 9 à 4, 11 à 6, 13 à 8) ; **essai v4 validé (« OK », graine 1) le 2026-11-02 15:4x** : la symétrie par rapport aux spawns n'est exacte qu'à 2 joueurs (à 4, 6 et 8, une base et son opposée sont égales, pas les autres) ; la zone de 4 m proposée en premier a été **refusée à l'essai : le rayon reste 12 m**.

> Note de lecture (découpage des docs, D637) : sur une carte à volcan, D647 éloigne le relais du milieu du centre, et D658 le dispense de la symétrie.

**D580** (Volcan — Fenêtres de Catastrophe : valeurs A, provisoires, 2026-10-30, § 12.2 bis) : **V-Q1 = A** (réponse de l'utilisateur : « A et on verra lors de vraies parties si c'est trop ou pas assez ») : première fenêtre entre la **6e et la 9e minute**, repos de **6 à 8 min** entre éruptions (D400), **3 à 4 éruptions** sur une partie d'environ 35 min ; préavis inchangé (D208). **Valeurs de table, à régler en vraie partie** (pas de constante dans le code). Précise D208. Journal : VolcanoInProgress.md.

**D607** (Volcan — Où vit un site : dans la recette de carte, 2026-11-01, § 12.1) : **V4-Q1 = A** (réponse de l'utilisateur, conforme à la recommandation) : la position du cratère et les **tracés de lave** d'un site de volcan sont écrits **dans la recette de la carte** (le script Python des cartes, `Tools/Editor/maps/`, comme les arbres et les ors), avec des tracés symétriques par construction : un volcan sur une carte = une ligne de recette ; l'équité entre côtés (D573) vient du dessin symétrique, vérifiée par un contrôle automatique ; on ne retouche pas à la main. Écartés : B (acteurs posés à la main dans le niveau) ; C (un fichier de données `Volcano.csv` par carte). Précise D573. Journal : `VolcanoInProgress.md`.

> Note de lecture (découpage des docs, D607) : Précisée par D644 : cratère au milieu de la carte et un tracé droit vers chaque base.

**D608** (Volcan — La graine de l'éruption vient du salon, 2026-11-01, § 12.1, § 12.2) : **V4-Q2 = C** (réponse de l'utilisateur, conforme à la recommandation) : **la graine du volcan est tirée au hasard par le salon, et peut être imposée pour les essais et les scénarios** (option cachée) ; elle est dans la config du match (champ `seed`, `HOLMatchConfig`) et publiée dans l'état du match avec l'heure de début : chaque joueur calcule la même éruption sans rien recevoir d'autre. Deux parties d'une même carte n'ont donc pas la même éruption, sauf graine imposée. Écartés : A (graine tirée par le serveur, jamais imposable) ; B (graine toujours dans la config). Précise D208 et D580. Journal : `VolcanoInProgress.md`.

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D658) : question pour l'utilisateur : D658 laisse « à décider » le relais du milieu posé sur une coulée (El Dorado et Couronne Petite et Normale, Gués Petite, d'après une relecture des documents) ; `relay_middle_test.py` l'affiche sans échouer. Aucune réponse trouvée ; cartes non vérifiées.

- À VÉRIFIER (découpage des docs, rien changé ; D399, D665) : Autel hors Catastrophe : D399 dit « pas d'autel » en standard (volcan endormi), D665 fait dessiner l'autel sur chaque carte à volcan sans parler du mode ; dans le code, AHOLVolcanoLayout::BeginPlay dessine l'autel de chaque site où bAltar est vrai, sans lire l'option Catastrophe ; aucun autre code C++ ou script trouvé qui le cache (recherche par nom de classe), non vérifié à l'écran ; à trancher : le cacher en standard ou l'accepter comme décor.

### Volcan et option Catastrophe *(D205, D208, D377-D380, D398-D400, D427, D649, `VolcanoInProgress.md`)*

- Reste V9b (traces au sol de l'alerte), V9c (lave, basalte : aujourd'hui ni lave ni autel dessinés en jeu), V4b sur le chargement des cartes (avec `maps`) ; valeurs du gisement provisoires

## Tâches


## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [VolcanoInProgress.md](../../../Docs/Archive/Journaux/VolcanoInProgress.md).
