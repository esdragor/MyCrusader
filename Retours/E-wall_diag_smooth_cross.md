# [LOGIQUE SEULEMENT] E-wall_diag_smooth_cross : un Paysan de l'IA ne traverse pas une ligne de palissade a 45 degres (pieces fines de 1 m tournees, SmoothDiagonal 1)

STATUT : LOGIQUE SEULEMENT   (ARWEN-0953a, 2026-11-30 10:2x ; preflight FAIL sur la version au geste reel, version main 48ce788 non rejouee ici ; jamais donne a l'utilisateur)
GESTE: interne      (la ligne est posee par hol.Wall.PlaceLine et le Paysan de l'IA par hol.Units.Move ; l'acteur de la mesure est l'IA)
branches: main

## Ce qui a ete essaye au geste reel (3 passes de preflight depuis le worktree Arwen, branche essais-0953, commits 13a495c, 124856c, 673f415 = retour a la version main)
- Geste reel OBTENU pour la ligne : hol.Select.ClickUnit, VRAIES touches A puis D (Palissade), vrai glisser hol.Mouse.Drag en fractions du viewport : journal `Mouse drag ... pressed at 384,330 on SViewport`, `Drag end`, `WALLDIAG pose yaw 45 for 12 pieces` ; le PNG `wall_diag_smooth_cross_line` a ete OUVERT : une file continue de 12 pieces tournees a 45 degres, sans fente visible, le Paysan a son extremite.
- Pieges trouves : (1) un glisser qui part en bas (y 0.774) tombe sur un bouton du panneau de commandes (`pressed ... on SCommonButton`) : rien ne se pose ; (2) un glisser qui finit pres du bord haut (y 0.10) fait defiler la camera (defilement au bord) : le sol d'arrivee change d'un lancement a l'autre (-3235, -4833, -10519 en y) ; (3) en restant dans la zone sure (y 0.60 -> 0.28) la ligne ne tient que 12 m a l'ecran, contre 30 m pour la mesure.
- Pourquoi ca reste LOGIQUE SEULEMENT : avec 12 m la mesure `WALLFINE diagonal crossed=` donne 1 (Paysan en (-13498, -3317)) parce qu'il CONTOURNE le bout de la ligne en 3 s, pas par une fente : faux positif. La mesure valide demande la ligne de 30 m (hol.Wall.PlaceLine) ; le scenario de main est donc laisse tel quel. Le PNG `wall_diag_smooth_cross_after` n'a pas ete pris (arret sur le timeout du crossed=0).
- Piste pour un vrai geste : deux glissers bout a bout (ou un glisser apres un hol.Camera.Zoom plus large) pour couvrir 30 m, depart de la ligne calibre sur x - y = -9500, et un reglage ou une cvar qui coupe le defilement au bord pour les scenarios.

Lancer UNE commande : (aucune : pas d'essai a donner ; pour le rejeu logique) powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\preflight.ps1 wall_diag_smooth_cross -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen

Aucune reponse de l'utilisateur (sans objet, verifie CLOTURE-1555 2026-12-08)
