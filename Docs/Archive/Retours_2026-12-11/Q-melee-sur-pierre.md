# [À RÉPONDRE] Une unité de mêlée devant un mur de pierre : que fait-elle ?

Contexte : D692 / D1001 : le mur de pierre n'est abîmé que par le siège. Une unité de mêlée (ou le héros) qui le frappe fait donc 0 dégât, et `HOLCombatProcessor.cpp:2904-2915` ne s'arrête jamais (`MarkBuildingGone` reste faux) : l'armée resterait plantée devant le mur.

Options
- A. L'unité ignore le mur de pierre (pas une cible valide sans siège) et cherche une autre cible ou contourne.
- B. Elle le frappe pour 0 sans fin (comportement du code brut, armée bloquée).
- C. Elle fait 1 PV par coup (le mur finit par tomber, très lentement).
- Autre : à préciser.

Conséquences visibles
- A : les troupes de mêlée passent d'un mur de pierre à autre chose ; seul le siège casse la pierre, lisible pour le joueur.
- B : armée immobile sans retour visuel, à éviter.
- C : la pierre n'est plus « siège seul » en pratique (un gros groupe la ferait tomber).

Recommandation : A.

Valeur par défaut codée : le lot C++ code la capacité (colonne `MeleeDamagePercent` à 0 pour StoneWall, donc 0 dégât en mêlée) ; le choix de cible de l'IA et des ordres (option A) n'est PAS branché dans ce lot : il reste à faire derrière la même colonne (une cible dont `MeleeDamagePercent` vaut 0 est écartée pour une unité sans siège). Pour passer à C, mettre 1 au lieu de 0 dans la colonne (le plancher de 1 PV ne saute qu'à 0).

RETRAIT_CAPACITE : ce lot retire à la mêlée et au héros la capacité de blesser le mur de pierre (branche `templiers-1520`, réglable par la colonne).

Reponse: A (une cible a MeleeDamagePercent 0 est ecartee pour une unite sans siege : elle cherche une autre cible ou contourne ; choix de cible IA et ordres a brancher) (2026-12-11, utilisateur, interface de choix).

Reponse 2 : Porte de pierre, Tour de pierre et Tour renforcee = siege seul aussi (MeleeDamagePercent 0, comme StoneWall) (2026-12-11, utilisateur, interface de choix, apres INTEG-1517).
