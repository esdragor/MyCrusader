# [À RÉPONDRE] Fosse des damnés : file de recherche de 1 ou de 5 ? (Lames empoisonnées)

Contexte : la grille 11.1 (D283, T-Q6 = A) veut une file de recherche de 5 par bâtiment. `Tools/Data/BuildingTypes.csv` donne `MaxQueue = 1` à la Fosse des damnés (elle ne produit rien), donc *Lames empoisonnées* (palier 2, Légions) se cherche une à la fois. `Script/Tests/HOLTechnologyTable_Test.as` (ARWEN-2150) et `Tools/Tests/technology_table_test.py` (GLORFINDEL-2350b) attendent 1 pour ce seul bâtiment ; aucun design tranché par l'agent.

Options :
- A (défaut codé, Recommandé) : file de 1 pour la Fosse des damnés (état actuel de la donnée, les deux tests le disent).
- B : file de 5 comme tous les autres bâtiments de recherche (une ligne à changer : `MaxQueue` de `DamnedPit` dans `BuildingTypes.csv`, puis le test AS et `QUEUE_OF` du test Python).
- Autre : à préciser.

Conséquence visible : A = le joueur Légions ne met qu'une recherche à la fois en attente à la Fosse ; B = jusqu'à 5, comme à la Forge.

Recommandation : A (rien à changer, la Fosse n'a qu'une technologie aujourd'hui).
Reponse (utilisateur, 2026-12-23, REPONSES-1026, réponse globale « tout comme recommandé sauf 7, je recommande de commencer le travail de faire une icone pour chaque et d'avoir le nom et les explications dans le hover de la case et le 12 qui est B ») : A (recommandé). File de recherche de 1 pour la Fosse des damnés : état des données et des deux tests, rien à changer. Décision D1100 (Docs/GDD/Systemes/11_Technologies.md) ; aucune tâche (REPONSES-1026).
