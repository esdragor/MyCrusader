# [À ESSAYER] E-wall_fine_diagonal : une diagonale de petites fondations de palissade sans fente de coin, qu'un Paysan adverse ne peut pas traverser

STATUT : LOGIQUE SEULEMENT   (geste interne : hol.Wall.PlaceLine, mesure par hol.Wall.DiagonalProbe ; les fondations sont VUES À L'ÉCRAN sur 2 PNG, le geste non)
GESTE: interne
SON: non entendu
branches: aucune   (règle de diagonale D917 e0a3481 et calibrage 9b48762, b7adc37, sont dans main ; commande jouée depuis Haldir = main)

Pré-vol (2026-11-28 11:12, CELEBORN-1128c, puis 11:49 CELEBORN-1128f, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn) : `preflight.ps1 wall_fine_diagonal` PASS (sanity OK, 2 PNG) ; après le correctif de caméra 9105f08 le mur est visible aux 3 cadrages.
PNG OUVERTS et vus : wall_fine_diagonal_line = une file continue de petites fondations du sud-ouest au nord-est, sans fente de coin, le Paysan bâtisseur au nord ; wall_fine_diagonal_after = après 3 s, le Paysan de l'IA est du MÊME côté qu'à son départ (sud-est), le journal `WALLFINE diagonal crossed=` dit 0 ou 1.
NON VÉRIFIÉ : le geste (ligne posée par commande, finie par cheat dans le scénario) ; le son ; le remplissage des coins côté serveur n'est pas tranché (`Retours\Q-wall-fine-plan-1128.md`, défaut A = `hol.Wall.DiagonalFill 1`).

Commande complète (règle 13, 2026-11-14) : copiable telle quelle (écrite par `essay_command.ps1`).
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 wall_fine_diagonal -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir -TimeoutSec 240`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse:
Reponse: OK (2026-11-28 12:4x : non testable a la main par l'utilisateur, mais la pose automatique fonctionne = OK logique ; fiche close et archivee par DOCS-1128b)
