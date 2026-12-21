# [À ESSAYER] E-hero_cells_legions : touche F4 puis regarder la grille du Seigneur damné : ni A (Serrez les rangs) ni Z (Étendard) ; le Paladin (hero_cells_dawn) a les deux

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, le PNG ouvert et vu par l'agent RECETTE-1150 sur main 1c9f6c563 ; rien joué au clavier par un humain)
GESTE: réel      (vraie touche F4 : hol.UI.Key F4 envoie un événement Slate, journal « Key pressed: F4 » x2 ; le scénario ne fait PAS de clic droit, la grille se lit juste après F4)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (glorfindel-v4-1910 est ancêtre de main 1c9f6c563, vérifié par git merge-base --is-ancestor le 2026-12-21)

Pré-vol (2026-12-21 11:52, agent RECETTE-1150, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, HEAD détaché sur main 1c9f6c563) : `preflight.ps1 hero_cells_legions -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (31 s, 1 PNG), binaire à jour (Get-StaleBinaryProblem vide à 11:45). Sortie : Docs\Rapports\0-PREFLIGHT-RECETTE-1150-hero_cells_legions.txt. Journal : « HUD selection name: Seigneur damné » et « HUD cells: Q: Attaque; S: Arrêt; F: Patrouille; V: Tenir ».
PNG OUVERTS et vus :
- hero_cells_legions : le Seigneur damné est sélectionné (anneau blanc sur une petite silhouette grise sous le Forum, 3 Lanciers bleus à côté) ; bloc héros en haut à gauche « Niveau 1, PV 450 / 450 » ; panneau « Seigneur damné, Points de vie 450 / 450, Niveau 1, Vivant, Sceaux : aucun, Clés : aucune » ; grille à droite : seulement Q Attaque, S Arrêt, F Patrouille, V Tenir ; cases A et Z (et E, R, D, W, X, C) vides.
NON VÉRIFIÉ : un clic droit après F4 (l'énoncé de la recette le demandait, le scénario n'en contient pas : aucune commande de mouvement du héros vue) ; le jumeau hero_cells_dawn (Paladin, A et Z présentes) non rejoué ici ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. Appuie sur F4 : le Seigneur damné est sélectionné (panneau « Seigneur damné », bloc héros « Niveau 1 »).
2. Regarde la grille à droite : seulement Attaque (Q), Arrêt (S), Patrouille (F), Tenir (V).
3. Les cases A (Serrez les rangs) et Z (Étendard) sont absentes : elles appartiennent au Paladin seul.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 hero_cells_legions -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.

Reponse: OK (utilisateur, 2026-12-21 16:17, REPONSES-1620)
