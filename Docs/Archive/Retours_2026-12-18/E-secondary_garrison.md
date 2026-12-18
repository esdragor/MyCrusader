# [À ESSAYER] E-secondary_garrison : au vrai clic droit, 3 Lanciers entrent dans le Centre secondaire du joueur (garnison de 5 places) et il tire des flèches sur trois ennemis proches

STATUT : LOGIQUE SEULEMENT   (LOGIQUE SEULEMENT n'est jamais listé prêt ; preflight FAIL (1) le 2026-12-12 13:25 sur l'avertissement de base « Unit type 'Abomination' has no mesh » (DA_Art vide créé par b30227353), pas sur le scénario ; SON non entendu)
GESTE: réel      (hol.Select.RightClickGround -12400 0 sur le Centre secondaire : HandleOrder puis HandleOrderCompleted comme la souris, modèle `neutrals_qground` ; journal 13:25:16 : « Order: 3 units garrison SecondaryCentre of slot 0 (own) » puis « Garrison: slot 0 puts 3 of 3 units in SecondaryCentre (5 places, 0 inside before) »)
SON: non entendu   (lancé avec -nosound)
branches: clic-droit-1255

Règle (L7-6) : un essai de GESTE ou de SON reste LOGIQUE SEULEMENT tant que la ligne dit `interne` ou `non entendu`.

Ce que tu regardes (1 min, le scénario joue seul ; les étapes sont numérotées à l'écran) :
1. AVANT : ton Centre secondaire, trois Lanciers bleus sélectionnés juste à côté, dehors.
2. Un vrai clic droit sur le Centre secondaire (D813 Q2 B : des soldats qui ne portent rien garnissent, ils ne marchent plus vers le point du sol).
3. APRÈS : les trois Lanciers ont disparu de l'écran (entrés dans la garnison, 5 places), plus de cercle de sélection.
4. Trois Lanciers ennemis rouges à environ 15 m : le Centre secondaire garni tire des flèches sur eux.

Pré-vol (2026-12-12 13:24-13:25, agent FARAMIR-1320, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, branche clic-droit-1255 29ae49337, main 3735da8c7) : `preflight.ps1 secondary_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` FAIL (1) (même seule ligne en échec que forum_garrison : Abomination sans mesh, au démarrage) ; check PASS 44 s, sanity audit OK, 3 PNG, clic réel vu au journal. Le scénario vient de fort-garnison-1700 (0df879da4, rouge de SAURON-1700 : l'ancien clic droit déposait) ; sur cette branche il a ensuite repris hol.Units.Garrison (e9c56affa) : la version de clic-droit-1255 remet le vrai clic.
PNG OUVERTS et vus (`Saved_Tests\Screenshots\WindowsEditor\HOL` du worktree Faramir, 13:25) :
- secondary_garrison_before : le toit du Centre secondaire vu de dessus, 3 Lanciers bleus sélectionnés (cercles blancs) au nord, dehors ; panneau Lancier (3) en bas à gauche.
- secondary_garrison_after : le même centre, les 3 Lanciers ont disparu, plus de cercle ni de panneau Lancier (3).
- secondary_garrison_during : le toit du centre ; une flèche blanche en vol et une barre de vie verte au bord nord du toit ; les Lanciers rouges sont en grande partie cachés par le panneau des notes (faiblesse du cadrage : l'ennemi se voit mal, la flèche se voit).
NON VÉRIFIÉ : son ; passage de l'avertissement « Abomination sans mesh » (preflight PASS) ; cadrage de secondary_garrison_during (ennemis sous le panneau de notes) ; clic droit d'un porteur d'une ressource acceptée sur un Centre secondaire ; sur un client réseau ; sortir la garnison.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 secondary_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse (utilisateur, 2026-12-18 17:2x) : « works mais les fleches sont super lentes » -> OK + REGLAGE (vitesse de dessin des fleches) ; meme cause probable que forum_garrison : le scenario force hol.Arrow.SlowMotion 4 (secondary_garrison.txt:31). Fiche close, archivee dans Docs\Archive\Retours_2026-12-18\ (REPONSES-1720).
