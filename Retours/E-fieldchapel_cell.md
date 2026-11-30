# [À ESSAYER] E-fieldchapel_cell : la cellule V de la page I des Paysans est la Chapelle de campagne ; son nom reste en français en en et ja (manque LOCTEXT)

STATUT : LOGIQUE SEULEMENT
GESTE: interne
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
