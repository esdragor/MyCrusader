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
