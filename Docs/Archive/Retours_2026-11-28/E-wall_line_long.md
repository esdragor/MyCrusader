# [À ESSAYER] E-wall_line_long : un glisser de palissade (Paysan, touches A puis D, glisser de souris) pose une file serrée de fondations de 1 m (sous-division 4 par défaut), plus la file de boîtes vertes fines pendant le glisser

STATUT : VU À L'ÉCRAN (CLOTURE-1329, 2026-11-28 15:32, rendu caché 1066x600 ; les 3 PNG du .look ouverts ; main 7ab5ebc contient wall-subdiv-1329 : D938 diagonale lisse et la porte sur mur fini ne sont PAS dans cet essai)
GESTE: réel (Paysan sélectionné, vraies touches A puis D de la grille, glisser de souris hol.Mouse.Drag en fractions du viewport ; restent internes : caméra et mise en place par triche)
SON: non entendu
branches: main

Pré-vol (2026-11-28 15:32, CLOTURE-1329, C:\Users\baudo\Documents\MyCrusader, main 7ab5ebc) : `preflight.ps1 wall_line_long -Root C:\Users\baudo\Documents\MyCrusader` PASS (check 34 s, 3 PNG, 0 warning, sanity OK ; WARN seul : pas de ligne « HUD overlap », le scénario n'appelle pas hol.HUD.Report).
PNG OUVERTS et vus :
- wall_line_long_during : pendant le glisser, une file de boîtes vertes plates très fines (pas de 1 m) du point d'appui au curseur, aucune boîte rouge.
- wall_line_long_build : le Paysan à l'extrémité gauche de la ligne, la file de fondations bleu-gris posée sur toute la longueur.
- wall_line_long_after : après le relâché, une file continue de fondations de 1 m (une trentaine de pièces), plus aucune boîte verte, le Paysan en marche à l'extrémité droite.
NON VÉRIFIÉ : le son ; le Bois (20200 -> 20161, vu au journal par ELROND-1329b) n'est pas dans le cadre des PNG ; la diagonale (note 4 du scénario, à la main) n'est pas jouée ; rendu 1066x600 caché.

Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 wall_line_long -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.

Reponse: OK (RETOURS-1128s, session principale, 2026-11-28 21:1x, main 7ab5ebc)
