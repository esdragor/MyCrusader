# [À ESSAYER] E-sites_win : tenir les 2 sites sacrés avec tes Moines, voir le compte « Victoire sacrée », les annonces à 60 s et 10 s, puis la victoire

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 5 PNG ouverts et vus par l'agent GLORFINDEL-0805 sur main c2ed2d631 ; rien joué à la souris par un humain)
GESTE: interne      (le scénario place les Moines sur les 2 sites par commande hol.* : le geste de prise est essayé par sites_gesture ; ici on juge le compte, les annonces et la victoire)
SON: non entendu   (lancé sans son ; la cloche d'attente des annonces est provisoire)
branches: aucune      (main c2ed2d631 contient tout)

Pré-vol (2026-12-23 08:10, agent GLORFINDEL-0805, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, main c2ed2d631) : `preflight.ps1 sites_win -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` PASS (105 s, 5 PNG ; WARN seulement : pas de ligne « Sanity: »). Binaire du 02:59 plus récent que le dernier commit de code (02:39). Sortie : Docs\Rapports\GLORFINDEL-0805-preflight-sites_win.txt.
PNG OUVERTS et vus :
- sites_count : « Victoire sacrée : Vous dans 1:04 » sous le panneau Triches ; 2 Moines bleus dans l'anneau de gauche ; les 2 anneaux (gauche, et droite autour du bosquet) sont BLEUS.
- sites_frozen : caméra sur le bosquet ; « Victoire sacrée : Vous dans 1:04 (en attente) » (le texte « en attente » prouve le gel) ; arc bleu épais du site visible sous le bosquet.
- sites_announce60 : « Victoire sacrée : Vous dans 0:59 » + une ligne « Sites sacrés : Vous gagne dans une minute » ; les 2 anneaux restent bleus.
- sites_announce10 : « Victoire sacrée : Vous dans 0:08 » + « Sites sacrés : Vous gagne dans 10 secondes » ; anneaux bleus.
- sites_won : « Victoire sacrée : Vous » à gauche, fenêtre « Victoire » (Continuer / Quitter vers le menu / Statistiques), IA marquée vaincue ; l'anneau bleu de gauche reste visible derrière, assombri.
NON VÉRIFIÉ : le son de la cloche d'annonce (provisoire, non entendu) ; l'adversaire réel dans la zone (seul sites_frozen le simule) ; la réponse réseau (un autre joueur) ; le geste de prise à la souris (voir E-sites_gesture) ; aucun humain n'a joué ce scénario.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. À gauche sous Triches : « Victoire sacrée : <ton nom> dans m:ss », l'horloge descend ; tes 2 anneaux sont bleus.
2. Un adversaire dans la zone : « (en attente) », l'horloge ne descend plus.
3. Sous 60 s puis 10 s : la ligne d'annonce s'ajoute sous le bandeau ; à zéro : la fenêtre « Victoire ».

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel\Tools\Scenarios\play.ps1 sites_win -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel`
Durée : environ 2 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse: OK (utilisateur, 2026-12-23 11:3x, REPONSES-1134 ; joue sur le worktree C:\Users\baudo\Documents\HeroesOfLiberty-Legolas, branche essais-2312 = main 07cb44620 (docs seuls depuis 71519eb76), binaire du 11:01, Get-StaleBinaryProblem vide ; pre-vol PASS d ESSAIS-2312 : Docs\Rapports\LEGOLAS-2312-preflight-sites_win.txt du worktree Legolas)
