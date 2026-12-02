# [A REFAIRE, NON DONNE : D1033 pas dans main] E-crusade_button : Q sur le Forum arme la visee de la croisade ; clic sur un batiment ennemi = la croisade part, clic sur le sol ou sur ton Forum = refuse (ligne courte)

STATUT : VU À L'ÉCRAN
GESTE: réel      (vrai clic gauche sur le Forum puis vraie touche Q par hol.UI.Key ; aucune commande hol.Crusade.*, aucun clic sur le sol)
SON: non entendu   (lancé avec -nosound par l'agent ; l'essai n'a pas de son attendu)
branches: essais-1520
ARWEN-2230b (2026-12-03 00:0x, Arwen essais-1520 4c6d44f0) : scenario REFAIT pour D1033 (crusade_button.txt/.look : Q arme la visee, clic sol refuse, clic Forum propre refuse, clic Forum ennemi = RpcCrusade target 16400 0 + call made, retour camera : 6 croises au rassemblement) ; preflight PASS (31 s), 6 PNG lus, Sanity OK ; cet essai n'est PAS donne : main ne contient pas D1033 (95be7486 absent de main) et le gate Essay donne 1 FAIL (code de essais-1520 different de main). A redonner apres l'integration de 95be7486 et 4c6d44f0 dans main : session_gate -Phase Essay -Essay crusade_button sans FAIL, puis rejouer. La Reponse: BUG ci-dessous date de l'ancien comportement (appel sans cible).

Pré-vol (2026-12-02 18:44, agent ARWEN-1840, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, essais-1520 = main d2cff01e + 1ecdc4fd) : `preflight.ps1 crusade_button -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` PASS (25 s, Sanity OK, 2 PNG). Avant le correctif de crusade_button.txt L24 (waitlog 'Q: Croisade' au lieu de 'HUD cells: Q: Croisade', car la case A Frère convers précède Q), le même pré-vol était FAIL à 18:43 (timeout au pas 28).
PNG OUVERTS et vus :
- crusade_button_grid : le Forum Templier (grand bâtiment au centre, caméra à 3000 cm) est sélectionné (panneau « Forum », PV 2400 / 2400, Vies 3) ; sur la grille, A « Lay Brother », Q « Croisade » (non grisée), S/D/F « Voie A/B/C du palier 1 », W « Cloche d'alarme Bientôt ; ressources 5200 partout, Population 3 / 70.
- crusade_button_called : même cadre après la vraie touche Q ; l'or reste à 5200 (D963) et la Population à 3 / 70 ; un groupe de croisés bleus apparaît devant le Forum (bas de l'image) ; la note 2/2 du panneau n'est pas rafraîchie (le panneau affiche encore 1/2).
Journal : `HUD cells: A: Lay Brother; Q: Croisade; S: Voie A du palier 1; ...` ; `Key pressed: Q` ; `Grid: crusade call` ; `RpcCrusade: slot 0 call made true troops 6`.
Gate (18:44) : `session_gate.ps1 -Phase Essay -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen -Essay crusade_button` : commande exacte PASS, tip de essais-1520 PASS, worktree propre PASS, binaire PASS ; 1 FAIL : Script/AI/HOLAITech.as et HOLAITech_Test.as de essais-1520 diffèrent de main (commits d'autres agents sur la branche, hors de cet essai). A lever : intégrer 1ecdc4fd (crusade_button.txt seul) dans main, puis rejouer depuis un worktree = main + ce commit.
NON VÉRIFIÉ : la marche vers une cible (aucune cible dans ce scénario, voir E-crusade_call), le son, les croisés sont des formes du moteur (Placeholders.txt), la note 2/2 du panneau non rafraîchie à la capture.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 crusade_button -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse: BUG: le bouton croisade existe mais quand je clique quelque part, ca a l'air de rien faire (utilisateur, 2026-12-02, apres la seance de 17:15) ; tache prio:2 dans AppelDeCroisade.md ; diagnostic en cours DIAG-CROISADE-1905 (ENREG-1925)
