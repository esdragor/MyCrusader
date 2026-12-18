# [À RÉPONDRE] La Forge a cinq lignes de recherche pour quatre cases : où mettre « Poudre raffinée » ?

Agent : GALADRIEL-1330 (sujet : `Docs/GDD/Systemes/11_Technologies/Palier3.md`, D181). Test rouge VU : `Test_CGSWResearchRowFits` (13:38, 2856/2859 après les autres correctifs).

Contexte : la rangée de recherche de la grille est W X C V (4 cases, une par LIGNE de technologies). D181 met « Poudre raffinée » à la Forge, sans prérequis : la Forge a donc 5 lignes (Attaque mêlée, Attaque à distance, Armure infanterie, Armure cavalerie, Poudre raffinée) et la cinquième n'a aucune case (`GetCommand(Forge, 12)` est vide). Aujourd'hui la technologie est grisée (Implemented False), donc rien n'est perdu en partie ; ce sera visible dès que son effet existera.

Options :
- **A** : Poudre raffinée exige « Attaque à distance III » (`Requires=RangedAttackIII`) : elle devient le niveau suivant de la ligne à distance, donc 4 lignes, la case C / X de l'attaque à distance passe à Poudre raffinée après le III. En jeu : on ne peut avoir la poudre qu'après avoir fini l'attaque à distance ; aucun changement de grille.
- **B** : la grille gagne une cinquième case de recherche (rangée plus longue ou recherche sur deux rangées) ; en jeu : plus de place pour les futures lignes ; changement de disposition (Slate / grille, lot C++).
- **C** : Poudre raffinée change de bâtiment (Académie : 4 lignes + Fortifications qui exige Masonry, soit 5 lignes aussi : ne règle rien) ou de Forge vers l'Atelier de siège (3 lignes, place libre). En jeu : la poudre se cherche à l'Atelier de siège ; contredit D181.
- **Autre** : à préciser.

Recommandation : A (aucun changement de grille, cohérent avec le thème armes à poudre / tir).

Valeur par défaut codée (GALADRIEL-1445, 2026-12-13) : **A est codée comme valeur PROVISOIRE et réversible** (`Requires=RangedAttackIII` sur `RefinedPowder` dans `Tools/Data/Technologies.csv`, commit 33370e184 sur volcan-ia-1400 ; `Test_CGForgeLines` suit la ligne à distance jusqu'à la poudre) ; **la question reste OUVERTE**. Pour revenir en arrière : vider cette cellule (colonne Requires), `regen_tables.ps1`, retirer les 5 lignes ajoutées à `Test_CGForgeLines` (ce qui rend `Test_CGSWResearchRowFits` rouge de nouveau).

Reponse (utilisateur, 2026-12-18 11:5x) : A = Poudre raffinée après Attaque à distance III (Requires=RangedAttackIII) ; le provisoire codé (33370e184) devient définitif. Décision D1069 (Docs/GDD/Systemes/11_Technologies/Palier3.md).
