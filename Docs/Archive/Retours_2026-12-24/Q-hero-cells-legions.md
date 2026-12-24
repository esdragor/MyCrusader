# [RÉPONDU 2026-12-24] Q-hero-cells-legions : les ordres Q / S / V d'un heros disparaissent de la grille des qu'il a une case propre

Contexte : le preflight de hero_cells_legions attendait `HUD cells: Q: Attaque; S: Arret; F: Patrouille; V: Tenir`, il lit `HUD cells: C: Moisson`. Cause lue dans le code (ARWEN-1925) : `UHOLGameScreen::RefreshGrid` (Source/HeroesOfLibertyUI/HUD/HOLGameScreen.cpp:1076) ne demande les ordres (`GetOrderCommands`, Script/Player/HOLCommandGridRules.as GetOrder : Q attaque-deplacement, S arret, F patrouille, V tenir) que si `!bGridShown` ; un heros qui a au moins une case de grille (Seigneur Damne : C Moisson ; Paladin : A, Z, E) cache donc le panneau d'ordres. Les pins etaient perimes pour les deux cas ; ils sont corriges (scenarios), le comportement n'est PAS change.

Question : le heros selectionne doit-il garder ses ordres Q / S / F / V visibles a cote de ses cases propres ?

- A (defaut, comportement actuel) : non, la grille de capacites remplace les ordres ; les touches de l'ordre restent actives au clavier si elles le sont deja. Rien a changer.
- B : oui, les ordres restent sur leurs cases (Q, S, F, V) et les capacites du heros prennent leurs propres cases (A, Z, E, C) : une seule grille fusionnee, la case d'ordre ne cede que si la case est prise. Consequence visible : le heros peut etre arrete / mis en garde a la souris, comme un soldat. Coute du C++ (RefreshGrid) : a planifier dans un lot C++.
- C : oui seulement pour S (Arret) et V (Tenir), pas Q ni F (le heros ne patrouille pas).
- Autre : a preciser.

Recommandation : B (un heros est une unite de combat ; l'utilisateur doit pouvoir lui donner Arret / Tenir au clic, comme AoE4).
Valeur par defaut codee : A (aucun reglage a poser, c'est le code actuel ; un cvar `hol.HUD.HeroKeepsOrders` serait a ajouter au lot C++ si B ou C est choisi).

Statut : REPONDU B le 2026-12-24 (REPONSES-1020). Agent : ARWEN-1925.
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : B (Recommandé) : grille fusionnée, les ordres Q / S / F / V restent sur leurs cases, les capacités du héros prennent A / Z / E / C ; C++ `RefreshGrid` (`HOLGameScreen.cpp`) dans un lot C++. Décision D1125 (`Docs\GDD\Systemes\15_Interface\GrilleDeCommandes.md`), tâche prio:9 (travail). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
