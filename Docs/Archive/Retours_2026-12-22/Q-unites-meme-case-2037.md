# [À RÉPONDRE] Une unité produite par plusieurs bâtiments : la même case partout ? (D1076, audit GLORFINDEL-2037)

Contexte : D1076 (réponse du 2026-12-18) dit « quand il existe une chose identique dans plusieurs bâtiments, il faut que ce soit toujours la même touche ». L'audit des commandes communes
(Patrouille F, Déployer D, Annuler un chantier V, Appel de croisade Q, Sortir tous F, Cloche W) est CONFORME : une seule case par commande. Mais trois UNITÉS sont produites par deux
bâtiments à des cases différentes (test rouge VU 20:44, `Test_GridSameUnitSameCellInEveryBuilding`, branche `sortir-tous-1940`) :

| Unité | Bâtiment 1 | Bâtiment 2 |
|---|---|---|
| Homme à la lance (Spearman) | Caserne case 0 (A) | Autel de sang case 1 (Z) |
| Guerrier damné (DamnedWarrior) | Caserne case 3 (R) | Autel de sang case 0 (A) |
| Moine lumineux (LuminousMonk) | Chapelle case 3 (R) | Chapelle de campagne case 0 (A) |

La case d'une unité est aujourd'hui sa position dans la liste `Produces` de `Tools\Data\BuildingTypes.csv` (liste dense, sans trou : impossible de mettre une unité seule en case 3).

## Question 1 : que faire de ces trois écarts ?
- **A.** Garder la table (aucun changement ; la règle D1076 ne vaut que pour les commandes, pas pour les unités). Conséquence : la touche d'une même unité change d'un bâtiment à l'autre.
- **B.** Ranger les listes pour que les unités communes aient la même position : Caserne = Homme à la lance, Guerrier damné, puis les autres ; Autel de sang = Homme à la lance, Guerrier damné ; Chapelle = Moine lumineux en tête (la Chapelle bouge aussi : Faramir y ajoute le Porte-gonfanon). Conséquence : les touches de la Caserne et de la Chapelle changent pour les joueurs qui les connaissent ; sans C++, tests de tables à mettre à jour.
- **C.** Une colonne « case » explicite par unité produite (une unité = une case dans tous les bâtiments, des trous permis). Conséquence : C++ (lecture de la table), lot C++ de la séance.
- **Autre.**

Recommandation : **C** à terme (une seule source de la case), **A** en attendant. Valeur par défaut codée : **A** (table inchangée ; le test les liste comme divergences connues et échoue pour toute NOUVELLE unité qui change de case, ou si l'une des trois s'aligne sans que la liste soit mise à jour).

## Question 2 : « Annuler » sur la même touche partout ?
Annuler un chantier est sur V (case 11) ; annuler une spécialisation en cours est sur la case de l'option elle-même (5, 6 ou 7 selon la faction). Deux « Annuler » à deux touches.
- **A.** Garder : la case de l'option en cours devient « Annuler » (comme les files d'AoE4), V reste l'annulation de chantier.
- **B.** Annuler spécialisation sur V aussi. Conséquence : V est la 4e technologie de la ligne du bas du Forum (W X C V) : le Forum ne pourrait plus avoir 4 lignes de technologies pendant une spécialisation.
- **Autre.**

Recommandation : **A**. Valeur par défaut codée : **A** (aucun changement).
Reponse (utilisateur, 2026-12-22, par l'interface de choix, REPONSES-2212) : Q1 = « A maintenant, C à terme (Recommandé) » ; Q2 = « A : garder (Recommandé) ». Q1 : table inchangée maintenant (le test `Test_GridSameUnitSameCellInEveryBuilding` garde les 3 divergences connues) ; à terme une colonne « case » explicite par unité produite dans `Tools\Data\BuildingTypes.csv`, lue par la table C++, dans un lot C++. Q2 : la case de l'option de spécialisation en cours devient « Annuler », V reste l'annulation de chantier (aucun changement). Décision D1092 (Docs/GDD/Factions/Templiers/Commanderies.md) ; tâche de l'option C : Commanderies.md prio:67 (REPONSES-2212).
