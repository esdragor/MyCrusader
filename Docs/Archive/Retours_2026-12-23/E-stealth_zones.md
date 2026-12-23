# [À ESSAYER] E-stealth_zones : tu sélectionnes un Homme d'armes (Ctrl+A) et tu l'envoies par clic droit dans une zone de furtivité (Forest) : il devient à demi transparent, puis opaque en sortant

STATUT : VU À L'ÉCRAN
GESTE: réel      (hol.Select.Army = Ctrl+A, puis hol.Select.RightClickGround par les gestionnaires d'entrée dans la zone, puis hors de la zone ; journal « StealthOwn opacity unit 11 = 0.5 » puis « = 1.0 »)
SON: sans objet
branches: aucune (main 8b8da5c69 seul compte)

Ce que tu regardes (1 min, le scénario joue seul) :
1. AVANT : Homme d'armes bleu plein hors zone (cônes verts en haut à droite = la zone).
2. Clic droit dans la zone : l'unité est tramée (motif de points, le sol et les cônes se voient à travers).
3. Clic droit pour la ramener : elle redevient bleu plein.
Limite : la caméra est posée 45 images avant chaque clic droit (la règle de pré-vol ne contrôle que les clics gauche/ClickUnit) ; l'essai est un rejeu de contrôle : l'utilisateur l'a déjà vu et validé le 2026-12-18 (REPONSES-1720, « OK »), ce rejeu confirme que main 8b8da5c69 (Académie, vague 2 intégrée) n'a rien cassé.

Pré-vol (2026-12-22 23:18, agent GLORFINDEL-2245, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, branche glorfindel-v3-2245 = main 8b8da5c69) : `preflight.ps1 stealth_zones -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` PASS (265 s de mur dont 210 s de file d'éditeur, 3 PNG). Rejeu `play.ps1 stealth_zones -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` : jeu quitté seul après 45,3 s, 3 PNG neufs (23:21).
PNG OUVERTS et vus (preflight Saved_Tests puis play Saved, 1280x720) :
- sz_out_before : Homme d'armes bleu #11 plein, opaque, hors zone ; cônes verts de la zone en haut à droite seulement.
- sz_in : même unité au milieu des cônes de la zone, trame de points bleu clair, le sol se voit à travers (preflight ET play).
- sz_out_after : même unité ressortie, bleu plein opaque.
Journal (play) : `LogHOLMatch: StealthOwn opacity unit 11 = 0.5` (22:21:22) puis `= 1.0` (22:21:33) ; preflight : 22:18:31 puis 22:18:42.
NON VÉRIFIÉ : pas de partie réseau ni de partie complète contre l'IA avec unités en lisière de zone ; mesure à 2000 unités non lancée ; le geste réel est celui des gestionnaires d'entrée du jeu (hol.Select.*), pas une souris Windows physique ; SON sans objet.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel\Tools\Scenarios\play.ps1 stealth_zones -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Recette independante GLORFINDEL-0830 (2026-12-23 08:46, main c2ed2d631, binaire a jour) : preflight stealth_zones PASS (mur long : editeur en file) ; play.ps1 non rejoue faute de temps (file d'editeur 160 s par lancement). 3 PNG OUVERTS et vus (1066x600) : sz_out_before = Homme d'armes bleu plein, opaque, hors zone, cones verts de la zone seulement en haut a droite ; sz_in = meme unite au milieu des cones, trame de points bleu clair, transparente (sol et cones visibles a travers) ; sz_out_after = meme unite ressortie, bleu plein opaque. Ligne de journal StealthOwn opacity non relue ce tour. STATUT : VU A L'ECRAN (rendu hors ecran, preflight seul), aucun humain.
Reponse: OK (utilisateur, 2026-12-23 11:3x, REPONSES-1134 ; joue sur le worktree C:\Users\baudo\Documents\HeroesOfLiberty-Legolas, branche essais-2312 = main 07cb44620 (docs seuls depuis 71519eb76), binaire du 11:01, Get-StaleBinaryProblem vide ; pre-vol PASS d ESSAIS-2312 : Docs\Rapports\LEGOLAS-2312-preflight-stealth_zones.txt du worktree Legolas)
