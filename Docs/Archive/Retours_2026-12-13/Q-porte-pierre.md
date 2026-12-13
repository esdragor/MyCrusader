# [À RÉPONDRE] Porte de pierre : qui passe, propriétaire seul ou coéquipiers aussi ? (F7 / F10, D694 (1) contre D892)

Contexte : D694 (1) dit que la Porte « s'ouvre aux unités du joueur et de ses coéquipiers », fermée aux ennemis et à l'ancien allié (D374) ; D892 a fixé la Porte de palissade au « propriétaire seul ». La Porte de pierre (palier 1, ligne `StoneGate` de `Tools\Data\BuildingTypes.csv`) est neuve : il faut dire laquelle des deux règles elle suit.

Question (une seule) : la Porte de pierre laisse-t-elle passer les coéquipiers ?

- A (défaut codé) : propriétaire ET coéquipiers (règle D694 (1)), l'ennemi et l'ancien allié (D374) restent bloqués ; la Porte de palissade reste propriétaire seul (D892).
- B : propriétaire seul, comme la Porte de palissade (D892) : une seule règle pour toutes les portes.
- C : propriétaire ET coéquipiers pour les DEUX portes (D892 est alors changée pour la palissade).
- Autre : à préciser.

Conséquences en jeu : A donne à une équipe de 2 à 4 joueurs des portes de pierre communes (on s'enferme à plusieurs derrière le même mur) mais deux règles différentes selon le matériau ; B garde une règle unique mais un coéquipier doit contourner la porte de pierre de son allié ; C unifie dans l'autre sens.

Recommandation : A (suit D694 (1), qui visait justement la Porte de pierre ; la palissade garde D892).

Valeur par défaut codée : cvar `hol.Gate.StoneAllies` (1 = A, 0 = B ; `Script\Buildings\HOLWallLineRules.as`, `HOLWallLine::GatePassesUnitOfTeam`) ; C = la même règle pour `PalisadeGate`, une ligne. ATTENTION : le branchement de cette règle au passage réel des unités (navigation / collision) est du C++ (comme pour la Porte de palissade, prio:16 de Fortifications.md) et n'est PAS fait : seule la règle script et son test existent.

Reponse: A (propriétaire et coéquipiers ; la Porte de palissade reste au propriétaire seul ; défaut déjà codé hol.Gate.StoneAllies 1 ; passage réel C++ dans prio:241 ; D1055) (2026-12-13, utilisateur, session principale).
