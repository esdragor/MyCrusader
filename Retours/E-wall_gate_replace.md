# [À ESSAYER] E-wall_gate_replace : une Porte posée sur une palissade finie remplace la pièce de mur dessous (un passage), et le Bois reçoit le remboursement de 25 % du mur retiré (D921)

STATUT : LOGIQUE SEULEMENT   (geste interne : hol.Select.Grid ; l'effet est vu a l'ecran, le geste non ; rejoue le 2026-11-28 11:55 par ELROND-1128d sur le build D932, 8 PNG ouverts)
GESTE: interne
SON: non entendu
branches: aucune   (D932 : ac0f6f3 + 900a4f1 + 13823a7 sont dans main depuis integ-120 ; la suite 628ef4d, porte tracee en ligne, n'est PAS dans main : sa branche gate-refund-credit-1126m3 reste prete) 

Rejeu D932 (2026-11-28 11:55, agent ELROND-1128d, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Elrond, branche gate-refund-credit-1126m3 dont ac0f6f3 + 900a4f1) : play.ps1 wall_gate_replace -Hidden VERT en 44 s, wall_gate_replace_y -Hidden VERT en 47 s (Sanity OK x4, scenario jusqu'a quit). Journal : 'RpcOrder: gate pose over 1 palisade pieces, kept standing until the gate's first work' (la pose ne retire RIEN), puis 'Building removed with refund: 25 % of W 5 = W 2' et 'Gate construction started: retires 1 palisade pieces (gate cell -47,-3, along X false)' AU PREMIER TRAVAIL ; tests 2461/2461 (11:54). Un BUG vu au PNG du 1er rejeu 11:42 (porte posee EN TRAVERS du mur : a SubDivision 1 la porte couvre une case par axe, egalite = X) est corrige (rouge ac0f6f3, correctif 900a4f1, la porte suit les pieces voisines).
PNG OUVERTS et vus (rejeu 11:55, correctif 900a4f1) :
- wall_gate_replace_pose (3 images apres la pose) : les 8 murs de la palissade sont TOUS debout, la fondation de la porte (contour clair) est posee SUR le 4e mur, allongee le long de la palissade ; Bois 20150.
- wall_gate_replace_after : le 4e mur a disparu, remplace par le chantier bas de la porte (dalle grise, dessus bleu) dans le sens de la palissade, SANS ruine ni gravats, les 7 autres murs entiers ; Bois 20152 (credit D921 +2). wall_gate_replace_y (colonne le long de X du monde) : pose, puis la porte dans la colonne, yaw 0 ; Bois 20170, 20160, 20162. wall_gate_replace est le long de Y du monde : yaw 90.
- Avant le correctif 900a4f1 (rejeu 11:42) : la porte etait posee EN TRAVERS du mur (languette etroite perpendiculaire), voir le rejeu ci-dessus.
NON VERIFIE : le fantome vert de la Porte PENDANT le glisser (aucune capture bouton tenu) ; une seule piece retiree (sous-division 1 : une porte = une piece de 4 m, le .look ne dit plus 2 a 3 cases) ; mur en FANTOME (fondation non commencee) sous la porte et porte tracee en ligne (ServerPlaceWallLine retire encore a la pose, sans ruine) non rejoues ; la porte FINIE (le chantier est instantane puis la dalle basse) ; geste = commandes hol.* ; aucun son.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 wall_gate_replace -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir -TimeoutSec 240`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse: BUG : cliquer une porte sur un mur détruit le mur (une ruine apparaît). Attendu : mur en fantôme -> le fantôme de mur est remplacé par le fantôme de porte ; mur construit -> le fantôme de porte se pose sur le mur, et dès que la construction commence le mur disparaît pour laisser place au chantier de la porte, puis à la porte (2026-11-28, joué par l'utilisateur ; reporté en D932 du GDD)
