# [A ESSAYER] E-ai_king_refuge : le Roi de l'IA se replie dans un batiment quand son forum tombe, y RESTE pendant la reconstruction, puis en SORT quand le forum est de nouveau debout

STATUT : LOGIQUE SEULEMENT   (le journal est lu et dit la sortie ; la couronne n'est visible qu'au bord haut de la capture finale)
GESTE: interne      (hol.Victory.FallForum et hol.Victory.SkipRuin : commandes de triche, aucun geste du joueur)
SON: non entendu   (-nosound)
branches: galadriel-v6-0935

Pre-vol (2026-12-23 10:42, agent GALADRIEL-1027, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel, main non fusionne) : `preflight.ps1 ai_king_refuge -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel` : check PASS (99 s, 4 PNG) ; le seul FAIL du pre-vol etait les 2 fichiers du scenario pas encore commites (commit ba5e0d628 fait ensuite). Rejeu `play.ps1 ai_king_refuge -Hidden -Root ...` 10:42-10:48 : meme journal.

Journal du rejeu (Saved\Logs\HeroesOfLiberty.log, play -Hidden) :
- forum of slot 1 fell -> "King enters MainCentre (refuge, forum fallen)" (pas 679) -> "Garrison: slot 1 puts 1 of 1 units in MainCentre"
- "forum of slot 1 ruin -> rebuilding" (le Roi reste : aucune ligne de sortie pendant la reconstruction)
- "forum of slot 1 rebuilt (skipped)" -> "King's refuge ends (forum rebuilt or building gone)" (pas 1004) -> "garrison exit empties 1 building(s)" (1009) -> "Ungarrison order: slot 1, every occupant of the building (AI)" -> "King goes to (18900.0, 0.0)" (1014, retour a son poste)

PNG OUVERTS et vus :
- ai_king_refuge_rebuilding : le forum de l'IA en reconstruction ("Reconstruction 5 %" dans le panneau des vies), les Paysans autour, AUCUN Roi (pas de couronne d'or) : il est dans le batiment.
- ai_king_refuge_out : le forum debout (maconnerie, tourelles), une couronne d'or visible au bord haut de l'image (le Roi sorti, en route vers (18900, 0), hors du cadre de la camera sur le forum). Visible mais a la limite du cadre.
- ai_king_refuge_before / ai_king_refuge_after : non rouverts cette fois (vus par GALADRIEL-0935 et GALADRIEL-0830).
NON VERIFIE : le Roi dans le cadre complet a la sortie (la camera reste sur le forum, il part vers l'est : un panoramique de fin serait un reglage de scenario) ; le meme rejeu sur le build de main fusionne (regle 19, avant toute commande donnee a l'utilisateur) ; le son ; un geste reel de joueur.

Commande complete : powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel\Tools\Scenarios\play.ps1 ai_king_refuge -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
Duree : environ 2 min (le scenario ne finit pas par quit : la fenetre reste ouverte). Reponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Rejeu RECETTE-1300 (2026-12-23 13:03, worktree Arwen, main e8e0ee852 qui contient galadriel-v6-0935) : preflight ai_king_refuge PASS (74 s, 4 PNG) ; les 4 PNG rouverts et vus : forum debout + 2 bâtiments rouges ; forum en ruine puis en reconstruction (7 % puis 17 % au panneau de vies, aucun Roi à l'écran) ; forum refait, couronne d'or à peine visible au bord haut du cadre. Reste LOGIQUE SEULEMENT (couronne au bord du cadre, geste interne).
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 ai_king_refuge -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
