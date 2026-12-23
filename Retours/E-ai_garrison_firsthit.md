# [LOGIQUE SEULEMENT] E-ai_garrison_firsthit : l'IA garnit sa tour une fois la tour frappee (delai mesure depuis SecondsSinceFirstHit) : 3 archers sur 4 disparaissent dans la Tour de guet en bois

STATUT : VU A L'ECRAN (disparition des archers) mais LOGIQUE SEULEMENT pour la regle (geste interne)
GESTE: interne      (scenario existant ai_garrison : hol.Units.SpawnHere, hol.Select.Army, hol.Select.AttackMoveNear)
SON: non entendu   (-nosound)
branches: aucune   (main d24a5e022 ; worktree Arwen sur arwen-v5-0125)

Pre-vol (2026-12-23 01:3x, agent ARWEN-0130, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, main d24a5e022) : `preflight.ps1 ai_garrison` PASS (28 s, 3 PNG), puis `play.ps1 ai_garrison -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` (le scenario n'a pas de `quit` : la fenetre cachee a tourne jusqu'au -TimeoutSec 150).
PNG OUVERTS et vus :
- ai_garrison_during : la tour (cube rouge) au centre, Hommes d'armes bleus a sa gauche, 2 a 3 silhouettes rouges (archers) serrees a son pied.
- ai_garrison_after : meme tour, UN seul archer rouge dehors a gauche, les Hommes d'armes bleus derriere : 3 archers disparus (entres).
(ai_garrison_before non ouvert : la tour seule, sans interet pour l'effet.)
Journal : `Garrison order: slot 1, 3 unit(s) queued (AI)`, `AI slot 1 step 144: 1 garrison order(s)`, `Garrison: slot 1 puts 3 of 3 units in TowerWood (3 places, 0 inside before)`. La chaine HOLAISummary (SecondsSinceFirstHit, HOLAISummary.cpp:435) -> HOLAIGarrisonCall::PlanFromSummary -> ordre de garnison marche en jeu reel.
NON VERIFIE : que le delai de reaction soit celui voulu (la valeur de hol.AI.GarrisonReactSeconds n'a pas ete relevee) ; le cas d'une tour jamais frappee (negatif) ; un `quit` manque au scenario.

Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 ai_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Duree : environ 1 min. Reponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
RECETTE ARWEN-0830 (2026-12-23 08:3x, worktree Arwen = main c2ed2d631, Get-StaleBinaryProblem vide) : preflight.ps1 ai_garrison -Root Arwen PASS (28 s) PUIS play.ps1 ai_garrison -Hidden -TimeoutSec 100 -Root Arwen (file editeur 200 s, 2 editeurs au plus). PNG du play (Saved\Screenshots\WindowsEditor\HOL, 1280x720) OUVERTS et vus : ai_garrison_during = la tour (cube rouge sur socle gris) au centre, un Homme d armes bleu a son flanc gauche, AUCUN archer rouge visible (pas encore arrives ; panneau : note 1 seule) ; ai_garrison_after = meme tour, UN seul archer rouge dehors a gauche (devant 2 Hommes d armes bleus), les 3 autres absents de l ecran donc entres ; le panneau affiche encore la note 2 « ils sont encore dehors » alors que 3 sont deja dedans (texte en retard sur l image, meme defaut que E-ai_knight_defi). Journal (Saved\Logs\HeroesOfLiberty.log) : Garrison order: slot 1, 3 unit(s) queued (AI) ; AI slot 1 step 149: 1 garrison order(s) ; Garrison: slot 1 puts 3 of 3 units in TowerWood (3 places, 0 inside before). Meme resultat que ARWEN-0130 (step 144 -> 149 ici : le pas varie de 5 d un lancement a l autre). STATUT RECETTE : confirme, LOGIQUE SEULEMENT pour la regle (GESTE interne) ; NON VERIFIE : la valeur de hol.AI.GarrisonReactSeconds, une tour jamais frappee, le quit manquant (play attend le TimeoutSec).
