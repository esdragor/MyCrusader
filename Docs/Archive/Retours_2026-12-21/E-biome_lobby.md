# [À ESSAYER] E-biome_lobby : ouvrir la liste Biome de l'écran Nouvelle partie, en français puis en anglais, et lire « Défaut : <biome de la carte> » et les cinq biomes

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 4 PNG ouverts et vus par l'agent RECETTE-1150 sur main 1c9f6c563 ; rien joué à la souris par un humain)
GESTE: réel      (clics Slate réels hol.Mouse.Click sur Jouer et sur la liste Biome, même chemin que le joueur ; seul le changement de langue fr / en est fait par hol.UI.Language, commande interne : toi tu le fais dans les options)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (Biomes B4, SAURON-1045, déjà dans main)

Pré-vol (2026-12-21 11:48, agent RECETTE-1150, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, HEAD détaché sur main 1c9f6c563) : `preflight.ps1 biome_lobby -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (41 s, 4 PNG, 4 notes ; WARN seulement : pas de ligne « HUD overlap: » ni « Sanity: »), binaire à jour (Get-StaleBinaryProblem vide à 11:45). Sortie : Docs\Rapports\0-PREFLIGHT-RECETTE-1150-biome_lobby.txt.
PNG OUVERTS et vus :
- biome_lobby_fr_ferme : écran « Nouvelle partie » en français, ligne « Biome » sous Mode / Nomade / Régicide / Catastrophe / Sites sacrés, liste fermée « Défaut : Herbe fraîche ».
- biome_lobby_fr_ouvert : liste ouverte : Défaut : Herbe fraîche, Herbe fraîche, Steppe sèche, Automne, Forêt sombre, Neige (6 lignes).
- biome_lobby_en_ferme : écran « New Game », « Default: Fresh grass », aucun mot français (Back / Start).
- biome_lobby_en_ouvert : Default: Fresh grass, Fresh grass, Dry steppe, Autumn, Dark forest, Snow, aucun mot français.
NON VÉRIFIÉ : le biome par défaut d'une autre carte que celle du scénario (Plaine) ; le japonais (ja) ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. Écran Nouvelle partie en français : sous les options (Mode, Nomade, Régicide, Catastrophe, Sites sacrés) une ligne « Biome » avec sa liste fermée qui affiche « Défaut : <biome de la carte> ».
2. Ouvre la liste : « Défaut : <biome> » puis Herbe fraîche, Steppe sèche, Automne, Forêt sombre, Neige.
3. Passe en anglais : le premier choix devient « Default: <biome> » (pas « Défaut : » en français) et les cinq biomes sont en anglais, aucun mot français.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 biome_lobby -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 2 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`

Reponse: OK (utilisateur, 2026-12-21 16:17, REPONSES-1620)
