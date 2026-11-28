# [À ESSAYER] E-wall_fine_hand : un mur diagonal de palissade en pièces de 1 m posé à la main se bâtit jusqu'au bout (10 pièces finies, sans trou)

STATUT : LOGIQUE SEULEMENT   (geste interne : hol.Wall.PlaceLine = chemin serveur du glisser ; le mur fini est VU À L'ÉCRAN sur le PNG _after)
GESTE: interne
SON: non entendu
branches: aucune   (80e75ef, correctif « no spot around its site », 9105f08, caméra, e71ecaf, .look, sont dans main depuis integ-119 ; commande jouée depuis Haldir = main)

Pré-vol (2026-11-28 11:49, CELEBORN-1128f, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn) : rejeu -Hidden après correctif, 10 / 10 pièces `finished Palisade` en 4 s (bug du joueur : le bâtisseur s'arrêtait après la 1re pièce, HOLBuildProcessor.cpp:552).
PNG OUVERTS et vus : wall_fine_hand_after = la diagonale de 10 petites pièces du sud-ouest au nord-est, finie de bout en bout, le Paysan bâtisseur à côté ; wall_fine_cam_a / b / c = la caméra est bien sur la ligne aux 3 cadrages. (Avant 9105f08 les PNG ne montraient AUCUN mur : défaut de caméra, corrigé.)
NON VÉRIFIÉ : le geste de pose à la souris (la ligne est posée par commande, pas tracée au glisser) ; le fantôme PENDANT le tracé ; le son ; le plan serveur des coins (question `Retours\Q-wall-fine-plan-1128.md`, défaut A).

Commande complète (règle 13, 2026-11-14) : copiable telle quelle (écrite par `essay_command.ps1`).
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 wall_fine_hand -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir -TimeoutSec 240`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse:
Reponse: OK (2026-11-28 12:4x, joue par l'utilisateur ; fiche close et archivee par DOCS-1128b)
