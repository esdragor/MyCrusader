# [À RÉPONDRE] Mur fin posé à la main : le serveur doit-il remplir les coins d'une diagonale ? (CELEBORN-1128d, D917)

Contexte : `ServerPlaceWallLine` (Script/Net/HOLRpcPlayer.as:1606) appelle `HOLWallLine::PlanFromRequest` au pas fin (Tile / SubDivision) : la ligne nue, sans pièce de remplissage de coin. `PlanFromRequestFine` (HOLWallLineRules.as:319) ajoute `FillDiagonalGaps` quand `hol.Wall.DiagonalFill` vaut 1, mais seul le fantôme du client le lit : une diagonale posée à la main a donc des fentes de coin (pièces de 1 m jointes par le coin seulement).
Note technique : `Occupied` est déjà rendu au pas fin par `GetWallLineWorldAtPitch(SubDivision, ...)` : appeler `PlanFromRequestFine` tel quel le développerait deux fois (à faire avec le bon jeu de cellules, pas un simple remplacement d'appel).

Options :
- A : le serveur pose les pièces de remplissage (comme le fantôme les montre), prix compté par pièce. Escalier plein, aucune fente, le mur coûte jusqu'à deux fois plus de pièces.
- B : le serveur reste sur la ligne nue ; la diagonale lisse (pièces tournées, D917 Q-mur-diagonale = B) viendra avec le lot C++.
- C : seulement le remplissage de coin entre deux pièces qui se touchent par le coin ET quand le joueur a choisi `hol.Wall.DiagonalFill 1` (réglage joueur).
- Autre : à préciser.

Conséquences visibles : A = un mur diagonal de palissade étanche dès aujourd'hui, ligne plus chère et plus longue à bâtir ; B = les Paysans passent entre les pièces d'une diagonale tant que la diagonale lisse n'est pas en jeu.

Recommandation : A tant que B n'est pas en jeu (c'est le défaut A de D917, `hol.Wall.DiagonalFill 1`).

Valeur par défaut codée : B (le serveur est inchangé, une ligne a un seul réglage à changer : `hol.Wall.DiagonalFill`, déjà lu par `PlanFromRequestFine`). Le bug du bâtisseur arrêté après la 1re pièce est corrigé à part (FindSpot, HOLBuildProcessor.cpp:579) et ne dépend pas de cette réponse.
Reponse: B (serveur inchange), MAIS la diagonale lisse (pieces tournees, D917) est a faire le plus tot possible (2026-11-28 12:4x ; reporte en D938 du GDD ; ligne [ ] en tete de la section Celeborn)
