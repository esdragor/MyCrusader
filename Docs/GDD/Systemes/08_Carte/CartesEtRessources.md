# 8.5 Cartes, tailles et ressources *(D490 à D493, D496, D498, D564, D565)*

[GDD](../../../../GDD.md) > [Carte](../08_Carte.md) > Cartes, tailles et ressources

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Cinq tailles nommées *(D490)*, chacune faite pour un nombre de joueurs**, aux proportions des tailles d'AoE2 ramenées à la plus grande carte (880 m, D344) ; 8 joueurs au plus (D01) :

| Taille | Faite pour | Côté |
|---|---|---|
| **Petite** | 2 joueurs | 440 m (110 cases) |
| **Moyenne** | 4 joueurs | 616 m (154 cases) |
| **Normale** | 6 joueurs | 732 m (183 cases) |
| **Grande** | 8 joueurs | 808 m (202 cases) |
| **Immense** | 8 joueurs, plus de place | 880 m (220 cases) |

- **La taille fixe le nombre de places** : une taille trop petite pour les joueurs déjà assis est grisée, les places au-delà de la taille sont fermées.
- **Un fichier par carte et par taille *(D491)***, fait par la **recette** de la carte, qui reçoit la taille. On choisit la **carte** puis la **taille**, dans deux listes.
- **Places de départ *(D492)*** : en cercle (2 face à face, 4 aux points cardinaux, 6 et 8 réguliers) ; **tirées au hasard** au lancement selon la graine de la partie. Avec l'option **« Équipes ensemble »**, cochée par défaut, les alliés sont côte à côte.
- **Ressources au choix de chaque carte *(D493)*** : chaque carte place ses ressources, dans la base de chaque joueur comme sur le reste de la carte. Seule règle commune : l'équité entre les places (§ 8.1).
  - *Exemple* : une carte **El Dorado** sans or dans les bases, mais avec beaucoup de mines au centre.
  - **Plaine** : la même base à toutes les tailles (bois, baies, pierre et or à ~60 m). Les ressources neutres, entre voisins et au centre, sont ajoutées selon la place libre.

**Cartes du prototype *(D496, D498)*** — retenues pour le prototype, chacune avec sa recette appelée par taille :

- **El Dorado** : pas d'or dans les bases, un amas de filons d'or au centre, entouré de marais.
- **Les Gués** : à 2 joueurs, une rivière droite coupe la carte ; de 4 à 8, un anneau d'eau entoure le centre *(D595)* ; **l'eau ne se traverse pas**, sauf aux **passages où l'eau est basse**. Un **pont large** (à 2 joueurs, au milieu ; de 4 à 8 joueurs, devant chaque base ; *D595*) : une armée y passe en formation, alors qu'aux passages elle défile en file. Le pont peut être détruit par le siège, et les villageois le refont **gratuitement**.
  - **Écart avec D33** : sur cette carte, les gués **ne ralentissent pas**.
- **La Forêt profonde** : une forêt dense entre les bases, avec des clairières et des routes ; les routes sont rapides mais exposées.
- **La Couronne** : un anneau de falaises de roche, sans hauteur, entoure chaque base, avec une rampe de 16 m par base vers une cuvette centrale riche *(D596)*.
- **La Steppe** : une plaine ouverte, avec des ressources éparpillées en petits gisements ; on s'étend tôt et il n'y a aucun point unique à tenir.
- **Les Cols** : une chaîne de montagnes entre chaque paire de bases voisines laisse 3 couloirs (une place centrale et 2 cols, *D594*), chacun avec ses ressources et ses hauteurs (hauteurs après le prototype, *D567, D693*).
- **L'Arrière-pays** : le centre est chargé de ressources ; les gros filons et une grande forêt sont derrière chaque base *(D568)*, en bord de carte, et on y accède par des chemins qui longent les bords.

**Décor et vides *(D566, D576, D578)*** — rien qui ne serve au jeu : pas de décor générique (sauf celui du biome, D656) ni de remplissage. Une carte peut avoir **son** décor d'identité si elle en a besoin pour se lire (rochers en montagne, sable ou terre brune en terrain aride, sable ou roseaux au bord de l'eau), décidé carte par carte. Les grands espaces vides sont acceptés pour l'instant (à rediscuter avec le gibier et les points d'intérêt).

## Décisions

**D664** (§ 8 Cartes, même réponse) : **la Steppe double encore ses arbres** : 600 par joueur, Immense 720 (900 ne tient pas : la Steppe Immense à 900 n'est pas résolue en 7 min, 720 en 412 s hors éditeur), en bosquets de 30 à 40 arbres (son esprit gardé). **Toutes les autres cartes** (Plaine, Forêt, Cols, Arrière-pays, El Dorado, Gués, Couronne) ont de **vraies forêts de 200 arbres ou plus** : blobs organiques à clairières, jamais des carrés de 16 ; budget 400 (Forêt 600, Immense 600 / 720), 2 ou 3 forêts de 200 à 230 arbres par joueur.

> Note de lecture (découpage des docs, D664) : en partie remplacée : restent les forêts de 200 arbres ou plus à clairières et les bosquets de 30 à 40 de la Steppe ; les nombres d'arbres ont changé le 2026-11-05 (réponse de l'utilisateur sans numéro D), voir « À VÉRIFIER ».

**D665** (§ 8 Cartes et § 12 Volcan, même réponse) : **le sol n'est plus gris** : chaque carte hors Steppe a un sol texturé à elle (couleur unie, texture CC0, sans plaques ; cause du gris : la Plaine n'avait pas de `GROUND` et les cinq autres copiaient celui de la Steppe). **Un mesh d'autel**, placeholder assumé (2 marches noires, pilier noir, haut rouge, formes de base du moteur, sans collision ni ombre), dessiné sur le site d'autel de chaque carte à volcan, par le serveur comme par les clients. **À confirmer** : les couleurs des sols des Cols, Gués, Couronne et El Dorado sont un choix provisoire de la session (réglables), l'autel n'est pas encore vu à l'écran.

**D673** (Q-autel-gues = A, § 8.5 et § 12 Volcan, précise D607 et D665, réponse de l'utilisateur du 2026-11-04) : **sur Les Gués à 2 joueurs, l'autel du volcan se tient sur le pont du milieu**, au centre de la carte (symétrique, lieu disputé), comme le relais a été sorti de l'eau ; il laisse environ 9 m de passage sur les 16 m du pont (sans collision pour l'instant). Écartés : une berge tirée au sort, pas d'autel sur cette carte. À coder par le chantier Cartes (`fords.py`, site du volcan).

**D674** (CQ2 = A, § 8.5, précise D496, réponse de l'utilisateur du 2026-11-04) : **El Dorado, valeurs figées** : tout l'or du budget (10 000 par joueur, 15 000 en Immense) au centre, aucun dans les bases ; marais de 30 m de large autour de l'amas, qui ralentit tout à 60 % de la vitesse (`hol.Terrain.MarshSpeedPercent`). Réglables en test d'équilibrage. Écartés : marais plus dur, moitié de l'or à la maison.

> Note de lecture (découpage des docs, D674) : en partie remplacée : restent tout l'or au centre et le marais de 30 m à 60 % ; les montants d'or ont changé le 2026-11-05 (Q-Maps-Budget = B, sans numéro D), voir « À VÉRIFIER ».

**D675** (CQ-sols = A, § 8.5 et § 15, précise D665, réponse de l'utilisateur du 2026-11-04) : **une famille de teinte distincte par carte** pour les sols (Steppe paille/dorée, Plaine vert vif, Gués vert-bleu, Couronne rouge-brun, El Dorado ocre sable, etc.) afin qu'aucune paire de cartes ne se ressemble ; les couleurs sont préparées par le chantier Cartes et validées en un lancement de `maps_review`. Écartés : ne changer que la Steppe, laisser comme c'est.

**D767** (§ 8, cartes, précise le réglage `GLADE_FORCE`, réponse du 2026-11-09 à `E-glade-sweep`, Q15) : **les huit variantes de clairières (A à H) plaisent toutes : un style de clairières différent par carte** (B/C pour la Forêt, D/E pour la Plaine, G pour la Steppe, etc., styles de `Q-glade-style.md`) ; les forêts peintes à la main (Cols, Couronne, El Dorado, Arrière-pays, Plaine Normale, Forêt Moyenne) restent intactes. `GLADE_FORCE` reste 0 jusqu'à la régénération unique des 7 cartes, tâche à part.

**D564** (Carte — Budget de ressources par joueur, 2026-10-29, § 8.5) : **Un budget commun à toutes les cartes, par joueur et hors fermes** (M-Q4 = A, puis M-Q4b, choix de l'utilisateur ; `MapsInProgress.md`). Règle posée après l'essai de la Steppe (« pas assez de ressources de tout ») : **aucun problème de ressource avant au moins les trois quarts d'une partie classique (30 min, D02)**, sauf contre-ordre de la carte. Calcul de la séance : ~45 Paysans actifs en moyenne x 0,5 récolte/s x 1 350 s, soit ~30 000 récoltés dont un tiers par les fermes (infinies), marge x1,5. **Petite à Grande : 150 arbres (15 000 bois), 4 filons d'or (10 000), 2 filons de pierre (5 000), 15 buissons de baies (3 000) ; Immense seule à x1,5 : 225 / 6 / 3 / 23.** Un joueur = les sources dont sa place est la plus proche. Contrôlé par le test commun `Map.Table` (colonne `Budget` de `Maps.csv`). La Plaine, qui ne tient pas ce budget (180 sources pour 2 joueurs à Petite), est à remettre au budget après les nouvelles cartes.

> Note de lecture (découpage des docs, D564) : en partie remplacée : restent le principe du budget commun et la définition du territoire ; TOUS les montants et nombres d'arbres sont périmés (arbres : D663, D664, puis réglage du 2026-11-05 ; or, pierre et baies : réponse Q-Maps-Budget = B du 2026-11-05, sans numéro D), voir les lignes « À VÉRIFIER » ; El Dorado (D674) et La Couronne (budget `centre` de Maps.csv) ont leur or au centre ; la remise au budget de la Plaine est faite dans sa recette (budget `standard`).

**D565** (Carte — Positions naturelles, même carte à chaque partie, 2026-10-29, § 8.5) : **Des cartes qui ont l'air de cartes, sans hasard par partie** (M-Q5, M-Q6 = A, choix de l'utilisateur, après l'essai de la Steppe : « très robotique, les forêts sont des carrés ou des rectangles »). Les positions et les formes sont **naturelles** (bosquets organiques en blob, allongés ou en haricot, clairières, arbres isolés ; pastilles de baies irrégulières ; gisements lointains non alignés), mais **la carte est la même à chaque partie** : ni variantes tirées par partie, ni génération au lancement ; l'équité reste garantie par le budget par territoire (D564) et la couche proche identique. **Les forêts sont des paquets de 14 arbres** (demande de l'utilisateur à l'essai de l'Arrière-pays), répartis par territoire. Les obstacles naturels (rochers qui bloquent) sont permis sur les cartes en général mais **pas dans la Steppe**, dont le principe est l'inverse.

> Note de lecture (découpage des docs, D565) : en partie remplacée : les paquets de 14 arbres sont remplacés par les forêts de 200 arbres ou plus et les bosquets de 30 à 40 de la Steppe (D664), et les clairières par un style propre à chaque carte (D767) ; D652 prévoit de générer au chargement le décor posé seulement, avec la même graine chez tous ; le budget cité (D564) n'a plus les mêmes montants.

**D567** (Carte — Effets de terrain visibles et filons de tailles variées, 2026-10-30, § 8.5) : **M-Q2 = A : seuls les effets de terrain visibles** (marais, forêt, route, eau) ; couvert et hauteur viennent après le prototype. **M-Q9 = A, précisée : des filons de tailles variées, à valeur égale** : six types (500, 1 000, 2 500 standard et 5 000 d'or ou de pierre), mélangés par territoire à **valeur égale (10 000 or, 5 000 pierre, Immense x1,5, D564)**, soit 14 sources minérales par territoire au lieu de 9 à 11 ; pas de gibier avant le prototype (il demande la chasse). Reste M-Q3 (le pont des Gués, § 8.5), à poser avant la carte Les Gués.

> Note de lecture (découpage des docs, D567) : en partie remplacée : les tailles 500, 1 000, 2 500 et 5 000 et les totaux 10 000 or et 5 000 pierre (Immense x1,5) sont périmés (réponse Q-Maps-Budget = B du 2026-11-05, sans numéro D, voir « À VÉRIFIER ») ; le couvert en forêt est supprimé (D796) et la forêt ne ralentit plus personne (D844) ; M-Q3 est tranchée (D496, option A) ; El Dorado et La Couronne ont leur or au centre ; restent les effets visibles seuls, la hauteur après le prototype, la valeur égale par territoire et le gibier plus tard.

**D568** (Carte — L'Arrière-pays : poches et murs, 2026-10-29, § 8.5) : **Une poche derrière chaque base** (A-Q1 = A, choix de l'utilisateur), entre la base et le bord et dans les coins du carré : gros filons d'or et de pierre, grande forêt ; accès par les chemins du bord, jamais par le centre. **Poches cernées de longs murs de rochers irréguliers** (A-Q2 = A : affleurements, pas des lignes droites) avec une ou deux ouvertures sur un **couloir de bord d'environ 20 m** ; une ceinture de rochers entre le centre et le bord, aux rares passages. Le centre n'est plus vide (D566) : il est chargé de ressources. À Petite, Moyenne et Normale la poche est en **croissant** (ailes) ; ceinture à 26 m, ouvertures de 14 m (plan à tester). Budget standard (D564), clé `Hinterland`, noms « L'Arrière-pays », « The Hinterland », « 奥地 ».

> Note de lecture (découpage des docs, D568) : « Le centre est vide » (texte du § 8.5 sur L'Arrière-pays) est remplacé par cette décision et D566 ; l'obligation de remplir les vides est retirée (D578) ; les montants du budget standard cité (D564) sont périmés, voir « À VÉRIFIER ».

**D594** (Carte — Les Cols : une chaîne entre chaque paire de places, 2026-11-01, § 8.5) : **CQ4 = A** (réponse de l'utilisateur, conforme à la recommandation) : **une chaîne de montagnes (20 m de roche) entre chaque paire de places voisines**, du bord de la carte jusqu'à une place centrale libre (20 % du demi-côté), avec **2 cols de 16 m par chaîne** ; chaque base a son vallon, trois couloirs mènent chez le voisin (la place centrale et les deux cols), 8 joueurs = 16 cols. C'est la seule forme équitable pour toute place (mêmes passages autour de chacune). Réglages `HOL_COLS_PASSES` (1 à 3 cols) et `HOL_COLS_PLAZA`. Écartés : B (un massif en anneau autour du centre) ; C (1 ou 2 chaînes qui traversent la carte). Précise D492. Journal : `MapsInProgress.md` (C4).

**D595** (Carte — Les Gués : anneau d'eau à 4-8 joueurs, rivière droite à 2, 2026-11-01, § 8.5) : **CQ5 = C** (réponse de l'utilisateur, conforme à la recommandation) : **de 4 à 8 joueurs, un anneau d'eau** autour du centre (la forme des chaînes des Cols tournée sur chaque place) : les bases sont à l'extérieur, le centre riche de l'autre côté de l'eau, **un gué par base et un pont large devant chacune** ; **à 2 joueurs, une rivière droite** qui coupe la carte en deux moitiés (un joueur de chaque côté), un pont large au milieu et 2 gués de part et d'autre. M-Q3 = A reste : le pont tombé devient un chantier qu'un Paysan relève sans coût (D496). Écartés : A (anneau partout) ; B (rivière droite partout, inéquitable à 6 ou 8 joueurs). Précise D493. Journal : `MapsInProgress.md` (C7).

> Note de lecture (découpage des docs, D595) : précisée par le réglage de l'utilisateur du 2026-11-05 (sans numéro D, MapsInProgress.md archivé l. 543-545) : à 2 joueurs, la rivière va jusqu'au bout du sol, on ne la contourne pas par les bords de la carte.

**D596** (Carte — Forêt profonde : routes à 130 % ; Couronne sans hauteur, 2026-11-01, § 8.5) : **CQ6a = A, CQ6b = A** (réponses de l'utilisateur, conformes aux recommandations ; seuls les effets de terrain visibles, M-Q2 = A, D567) : les **routes de la Forêt profonde vont à 130 % de la vitesse** (zones rondes alignées en couloir de 8 m, sans effet sur la forêt ; le ralentissement de la cavalerie et du siège attend leur arrivée) ; **La Couronne est un anneau de falaises de roche, sans hauteur**, autour de chaque base, avec **une rampe de 16 m par base** vers une cuvette centrale riche : chaque base est un fortin à une porte ; pas de bonus de hauteur des tireurs (D23) avant le relief. Écartés : routes à 150 % ; pas de routes avant la cavalerie ; attendre le relief pour la Couronne. Précise D33 et D567. Journal : `MapsInProgress.md` (C5, C6).

> Note de lecture (découpage des docs, D596) : en partie remplacée : le ralentissement de la cavalerie et du siège en forêt n'est plus attendu, il est supprimé (D844) ; les « plateaux » du § 8.5 (La Couronne) sont, pour l'instant, ces anneaux de falaises sans hauteur.

**D496** (Carte — Idées de cartes, 2026-10-27, § 8.1, § 8.5) : **Sept cartes retenues pour plus tard**, chacune avec sa recette appelée par taille : **El Dorado**, **Les Gués**, **La Forêt profonde**, **La Couronne**, **La Steppe**, **Les Cols** et **L'Arrière-pays** (détail au § 8.5). **Les Gués, revue par l'utilisateur** : l'eau ne se traverse pas, sauf aux passages où elle est basse, qui ne ralentissent pas. Au milieu, un pont, détruit par le siège et refait gratuitement par les villageois. Son avantage est d'être **large** : une armée y passe en formation, alors qu'aux gués elle défile en file (choix B de l'utilisateur). C'est un **écart avec D33** (gué étroit qui ralentit), propre à cette carte. Écartée : **Les Ruines**, un point central à tenir, parce que c'était une troisième carte « tout au centre » et qu'elle manquait de diversité. **M-Q3 confirmée par l'utilisateur le 2026-10-30 (option A)** : le pont des Gués tombé devient un chantier (comme la ruine du forum, V3) qu'un Paysan relève en quelques secondes, sans coût ; l'ennemi peut le frapper pendant ce temps.

> Note de lecture (découpage des docs, D496) : Partie périmée : les sept cartes sont retenues pour le prototype, et non « pour plus tard » (D498) ; le pont « au milieu » ne vaut qu'à 2 joueurs, il y en a un devant chaque base de 4 à 8 joueurs (D595).

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D674) : Or du budget, tout au centre à El Dorado : D674 (2026-11-04) dit 10 000 par joueur (Immense 15 000) ; la réponse Q-Maps-Budget = B du 2026-11-05 (jamais numérotée, MapsInProgress.md archivé l. 546) et les données disent 21 000 (Immense 25 000), avec des filons de 2 000, 2 500, 3 000 et 4 000 ; vérifié dans SourceTypes.csv, MINERAL_AMOUNTS de common.py et HOLMapTableTests.cpp, pas dans les fichiers de carte ; tout l'or au centre, la largeur (30 m) et la vitesse (60 %) du marais concordent avec le code ; montants à confirmer et à numéroter.

- À VÉRIFIER (découpage des docs, rien changé ; D663, D664) : Arbres par joueur : D663 et D664 disent 400 (Immense 600), Steppe 600 (Immense 720), Forêt profonde 600 (Immense 720) et 2 ou 3 forêts par joueur ; le réglage de l'utilisateur du 2026-11-05 (« x3 sauf Steppe x1,5 », confirmé à 12:27, jamais numéroté, MapsInProgress.md archivé l. 543-551) et les recettes disent 1 200 (Immense 1 800 ; facteur réduit pour Cols Grande x2, Cols Immense et Arrière-pays Normale x2,5) et Steppe 600 (Immense 900) ; pour la Forêt profonde, la recette dit 1 200 (Immense 1 800) et 2 400 pour la Moyenne peinte ; le même journal redit « 400 arbres/joueur » le 2026-11-08 (l. 710) ; vérifié dans steppe.py, plain.py, forest.py et les planchers de HOLMapTableTests.cpp, pas dans les fichiers de carte ; valeurs à confirmer et à numéroter.
- Cartes : faites et dans main ; reste en tâches : la régénération unique et `bSitesLaidByMaps` (encore `false` dans main le 2026-12-01)
- Cartes : `sizes`, `aiduel`, `crossings` et `hinterland_paths` n'ont pas été rejoués juste après la fusion 584f434 : les rejouer avec la régénération unique
- Cartes : forêts « en blobs » à balayer dans l'éditeur (à vérifier)
- El Dorado : marais 30 m à 60 % et tout l'or au centre figés (D674, 2026-11-04). Sols : une teinte distincte par carte (D675, à coder, valider par `maps_review`). Non mesuré : coût en i/s du sol CC0 à 2 000 unités non mesuré

## Tâches

- [ ] {prio:245 wt:Haldir} (cartes, Haldir, TÂCHE À PART, éditeur seul, 2026-11-10) UNE seule régénération des 7 cartes (réponse « oui » du 2026-11-09 sur `glade_sweep`) : choisir d'abord le style de chaque carte générée (B/C Forêt, D/E Plaine, G Steppe..., `Q-glade-style.md`), réglage par carte dans `Tools\Editor\maps\common.py` ; CONDITIONS DE DÉPART : `bSitesLaidByMaps = true` (ligne C++ ci-dessous), lettre + Q-sites-nombre + AHOLSiteLayout, `SITES_CLEAR_SOURCES = True` ; `-Multiprocess`, au plus 2 éditeurs ; ensuite `tests,sizes`, `crossings`, `hinterland_paths` (Moyenne/Grande à rejouer ; Petite PASS, sites_test 24 s au 2026-11-08), `aiduel`, perf S5 à 14 400 arbres, mesure de perf et scénario `maps_review` ; forêts peintes à la main non touchées ; plan P1-P5 dans `MapsInProgress.md`.
- [?] {prio:246 wt:Haldir} (attend l'utilisateur) El Dorado : valeurs finales après CQ2 (`hol.Terrain.MarshSpeedPercent`, `HOL_ELDORADO_GOLD`), marche en bloc dans le marais non testée, essai map_eldorado.
- [ ] {prio:247 wt:Haldir} (C++ puis éditeur, Haldir) `bSitesLaidByMaps = true` (une ligne de `HOLMapTableTests.cpp`, test rouge = couche de sites exigée par carte) avant la régénération unique des 7 cartes ; `MapsInProgress.md` (P3). (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)

## Journal

Détail daté, le plus récent en dernier.
