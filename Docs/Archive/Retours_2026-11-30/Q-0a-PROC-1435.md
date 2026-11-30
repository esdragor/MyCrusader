# [À RÉPONDRE] Q-0a-PROC-1435 : doutes du nettoyage 0a de la procédure et de la check-list (2026-11-29 14:3x)

Contexte : ce passage a archivé la liste détaillée des archives du Sommaire, condensé les paragraphes datés « Nettoyage du ... » de la check-list en un inventaire d'ID (aucun ID perdu, vérifié par comparaison avec la copie d'avant) et dit une fois la cadence du veilleur. Aucune règle changée. Les doutes de `Retours\Q-0a-proc-0932.md` (points 2 à 9) restent ouverts et inchangés : valeur par défaut = la ligne reste.

| # | Point douteux | Option A (défaut) | Option B | Recommandation |
|---|---|---|---|---|
| 1 | Point 1 de Q-0a-proc-0932 (paragraphes datés de la check-list) : traité par condensé, pas par renvoi unique, car `session_gate.ps1:118-125` lit le plus grand `L<N>-` du fichier (L32 reste dans les tableaux) et le bilan compte les ID retirés | garder l'inventaire condensé (~5 Ko) | le réduire à un seul renvoi vers l'archive (les ID retirés ne seraient plus listés au bilan) | A |
| 2 | L32-1 : `session_gate.ps1:110-114` fait déjà un FAIL de lancement isolé hors fenêtre :07-:11 / :37-:41, alors que la ligne L32-1 est encore titrée « statut : proposée » | garder la ligne et son titre | passer la section L32 en « appliquée (gate Launch) » pour L32-1 | A (à décider par la principale) |

Fichier : `C:\Users\baudo\Documents\MyCrusader\Docs\Rapports\0a-PROC-1435.md`.

Reponse: Tout garder et archiver (2026-11-30 ; D954). Les lignes douteuses restent en place ; fiche archivée dans Docs\Archive\Retours_2026-11-30\.
