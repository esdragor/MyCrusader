# [À ESSAYER] E-wall_gate_replace : une porte glissée le long d'une palissade finie à sous-division 4 remplace les 4 pièces de mur sous elle (un passage dans la palissade), les murs à gauche et à droite restent debout

STATUT : VU À L'ÉCRAN (CLOTURE-1329, 2026-11-28 15:33, rendu caché 1066x600 ; les 4 PNG du .look ouverts ; ancien BUG de l'utilisateur D932 / D935 : « la porte ne détruit pas le mur », corrigé par FindSpot de HOLBuildProcessor.cpp et la sous-division 4 de wall-subdiv-1329, dans main 7ab5ebc ; le .look dit encore « sous-division 1 » à deux endroits, texte périmé)
GESTE: réel (Paysan sélectionné, vraies touches A puis D de la grille, glisser de souris hol.Mouse.Drag ; restent internes : palissade finie posée par triche, caméra)
SON: non entendu
branches: main

Pré-vol (2026-11-28 15:33, CLOTURE-1329, C:\Users\baudo\Documents\MyCrusader, main 7ab5ebc) : `preflight.ps1 wall_gate_replace -Root C:\Users\baudo\Documents\MyCrusader` PASS (check 52 s, 4 PNG, 0 warning, sanity OK ; WARN seul : pas de ligne « HUD overlap »). Journal (ELROND-1329c/d, HALDIR-1329d sur integ-125 = main) : `retires 4 palisade pieces (gate cell ..., along X, 4 found, sub-division 4)`.
PNG OUVERTS et vus :
- wall_gate_replace_before : une palissade finie (murs pleins, bandes bleues, pas de fondations) sur toute la largeur, aucun trou.
- wall_gate_replace_pose : la fondation de la porte (cadre blanc) posée SUR le mur, le mur debout dessous.
- wall_gate_replace_during : le chantier de la porte (bloc clair) dans la palissade, le Paysan au-dessus.
- wall_gate_replace_after : la porte (bloc plein bleu) à la place des pièces de mur, murs à gauche et à droite entiers.
NON VÉRIFIÉ : le son ; le prix en Bois (portes 10 par case moins le remboursement 25 % des murs retirés) non lu sur les PNG (barre hors cadre) ; porte glissée à la verticale (wall_gate_replace_y) non rouverte en PNG par la clôture ; rendu 1066x600 caché.

Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 wall_gate_replace -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.

Reponse: OK (RETOURS-1128s, session principale, 2026-11-28 21:1x, main 7ab5ebc) ; leve la suspension D935 (GDD, suite de D935)
