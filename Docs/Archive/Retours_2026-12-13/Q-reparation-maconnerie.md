# [À RÉPONDRE] Réparation par les Paysans : que veut dire « préalable de Maçonnerie » ?

Contexte : la règle de réparation (`Script/Buildings/HOLRepairRules.as`, hol.Repair.*) est codée, mais le GDD parle d'un « préalable de Maçonnerie » sans dire si c'est une porte (pas de réparation avant la tech) ou le contraire (D694 : la réparation SERT à Maçonnerie / Pierres de l'Aube / Veille des saints). Aucune porte de tech n'est codée aujourd'hui.

Options
- A. Réparation toujours permise dès que le Paysan est à portée ; la Maçonnerie ne fait que l'améliorer (vitesse, coût moindre). Aucune porte.
- B. Maçonnerie = porte : pas de réparation tant que la tech n'est pas recherchée.
- C. La réparation est le prérequis de Maçonnerie (le joueur doit avoir réparé N fois / N PV avant de débloquer la tech).
- Autre : à préciser.

Conséquences visibles
- A : un joueur qui n'a pas la tech peut déjà réparer ses palissades dès le début.
- B : bâtiments abîmés non réparables en début de partie ; l'IA doit rechercher la tech avant d'envoyer des Paysans.
- C : la tech Maçonnerie reste verrouillée tant que le compteur de réparation n'est pas atteint.

Recommandation : A (le plus simple, aucune porte à tester, réversible).

Valeur par défaut codée : A. `CanRepair` ne regarde aucune tech ; pour passer à B il suffira d'ajouter la porte dans `HOLRepairRules::CanRepair` derrière un cvar (`hol.Repair.RequireMasonry`, une ligne).

Lot C++ de branchement (signalement seulement, non écrit ici) : (1) branche « bâtiment fini abîmé » au clic droit (`HOLPlayerController.cpp:1431`, aujourd'hui `NeedsBuilders()` = `!IsFinished() || IsForumDown()`, `HOLBuilding.cpp:375`) ; (2) soin partiel `AHOLBuilding::Repair(Points)` (aujourd'hui seulement `TakeDamagePoints` / `RestoreHealth`, `HOLBuilding.h:178-180`) exposé au script ; (3) pas de travail dans `HOLUnitOrderProcessor.cpp` appelant `HOLRepairRules::PointsRepaired` / `ResourceCost` ; (4) débit des ressources ; (5) scénario `repair_peasant`.

Reponse: A (réparation toujours permise, la Maçonnerie l'améliore ; tâche prio:82 de Fortifications.md, valeurs à proposer ; D1057) (2026-12-13, utilisateur, session principale).
