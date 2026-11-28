# [À RÉPONDRE] Défi du Chevalier : la case 4 est la touche Q, pas T

Contexte : D923 (Q-chevalier-defi-bouton, réponse « case T (cell 4) ») : la grille des ordres n'a que 12 touches AZERTY, `A Z E R / Q S D F / W X C V`
(`make_game_input.py` GRID_KEYS, `HOLGameScreen.cpp:224` GridKeys). La cell 4 est donc la touche **Q** (1re de la 2e rangée), il n'existe aucune
touche T dans la grille. Le bouton marche de bout en bout sur la cell 4 (scénario `knight_defi`, `hol.UI.Key Q` : case « Défi », journal
« Grid: knight challenge », « RpcUnitAbility: Knight challenge cast by the Knight ») ; seul le nom de la touche écrit dans le GDD / les commentaires (« T ») est faux.

Question : quelle touche pour le Défi du Chevalier ?
- A. Garder la cell 4 = Q (aucun changement de code ; corriger « T » en « Q » dans D923 et les commentaires de `HOLCommandGrid.h` / `HOLCommandGridRules.as`).
- B. Une vraie touche T : il faut une 13e case (4e rangée ou 5e colonne) : `NumGridCells` 12 -> 13, `IA_Grid_12`, `make_game_input.py`, regénération de l'asset d'entrée,
  mise en page du panneau (lot C++) ; le clavier de la grille n'est plus un 3 x 4 régulier.
- C. Autre touche / autre case (E comme la Rage, R comme le Sceau : conflit en sélection mixte, voir Q-chevalier-defi-bouton).
- Autre : ta touche.
Recommandation : A (coût nul, même emplacement que prévu, la case existe déjà et se voit).
Valeur par défaut codée : cell 4 = Q derrière `HOLCommandGridRules::GetKnightChallengeCell()` (une ligne à changer), scénario `knight_defi` avec `hol.UI.Key Q`.
Reponse: A (2026-11-28 ; reporté en précision de D923 du GDD)
