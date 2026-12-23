# [À ESSAYER] E-volcano_bait : une seule unité (un appât, Cavalier léger gris) part de l'IA vers le tracé de la coulée du volcan, les Hommes d'armes restent à l'écart, et l'appât est rappelé à 15 s

STATUT : VU À L'ÉCRAN
GESTE: interne      (commandes hol.* du scénario : coup d'oeil sur le comportement de l'IA ; rien à jouer)
SON: non entendu   (lancé avec -nosound)
branches: aucune   (main e8e0ee852 = integ-v6-1235, appât unique du volcan dedans)

Pré-vol (2026-12-23 13:05, agent RECETTE-1300, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, main e8e0ee852) : `preflight.ps1 volcano_bait -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` PASS (87 s, 5 PNG).
PNG OUVERTS et vus :
- volcano_bait_before : 6 Hommes d'armes rouges et un mannequin gris (le Cavalier léger) groupés devant le Forum de l'IA, 3 rochers gris en dessous ; pas de ligne Volcan au HUD.
- volcano_bait_sent : "Volcan : éruption dans 0:28" en haut à gauche ; le mannequin gris encore au milieu des rouges.
- volcano_bait_walk : "éruption dans 0:25" ; le mannequin gris seul, en marche vers le sud, loin du groupe.
- volcano_bait_recalled : "éruption dans 0:15" ; le mannequin gris juste au-dessus d'une bande orange continue (le tracé de la coulée).
- volcano_bait_trace : "éruption dans 0:15" ; la bande orange continue et droite, le mannequin gris s'en écarte (rappelé).
À regarder : une seule unité sort ; aucun Homme d'armes ne la suit ; le mannequin est le Cavalier léger sans modèle (forme d'attente).
NON VÉRIFIÉ : la partie complète sans le scénario (appât décidé par l'IA seule : voir E-volcano_natural), la coulée elle-même (le scénario s'arrête à 15 s).

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 volcano_bait -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 1 min 30. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Réponse :
