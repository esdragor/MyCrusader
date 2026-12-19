# [À ESSAYER] E-sites_gesture : prendre un site sacré avec tes 2 Moines (Ctrl+A puis clic droit) et voir l'anneau du site passer du gris sombre à ta couleur

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 2 PNG ouverts et vus par l'agent ; rien joué à la souris par un humain)
GESTE: réel      (le clic droit passe par les gestionnaires d'entrée : hol.Select.RightClickGround ; la sélection Ctrl+A est faite par hol.Select.Army, commande interne : toi tu fais vraiment Ctrl+A)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: glorfindel-v2-1115, glorfindel-v3-1235

Pré-vol (2026-12-19 12:32, agent GLORFINDEL-1235, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, main 71d5d0d72) : `preflight.ps1 sites_gesture -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` PASS (40 s, 2 PNG, 1 note, 0 attente morte), rejoué sur le binaire du 12:11 ; le FAIL preflight de GLORFINDEL-1115 n'est pas reproduit (premier pré-vol 11:44 de GLORFINDEL-1145 : PASS aussi).
session_gate -Phase Essay -Root <worktree> -Essay sites_gesture (12:35, GLORFINDEL-1235) : 4 PASS (worktree propre, binaire du 12:11 >= dernier commit de code 12:08, commande exacte, tips de glorfindel-v2-1115 et glorfindel-v3-1235 dans le worktree) et 1 FAIL « 4 fichiers de code diffèrent de main » (HOLPlayerController.cpp, HOLSelectionMarkers.cpp/.h, HOLSiteRingTests.cpp = l'anneau lui-même, absent de main) : ce FAIL tombe tant que la branche n'est pas fusionnée dans main (main n'a que 2 commits de docs d'avance, aucun code ; la fusion de l'anneau est le travail de l'intégrateur, un agent ne fusionne pas dans main). La commande ci-dessous n'est à donner qu'APRÈS : fusion de glorfindel-v3-1235 dans main, Tools\build.ps1 -LiveCoding=0 -Wait, puis ce même gate en PASS (session principale).
PNG OUVERTS et vus :
- sites_gesture_avant : 2 Moines bleus au centre ; 2 anneaux fins gris sombre (le site du haut à droite, derrière un bosquet, et celui du bas, en bas de l'image) ; personne ne les tient ; le journal dit « Site rings: 2 ... owner -1 ».
- sites_gesture_apres : les 2 Moines sélectionnés (cadre, panneau « Moine Lumin. (2) ») au bord du site du haut à droite, dont l'anneau est BLEU (couleur du joueur) ; l'anneau du site du bas reste gris sombre ; le journal dit « Site 0: slot 0 takes it from slot -1 » puis « #0 ... owner 0 ».
Même anneau vu sur sites_win (preflight PASS 112 s, 5 PNG ouverts et vus : sites_count, sites_frozen, sites_announce60, sites_announce10, sites_won) : anneaux bleus sur les 2 sites tenus (un Moine sur le gauche, le bosquet sur le droit), arc bleu épais sous le bosquet au gel, anneau gauche encore visible assombri derrière la fenêtre « Victoire ».
NON VÉRIFIÉ : l'anneau sous le brouillard (les sites vus sont figés), sur un terrain en pente (hauteur lue par trace, comme les relais), la couleur d'un site tenu par un autre joueur en réseau, l'épaisseur et le gris « à l'œil » (anneau fin, pas de ligne Placeholders.txt) ; le son ; aucun humain n'a joué le geste.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel\Tools\Scenarios\play.ps1 sites_gesture -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...` (par exemple l'épaisseur ou le gris de l'anneau).
