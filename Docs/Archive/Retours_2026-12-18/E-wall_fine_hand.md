# [LOGIQUE SEULEMENT] E-wall_fine_hand : une diagonale de palissade de 10 pieces de 1 m posee en un appel est FINIE de bout en bout par un seul Paysan (bug joueur 1128d : il s arretait apres la 1re piece)

STATUT : LOGIQUE SEULEMENT
GESTE: interne      (ligne posee par `hol.Wall.PlaceLine` : appel du chemin serveur du glisser, pas de souris ; Paysan selectionne par hol.Select.ClickUnit)
SON: sans objet
branches: aucune      (corrige dans main : 80e75ef, 7dfd46d et 48ce788 sont dans HEAD de walls-0953)

Pré-vol (2026-11-30 10:27, agent CELEBORN-0953b, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn, main 050f0cc) : `preflight.ps1 wall_fine_hand` PASS (31 s, 1 PNG ; WARN seulement : pas de HUD overlap, pas de Sanity). Le journal donne 10 lignes `finished Palisade` de (-14950,-5450) a (-14050,-4550), puis `a builder of slot 0 stops (no site left)` (fin normale, plus `no spot around its site`). Bois 20200 -> 20187 (13 pour 10 pieces).
PNG OUVERTS et vus :
- wall_fine_hand_after : 10 petites pieces finies (cubes bleus du slot 0) en escalier du sud-ouest au nord-est, sans trou, aucune fondation nue ; le Paysan est a cote de la derniere piece. Le tracé est un ESCALIER de pieces alignees sur la grille (hol.Wall.SmoothDiagonal 0 dans le scenario), pas des pieces tournees a 45 degres.
NON VÉRIFIÉ : le glisser a la souris (appel interne) ; le son ; la diagonale lisse (hol.Wall.SmoothDiagonal 1) : voir wall_diag_smooth.

Commande complète : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn\Tools\Scenarios\play.ps1 wall_fine_hand -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.