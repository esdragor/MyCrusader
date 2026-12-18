# [À ESSAYER] E-stealth_zones : tu sélectionnes un Homme d'armes (Ctrl+A) et tu l'envoies par clic droit dans une zone de furtivité : il devient à demi transparent, puis opaque en sortant

STATUT : VU À L'ÉCRAN
GESTE: réel      (hol.Select.Army = Ctrl+A, puis hol.Select.RightClickGround dans la zone, puis hors de la zone ; journal « StealthOwn opacity unit 11 = 0.5 » puis « = 1.0 »)
SON: sans objet
branches: scen-essais-1520

Ce que tu regardes (1 min, le scénario joue seul) :
1. AVANT : Homme d'armes bleu plein hors zone (cônes verts en haut à droite = la zone).
2. Clic droit dans la zone : l'unité est tramée (le sol se voit à travers), au milieu des cônes.
3. Clic droit pour la ramener : elle redevient bleu plein.
Limite : la caméra est posée 45 images avant chaque clic droit (la règle de pré-vol ne contrôle que les clics gauche/ClickUnit).
Pré-vol SCEN-1520 (2026-12-18 15:39, worktree Glorfindel, branche scen-essais-1520 a8487c22e, build PASS) : preflight stealth_zones PASS ; sz_out_before / sz_in / sz_out_after ouverts et vus.
Réponse : OK / BUG: ... / REGLAGE: ...
Reponse (utilisateur, 2026-12-18 17:2x) : « OK ». Fiche close, archivee dans Docs\Archive\Retours_2026-12-18\ (REPONSES-1720).
