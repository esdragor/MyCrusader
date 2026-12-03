# [À RÉPONDRE] Q-crusade-delai : combien de temps dure une croisade avant l'échec ?

Contexte : le GDD (13.7) dit « échec = délai écoulé » mais ne donne aucune durée ; sans elle, la croisade en cours (drapeau qui donne +15 % au Frère convers) ne s'éteint jamais sur un échec (ELROND-1055, ELROND-1825).

Options :
- A (recommandée) : 300 s (5 min), la même valeur que la recharge indicative (`HOLRpc::CrusadeMainCooldownSeconds`) : la croisade finit avant de pouvoir être rappelée.
- B : 180 s (3 min) : plus court, le contre-jeu « tenir jusqu'à la fin du délai » est plus facile.
- C : 600 s (10 min) : laisse le temps de marcher sur une grande carte, mais le bonus du Frère convers dure longtemps.
- Autre : une durée selon la distance du rassemblement à la cible.

Conséquences visibles : durée du +15 % du Frère convers sur un échec, difficulté de « tenir jusqu'au délai », fenêtre où une 2e croisade est impossible.

Valeur par défaut codée : A, 300 s, derrière une constante script unique (`HOLRpc::CrusadeDelaySeconds()`, comme `CrusadeMainCooldownSeconds`), une ligne à changer.
Reponse: A (300 s ; utilisateur, 2026-12-03 ; D1034, deja code)
