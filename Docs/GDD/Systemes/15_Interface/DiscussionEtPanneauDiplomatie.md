# 15 Discussion et panneau Diplomatie *(D385, D387, D650, D792, D807, D872)*

[GDD](../../../../GDD.md) > [Interface](../15_Interface.md) > Discussion et panneau Diplomatie

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- **Canaux de discussion *(décision D385)*** : **Alliés** et **Tous** (Entrée pour écrire, un raccourci pour basculer), plus des **messages privés à un joueur précis** (choisi dans une liste ou par son nom), invisibles des autres, comme le choix des destinataires d'AoE2 : en *Diplomatie*, on négocie et l'on complote en secret. Les spectateurs ont leur canal (D376). Les annonces de diplomatie (postures) passent dans le fil ; un tribut n'est annoncé qu'au joueur qui le reçoit *(D667)*.

- **Panneau « Diplomatie » *(décision D387)*** : comme AoE2, un **bouton dans la barre du haut** (et un raccourci clavier) ouvre un panneau **par-dessus la partie, qui continue** : **une ligne par joueur** (couleur, nom, faction, vies du forum ; posture Allié / Neutre / Ennemi, D369 ; case « partager ma vision », D371 ; tribut : quatre ressources et « Envoyer », grisé sans Marché, taxe affichée, D372 ; bouton « message privé », D385). En standard, même panneau, postures **verrouillées et grisées** (équipes fixes), tributs et messages disponibles.

## Décisions

**D650** (Q-diplomacy-panel = présentation 1, essai E-diplomacy-compare du 2026-11-03, § 15 Diplomatie, précise D387) : le panneau « Diplomatie » prend la **présentation 1** : la **posture est une puce colorée dans la ligne du joueur, un clic la fait tourner Allié → Neutre → Ennemi**, le **panneau est étroit, à droite, sous le tableau des joueurs** (au-dessus de la mini-carte) ; c'est la valeur par défaut du réglage `hol.UI.DiplomacyLayout` (les présentations 0 « trois boutons » et 2 « menu déroulant » restent dans le réglage pour comparer). **F11 est écarté** (touche du plein écran / fenêtré) : le raccourci du panneau est **Ctrl + D** (provisoire, libre dans la grille de D30, reconfigurable comme les autres), affiché dans l'info-bulle du bouton. Correctif du même essai : le bouton « Diplomatie » (à gauche de « Menu ») se place dans l'espace du HUD, identique en plein écran et en fenêtre.

**D737** (Interface, § 14.4, précise D340, réponse de l'utilisateur du 2026-11-05 soir) : **le cadre du panneau Diplomatie s'allonge pour que les 8 joueurs tiennent sans défilement (2 lignes par joueur) en mordant sur la place du fil de messages seulement si nécessaire** ; la présentation 2 défile quand la place manque. Écartés : ne jamais mordre sur le fil, resserrer encore la présentation 2. Dossier : `DiplomacyInProgress.md`.

**D792** (§ 15 Canaux de discussion, complète D385, D376 et D357, 2026-11-13, réponse du 2026-11-13 à `Q-chat-channels`, comme recommandé) : **1 A : le « Tous » d'un joueur vivant arrive aussi aux spectateurs (le spectateur lit le fil public) ; 2 A : en partie par équipes, l'« Alliés » d'un joueur vivant arrive à son coéquipier devenu spectateur (D357 : vision et discussion de l'équipe)**. Écartés : B des deux questions (spectateurs limités à leur canal ; coéquipier spectateur qui ne lit pas les plans). Le spectateur ne parle toujours qu'aux spectateurs (D376). Règle pure : `Script\Chat\HOLChatRules.as` (branche net-playtest).

**D806** (Chat, spectateur sans siège, 2026-11-15, réponse à `Q-chat-rules`) : **A** : un spectateur sans siège (pur observateur, D376) est traité comme un vaincu : il écrit et lit avec les spectateurs (vaincus et autres sans siège) sur Tous et Alliés, **jamais en privé**, et il lit le Tous des joueurs vivants (D792 1 A). Deux observateurs bavardent entre eux, les joueurs ne les lisent jamais. À faire : aligner `HOLChatRules.as` (cas « sans siège » + test) sur le miroir C++ déjà en place (`ServerPostChat`). Journal : `ChatInProgress.md`.

**D807** (Chat, saisie et canal, 2026-11-15, réponse à `Q-chat-ui`) : **A** : **Entrée** ouvre un champ sur le canal **Alliés** (Tous en chacun pour soi, sans allié) ; **Tab** bascule Alliés -> Tous -> (privé au joueur choisi dans le panneau Diplomatie, D387) ; la ligne reçue dit « Bob : (Alliés) texte », « Bob : (Privé) texte », « Bob : texte » pour Tous (`HOLForumMessages::GetChatMessage`, déjà codé). La saisie reste à coder. Précise D385 et D446. Journal : `ChatInProgress.md`.

> Note de lecture (découpage des docs, D807) : complétée par D872 (choix du destinataire privé) ; « La saisie reste à coder » est périmé (saisie branchée, GALADRIEL-1120pb).

**D872** (Chat, destinataire du message privé, complète D807 et D387 ; 2026-11-20 ~15:5x, réponse à la question du destinataire privé de `Docs\Rapports\GALADRIEL-1120pa.md`, par l'interface de choix) : « A ET B » : un **clic sur la ligne d'un joueur du panneau Diplomatie** le choisit comme destinataire du canal privé, **et** la commande **« /w Nom message »** envoie un message privé à ce joueur. Sans destinataire choisi, Tab saute le privé (défaut `ChosenSlot = -1`). `ChatInProgress.md`.

**D972** (Panneau Diplomatie, boutons de tribut, § 15 et § 14.3, précise D671 point 3 « une ligne ou un sélecteur par ressource » ; 2026-11-05 11:05, réponse à l'essai `E-diplomacy_locked` : « REGLAGE: pas un bouton de switch, 4 boutons pour chaque ressource ») : **pas de bouton qui change de ressource : quatre boutons de tribut, un par ressource** (or, nourriture, bois, pierre).

## Avancement

## Tâches

## Journal

Détail daté, le plus récent en dernier.
