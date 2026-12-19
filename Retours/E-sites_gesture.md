# [À ESSAYER] E-sites_gesture : prendre un site sacré avec tes 2 Moines (Ctrl+A puis clic droit) et voir l'anneau du site passer du gris sombre à ta couleur

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 2 PNG ouverts et vus par l'agent ; rien joué à la souris par un humain)
GESTE: réel      (le clic droit passe par les gestionnaires d'entrée : hol.Select.RightClickGround ; la sélection Ctrl+A est faite par hol.Select.Army, commande interne : toi tu fais vraiment Ctrl+A)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: glorfindel-v2-1115

Pré-vol (2026-12-19 11:44, agent GLORFINDEL-1145, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, main 07403f250) : `preflight.ps1 sites_gesture -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` PASS (31 s, 2 PNG, 1 note, 0 attente morte).
session_gate -Phase Essay -Root <worktree> -Essay sites_gesture (11:55) : 3 PASS (commande exacte, tip de glorfindel-v2-1115 dans le worktree, binaire à jour) mais FAIL « 33 fichiers de code diffèrent de main » : le worktree a 30 commits de retard sur main, dont du C++ (HOLNewGameScreen, HOLFactionRulesReadLibrary). La commande ci-dessous n'est à donner qu'APRÈS : git merge main dans ce worktree, Tools\build.ps1 -LiveCoding=0 -Wait, puis ce même gate en PASS (session principale).
PNG OUVERTS et vus :
- sites_gesture_avant : 2 Moines bleus au centre ; 2 anneaux fins gris sombre (le site du haut à droite, derrière un bosquet, et celui du bas, en bas de l'image) ; personne ne les tient ; le journal dit « Site rings: 2 ... owner -1 ».
- sites_gesture_apres : les 2 Moines sélectionnés (cadre, panneau « Moine Lumin. (2) ») au bord du site du haut à droite, dont l'anneau est BLEU (couleur du joueur) ; l'anneau du site du bas reste gris sombre ; le journal dit « #0 ... owner 0 ».
Même anneau vu sur sites_win (5 PNG ouverts, preflight PASS 109 s) : bleu sur les 2 sites tenus.
NON VÉRIFIÉ : l'anneau sous le brouillard (les sites vus sont figés), sur un terrain en pente (hauteur lue par trace, comme les relais), la couleur d'un site tenu par un autre joueur en réseau, l'épaisseur et le gris « à l'œil » (anneau fin, pas de ligne Placeholders.txt) ; le son.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel\Tools\Scenarios\play.ps1 sites_gesture -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...` (par exemple l'épaisseur ou le gris de l'anneau).
