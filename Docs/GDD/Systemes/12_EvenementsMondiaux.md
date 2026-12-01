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

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D399, D665) : Autel hors Catastrophe : D399 dit « pas d'autel » en standard (volcan endormi), D665 fait dessiner l'autel sur chaque carte à volcan sans parler du mode ; dans le code, AHOLVolcanoLayout::BeginPlay dessine l'autel de chaque site où bAltar est vrai, sans lire l'option Catastrophe ; aucun autre code C++ ou script trouvé qui le cache (recherche par nom de classe), non vérifié à l'écran ; à trancher : le cacher en standard ou l'accepter comme décor.

### Volcan et option Catastrophe *(D205, D208, D377-D380, D398-D400, D427, D649, `VolcanoInProgress.md`)*

- Reste V9b (traces au sol de l'alerte), V9c (lave, basalte : aujourd'hui ni lave ni autel dessinés en jeu), V4b sur le chargement des cartes (avec `maps`) ; valeurs du gisement provisoires

## Tâches


## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [VolcanoInProgress.md](../../../Docs/Archive/Journaux/VolcanoInProgress.md).
