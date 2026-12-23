# [À ESSAYER] E-ai_entrance : une IA Normale au palier 1 pose son goulot d'entrée (porte + murs de palissade), la porte refusée par les rochers est décalée

STATUT : LOGIQUE SEULEMENT   (preflight FAIL : Sanity, Paysans de l'IA qui secouent ; jamais listé prêt)
GESTE: interne      (aucun geste du joueur : comportement d'IA dans une partie réelle cachée, commandes hol.* du scénario)
SON: non entendu
branches: faramir-v6-1156

Pré-vol (2026-12-23 12:0x, agent FARAMIR-1156, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, branche faramir-v6-1156 @ 57f01b139) : `preflight.ps1 ai_entrance -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` FAIL (sanity : unité #7 slot 1, cueilleuse de Nourriture, tourne en rond en (17054, -2449) ; avec la 3e capture 13 Paysans secouent au bout du mur, (13200-13800, 2000-2800)). Les 3 PNG existent.
PNG OUVERTS et vus :
- ai_entrance_forum : le forum de l'IA et ses maisons, Paysans autour ; la porte n'est pas encore posée.
- ai_entrance_gate_plus_x : les 3 rochers gris du décor au milieu, le début du mur de palissade posé juste à droite des rochers (fondations rouges).
- ai_entrance_gate_shifted : les 3 rochers sans aucune pièce dessus, le mur (fondations rouges, nombreuses) et la porte décalée à droite des rochers, contigus au dernier rocher.
NON VÉRIFIÉ : le mur fini (les constructeurs se bousculent, voir Sanity) ; les modes 0 et 2 ne sont rejoués qu'au journal (0 : porte refusée en (13450, 200), rien posé là ; 2 : « try -1 (-1 = given up) », rien posé), pas aux PNG.

Commande complète (règle 13) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 ai_entrance -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir`
Durée : environ 2 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
