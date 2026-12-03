# [À ESSAYER] E-knight_defi : le Chevalier Vertueux lance le Défi (touche W) et un anneau doré de 8 m se dresse 8 s autour de chaque Chevalier du joueur (miroir par emplacement)

STATUT : VU À L'ÉCRAN
GESTE: réel      (hol.UI.Key W = vrai événement clavier Slate ; la sélection est un setup interne hol.Select.Type)
SON: sans objet  (aucun son du Défi dans HOLAudioTable.as)
branches: aube-1520

Règle (L7-6) : un essai de GESTE ou de SON reste LOGIQUE SEULEMENT tant que la ligne dit `interne` ou `non entendu`.

Pré-vol (2026-12-03 16:17, agent FARAMIR-1600, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, branche aube-1520 = main 901c1375) : `preflight.ps1 knight_defi -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` PASS (25 s, 2 PNG).
PNG OUVERTS et vus :
- knight_defi_before : le Chevalier Vertueux sélectionné seul au centre ; la case W (première de la 3e rangée) porte le libellé « Défi » ; un anneau bleu pâle de 8 m (la redirection des dégâts) entoure le Chevalier.
- knight_defi_cast : après la touche W, la case W affiche « Défi » avec « 45 s » dessous ; un anneau doré épais de 8 m (le Défi, 8 s) recouvre l'anneau bleu autour du Chevalier.
NON VÉRIFIÉ : plusieurs Chevaliers (le scénario n'en pose qu'un ; le miroir par emplacement est par slot — HOLSelectionMarkers.cpp:783-812 : chaque Chevalier du joueur montre l'anneau, pas seulement celui qui a lancé), le décrément de la recharge au-delà des 45 s affichés, le rendu chez un client pur.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 knight_defi -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse: OK (utilisateur, 2026-12-03)
