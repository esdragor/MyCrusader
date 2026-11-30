# [RÉPONDU 2026-11-30] Nécropole des Légions : valeurs du bâtiment (REPONSES-1200, 2026-11-30)

Contexte : réponse C de `Q-necrotower-0953c` (D949) : la Tour des nécromanciens se recherche à la **Nécropole**, un bâtiment à créer. Le coût et la durée de la RECHERCHE de la Tour restent 200 nourriture, 200 or, 45 s. Il manque les valeurs de la ligne `Necropolis` de `Tools/Data/BuildingTypes.csv` (aucune ligne n'existe aujourd'hui : vérifié, `grep Necropol Tools/Data/*.csv` vide). L'agent n'invente aucun nombre.

Ce que le GDD fixe déjà : D338 (2026-10-20) : un bâtiment propre à chaque faction pour les lanceurs de sorts, ici la *Nécropole* (Nécromancien), palier 1, nom provisoire ; D682 : la Nécropole est un vrai bâtiment, constructible en plusieurs exemplaires, effet actif tant qu'un exemplaire tient, sans cumul ; GDD l.1259 : marque visible de la Tour = une flamme violette au sommet de la Nécropole (D336). Aujourd'hui aucun bâtiment ne produit le Nécromancien (aucune ligne `Produces` de `BuildingTypes.csv` ne le cite).

Bâtiments existants des Légions (`BuildingTypes.csv`, pour comparer) : Autel de sang 800 x 800, 900 PV, 100 bois + 100 or, 25 s, case 10, âge 1, produit Guerrier damné et Lancier ; Fosse des damnés 1200 x 1200, 1500 PV, 150 bois + 100 pierre, 30 s, case 9, âge 1 ; Caserne 1200 x 1200, 1500 PV, 150 bois, 20 s, case 4. Nécromancien : 90 nourriture + 60 or (`UnitTypes.csv` ligne 23).

## Q1. Ligne `Necropolis` (bâtiment, produit le Nécromancien et héberge la recherche de la Tour)

- **A (recommandée)** : taille de la Fosse des damnés, moins chère en pierre : empreinte 1200 x 1200, 1500 PV, 150 bois + 100 or, 30 s, `Produces` = Necromancer, âge 1 (palier 1, D338), faction Legions, catégorie Military, case 11 (à vérifier : la case 11 est celle de la Chapelle de campagne de l'Aube ; la grille se filtre par faction, non prouvé ici). Raison : un bâtiment de lanceurs de sorts qui tient comme un bâtiment de production, plus coûteux que l'Autel parce qu'il héberge la recherche de palier 2.
- **B** : comme l'Autel de sang : 800 x 800, 900 PV, 100 bois + 100 or, 25 s (petit et fragile, facile à raser : la recherche de la Tour devient risquée).
- **C** : Autre (à préciser : PV, coût, durée, case de la grille).

Conséquence en jeu : la Nécropole devient constructible et produit le Nécromancien (aujourd'hui introuvable en partie) ; la recherche de la Tour y apparaît (grisée « Bientôt » tant que l'effet C++ n'est pas codé).

## Q2. Quand la Nécropole devient-elle constructible ?

- **A (recommandée)** : dès le palier 1 (D338), plusieurs exemplaires (D682) ; la Tour (palier 2) se recherche dans n'importe quel exemplaire debout.
- **B** : seulement après le choix d'une spécialisation de palier 1 (lecture de D682 qui range la Nécropole parmi les choix exclusifs des Légions ; D338 et D682 ne disent pas la même chose, doute à trancher).
- **C** : Autre.

Conséquence en jeu : A ouvre le Nécromancien à tout joueur Légions dès le palier 1 ; B le lie au choix d'Autel ou de Fosses de labeur.

Recommandation : A et A.
Valeur par défaut codée : aucune (la ligne n'existe pas ; la branche `raise-0953` met la Tour à la Caserne et n'est pas à fusionner telle quelle, D949).
Reponse: Q1 A (valeurs de la fiche ; case 11 à vérifier, c'est celle de la Chapelle de campagne de l'Aube) ; Q2 A (dès le palier 1, plusieurs exemplaires, la Tour au palier 2 dans n'importe quel exemplaire debout) (2026-11-30 vers 13:00 ; D957, qui lève la divergence D338 / D682).
