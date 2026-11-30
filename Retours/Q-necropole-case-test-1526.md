# [RÉPONDUE : A, fiche non archivée tant que le test n'est pas vert] Le test des cases de la grille accepte-t-il la Nécropole et la Chapelle de campagne sur la même case ?

Contexte (5 lignes) :
1. D957 a placé la Nécropole (Légions) en `BuildGridSlot=11, Age=0` (`Tools/Data/BuildingTypes.csv`), la seule case libre de la page I : c'est la case de la Chapelle de campagne (Aube, `FieldChapel`).
2. Côté joueur il n'y a pas de collision : la grille d'un siège ne liste que les types de sa faction (`HOLPlayerController.cpp:2450`, `HOLBuildingTypes.cpp:39-55`, test `HOLFactionRulesTests.cpp:277-289`).
3. Le test `HOLCommandGridSweeps_Test.Test_CGSWTableCellsUnique` balaie toutes les factions ensemble et voit la Nécropole « cachée derrière » la Chapelle (`Shadowed` = 2 au lieu de 1) : il reste ROUGE (HALDIR-DIAG-1526).
4. Le patch qui autorisait cette paire dans le test a été REFUSÉ par le classifieur : il n'est PAS appliqué (Edit de `Script/Tests/HOLCommandGridSweeps_Test.as`, branche integ-144).
5. Sans réponse, integ-144 ne peut pas être fusionnée (un test reste rouge) ; rien n'est appliqué sans ta réponse, pas même l'option par défaut.

Question : comment sortir ce test du rouge ?

- A (recommandée) : le test filtre par faction comme le jeu (il ne compare que les types d'une même faction) et garde les vraies collisions : une collision entre deux bâtiments d'une même faction échoue toujours. Les paires déjà tolérées (Citadelle / Fosse des damnés) deviennent inutiles, ce qui simplifie le test. Conséquence : le test colle à ce que voit le joueur, un petit refactor du test (script, sans C++).
- B : accepter cette paire dans le test (patch du rapport `Docs\Rapports\HALDIR-DIAG-1526.md` : une variable `bChapelPair` pour Nécropole / FieldChapel à la case 11 âge 0, `AssertEquals(2, Shadowed, ...)`). Conséquence : changement minimal, mais le test garde une liste de paires tolérées qui grandit à chaque faction.
- C : changer de case (D957 a fixé la case 11) : déplacer la Nécropole ou la Chapelle. Conséquence : aucune case libre sur la page I (cases 0 à 10 prises par les bâtiments communs), donc il faudrait la page II ou renoncer à l'ordre actuel ; ça rouvre D957 et des scénarios (`necropolis_build`).
- Autre.

Recommandation : A.

Valeur par défaut codée : AUCUNE. Le test reste rouge (`Test_CGSWTableCellsUnique`) tant que tu n'as pas répondu ; le patch B est décrit dans le rapport mais non appliqué.

Fichiers : `Docs\Rapports\HALDIR-DIAG-1526.md`, `C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Script\Tests\HOLCommandGridSweeps_Test.as` (branche integ-144, commits c9a1ddc et 3248568).

Reponse: A (le test filtre par faction comme le jeu) ET OUI pour la case V grisée sans la voie B. Citation de l'utilisateur, 2026-11-30 vers 15:51, REPONSES-1553 : « option A pour le test, et oui grise la case V ». Enregistré en D959 et D960 (GDD.md). Appliqué : integ-144 e369605 (Test_CGSWTableCellsUnique par faction, aucune paire tolérée, NON COMPILÉ, non lancé). Fiche NON archivée tant que le test n'est pas vert.
