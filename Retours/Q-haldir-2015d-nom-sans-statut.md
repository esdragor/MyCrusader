# [À RÉPONDRE] Q-haldir-2015d-nom-sans-statut : le nom d'une case SANS statut est-il borné à la case ?

Contexte : la règle de HALDIR-2015 (un nom qui passe sur plus de lignes que sa zone n'en garde prend une police plus petite) ne s'appliquait qu'aux cases AVEC statut (`HOLGridCell.cpp` RefreshNameZone : `NameZoneLines = bHasStatus ? ... : 0`). La case V de la Chapelle de campagne (grisée, SANS statut) débordait donc toujours en français (HALDIR-2015c, cause vue : `zoneLines=0`). Le test `GridCell.NameLinesFit` (`HOLGridCellStatusTests.cpp` « without a status the name is not reduced ») et le commentaire « Without a status the cell is as before: nothing bounded » disaient le contraire : décision de design, donc question.

Options :
- A. Borner aussi les cases sans statut (toute la place sous la bande de la touche, en lignes entières, police réduite jusqu'à 0,6 si le nom en demande plus). Conséquence en jeu : « Chapelle de campagne » (V) et « Tour de guet en bois » (F) tiennent dans leur case, en police un peu plus petite ; tous les noms de 3 lignes ou plus d'une case sans statut sont touchés (Sanctuaire de l'Aube, Porte de palissade...).
- B. Garder le comportement d'avant (pas de borne sans statut) et raccourcir les noms trop longs dans `HOLGameNames.cpp` / `Game.po` (« Chapelle de camp. »). Conséquence : cases à la même police partout, mais des noms abrégés dans 3 langues à tenir.
- C. Agrandir la case ou sa zone de nom pour tout le monde (changement de la grille entière, hors périmètre).
- Autre : à préciser.

Recommandation : A (c'est ce que VU à l'écran fieldchapel_cell fr : le nom tient en 2 lignes dans la case, plus aucune lettre coupée).

Valeur par défaut codée : A, derrière le cvar `hol.UI.GridCell.BoundNameWithoutStatus` (1 = borné, 0 = comme avant ; `HOLGridCell.cpp`, branche `haldir-335c-1240`, commits fdca9105a test rouge puis bfebed4a3 correctif). Test : `GridCell.NameWithoutStatus` (défaut 1, borne, police réduite ; cvar 0 = rien de borné) ; les tests de règle de statut (`StatusLine`, `StatusFit`, fin de `NameLinesFit`) fixent le cvar à 0 pour garder l'ancien comportement. Changer de réponse = une ligne (le défaut du cvar).

Agent : HALDIR-2015d.
