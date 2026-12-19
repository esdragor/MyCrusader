# [À ESSAYER] E-hero_cells_legions : touche F4 puis regarder la grille du Seigneur damné : ni A (Serrez les rangs) ni Z (Étendard) ; le Paladin (hero_cells_dawn) a les deux

STATUT : VU À L'ÉCRAN
GESTE: réel
SON: non entendu
branches: glorfindel-v4-1910

Pré-vol (2026-12-19 19:19, agent GLORFINDEL-1915, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel) : `preflight.ps1 hero_cells_legions` : toutes les lignes OK sauf « user's launch : 1 fichier non commité » (corrigé par le commit 437e24b2f, fichier relu propre), 15 s, 1 PNG. Rouge vu avant : a70fdfa10 (timeout à l'étape 14, `waitlog Key pressed: F4`, 19:15).
PNG OUVERTS et vus :
- hero_cells_legions : le Seigneur damné est sélectionné par la vraie touche F4 (journal « Key pressed: F4 » x2, down et up handled) ; panneau « Seigneur damné », grille à droite avec seulement Q Attaque, S Arrêt, F Patrouille, V Tenir ; cases A et Z vides.
- hero_cells_dawn (jumeau, même geste) : panneau « Paladin-Commandant », cases A « Rangs » active et Z « Bannière » grisée (niveau 4).
NON VÉRIFIÉ : jeu avec le son, essai à la souris réelle par l'utilisateur (le geste est un événement Slate envoyé par `hol.UI.Key`, pas le clavier du bureau) ; rouge de hero_cells_dawn non rejoué séparément (même étape 14, même structure).

Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel\Tools\Scenarios\play.ps1 hero_cells_legions -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
