# [À RÉPONDRE] Le Moine commun des Templiers garde-t-il le Sceau de lumière ? (FARAMIR-1110, PREP-2316 §6)

Contexte : D1011 donne l'Honneur et le Sceau au Moine Lumineux de l'Aube et « le Moine commun, sans ces bonus » aux Templiers ; mais `HOLCommandGrid::IsSealCasterType` (HOLCommandGrid.cpp:118, branche aube-1520) accepte encore `Monk` ET `LuminousMonk`.
Retirer le Sceau au Moine commun est un RETRAIT de capacité (brief_commun 3h) : non fait sur aube-1520.

- A : le Moine commun perd le Sceau (`IsSealCasterType` = LuminousMonk seul ; les tests `HOLMonkTests` à adapter, une ligne chacun).
- B : le Moine commun garde le Sceau jusqu'à nouvel ordre (comportement actuel).
- Autre : à préciser.

Conséquence visible : A, un Moine Templiers sélectionné n'affiche plus la case Sceau (R) ; B, rien ne change pour les Templiers.
Recommandation : A (suit la lettre de D1011).
Valeur par défaut codée : B (comportement actuel, `IsSealCasterType` inchangé) ; passer à A = une ligne à changer dans HOLCommandGrid.cpp:121.
Reponse: A (le Moine commun perd le Sceau ; utilisateur, 2026-12-03 ; D1038)
