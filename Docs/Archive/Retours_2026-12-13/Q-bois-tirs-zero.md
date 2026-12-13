# [À RÉPONDRE] Le bois prend-il aussi 0 dégât des tirs (D692) ?

Contexte : la réponse du 2026-12-11 dit que les murs et tours de PIERRE ne subissent plus aucun dégât des flèches (prio:1 de Fortifications, plancher de 1 PV retiré, HOLConstructionRules.cpp:431-435). Elle ne dit rien du bois (Palissade, Porte de bois, Tour de guet), qui ne subit aujourd'hui que mêlée réduite + siège, plus au moins 1 PV par flèche.

Options :
- A : pierre seule à 0 dégât des tirs ; le bois garde le plancher de 1 PV par flèche (une armée d'archers use lentement une palissade).
- B : pierre ET bois à 0 dégât des tirs (seuls mêlée, siège et feu abîment le bois ; une palissade ne se détruit plus à l'arc).
- Autre : à préciser.

Recommandation : A (c'est ce qui a été répondu ; B retire au joueur la capacité d'abîmer le bois à l'arc, règle 3h de brief_commun.md).

Valeur par défaut codée : A, pierre seule, comme répondu ; le bois reste derrière le plancher de 1 PV (une ligne de donnée ou un cvar à changer pour B).

Reponse: A (pierre seule à 0 dégât des tirs ; le bois garde le plancher de 1 PV par flèche ; défaut déjà codé ; D1053, Fortifications.md prio:1) (2026-12-13, utilisateur, session principale).
