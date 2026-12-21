# [REPONDU OK 2026-12-21, REPONSES-1755, ARCHIVE] E-sites_gesture : prendre un site sacre avec tes 2 Moines et voir l anneau du site passer du gris sombre a ta couleur (SANS toucher souris ni clavier : le script selectionne et donne l ordre seul)

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 2 PNG ouverts et vus par l'agent RECETTE-1150 sur main 1c9f6c563 ; rien joué à la souris par un humain)
GESTE: réel      (le clic droit passe par les gestionnaires d'entrée : hol.Select.RightClickGround ; la sélection Ctrl+A est faite par hol.Select.Army, commande interne : toi tu fais vraiment Ctrl+A)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (glorfindel-v2-1115, glorfindel-v3-1235 et glorfindel-v4-1910 sont ancêtres de main 1c9f6c563, vérifié par git merge-base --is-ancestor le 2026-12-21)

Pré-vol (2026-12-21 11:49, agent RECETTE-1150, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, HEAD détaché sur main 1c9f6c563) : `preflight.ps1 sites_gesture -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (51 s, 2 PNG, 1 note ; WARN seulement : pas de ligne « Sanity: »), binaire à jour (Get-StaleBinaryProblem vide à 11:45). Sortie : Docs\Rapports\0-PREFLIGHT-RECETTE-1150-sites_gesture.txt. Journal : « Site rings: 2 | #0 (6000, 3000) ... owner -1 | #1 (6000, -3000) ... owner -1 » puis « Site 0: slot 0 takes it from slot -1 » puis « #0 ... owner 0 | #1 ... owner -1 ».
PNG OUVERTS et vus :
- sites_gesture_avant : 2 Moines bleus minuscules au centre-bas ; 2 anneaux fins gris sombre, un à gauche et un à droite (celui de droite en partie derrière un bosquet) ; personne ne les tient. Un 3e arc gris sombre, très grand, coupe le bas de l'image : le journal ne compte que 2 sites, c'est probablement l'anneau de tenue du Forum (HOLSelectionMarkers ForumRings), non vérifié.
- sites_gesture_apres : les 2 Moines sélectionnés (panneau « Moine Lumin. (2) », case R Sceau) sont au bord sud de l'anneau de droite, devenu BLEU ; l'anneau de gauche et l'arc du bas restent gris sombre ; Or 201.
NON VÉRIFIÉ : ce que dessine l'arc gris du bas de l'image (anneau de Forum supposé) ; l'anneau sous le brouillard, sur un terrain en pente, la couleur d'un site tenu par un autre joueur en réseau, l'épaisseur et le gris « à l'œil » ; le .look parle d'un anneau « du haut à droite » et d'un « du bas » : sur ce cadrage ce sont droite et gauche (à rectifier dans sites_gesture.look, hors de cette recette, aucun commit) ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. AVANT : tes 2 Moines au centre, 2 anneaux fins gris sombre (les 2 sites), personne ne les tient.
2. Ne touche ni souris ni clavier : le script fait seul Ctrl+A puis le clic droit sur le site de droite (derriere le bosquet) ; les Moines marchent dans la zone et le prennent (4 s).
3. APRÈS : l'anneau du site pris est BLEU (ta couleur), l'autre reste gris sombre ; un seul site tenu : pas de compte de victoire.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 sites_gesture -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...` (par exemple l'épaisseur ou le gris de l'anneau).

Reponse precedente (16:17, essai donne avec un geste a faire a la main) : BUG: le scenario a timeout (utilisateur, REPONSES-1620) ; cause : la selection videe venait du clic de l utilisateur, demande a tort par cette fiche (Fais Ctrl+A puis clic droit alors que le script fait les deux seul).
Reponse: OK (utilisateur, 2026-12-21 17:5x, REPONSES-1755 : rejoue sur le worktree Celeborn, branche bug-sites-1620, sans toucher souris ni clavier ; pas de bug du jeu ; texte d essai corrige dans Tools\Scenarios\sites_gesture.txt, main 3095b087c)
