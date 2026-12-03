# [À ESSAYER] E-mouse_capture_release : un clic du monde ne garde pas la capture de la souris ; le clic suivant sur la case A (GridCell00) atteint la case et forme le Moine Lumineux

STATUT : VU À L'ÉCRAN (PNG lu : Chapelle sélectionnée, case A Moine Lumineux dans la file ; journal : « DIAG-1151 capture after release: anyCaptor=0 userCapture=0 » après chacun des deux clics)
GESTE: réel (deux vrais clics `hol.Mouse.Click` : le monde 0.5 0.5 puis la case A GridCell00 ; sélection de la catégorie par `hol.Select.Category Military`, pas de touche)
SON: sans objet
branches: essais-1520

Pré-vol (2026-12-03 16:16, agent ARWEN-1600, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, main 901c1375) : `preflight.ps1 mouse_capture_release -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` PASS (25 s, 1 PNG).
PNG OUVERTS et vus (`Saved_Tests\Screenshots\WindowsEditor\HOL\` du worktree) :
- mouse_capture_release.png : Chapelle de l'Aube sélectionnée (bloc du bas « Chapelle, Vous, Points de vie 1500 / 1500 »), grille de commandes avec la case A « Moine Lumineux » (coût 100 Nourriture, 100 Or) ; le panneau de droite montre le Moine Lumineux en file de production.
NON VÉRIFIÉ : le geste est rejoué par l'outil `hol.Mouse.Click` (press avec fenêtre nulle) ; le vrai clic de la souris de l'utilisateur passe par le chemin plateforme, qui n'est pas journalisé (le correctif `ReleaseCaptureAfterClick` de 249e14a5 ne couvre que l'outil) ; le son n'est pas concerné.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 mouse_capture_release -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse: OK (utilisateur, 2026-12-03)
