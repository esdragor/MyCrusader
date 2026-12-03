# [À ESSAYER] E-fieldchapel_cell : la cellule V de la page I des Paysans est la Chapelle de campagne ; son nom reste en français en en et ja (manque LOCTEXT)

STATUT : LOGIQUE SEULEMENT
GESTE: réel
SON: non entendu
branches: voies-1110

Pré-vol (2026-11-30 11:27, agent ELROND-1110, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Elrond, voies-1110 cfb15c8) : `preflight.ps1 fieldchapel_cell` PASS (37 s, 3 PNG).
PNG OUVERTS et vus :
- fieldchapel_cell_fr : page I ouverte, cellule V (rangée W X C V) = « Chapelle de campagne », allumée (non grisée).
- fieldchapel_cell_en : cellule V = « Chapelle de campagne » (français, PAS « Field Chapel »).
- fieldchapel_cell_ja : cellule V = « Chapelle de campagne » (français, PAS de japonais).
NON VÉRIFIÉ : infobulle de la cellule V, grisage sans voie B (champ voie = lot C++), geste réel, son.

Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Elrond\Tools\Scenarios\play.ps1 fieldchapel_cell -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
ARWEN-1455 (2026-11-30, consigne de l'utilisateur) : le pré-vol -Root Haldir de ARWEN-1415 sur cette fiche a été fait pendant que la principale changeait de branche dans Haldir : pré-vol sur Haldir pendant un changement de branche : NON COMPTÉ, à rejouer avec le feu vert écrit de la principale ; état = LOGIQUE SEULEMENT, aucun essai donné à l'utilisateur (aucun PNG ni rapport effacé). (cette fiche n'avait pas été jouée au pré-vol de ARWEN-1415 ; son pré-vol PASS d'ELROND-1110 reste le seul, ancien)
ARWEN-0940 (2026-12-03 09:5x, worktree HeroesOfLiberty-Arwen, essais-1520 7b020729) : GESTE REEL : vrai clic gauche (hol.Mouse.Click 0.5 0.66, journal Selection: Peasant #3) sur un Paysan, plus hol.Select.Own / hol.Select.Grid ; preflight PASS ; 3 PNG OUVERTS et VUS : fr = Chapelle de campagne, en = Field Chapel, ja = 野戦礼拝堂 (le bug de traduction est corrige) ; cellule V grisee dans les 3 langues (voie B non choisie). NON VERIFIE : infobulle, son, gate Essay (session_gate -Phase Essay) non lance.
Reponse: OK
