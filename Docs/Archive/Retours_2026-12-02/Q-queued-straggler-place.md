# [RÉPONDU 2026-12-02, D1030] Un traînard mis en file s'arrête-t-il au fond de la formation, loin du clic ?

Contexte (GLORFINDEL-2210, scénario wall_fine_block_slots, journal vu 2026-12-01 22:21) : le Paysan #14, à 1822 cm du bloc, est un traînard « queued behind it » ; la marche en bloc (ReserveRearSlots) lui donne la dernière rangée, place (-16663, -1259), au lieu de sa place d'ordre (-16903, -916) : il s'arrête à 438 cm du clic (-17100, -1200) et attend. C'est le comportement décrit dans HOLUnitOrderProcessor.h:215 ; aucun défaut prouvé, la question est le choix de jeu.

Options :
- A. Garder : un traînard prend la dernière rangée de la formation (défaut, rien à changer).
- B. Un traînard mis en file qui a fini sa file continue vers sa place d'ordre (Order.Slot) quand la rangée est libre.
- C. Le traînard prend la place la plus proche du clic parmi les places libres de la formation.
- Autre : à préciser.

Conséquences visibles : A = un ouvrier lent s'arrête derrière les autres, parfois à 4 à 5 m du clic ; B/C = il se rapproche du clic mais peut croiser le bloc.

Recommandation : A tant qu'aucun essai ne montre une gêne (un mur ou un chantier devant la rangée du fond).

Valeur par défaut : A (comportement actuel, aucun réglage ajouté).

Réponse (2026-12-02 00:02, conversation) : « A » = **A, garder** (D1030).
