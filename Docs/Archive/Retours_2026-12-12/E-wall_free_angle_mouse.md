# [À ESSAYER] E-wall_free_angle_mouse : tu poses trois murs de palissade à angle libre (~17°, ~2° qui s'accroche à l'horizontale, 45°), puis une Porte en cliquant À CÔTÉ du milieu de chaque mur : la porte prend l'angle du mur
Reponse: OK (utilisateur, 2026-12-12 ; essai joue, reporte dans Auto_Journey_Retours.md ; REPONSES-1322)

STATUT : VU À L'ÉCRAN (HALDIR-1108, 2026-12-08 11:34, rendu caché, pas la fenêtre du joueur) ; à jouer par l'utilisateur après la fusion de integ-169 dans main
GESTE: réel (Paysan sélectionné par hol.Select.ClickUnit, VRAIES touches hol.UI.Key A puis D = Palissade, vrai glisser hol.Mouse.Drag ; puis vrai clic hol.Select.Click un peu SOUS le milieu du mur et VRAIES touches A puis C = Porte de palissade ; journal « Key pressed : A / D / A / C » ; restent internes : la caméra hol.Camera.Focus et la mise en place des Paysans par hol.Units.Spawn)
SON: non entendu
branches: walls-1520   (integ-169 = main 28a494c2 + walls-1520 970b9a23, merge 599da7a1, puis scénario 526a315b / 80496d0a)

Pré-vol (2026-12-08 11:34, agent HALDIR-1108, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Haldir, branche integ-169, main 28a494c2) : `preflight.ps1 wall_free_angle_mouse -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir` : check PASS (le scénario atteint ready, aucun avertissement ni asset manquant, Sanity OK, 6 PNG) ; seul FAIL du pré-vol = « fichier non commité » (corrigé par le commit 80496d0a juste après). Le 1er jet avait un 3e mur près de la base de l'IA : le clic sur le Paysan prenait un Paysan de l'IA (« Selection: none »), le 3e mur est maintenant à (-16000, -1500).
Journal (rejeu 11:34) : mur 1 `WALLDIAG pose yaw 75 for 13 pieces` (≈ 15° de l'axe nord-sud = environ 17° à l'écran) puis `RpcOrder: gate on an oblique wall: yaw 75 at (-18212, -2500)` ; mur 2 `WALLDIAG pose yaw 0 for 12 pieces` (accroché : le mur est droit) puis `RpcOrder: gate on wall accepted ... along X false` ; mur 3 `WALLDIAG pose yaw 45 for 13 pieces` puis `RpcOrder: gate on an oblique wall: yaw 45 at (-15800, -1600)` et `Gate construction started: retires 4 palisade pieces (oblique wall, yaw 45, 4 found, sub-division 4)`. Bois 20182 / 20172 (-10 la porte) / 20157 / 20147 (-10) / 20123 / 20117 (-6).
PNG OUVERTS et vus :
- wall_free_angle_mouse_17_wall : un mur de palissade fini incliné d'environ 17° (pieces bleues alignées sur une droite montante, ni escalier ni 45°), le Paysan au bout ; Bois 20182.
- wall_free_angle_mouse_17_gate : la fondation de la porte (cadre clair) posée dans le mur incliné, tournée comme lui, pièces voisines debout ; Bois 20172.
- wall_free_angle_mouse_2_wall : un mur fini presque horizontal, parfaitement droit (accroché), pas d'escalier ; Bois 20157.
- wall_free_angle_mouse_2_gate : fondation de la porte (cadre clair) au milieu du mur horizontal, pièces de part et d'autre debout ; Bois 20147.
- wall_free_angle_mouse_45_wall : un mur fini à 45° (pieces tournées en diagonale du sud-ouest au nord-est) ; Bois 20123.
- wall_free_angle_mouse_45_gate : le bloc de porte est dans le mur à 45°, 4 pièces retirées, le reste du mur debout de part et d'autre ; Bois 20117.
Ce qu'il faut regarder : (1) un glisser un peu oblique donne un mur DROIT à cet angle (pas une marche d'escalier ni la direction à 8 sens) ; un glisser presque horizontal s'accroche à l'horizontale ; (2) la Porte, visée un peu à côté du milieu du mur (pas pile dessus), se pose DANS le mur, tournée comme lui, et non devant en travers à 90° ; (3) les pièces voisines restent debout, sans fente.
Verdict attendu : OK si les trois portes sont dans leur mur et tournées comme lui ; BUG ou REGLAGE sinon.
NON VÉRIFIÉ : le son ; le geste fait à la main par un humain (le glisser est un hol.Mouse.Drag en fractions du viewport) ; le fantôme PENDANT le glisser ; sur les captures 17° et 2° les pièces sous la porte sont encore debout (elles disparaissent au premier travail du Paysan : `Gate construction started` n'est lu au journal que pour le 45°) ; rendu caché ; la porte est un provisoire du moteur (Placeholders.txt) ; la valeur d'angle exacte du mur 1 est lue au journal par le lacet (75 = 15° de l'axe), pas par une mesure à l'écran.

Commande complète (règle 13, copiable telle quelle) : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 wall_free_angle_mouse -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
