# [A ESSAYER] E-necro_tower_lane : la case W (Tour des nécromanciens) de la Nécropole doit être GRISÉE tant que le Forum n'a pas le palier 2 option 1, puis s'ouvrir après ce choix

STATUT : A ESSAYER   (correctif C++ GALADRIEL-1311 27405855 : case W VUE grisée à l'écran avant le choix du Forum, ouverte après ; rejeu -Hidden OK 2026-12-08 13:20)
GESTE: réel
SON: non entendu
branches: legions-int-2206

Pré-vol (2026-12-08 13:08, agent GALADRIEL-1305, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel, legions-int-2206 30d52247) : `preflight.ps1 necro_tower_lane -Root <worktree>` PASS (75 s, 3 PNG). Rejeu `play.ps1 necro_tower_lane -Hidden -Root <worktree>` OK (66 s).
PNG OUVERTS et vus :
GALADRIEL-1311 (2026-12-08 13:20, legions-int-2206 27405855, after_commit PASS build 53 s, tests 2748/2748) : HOLGameScreen.cpp case Research grise aussi sur Command.bGreyed. Rejeu play.ps1 necro_tower_lane -Hidden -Root <worktree> OK (68 s). PNG OUVERTS et vus : necro_tower_lane_grey = case W « Tour des nécromanciens » dessinée grisée (texte et fond atténués, comme Z/E/R), necro_tower_lane_open = case W claire après le choix du Forum (palier 2 voie B). NON VÉRIFIÉ : infobulle de raison « Choisis la Tour au Forum », effet de la Tour après 45 s.
- necro_tower_lane_grey : Nécropole sélectionnée, palier 2 sans choix ; la case W « Tour des nécromanciens » est dessinée comme une case prête ; `HUD report` dit `W=NecroTower enabled`.
- necro_tower_lane_refused : après le vrai clic sur GridCell08 : tooltip 200 nourriture + 200 or, ressources inchangées (5200), rien en file, aucun message au joueur (refus silencieux).
- necro_tower_lane_open : après le choix du Forum (vrais clics SpecButton puis SpecOption1, 45 s, « Voie B (palier 2) » affichée) : la case W est pixel pour pixel la même qu'avant (moyenne 94 93 102 dans les deux PNG) ; le clic lance bien `Production: slot 0 queued research NecroTower`.
CAUSE du rouge (lue dans le code, non corrigée, sans C++ impossible) : `HOLGameScreen.cpp:1151-1167` (case Research) grise seulement sur `GetResearchFeedback` et ignore `Command.bGreyed` que `HOLCommandGridRules.as:248` pose ; le clic, lui, est refusé (HOLPlayerController.cpp:2864 passe `Command.bGreyed`). Correctif C++ (une ligne) : `Feedback.IsNone() && !Command.bGreyed ? Ready : Greyed`, plus un texte d'infobulle « Choisis la Tour au Forum (palier 2) ».
NON VÉRIFIÉ : aspect grisé de la case (pas de correctif C++ posé) ; refus serveur par RPC de bout en bout (le client refuse avant) ; effet de la Tour après les 45 s de recherche.

Commande complète : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel\Tools\Scenarios\play.ps1 necro_tower_lane -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel`
Durée : environ 2 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse: OK (utilisateur, 2026-12-08 ; essai joue, reporte dans le document du sujet)
