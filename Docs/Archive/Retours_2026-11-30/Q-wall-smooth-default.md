# [RÉPONDU 2026-11-30] Mur en diagonale : pièces tournées par défaut ?

Contexte : la diagonale lisse (pièces de 1 m tournées à 45 degrés, D917 / D938, réponse B) est en jeu et mesurée sans C++ (CELEBORN-1435d) : sans mur le Paysan traverse (crossed=1, chemin navmesh 12,8 m) ; avec la diagonale de 31 pièces il ne traverse pas (crossed=0, chemin navmesh 48,5 m = détour par le bout, 0 corps dans une empreinte sur 1512 échantillons). Le réglage `hol.Wall.SmoothDiagonal` est encore à 0 (escalier rempli A).

Question : `hol.Wall.SmoothDiagonal` vaut-il 1 par défaut ?

- A : oui, 1 par défaut (le joueur trace une diagonale, il obtient des pièces tournées jointives ; l'escalier A reste avec `hol.Wall.SmoothDiagonal 0`).
- B : non, 0 par défaut tant que les rejeux wall_fine_block / wall_fine_diagonal ne sont pas rejoués avec le défaut à 1 (le joueur voit toujours l'escalier A).
- Autre : ...

Recommandation : A (c'est la réponse B du joueur au Q-mur-diagonale, D938 ; la diagonale est mesurée infranchissable).

Valeur par défaut codée : 1 sur la branche à part `wall-smooth-default-1435d` (test rouge puis correctif, une ligne dans `Script\Buildings\HOLWallDiagonalRules.as:5`) ; la branche `walls-1435` garde 0. Capacité retirée par défaut si A : l'escalier rempli (retrouvable par `hol.Wall.SmoothDiagonal 0`).

Reponse: A (2026-11-30, AskUserQuestion ; D940) : hol.Wall.SmoothDiagonal = 1 par défaut ; la branche wall-smooth-default-1435d devient candidate à l'intégration (build, tests, gate) ; l'arrêt du Paysan #14 sur wall_fine_block reste sans cause prouvée.
