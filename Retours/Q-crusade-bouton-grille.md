# [RÉPONDU 2026-11-30] Où mettre le bouton d'appel de croisade (Templiers) ?

Contexte : le serveur sait appeler la croisade (RPC ServerCrusadeCall, refus hors Templiers) et le client l'envoie par la commande `hol.Crusade.Request` (SAURON-0932b). Il manque le geste du joueur : un bouton de la grille de commandes, dont la cellule et le bâtiment sélectionné sont un choix de design (je ne le tranche pas).

Options :
- A : bouton sur la grille de la Citadelle (page I, première cellule libre), visible Citadelle sélectionnée. Visible : le joueur sélectionne sa Citadelle et clique ; grise pendant la recharge.
- B : bouton sur la grille de la Chapelle (ou du Précheur de croisade quand il existera). Visible : plus tard dans la partie, lié au clergé.
- C : touche seule (sans bouton), par exemple dans l'écran des Raccourcis. Visible : aucun bouton, découvrable seulement dans les réglages.
- Autre : à dire.

Conséquences : A donne le geste le plus direct mais exige une Citadelle posée ; B est plus thématique mais le Précheur n'existe pas encore en jeu ; C ne coûte aucun pixel mais cache la fonction.

Recommandation : A (le Précheur arrive plus tard ; la Citadelle est déjà posable, page II case 9).

Valeur par défaut codée : aucun bouton ; la commande console `hol.Crusade.Request` (Script\Player\HOLControllerCommandsC2.as) est le seul geste, le rejeu se fait avec elle. Changer la valeur = ajouter la cellule dans HOLCommandGridRules.as.

Reponse: Autre, mot pour mot : « dans le forum » (2026-11-30 ; D948). Ce n'est PAS l'option A (Citadelle). Interprétation de la principale : un bouton sur la grille du Forum (bâtiment MainCentre, voir D948).
Reponse: Confirmé par l'utilisateur (2026-11-30 vers 13:00 ; D956) : le bouton de croisade va sur la grille du Forum (MainCentre) ; la case libre reste à vérifier pour chaque faction.
