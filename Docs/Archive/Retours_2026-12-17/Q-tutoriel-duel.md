# [RÉPONDU] Tutoriel scénarisé : comment le joueur gagne-t-il son duel ? (prio:311 lot 2, GLORFINDEL-1453)

**Contexte.** Le chapitre « Héros et duel » se ferme sur un duel gagné (KindDuelWon). Dans une partie normale contre l'IA, un nouveau joueur ne peut pas y arriver de façon sûre. Il n'a aucun geste pour défier : pas de bouton, seule la commande console `hol.Duel.Challenge` existe. Le héros de l'IA ne quitte pas la zone de son Forum, où le défi est refusé (25 m). Enfin, à force égale l'IA refuse un défi environ 9 fois sur 10.

Le duel lui-même est un vrai combat entre les deux héros, qui échangent des attaques automatiques. Le joueur a 6,5 s pour répondre à un défi, et les boutons « Accepter » / « Refuser » sont en français dans toutes les langues.

**Option A (codée par défaut).** L'IA scriptée vient défier le joueur au centre de la carte.
- Au chapitre « Héros et duel », le héros de l'IA du tutoriel marche jusqu'au milieu de la carte, à mi-chemin des deux Forums.
- La consigne dit d'y amener son héros. Dès que les deux héros sont à moins de 11 m l'un de l'autre, l'IA défie le joueur.
- Le joueur clique sur « Accepter » dans la fenêtre de duel existante, puis le combat se joue.
- Ce qu'on voit en jeu :
  - on apprend à répondre à un défi, pas à en lancer un ;
  - la victoire n'est pas garantie : le héros du joueur a gagné de l'expérience au chapitre Combat, donc il est souvent plus fort, mais ce n'est pas sûr ;
  - en cas de défaite, le héros revient au Forum après le délai habituel, et l'IA défie de nouveau quand il revient au centre ;
  - un défi refusé ou laissé sans réponse coûte un délai de 150 s à l'IA avant le défi suivant.

**Option B.** Option A, et en plus le héros de l'IA du tutoriel est affaibli.
- Par exemple, il commence le duel à 60 % de ses PV : la victoire du joueur devient presque sûre.
- Coût : une règle propre au tutoriel, dans le duel ou dans l'IA scriptée, avec un réglage.

**Option C.** Un vrai bouton « Défier » pour le joueur, et une IA du tutoriel qui accepte toujours au chapitre duel.
- On apprend alors le geste complet.
- Coût : un nouveau bouton dans la grille de commandes du héros, en C++ ou en script selon la chaîne d'appel (`AHOLPlayerController::RequestDuelChallenge` existe sans appelant). Le bouton servirait aussi en partie normale : c'est une décision de jeu qui dépasse le tutoriel.

**Autre.** Par exemple, un chapitre « acceptez un duel » qui se ferme sur un duel accepté, gagné ou perdu.

**Recommandation.** A tout de suite, puis C quand le bouton « Défier » sera décidé pour le jeu entier. Ajouter B seulement si l'essai montre trop de défaites.

**Valeur par défaut codée :** A.
- `Script/AI/HOLAITutorial.as` (DuelStep, MeetingPoint) et `HOLAIBrain.as` (ThinkTutorialDuel).
- Portée du défi : `HOLAITutorial::ChallengeReach` = 1100 cm.

Reponse: A tout de suite, C quand le bouton Defier sera decide pour le jeu, B seulement si trop de defaites a l'essai (« comme recommande », utilisateur, 2026-12-17 16:3x) = D1067 (Docs/GDD/Systemes/15_Interface/Tutoriel.md).
