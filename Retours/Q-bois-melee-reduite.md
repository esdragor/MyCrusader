# [À RÉPONDRE] Bois (tour, palissade, porte) : de combien la mêlée est-elle réduite ?

Contexte : D692 dit « mur de pierre abîmé par le siège seul, bois = mêlée réduite + siège » sans donner de chiffre. Le lot de `templiers-1520` ajoute la colonne `MeleeDamagePercent` à `Tools\Data\BuildingTypes.csv` (100 = tout passe, 0 = siège seul).

Options
- A. 50 % : la mêlée et le héros font la moitié de leurs dégâts aux bâtiments en bois (siège et flèches inchangés).
- B. 25 % : le bois résiste presque comme la pierre, la mêlée ne sert qu'à finir.
- C. 75 % : le bois est à peine plus dur que les autres bâtiments.
- Autre : un chiffre à préciser (une colonne par type, donc un chiffre par bâtiment est possible).

Conséquences visibles
- A : une escouade de mêlée met deux fois plus longtemps à abattre une palissade ; le siège garde son rôle.
- B : les palissades tiennent longtemps face à la mêlée, la tour de bois devient un vrai obstacle sans siège.
- C : presque aucun changement perçu par rapport à aujourd'hui.

Recommandation : A (50 %, valeur neutre entre « réduite » et « pas de blocage »).

Valeur par défaut codée : A. Colonne `MeleeDamagePercent` de `Tools\Data\BuildingTypes.csv` : 50 pour TowerWood, Palisade, PalisadeGate (une ligne à changer, puis régénérer la table).

Reponse: A (MeleeDamagePercent 50 pour TowerWood, Palisade, PalisadeGate ; defaut deja code) (2026-12-11, utilisateur, interface de choix).
