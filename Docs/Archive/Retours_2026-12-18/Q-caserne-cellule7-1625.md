# [À RÉPONDRE] Q-caserne-cellule7-1625 : Porte-gonfanon des Templiers ou « Sortir tous » sur la case 7 de la Caserne ?

Contexte (INTEG-1500, 2026-12-18) : la branche `faramir-libre-1915` (ed6ba9eff, noyau fixe des Templiers : Chevalier du Temple et Porte-gonfanon, tâche prio:180) a été RETIRÉE de la fusion parce que le Porte-gonfanon, 8e type de la Caserne, tombe sur la case 7 (touche F) : c'est justement la case de « Sortir tous » (D1005 : case 3 (R) sur le Forum, case 7 (F) sur les autres bâtiments garnisonnables). Trois tests de grille échouent (`Test_CGTables`, `Test_Production_Tables`, `Test_GridUngarrisonAllCellOfAGarrisonedBuilding`) : ce n'est pas un test à mettre à jour, c'est un conflit de conception.

En jeu : un joueur Templiers (faction derrière le code de triche pour l'instant) ne pourrait pas avoir à la fois le Porte-gonfanon et le bouton « Sortir tous » sur la même case de sa Caserne.

Options :
- A (recommandée). Le Porte-gonfanon est produit par un autre bâtiment Templiers (la Chapelle, thème étendard / moral). La Caserne garde 7 types, « Sortir tous » reste en case 7 (F) : aucun test de grille de la Caserne à changer, D1005 intacte.
- B. Le Porte-gonfanon reste à la Caserne ; « Sortir tous » passe en case 8 (touche à choisir) sur la Caserne seulement. Une exception de plus à D1005.
- C. Le Porte-gonfanon reste à la Caserne ; « Sortir tous » passe en case 8 sur TOUS les bâtiments garnisonnables (règle uniforme, remplace la case 7 de D1005). Plus de tests à changer.
- D. Autre (à préciser).

Recommandation : A (plus petit changement, rien à défaire dans les tests de grille).

Valeur par défaut codée : aucune (la branche n'est pas dans main ; le Porte-gonfanon n'existe pas encore dans le jeu). Tant qu'il n'y a pas de réponse, la tâche « Faramir à refaire » prend A.

Fichiers : `Docs\Rapports\INTEG-1500.md` (rouge détaillé), `Docs\GDD\Factions\Templiers.md` (prio:180), `Docs\GDD\Factions\Templiers\Commanderies.md` (D1005).

Reponse (utilisateur, 2026-12-18 16:4x) : « il faut que sortir tous soit sur la meme touche partout qu'importe le batiment, quand il existe une chose identique dans plusieurs batiment, il faut que ce soit toujours la meme touche sinon porte-gonfanon a la chapelle ». Lecture : (1) REGLE GENERALE : une commande identique presente dans plusieurs batiments a toujours la meme touche / case ; « Sortir tous » sur la meme case partout, Forum compris (remplace l'exception Forum de D1005) ; (2) le Porte-gonfanon est produit par la Chapelle (option A), la Caserne garde 7 types. Decision D1076 (Docs/GDD/Factions/Templiers/Commanderies.md).
