# [LOGIQUE SEULEMENT] E-wall_fine_block : une ligne de palissade en pièces de 1 m bloque un Paysan ; sur une ligne avec UN trou de 1 m, la mesure dit si le Paysan passe (résultat : il passe)

STATUT : LOGIQUE SEULEMENT
NON COMPTE (CELEBORN-1455, 2026-11-30) : le rejeu CELEBORN-1415 de wall_fine_block (-Hidden -Root Haldir, 88 pas, ligne A finie vue au PNG, WALLFINE gap crossed=1) a ete fait sur le binaire de Haldir pendant un changement de branche de la principale : NON COMPTE, a rejouer sur un build final de la principale avec son feu vert ecrit ; etat = LOGIQUE SEULEMENT (inchange).
GESTE: interne      (ligne posée par `hol.Wall.PlaceLine` : appel de ServerPlaceWallLine, pas de glisser à la souris)
SON: sans objet
branches: walls-fine-1124s

Règle (L7-6) : un essai de GESTE ou de SON reste LOGIQUE SEULEMENT tant que la ligne dit `interne` ou `non entendu`.

Pré-vol (2026-11-24 20:34, agent CELEBORN-1124sh, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn, branche walls-fine-1124s tip 621573a) : `preflight.ps1 wall_fine_block` PASS (47 s, 4 PNG).
Mesure (journal `WALLFINE gap crossed=1 unit #16 at (-18395, 249) line x -19450`) : sur la ligne B (pièces de 1 m, un trou d'une pièce à y -100..0), le Paysan parti de l'ouest (x -19800) est de l'autre côté de x -19450 après 5 s, au repos, sans détour par le bout de 15 m : le trou d'une sous-case de 1 m est FRANCHISSABLE. Ligne A (sans trou) : le Paysan de l'IA reste à (-17806, -3), il ne traverse pas.
PNG OUVERTS et vus :
- wall_fine_gap_after : une longue file de petites fondations de palissade (cadres), alignée ; le panneau du scénario cache le haut de l'écran, le trou de 1 m et le Paysan mesuré ne se distinguent pas à l'image (la mesure vient du journal, pas de l'image).
NON VÉRIFIÉ : 3 PNG sur 4 non ouverts (wall_fine_block_line, wall_fine_block_after, wall_fine_gap_line) ; geste réel du glisser non rejoué (hol.Wall.PlaceLine à la place) ; un Paysan passe un trou de 1 m, rien n'est dit d'une unité plus large (Hôte, engin) ; le design du trou (ligne B) n'est pas tranché ici (D898, D906).

Commande complète (règle 13) :
`powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn\Tools\Scenarios\play.ps1 wall_fine_block -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.

Retire de la liste [À ESSAYER] (ARWEN-1435a, 2026-11-29, tri à 6 au plus, Q11 / L28-9) : STATUT LOGIQUE SEULEMENT ; la fiche reste, rien n'est supprimé ; à repasser [À ESSAYER] quand la condition est levée (preflight PASS, PNG vus, branche dans main).
Recette independante GLORFINDEL-0900 (2026-12-23 09:03, glorfindel-v6-0800 = main c2ed2d631) : preflight.ps1 wall_fine_block PASS (55 s, Sanity OK, 7 pas, 13 unites), 4 PNG OUVERTS et vus : wall_fine_block_line = ligne A en cadres bleus et blancs de 1 m, continue, 5 Hommes d'armes devant le Forum, le Paysan a l'extremite droite avec le fantome ; wall_fine_block_after = ligne A finie, le Paysan de l'IA (rouge) reste a gauche, il n'a pas traverse ; wall_fine_gap_line = ligne B en deux files separees par un trou d'une sous-case (visible), le Paysan a droite ; wall_fine_gap_after = deux files + le trou, texte de la note 5 recouvre le haut. Journal : WALLFINE gap crossed=1 unit #17 at (-18996, -5) line x -19450 : le Paysan franchit le trou de 1 m (inchange). Geste : hol.Wall.PlaceLine (RpcOrder place wall line au journal), pas de glisser : reste LOGIQUE SEULEMENT.
