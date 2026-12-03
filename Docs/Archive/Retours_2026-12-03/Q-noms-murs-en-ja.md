# [À RÉPONDRE] Q-noms-murs-en-ja : quels noms en anglais et en japonais pour la palissade, sa porte, la tour de guet en bois et le mur de pierre ?

Contexte : en `en` et `ja`, les cases de grille Palissade, Porte de palissade, Tour de guet en bois, Mur de pierre (et Écurie) restent en français : HOLGameNames.cpp:237-239 renvoie le `DisplayName` de la table (BuildingTypes.csv, texte sans clé) pour ces cinq types, aucune ligne `HOLGameNames,<type>` n'existe dans Game.po (GLORFINDEL-1121, suite de ARWEN-1055). Écurie a déjà ses noms dans `Tools/Localization/fill_po.py` (Stable / 厩舎) ; les quatre autres n'ont de nom anglais ni japonais nulle part dans le dépôt ni le GDD.

Options (noms en, ja) :
- A (recommandée) : Palisade / 木の柵 ; Palisade gate / 木の柵の門 ; Wooden watchtower / 木造の見張り塔 ; Stone wall / 石壁.
- B : Wooden wall / 木壁 ; Wooden gate / 木の門 ; Wooden tower / 木の塔 ; Stone wall / 石壁 (plus court, moins fidèle au français).
- C : noms de la grille AoE4 (Palisade Wall, Palisade Gate, Outpost, Stone Wall) ; ja au choix.
- Autre : tes propres noms.

Conséquences visibles : le texte de la case de grille, du bloc du bas et de l'infobulle de ces quatre bâtiments en `en` et `ja` ; rien en `fr`.

Valeur par défaut : aucune valeur n'est codée (les noms ne se devinent pas) : le nom français reste affiché dans les trois langues jusqu'à ta réponse. La correction elle-même est du C++ (un LOCTEXT par type dans HOLGameNames.cpp, dans le lot C++ de la séance) plus cinq lignes `HOLGameNames,<type>` dans `Tools/Localization/fill_po.py` puis les .po ; Écurie n'attend que le lot C++.
Reponse: A (Palisade / Palisade gate / Wooden watchtower / Stone wall ; ja : 木の柵 / 木の柵の門 / 木造の見張り塔 / 石壁 ; utilisateur, 2026-12-03 ; D1035)
