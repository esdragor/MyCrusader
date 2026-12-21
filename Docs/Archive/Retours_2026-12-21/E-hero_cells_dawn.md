# [À ESSAYER] E-hero_cells_dawn : F4 sélectionne le Paladin ; sa grille montre la case A (Rangs, active) et la case Z (Bannière, grisée au niveau 1)

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, le PNG ouvert et vu par l'agent RECETTE-1155 sur main 1c9f6c563 ; rien joué à la souris par un humain)
GESTE: réel      (F4 = hol.UI.Key, touche passée par les gestionnaires d'entrée comme au clavier ; toi tu fais vraiment F4)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (scénario de GALADRIEL-1025, D1081 : déjà dans main)

Pré-vol (2026-12-21 12:02, agent RECETTE-1155, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, HEAD détaché sur main 1c9f6c563) : `preflight.ps1 hero_cells_dawn -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (25 s, 1 PNG ; HUD overlap OK ; WARN seulement : pas de ligne « Sanity: »), binaire à jour (Get-StaleBinaryProblem vide à 11:59). Les lignes pinnées du journal : « HUD selection name: Paladin-Commandant », « HUD cells: A: Rangs; Z: Bannière ».
PNG OUVERTS et vus :
- hero_cells_dawn : interface en français ; le Paladin-Commandant est sélectionné (cercle blanc), à côté de 3 soldats bleus devant le Forum ; en bas à gauche le bloc « Paladin-Commandant, Niveau 1, PV 450 / 450 » ; sa grille à droite : A « Rangs » (surlignée, active), Z « Bannière » grisée, les autres cases vides. Le panneau du scénario (« Scénario hero_cells_dawn en préparation... ») est en haut ; l'IA est « IA Normal 2 ».
NON VÉRIFIÉ : la note du scénario écrit « Serrez les rangs » et « Etendard » alors que les cases affichent « Rangs » et « Bannière » (libellés courts) ; que Z se dégrise au niveau 4 ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. Le scénario sélectionne le Paladin avec F4 (tu peux aussi appuyer sur F4).
2. La grille du Paladin en bas : A « Rangs » active, Z « Bannière » grisée.
3. Le bloc du héros en bas à gauche : Niveau 1, PV 450 / 450.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 hero_cells_dawn -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 1 min (le scénario dure 25 s). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`

Reponse: OK (utilisateur, 2026-12-21 16:17, REPONSES-1620)
