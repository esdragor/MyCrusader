# [À ESSAYER] E-forum_garrison : envoyer 3 Lanciers dans ton Forum par un clic droit, puis voir le Forum garni tirer 4 flèches sur 3 Lanciers ennemis

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 3 PNG ouverts et vus par l'agent RECETTE-1150 sur main 1c9f6c563 ; rien joué à la souris par un humain)
GESTE: réel      (le clic droit sur le Forum passe par les gestionnaires d'entrée : hol.Select.RightClickGround = HandleOrder puis HandleOrderCompleted, comme la souris ; la sélection des 3 Lanciers est faite par hol.Select.Army, commande interne : toi tu fais vraiment Ctrl+A puis le clic droit)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (le correctif des flèches 8caeef041 et clic-droit-1255 sont déjà dans main)

Pré-vol (2026-12-21 11:47, agent RECETTE-1150, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, HEAD détaché sur main 1c9f6c563) : `preflight.ps1 forum_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (81 s, 3 PNG, 3 notes, sanity audit OK ; WARN seulement : pas de ligne « HUD overlap: »), binaire à jour (Get-StaleBinaryProblem vide à 11:45). Sortie : Docs\Rapports\0-PREFLIGHT-RECETTE-1150-forum_garrison.txt.
PNG OUVERTS et vus :
- forum_garrison_before : le Forum occupe la moitié basse du cadre (caméra proche, pas « au milieu »), 3 Lanciers bleus sélectionnés (cercles blancs) juste au nord, dehors ; panneau « Lancier (3) » en bas à gauche.
- forum_garrison_after : le même Forum, plus aucun Lancier, plus de cercles ni de panneau « Lancier (3) » ; Population toujours 3 / 175 (ils sont dans la garnison).
- forum_garrison_during : 3 Lanciers rouges ennemis au bord nord du toit du Forum, plusieurs grosses flèches (hol.Arrow.Scale 3) alignées sur le toit et une petite flèche orange en vol au-dessus d'eux.
NON VÉRIFIÉ : le nombre exact de flèches (4) sur un seul cliché, la vitesse de dessin des flèches (« super lentes » le 2026-12-18, cause probable hol.Arrow.SlowMotion 4 du scénario) ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. AVANT : le Forum (grand bâtiment central) et tes 3 Lanciers bleus sélectionnés juste à côté, dehors.
2. Fais Ctrl+A puis clic droit sur le Forum : les 3 Lanciers entrent dans le Forum (ils disparaissent de l'écran, plus de panneau « Lancier (3) »).
3. APRÈS : 3 Lanciers rouges ennemis arrivent à environ 15 m ; le Forum garni tire 4 flèches (1 + une par Lancier garni), chacune sur sa ligne.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 forum_garrison -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 3 min au plus (le scénario dure environ 1 min). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`

Reponse: OK (utilisateur, 2026-12-21 16:17, REPONSES-1620)
