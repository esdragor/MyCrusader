# [À ESSAYER] E-forum_garrison : envoyer 3 Lanciers dans ton Forum par un clic droit, puis voir le Forum garni tirer 4 flèches sur 3 Lanciers ennemis

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 3 PNG ouverts et vus par l'agent RECETTE-1355 ; rien joué à la souris par un humain)
GESTE: réel      (le clic droit sur le Forum passe par les gestionnaires d'entrée : hol.Select.RightClickGround = HandleOrder puis HandleOrderCompleted, comme la souris ; la sélection des 3 Lanciers est faite par hol.Select.Army, commande interne : toi tu fais vraiment Ctrl+A puis le clic droit)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (le correctif des flèches 8caeef041 et clic-droit-1255 sont déjà dans main)

Pré-vol (2026-12-19 vers 14:00, agent RECETTE-1355, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, main b70eeebe5) : `preflight.ps1 forum_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` PASS (18 s, 3 PNG), binaire du 13:37 (Get-StaleBinaryProblem vide). Sortie : Docs\Rapports\0-PREFLIGHT-RECETTE-1355-forum_garrison.txt.
PNG OUVERTS et vus :
- forum_garrison_before : 3 Lanciers bleus sélectionnés (panneau « Lancier (3) ») près du Forum, encore dehors.
- forum_garrison_after : plus de Lanciers ni de panneau (entrés dans le Forum par le clic droit).
- forum_garrison_during : 4 flèches alignées sur le toit du Forum, 2 Lanciers rouges ennemis visibles au nord.
NON VÉRIFIÉ : la vitesse de dessin des flèches (déjà signalée « super lentes » par l'utilisateur le 2026-12-18 ; cause probable hol.Arrow.SlowMotion 4 posé par le scénario, réglage à demander, hors cette fiche) ; le son ; aucun humain n'a joué le geste ; le 3e Lancier ennemi (2 sur 3 visibles au cadrage).

CE QU'IL FAUT REGARDER (3 min au plus) :
1. AVANT : le Forum (grand bâtiment central) et tes 3 Lanciers bleus sélectionnés juste à côté, dehors.
2. Fais Ctrl+A puis clic droit sur le Forum : les 3 Lanciers entrent dans le Forum (ils disparaissent de l'écran, plus de panneau « Lancier (3) »).
3. APRÈS : 3 Lanciers rouges ennemis arrivent à environ 15 m ; le Forum garni tire 4 flèches (1 + une par Lancier garni), chacune sur sa ligne.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 forum_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 3 min au plus (le scénario dure environ 1 min). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`

Réponse:
