# [À ESSAYER] E-wall_gate_camps : une porte de palissade dans un mur de 60 m laisse passer ton Paysan, pas celui de ton coéquipier ni celui de l'ennemi (clé wall_gate_camps)
Reponse: OK (utilisateur, 2026-12-12 ; essai joue, reporte dans Auto_Journey_Retours.md ; REPONSES-1322)

STATUT : LOGIQUE SEULEMENT   (jamais listé prêt : geste interne ; aucun préflight PASS sur la DLL du 16:23 pour wall_gate_camps ; le jeu n'a pas été relancé par ARWEN-1700, consigne de la vague 5 : aucun lancement)
GESTE: interne      (le mur, la porte et les marches sont posés par des commandes `hol.Wall.PlaceLine`, `hol.Wall.GateOnWall`, `hol.Units.Move` ; aucune vraie touche ni vrai clic ; le modèle d'un geste réel est `Tools\Scenarios\neutrals_qground.txt`)
SON: sans objet   (le passage d'une porte n'a aucun son attendu)
branches: walls-1520

Règle (L7-6) : un essai de GESTE reste LOGIQUE SEULEMENT tant que la ligne dit `interne`.

Ce que tu regardes (3 min, tu ne fais rien : le scénario joue seul, le texte à l'écran numérote les étapes) :
1. Un mur de palissade de 60 m est posé et fini, ligne bleue continue ; au milieu, une porte (un tronçon plus bas et plus clair).
2. Ton Paysan, à l'ouest du mur (en haut de l'écran), reçoit l'ordre d'aller à l'est : il doit passer PAR la porte, en environ 2,5 s, et se retrouver de l'autre côté.
3. Le Paysan de ton coéquipier (IA verte, même équipe) reçoit le même ordre : il ne doit pas traverser la porte, il longe le mur et le contourne par le bout (environ 9 s) ; à 4 s il est encore à l'ouest.
4. Le Paysan de l'ennemi (IA rouge) : pareil, à 4 s encore à l'ouest du mur.
5. Seconde commande, même idée avec des groupes de 10 Paysans par camp (marche en bloc) : aucun Paysan ennemi ni coéquipier à l'est à 4 s, le groupe du propriétaire à l'est à 10 s.

Résultat de vérification de cette session (pas un essai VU) :
- Scénario à un Paysan par camp : dernier rejeu caché 14:31 (CELEBORN-1421, walls-1520 @ d2752e536, DLL d'avant 637506fad) + `wall_gate_camps_check.ps1` PASS : propriétaire #22 à l'est (-16561, -40), coéquipier #23 à l'ouest (-18095, 3070), ennemi #26 à l'ouest (-18094, -3103) ; il contourne par le bout sud. Sur la DLL actuelle du 16:23 (tip 637506fad), ce scénario n'a PAS été rejoué.
- Scénario de groupes `wall_gate_camps_group` (DLL du 16:23, Docs\Rapports\0-VERIF-CELEBORN-1550.txt, 16:50) : propriétaire OK (10 sur 10 Paysans à l'est), ennemi OK (0 sur 10), coéquipier FAIL : 1 Paysan sur 10 à l'est, #51 en (-17910, -3275). Ce point est au SUD du bout du mur (le mur va de y -3000 à y 3000) : lecture probable = un contournement légitime par le bout sud en 4 s (les Paysans du groupe partent de y -600 à 600 : ceux du sud ont jusqu'à 6 m de moins à parcourir que le Paysan unique pour atteindre le bout sud du mur), pas un passage par la porte ; NON PROUVÉ (aucune trace de #51, aucun PNG de lui). Le seuil du contrôle (`x > -18000` à 4 s, sans regarder y) est trop strict pour un groupe qui part près du bout du mur ; ne pas le corriger dans l'agent (hors périmètre, Celeborn est un support de lancement).

PNG OUVERTS et vus (Celeborn, Saved\Screenshots\WindowsEditor\HOL) :
- wall_gate_camps_gate (14:31) : longue ligne de palissade bleue avec la porte au milieu (tronçon plus bas), un Paysan bleu sélectionné au pied de la porte, texte « 1. mur ... 2. La Porte est posée ». Vu.
- wall_gate_camps_owner (14:31) : texte « 3. LE PROPRIETAIRE », Paysans bleus au nord (ouest) du mur ; le Paysan du propriétaire à l'est N'EST PAS dans le cadre (la caméra reste centrée sur le mur, l'est est sous le panneau du bas) : la preuve est le journal (#22 à l'est), pas l'image, alors que le `.look` promet « le Paysan du propriétaire à l'est de la porte ». À corriger dans le scénario (caméra vers l'est avant la capture) : réglage de scénario, non fait ici.
- wall_gate_camps_ally (14:31) : texte « 4. LE COEQUIPIER », quelques petits points bleus au nord du mur, rien au sud : cohérent avec « pas passé », mais trop petit pour être une preuve visuelle.
- wall_gate_camps_enemy (14:31) : texte « 5. L ENNEMI », un Paysan vert (celui du coéquipier) au nord du mur ; le Paysan rouge de l'ennemi n'est pas visible dans le cadre.
- wall_gate_camps_group_ally (16:50, DLL actuelle) : groupe bleu du propriétaire près de la porte côté ouest, groupe rouge de l'ennemi en course dans l'arène à l'ouest ; le groupe vert du coéquipier n'est pas dans le cadre (rien de lisible sur #51). Vu.
NON VÉRIFIÉ : le passage à la porte à la vue (les images ne montrent pas qui est de l'autre côté, seul le journal le dit) ; wall_gate_camps sur la DLL actuelle (tip 637506fad, correctif des marches en bloc) ; le groupe du coéquipier (1 Paysan à l'est, #51, probablement un contournement par le bout sud) ; la porte et un coéquipier réel (humain) ; un geste réel (vraie touche + vrai clic) ; `session_gate.ps1 -Phase Essay -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn -Essay wall_gate_camps` = FAIL « 37 fichier(s) de code différent de main » (walls-1520 n'a pas reçu main : l'intégrateur fait `git merge main` + build avant de donner la commande ; ce FAIL ne dit rien du passage de la porte) ; aucun préflight `preflight.ps1 wall_gate_camps` PASS sur la DLL du 16:23.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande (un Paysan par camp) : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn\Tools\Scenarios\play.ps1 wall_gate_camps -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn`
Lancer UNE commande (groupes de 10 Paysans par camp) : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn\Tools\Scenarios\play.ps1 wall_gate_camps_group -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn`
Durée : environ 1 min 30 chacune (le groupe : environ 110 s). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...` (par exemple : le seuil du contrôle de groupe, qui devrait ignorer les Paysans passés au-delà du bout du mur, ou la caméra de la capture owner).
