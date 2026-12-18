# [À RÉPONDRE] Le Canon est-il une machine de l'Aube seule, ou commune aux factions à poudre ?

Agent : GALADRIEL-1330 (sujet : `Docs/GDD/Systemes/11_Technologies/Palier3.md`, palier 3, D180 / D715).

Contexte : la ligne `Cannon` de `Tools/Data/UnitTypes.csv` est `Faction Common`, MinTier 3. La branche `palier3-1410-siegeworkshop` (c28a4ecb8, non fusionnée) met `Trebuchet` et `Cannon` dans `Produces` de l'Atelier de siège. Le filtre de faction de l'Arquebusier (Faction Dawn) existe ; le Canon n'en a pas encore. Les Légions n'ont pas la poudre (D181 : « sans objet pour les Légions »).

Options :
- **A (défaut codé dans c28a4ecb8)** : le Canon est de l'Aube seule (Faction Dawn, comme l'Arquebusier). Les Légions et les autres factions n'ont que Bélier, Mangonneau, Trébuchet. En jeu : seul le camp de l'Aube voit le bouton Canon à l'Atelier de siège au palier 3.
- **B** : le Canon est commun à toutes les factions sauf les Légions (colonne Faction « Common », filtre « pas de poudre » pour les Légions). En jeu : Templiers, Feu, Dragon et Ombre le construisent aussi ; demande un filtre de faction par exclusion (lot C++, TYPES_A_EXPOSER).
- **C** : le Canon est commun à tous, Légions comprises (la poudre n'est alors que la recherche « Poudre raffinée »). En jeu : aucun filtre, mais contredit D181.
- **Autre** : à préciser.

Recommandation : A (cohérent avec l'Arquebusier, aucun filtre neuf, un seul changement de donnée).

Valeur par défaut codée : A, dans `c28a4ecb8` (ligne `Cannon` Faction Dawn ; non fusionnée tant que `HOLSiegeRules.cpp:19` `InPrototype` n'accepte pas Trébuchet / Canon, lot C++).

Reponse (utilisateur, 2026-12-18 11:5x) : B = « Toutes sauf Légions » (Canon Common + filtre de faction par exclusion des Légions, lot C++). PAS le défaut A. Décision D1068 (Docs/GDD/Systemes/11_Technologies/Palier3.md).
