# [À ESSAYER] E-reparation-paysans : tes quatre Paysans réparent une Maison abîmée de ta base sur ordre : la barre de vie remonte, un peu de bois en moins
Reponse: OK (utilisateur, 2026-12-12 ; essai joue, reporte dans Auto_Journey_Retours.md ; REPONSES-1322)

STATUT : VU À L'ÉCRAN (rejeu hors écran, PNG ouverts) ; sons non entendus ; la commande n'est pas encore jouable telle quelle (aube-1520 n'a pas reçu main, voir NON VÉRIFIÉ)
GESTE: réel
SON: non entendu
branches: aube-1520

Règle (L7-6) : GESTE réel = `hol.Select.RightClickGround` (vrai clic droit par les gestionnaires d'entrée, journal « Scripted right click »), sur la maison réelle (-16000, 1200). SON non entendu (`-nosound`) : le son de réparation n'existe pas encore dans cet essai.

Ce que tu regardes (1 min, le scénario joue seul ; les étapes sont numérotées à l'écran) :
1. Une Maison finie de 600 PV a pris 300 de dégâts : sa barre de vie est à moitié, le Bois est à 5150, quatre Paysans sélectionnés sont au repos à côté.
2. Les quatre Paysans reçoivent l'ordre de réparer la Maison : ils vont au contact, la barre de vie remonte par paliers et le Bois baisse un peu (au prorata des PV rendus).
3. Fin : barre de vie pleine (elle disparaît), Paysans au repos, Bois à 5137 (13 de moins : 50 % du coût de 50, pour 300 PV sur 600).

Pré-vol (2026-12-11 13:42, agent FARAMIR-1329, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, aube-1520 @ 749bb2322) : `preflight.ps1 repair_peasants_click -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` PASS (38 s de jeu, 3 PNG). Le jumeau `repair_peasants` (geste interne `hol.Select.OrderNear`) PASS aussi (46 s, 3 PNG, vus).
Vérifié par ARWEN-1700 (2026-12-11 17:0x, sans jeu) : le tip de aube-1520 est maintenant c31e28a6f (deux commits d'IA qui répare ajoutés depuis 749bb2322, scripts seulement) ; le worktree Faramir (branche fort-aube-1700) contient ce tip, binaire du 12:41 à jour (Get-StaleBinaryProblem vide), `session_gate.ps1 -Phase Essay` : commande exacte valide, scénario présent, branche contenue. Les 3 PNG du 13:42 sont toujours dans `Saved_Tests\Screenshots\WindowsEditor\HOL` du worktree Faramir.
PNG OUVERTS et vus (repair_peasants_click, premier jet par FARAMIR-1329 ; rpc_done rouvert par ARWEN-1700) :
- rpc_damaged : la Maison bleue au centre (objet nommé : la Maison, bloc bleu à droite du Forum), barre de vie à moitié, Bois 5150, 4 Paysans inactifs au pied de la Maison.
- rpc_midway : mêmes Paysans au contact, panneau « 4 en construction », Bois 5144, barre de vie de la Maison encore à mi-chemin.
- rpc_done (rouvert, vu) : le bloc bleu de la Maison à droite du Forum, aucune barre de vie au-dessus, 4 Paysans sélectionnés (cercles blancs) au bord gauche de la Maison, panneau « Paysan (4), 4 inactifs », Bois 5137.
Journal : « Scripted right click at (0.557, 0.467) » puis « Order: 4 units repair House of slot 0 (own) » puis « Repair: slot 0 repaired House at (-16000, 1200): 300 points restored, paid F 0 W 13 S 0 G 0, 4 Peasants at the last step ».
Chaîne (pour ce qui se joue) : clic droit du joueur sur un bâtiment fini abîmé = ordre `OrderAt` -> règle en script `HOLRepairRules.as` (hol.Repair.PercentPerSecond 2 par Paysan, hol.Repair.CostPercent 50) -> soin partiel `AHOLBuilding::RepairPoints` -> travail par pas `UHOLBuildProcessor::ApplyRepair`.
NON VÉRIFIÉ : `session_gate.ps1 -Phase Essay -Essay reparation-paysans` = FAIL « 90 fichier(s) de code différent de main » (aube-1520 non fusionnée avec main : l'intégrateur fait `git merge main` + build avant de donner la commande ; 66 fichiers ce matin à 13:42, 90 maintenant) ; le son ; le texte du panneau dit « en construction » pendant une réparation (libellé de réparation absent, vu dans rpc_midway) ; un Paysan qui repart récolter après une réparation de ferme ou de camp (reste du lot C++) ; le bloc du bâtiment ne montre pas les réparateurs ; la durée réelle sur la machine de l'utilisateur ; Sanity et HUD overlap non appelés par le scénario ; une réparation d'un mur, d'une porte ou d'une tour (le scénario ne répare qu'une Maison) ; une réparation sous attaque ennemie.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 repair_peasants_click -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...` (par exemple : le pourcentage de coût hol.Repair.CostPercent 50, ou la vitesse hol.Repair.PercentPerSecond 2).
