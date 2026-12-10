# [À ESSAYER] E-rampart_blessed : poser le Rempart béni de l'Aube sur trois palissades (case du panneau de faction puis clic sol) et voir l'Honneur baisser et la case passer en recharge

STATUT : LOGIQUE SEULEMENT   (le halo du sort n'existe pas : seul le panneau et le journal prouvent le sort ; pas de rendu de l'effet sur les murs)
GESTE: réel      (vrai clic sur FactionBox1 par hol.Mouse.Click, puis vrai clic sol hol.Select.LeftClickGround ; la touche de la case n'est pas pressée)
SON: non entendu   (lancé sans son ; aucun son attendu pour ce sort)
branches: aube-1520

Pré-vol (2026-12-10 14:23, agent FARAMIR-1418, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, aube-1520 @ a8c32fcb5) : `preflight.ps1 rampart_blessed -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` PASS (32 s de scénario, 3 PNG).
PNG OUVERTS et vus :
- rampart_blessed_before : trois palissades (poteaux bleu et blanc) au sol à droite du centre de l'Aube, sous les soldats ; panneau de faction bas gauche avec « Lumière sacrée : coût 25, prêt » et « Rempart béni : coût 40, prêt », jauge 100 / 100. Vu.
- rampart_blessed_aim : mêmes palissades ; la case « Rempart béni » est en surbrillance (visée) et un curseur de visée ovale blanc est au sol. Vu.
- rampart_blessed_after : mêmes palissades ; jauge 60 / 100, case « Rempart béni : coût 40, recharge 60 s ». Vu. Aucun halo sur les palissades (non codé).
NON VÉRIFIÉ : effet du sort sur les murs (PV, durée de 8 s : seul le journal « Blessed Rampart put down by slot 0, Honor now 60 » le dit), son, partie contre une IA active ; le visuel de l'effet est absent.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 rampart_blessed -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
