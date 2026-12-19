# [À ESSAYER] E-biome_lobby : ouvrir la liste Biome de l'écran Nouvelle partie, en français puis en anglais, et lire « Défaut : <biome de la carte> » et les cinq biomes

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 4 PNG ouverts et vus par l'agent RECETTE-1355 ; rien joué à la souris par un humain)
GESTE: réel      (clics Slate réels hol.Mouse.Click sur Jouer et sur la liste Biome, même chemin que le joueur ; seul le changement de langue fr / en est fait par hol.UI.Language, commande interne : toi tu le fais dans les options)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (Biomes B4, SAURON-1045, déjà dans main)

Pré-vol (2026-12-19 vers 14:00, agent RECETTE-1355, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, main b70eeebe5) : `preflight.ps1 biome_lobby -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` PASS (25 s, 4 PNG ; attente de ~2 min avant lancement : éditeurs des autres sessions), binaire du 13:37 (Get-StaleBinaryProblem vide). Sortie : Docs\Rapports\0-PREFLIGHT-RECETTE-1355-biome_lobby.txt.
PNG OUVERTS et vus :
- biome_lobby_fr_ferme : ligne « Biome » avec la liste fermée « Défaut : Herbe fraîche ».
- biome_lobby_fr_ouvert : liste ouverte : Herbe fraîche, Steppe sèche, Automne, Forêt sombre, Neige.
- biome_lobby_en_ferme : « Default: Fresh grass », tout l'écran en anglais.
- biome_lobby_en_ouvert : Fresh grass, Dry steppe, Autumn, Dark forest, Snow, aucun mot français.
NON VÉRIFIÉ : le bandeau jaune des notes du scénario et le bandeau « Scénario ... en préparation » restent à l'écran (normal pour un scénario) ; le biome par défaut d'une autre carte que celle du scénario ; le japonais (ja) ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. Écran Nouvelle partie en français : sous les options (Mode, Nomade, Régicide, Catastrophe, Sites sacrés) une ligne « Biome » avec sa liste fermée qui affiche « Défaut : <biome de la carte> ».
2. Ouvre la liste : « Défaut : <biome> » puis Herbe fraîche, Steppe sèche, Automne, Forêt sombre, Neige.
3. Passe en anglais : le premier choix devient « Default: <biome> » (pas « Défaut : » en français) et les cinq biomes sont en anglais, aucun mot français.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 biome_lobby -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 2 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`

Réponse:
