# [A ESSAYER] E-volcano_natural : une partie naturelle (Steppe Petite, IA Difficile) pour voir l'appat du volcan sans site ni unite de test

STATUT : LOGIQUE SEULEMENT   (le HUD et le journal prouvent l'appat naturel, mais l'appat n'est dans aucun PNG ; jamais liste pret)
GESTE: interne      (aucun geste : le joueur est inactif, tout vient de l'IA)
SON: non entendu
branches: elrond-v5-0125

Pre-vol (2026-12-23 02:27, agent ELROND-0200, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Elrond, main 57088b492) : `preflight.ps1 volcano_natural -Root <worktree> -MaxSeconds 520 -AllowUncommitted` : check.ps1 PASS (387 s), mais le verdict global est FAIL (1) (ligne non lue : la sortie gardee est coupee a 25 lignes) et wall time 526 s > 520 ; PAS de PASS.
PNG OUVERTS et vus :
- volcano_natural_bait_sent : steppe vide, un cube blanc (pierre ?) et le coin du forum rouge de l'IA en bas ; HUD Volcan : eruption dans 0:33 ; l'appat n'est PAS dans le cadre
- volcano_natural_bait_walk : steppe vide, HUD 0:28 ; l'appat n'est PAS dans le cadre
- volcano_natural_recalled : steppe vide, HUD 0:15 ; l'appat n'est PAS dans le cadre
- volcano_natural_erupt : steppe vide, HUD Volcan : la lave avance ; ni lave ni cratere dans le cadre
- volcano_natural_start (non rouvert au 2e run, vu au 1er run sous le nom t_1) : le forum bleu du joueur, HUD Volcan : eruption dans 0:17 a 340 s
Journal (preuve logique) : `AI slot 1 volcano bait: 1 unit(s) sent to (5000.0, 0.0) at step 6464, sec 34, unit 24 kind Halberdier (fast soldiers in the army: 0)` : un Hallebardier, l'IA n'avait aucun cavalier a 5 min.
NON VERIFIE : un cavalier nomme appat a l'ecran (l'IA n'en avait pas : l'appat est un Hallebardier) ; le cadre de camera (`hol.Camera.FocusNear <dx> <dy> enemy` ne tombe pas sur le monde x = 17400 - ...) ; le verdict preflight ; play.ps1 volcano_natural (non rejoue faute de temps).

Commande complete :
`powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Elrond\Tools\Scenarios\play.ps1 volcano_natural -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond -TimeoutSec 700`
Duree : environ 6,5 min. Reponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
