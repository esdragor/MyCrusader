# [RÉPONDU 2026-11-30] Tour des nécromanciens : bâtiment de recherche, coût, durée (GALADRIEL-0953c)

Contexte : la Tour est une technologie de palier 2 des Légions (D682, GDD 13.3). La ligne `NecroTower` est dans `Tools/Data/Technologies.csv`
(grisée « Bientôt », `Implemented=False`, aucun effet codé) ; une technologie a besoin d'un bâtiment de recherche (D583) et d'un coût.

Q1 - Où se recherche la Tour, et à quel prix (défaut = A, une ligne à changer dans Technologies.csv puis regen_tables)
- A (défaut codé, recommandée) : Caserne (`Barracks`, toujours là, comme les Hallebardes trempées de l'Aube), 200 nourriture + 200 or, 45 s (comme la Bénédiction des armes, palier 2).
- B : Autel de sang (`BloodAltar`) ; mais le palier 1 est exclusif (Autel OU Fosses de labeur) : sans Autel, pas de Tour.
- C : Nécropole (bâtiment pas encore en données).
- Autre : à préciser.
Conséquences visibles : A = bouton dans la Caserne des Légions, grisé « Bientôt » tant que l'effet n'est pas codé ; B = Tour inaccessible à qui a pris les Fosses de labeur.

Recommandation : A. Rappel : choisir la Tour doit fermer la Fosse des damnés (D07, exclusif) : ce lien reste à brancher (C++, HOLSpecialization).

Reponse: C (Nécropole, bâtiment à créer), coût et durée gardés à 200 nourriture, 200 or, 45 s (2026-11-30 ; D949). La branche raise-0953, qui met la Tour à la Caserne, est à reprendre et n'est pas à fusionner telle quelle. Valeurs du bâtiment Nécropole : Retours\Q-necropole-valeurs-1200.md.
