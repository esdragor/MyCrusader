[GDD](../../../GDD.md) > Interface

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## 15. Interface

**HUD principal :** ressources, population, minimap, sélection, commandes, production, technologies, niveau du héros, XP du héros, état du héros, temps de récupération.

**Structure du HUD *(décision D201)* : base AoE4, avec un emplacement de faction fixe.**

- **En bas *(précisé par D340)* :** une rangée façon AoE4 **à positions fixes**, de gauche à droite : le bloc de la sélection (largeur fixe ; plusieurs unités en **pastilles** « Tous (N) » puis une par type, qui passent à la ligne), le **panneau de commandes** 3 × 4 (grille de raccourcis de D30 : ordres des unités, production d'un bâtiment ; cases vides visibles), puis le panneau secondaire (les **paliers** du Paysan) ; la **mini-carte en bas à droite**. Rien ne bouge d'une sélection à l'autre.
- **En haut :** ressources, population, palier, Paysans inactifs.
- **Bloc du héros, permanent**, près de la mini-carte : portrait, niveau et XP, barre de vie, capacités, indicateur de récupération ou de duel. Clic sur le portrait : sélection du héros ; double-clic : caméra centrée sur lui (comme `F4`, D30).
- **Emplacement de faction : le même pour les 6 factions**, juste au-dessus du bloc du héros. Il accueille la mécanique de chaque faction : barre d'Honneur et pouvoirs (Aube), panneau de croisade (Templiers : cible, délai, contingents), jauge de l'*Ossuaire* (Légions), élément actif (Dragon), ordres du marché noir (Ombre), Chaleur (Héritiers). Un joueur qui connaît une faction sait où regarder dans les autres (pilier 1).

**Alertes *(décision D202)* : deux niveaux, doublés de signaux dans le monde** *(choix de l'utilisateur : options A et C)*.

- **Majeures** (ce qui vous vise directement : croisade ou mini-croisade contre vous, événement mondial, *Tour livrée* sur vos murs, attaque de votre centre) : **bandeau bref en haut de l'écran**, **voix d'un héraut propre à la faction**, **ping sur la mini-carte** ; clic ou raccourci pour centrer la caméra.
- **Mineures** (unité ou bâtiment attaqué ailleurs, recherche terminée, population pleine…) : **fil discret** sur le côté, ping et **son court** propre à chaque type.
- **Signaux dans le monde et sur la mini-carte**, en plus des deux niveaux : icônes animées sur la mini-carte (cible de croisade, zone d'événement), et signaux visibles sur le terrain (colonne et bannières de croisade, fumée ou grondement d'un événement, signal de la *Tour livrée* sur la porte visée). Le joueur qui regarde la bataille perçoit l'annonce sans quitter le terrain des yeux.
- Le défi de duel garde sa fenêtre propre (D117).
- But : les mécaniques « annoncées, donc contrables » n'ont de sens que si l'annonce est perçue.

**Communication entre joueurs** *(séance du 2026-10-23, § 22)* :

- **Canaux de discussion *(décision D385)*** : **Alliés** et **Tous** (Entrée pour écrire, un raccourci pour basculer), plus des **messages privés à un joueur précis** (choisi dans une liste ou par son nom), invisibles des autres, comme le choix des destinataires d'AoE2 : en *Diplomatie*, on négocie et l'on complote en secret. Les spectateurs ont leur canal (D376). Les annonces de diplomatie (postures, tributs) passent dans le fil.
- **Signaux sur la carte *(décision D386)*** : **roue de signaux typés** (Alt maintenu + clic, sur le monde ou la mini-carte) : **Attaque ici**, **Défends ici**, **Besoin d'aide**, **Regroupement**, **Éclaire ici** ; chacun avec son icône, son son et une ligne dans le fil (traduite d'office, fr / en / ja) ; un simple Alt + clic pose un signal neutre. Vus des **alliés seulement** (en *Diplomatie*, des alliés mutuels, D369) ; nombre limité contre le spam (indicatif : 3 toutes les 5 s). Une IA alliée pourra plus tard y réagir.
- **Panneau « Diplomatie » *(décision D387)*** : comme AoE2, un **bouton dans la barre du haut** (et un raccourci clavier) ouvre un panneau **par-dessus la partie, qui continue** : **une ligne par joueur** (couleur, nom, faction, vies du forum ; posture Allié / Neutre / Ennemi, D369 ; case « partager ma vision », D371 ; tribut : quatre ressources et « Envoyer », grisé sans Marché, taxe affichée, D372 ; bouton « message privé », D385). En standard, même panneau, postures **verrouillées et grisées** (équipes fixes), tributs et messages disponibles.

**Lecture de l'adversaire *(décision D203)* : l'inspection seulement.** Un clic sur un héros, une unité ou un bâtiment adverse **visible** affiche sa fiche (héros : niveau, sceaux et talents clés, D103, état). La spécialisation adverse se reconnaît à son bâtiment ou à son unité propre. Sans vision, aucune information : pas de carnet de renseignements, pas d'information publique sur le palier ou les spécialisations. L'éclairage garde toute sa valeur (D07).

**Duel :** fenêtre de défi reçu (Accepter / Refuser, compte à rebours, sans pause, D117), indicateur de défi envoyé, recharge du défi, posture active et kit de duel pendant l'affrontement.

Le joueur doit comprendre immédiatement :

1. ce qu'il peut construire ;
2. ce qu'il peut produire ;
3. ce qu'il peut rechercher ;
4. ce que fait son héros ;
5. ce que fait l'ennemi.

**Menu et réglages *(décisions D240 à D251, D266)* :** carte de menu dédiée avec écran titre (Jouer, Réglages, Quitter avec confirmation) et écran « Nouvelle partie » en solo façon AoE4, qui remplit la **configuration de partie** lue par le mode de jeu (carte, 8 emplacements avec état, faction, couleur et équipe, mode Standard et ses trois options ; ce qui n'existe pas encore est grisé, D240, D244). La carte et sa **taille** se choisissent dans deux listes (« Plaine », puis « Petite (2 joueurs) »…), au menu solo comme au salon ; l'option « Équipes ensemble » y est cochée par défaut (D491, D492). **L'équipe se choisit aussi en solo** (D495). Réglages vidéo, son, commandes (grisé jusqu'à M4) et langue : **français** (langue source), **anglais** et **japonais**, la langue de Windows au premier lancement (D245, D249). Interface en **Common UI**, écrans construits en C++ (D241, D242), dans un module à part que le serveur dédié ne charge pas (D247). À la manette, LB et RB passent d'une colonne à l'autre d'un écran, Gauche et Droite changent la valeur (D250), sauf dans « Nouvelle partie » où chaque paramètre se choisit dans une liste déroulante (D266) ; police de l'interface : Roboto, et Noto Sans JP normal et gras pour le japonais (D251).

**Multijoueur et salon *(décisions D503 à D509, D513)* :** le bouton Multijoueur de l'écran titre ouvre **la liste des salons** du PC de l'utilisateur (nom, joueurs, « au salon » / « en partie »), sans adresse affichée ; on y crée un salon, on rejoint, on regarde une partie en cours ou on revient dans la sienne (D503). Le salon est **l'écran « Nouvelle partie » en version réseau** : nom sur chaque ligne, « Prêt », couronne du chef, qui règle carte, taille et options et lance quand tous sont prêts ; chacun règle sa ligne ; couleur « Aléatoire » possible ; pas de discussion (D504, D505). **Spectateur de salon *(D642)* :** un bouton « Spectateur » libère mon emplacement (« Jouer » en reprend le premier ouvert) et « Observer » dans la liste entre sans emplacement, même dans un salon plein, sans plafond ; un spectateur n'a ni couleur, ni équipe, ni « Prêt », ne compte pas parmi les joueurs, et peut être chef (il règle et lance sans jouer). En fin de partie, le bandeau (D362) propose **« Retour au salon »** et **« Quitter vers la liste »**, sans retour d'office (D506) ; **statistiques « comme AoE »** (tableaux et courbes) à la fin pour tous et pendant la partie pour les spectateurs (D507, D508). En partie, le tableau des joueurs montre les noms, un bouclier vert (allié) ou des épées rouges (ennemi), et raye le nom d'un vaincu (D509) ; le menu d'Échap a un bouton **« Pause »** : 3 pauses par partie pour tous, écran de pause et minuteur de 60 s, libre en solo (D513).
