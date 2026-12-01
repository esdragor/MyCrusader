# [À ESSAYER] E-renforts_column : l'Aube appelle les Renforts depuis le panneau de faction et une colonne de lumiere doree se dresse 5 s au centre principal

STATUT : VU À L'ÉCRAN
GESTE: interne      (hol.Mouse.Click FactionBox1 clique la case par le chemin de la souris, mais le palier et l'Honneur viennent de hol.Cheat.Tier 2 / hol.Cheat.Honor 100)
SON: sans objet   (aucun son n'est joue par la colonne ; provisoire, Placeholders.txt L242)
branches: aube-cpp-0953, renforts-1035

Règle (L7-6) : un essai de GESTE ou de SON reste LOGIQUE SEULEMENT tant que la ligne dit `interne` ou `non entendu`.

Pré-vol (2026-11-30 10:51, agent FARAMIR-1035, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, branche renforts-1035 (7be0636) depuis aube-cpp-0953 (863ee5b)) : `preflight.ps1 renforts_column -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` PASS (46 s de jeu, 4 PNG).
PNG OUVERTS et vus :
- renforts_column_before : le centre principal vu de haut, aucun cylindre ; panneau de faction a 100 / 100, cases « Lumiere sacree : cout 25, pret » et « DawnReinforcements : cout 60, pret » (la case porte la CLE brute, pas un nom traduit)
- renforts_column_called : OBJET VU : un cylindre dore (fils jaune-or) se dresse au sol, centre en haut de l'image, il monte hors de l'ecran (haut du cylindre non visible a zoom 3) ; la jauge est a 40 / 100, la case dit « recharge 119 s »
- renforts_column_pulse : le meme cylindre, meme largeur a l'oeil (la pulsation de rayon ne se distingue pas sur une image) ; jauge 40 / 100, recharge 118 s
- renforts_column_after : plus de cylindre, Population 7 / 10 (3 + 4 Chevaliers), un cercle clair au sol autour du centre ; les Chevaliers sont sur le sol devant le batiment (un seul bleu en plus distinct ; les autres se confondent avec les Paysans)
NON VÉRIFIÉ : la pulsation (une image par seconde ne la prouve pas), la hauteur totale (zoom 3 coupe le haut), le rendu chez un client pur (la liste n'est pas repliquee : un client ne voit aucune colonne), le nom de la case (cle brute DawnReinforcements).

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 renforts_column -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
ARWEN-1455 (2026-11-30, consigne de l'utilisateur) : le pré-vol -Root Haldir de ARWEN-1415 sur cette fiche a été fait pendant que la principale changeait de branche dans Haldir : pré-vol sur Haldir pendant un changement de branche : NON COMPTÉ, à rejouer avec le feu vert écrit de la principale ; état = LOGIQUE SEULEMENT, aucun essai donné à l'utilisateur (aucun PNG ni rapport effacé).
Pre-vol ARWEN-1726 (2026-12-01 17:35) : NON JOUE. session_gate -Phase Essay -Root Arwen -Essay renforts_column = 2 FAIL : le -Root de la commande (Faramir) differe de celui du gate (Arwen) ; branche renforts-1035 ABSENTE du worktree (git merge renforts-1035 puis build.ps1). Rien rejoue, statut inchange, jamais compte pret.
