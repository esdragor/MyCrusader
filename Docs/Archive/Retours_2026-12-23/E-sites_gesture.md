# [À ESSAYER] E-sites_gesture : prendre un site sacré avec tes 2 Moines et voir l'anneau du site passer du gris sombre à ta couleur (SANS toucher souris ni clavier : le script sélectionne et donne l'ordre seul)

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 2 PNG ouverts et vus par l'agent GLORFINDEL-0805 sur main c2ed2d631 ; rien joué à la souris par un humain)
GESTE: réel      (le clic droit passe par les gestionnaires d'entrée : hol.Select.RightClickGround ; la sélection Ctrl+A est faite par hol.Select.Army, commande interne)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (main c2ed2d631 contient tout : glorfindel-v2-1115, v3-1235 et v4-1910 sont ancêtres de main)

Contexte : réponse précédente OK le 2026-12-21 (REPONSES-1755, archive `Docs\Archive\Retours_2026-12-21\E-sites_gesture.md`). Cette fiche est rouverte uniquement pour que `session_gate -Phase Essay` ait une fiche à vérifier sur le binaire à jour de main (prio:230).

Pré-vol (2026-12-23 08:08, agent GLORFINDEL-0805, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, main c2ed2d631) : `preflight.ps1 sites_gesture -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` PASS (95 s, 2 PNG ; WARN seulement : pas de ligne « Sanity: »). Binaire du 02:59 plus récent que le dernier commit de code (02:39). Sortie : Docs\Rapports\GLORFINDEL-0805-preflight-sites_gesture.txt.
PNG OUVERTS et vus :
- sites_gesture_avant : 2 Moines bleus minuscules au centre-bas ; 2 anneaux fins gris sombre (un à gauche, un à droite, celui de droite sous un bosquet) ; personne ne les tient ; un 3e arc gris sombre coupe le bas à droite de l'image.
- sites_gesture_apres : les 2 Moines sélectionnés (panneau « Moine Lumin. (2) », case R Sceau) sont au bord sud de l'anneau de droite, devenu BLEU ; l'anneau de gauche et l'arc du bas restent gris sombre ; Or 201.
NON VÉRIFIÉ : ce que dessine l'arc gris du bas (anneau de Forum supposé) ; l'anneau sous brouillard ou sur pente, la couleur d'un site tenu par un autre joueur en réseau, l'épaisseur et le gris « à l'œil » ; le .look dit « haut à droite / bas » alors que le cadrage montre droite et gauche ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. AVANT : tes 2 Moines au centre, 2 anneaux fins gris sombre (les 2 sites), personne ne les tient.
2. Ne touche ni souris ni clavier : le script fait seul Ctrl+A puis le clic droit sur le site de droite (derrière le bosquet) ; les Moines marchent dans la zone et le prennent (4 s).
3. APRÈS : l'anneau du site pris est BLEU (ta couleur), l'autre reste gris sombre ; un seul site tenu : pas de compte de victoire.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel\Tools\Scenarios\play.ps1 sites_gesture -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...` (par exemple l'épaisseur ou le gris de l'anneau).
Reponse: OK (utilisateur, 2026-12-23 11:3x, REPONSES-1134 ; joue sur le worktree C:\Users\baudo\Documents\HeroesOfLiberty-Legolas, branche essais-2312 = main 07cb44620 (docs seuls depuis 71519eb76), binaire du 11:01, Get-StaleBinaryProblem vide ; pre-vol PASS d ESSAIS-2312 : Docs\Rapports\LEGOLAS-2312-preflight-sites_gesture.txt du worktree Legolas)
