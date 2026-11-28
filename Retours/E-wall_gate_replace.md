# [À ESSAYER] E-wall_gate_replace : une Porte posée sur une palissade finie remplace la pièce de mur dessous (un passage), et le Bois reçoit le remboursement de 25 % du mur retiré (D921)

STATUT : LOGIQUE SEULEMENT   (geste interne : hol.Select.Grid ; l'effet est vu à l'écran, le geste non)
GESTE: interne
SON: non entendu
branches: gate-refund-credit-1126m3

Pré-vol (2026-11-27 19:07, agent ELROND-1127m7, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Elrond, scénario 4ca317e) : `play.ps1 wall_gate_replace -Hidden -TimeoutSec 240` VERT en 45 s (3 PNG, Sanity OK x3, le scénario va jusqu'à `quit`) ; `preflight.ps1` non lancé par l'agent (play seul). Journal : `Building removed with refund: slot 0, 25 % of W 5 = W 2` puis `RpcOrder: gate pose retires 1 palisade pieces for sender slot 0` ; Bois 20160 (avant) -> 20162 (pendant et après).
PNG OUVERTS et vus :
- wall_gate_replace_before : 8 murs pleins bleus alignés sur y=360, aucun trou, Bois 20160.
- wall_gate_replace_during : la 3e pièce est remplacée par le chantier gris de la Porte (cailloux et cube bleu), les autres murs entiers, Bois 20162.
- wall_gate_replace_after : identique à during (la porte reste en chantier), Bois 20162.
NON VÉRIFIÉ : le fantôme vert de la Porte pendant le glisser (la capture « during » est prise 40 images après le relâché : on voit le résultat, pas le fantôme) ; une seule pièce est retirée (le .look attend 2 à 3 cases) ; le prix de la Porte n'est pas vu déduit du Bois (+2 net seulement : à vérifier, coût peut-être prélevé plus tard ou nul en `hol.Build.Instant`) ; la Porte finie (non vue, chantier gris) ; geste = commandes `hol.*` (pas de vraie touche) ; aucun son (-nosound) ; capture hors écran.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Elrond\Tools\Scenarios\play.ps1 wall_gate_replace -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond -TimeoutSec 240`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse: BUG : cliquer une porte sur un mur détruit le mur (une ruine apparaît). Attendu : mur en fantôme -> le fantôme de mur est remplacé par le fantôme de porte ; mur construit -> le fantôme de porte se pose sur le mur, et dès que la construction commence le mur disparaît pour laisser place au chantier de la porte, puis à la porte (2026-11-28, joué par l'utilisateur ; reporté en D932 du GDD)
