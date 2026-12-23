# [À ESSAYER] E-great_harvest_cell : le Seigneur damné a une case C "Moisson" prête, la touche C la lance et la case se grise avec sa recharge (120 s qui descendent)

STATUT : VU À L'ÉCRAN
GESTE: interne      (le Seigneur damné est sélectionné par commande hol.Select.Type ; la touche C est une vraie touche injectée par hol.UI.Key)
SON: non entendu   (lancé avec -nosound)
branches: aucune   (main e8e0ee852 = integ-v6-1235)

Pré-vol (2026-12-23 13:00, agent RECETTE-1300, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, main e8e0ee852) : `preflight.ps1 great_harvest_cell -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` PASS (28 s, 3 PNG ; il était FAIL à l'intégration 11:39, grisage de la cellule C au niveau 6 : corrigé dans main). Un seul WARN : pas d'audit Sanity.
PNG OUVERTS et vus :
- great_harvest_cell_ready : panneau "Seigneur damné" (niveau 6, 630/630) en bas à gauche, grille en bas à droite : seule la case C "Moisson" est allumée (non grisée, sans secondes). ATTENTION : le Seigneur damné lui-même (silhouette) n'est PAS dans le cadre (3 rochers gris seulement au centre) : on voit la sélection au panneau, pas sur la carte.
- great_harvest_cell_recharge : après la touche C : case C grisée, "Moisson 120 s" dessous.
- great_harvest_cell_recharge5s : 5 s plus tard : "Moisson 115 s" (le compte a baissé de 5).
À regarder : la case C n'a pas d'icône (libellé seul) ; le panneau de messages en haut à droite dit "Paladin-Commandant : niveau 6" alors que le héros du joueur est le Seigneur damné (bug vu, ligne en file).
NON VÉRIFIÉ : l'effet de la Moisson sur la carte (récolte, ressources reçues), le niveau de déblocage 10 par défaut (le scénario le met à 6 par le cvar hol.DamnedLord.GreatHarvestUnlockLevel).

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 great_harvest_cell -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Réponse :
