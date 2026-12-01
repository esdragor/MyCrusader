# [LOGIQUE SEULEMENT] E-crusade_call : appel de croisade Templier vers une cible (hol.Crusade.Request <X> <Y>), rassemblement a la citadelle debout la plus proche

STATUT : LOGIQUE SEULEMENT   (preflight.ps1 non joue dans la fenetre de l'agent : il rejoue le scenario 3 min de plus ; l'appel est dans le journal, pas a l'ecran)
GESTE: interne      (commande de console hol.Crusade.Request ; le bouton de la grille / la touche de l'appel n'existent pas encore)
SON: sans objet
branches: crusade-call-1435

Rejeu (2026-11-29 15:53, agent SAURON-1435c, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron) : `play.ps1 crusade_call -Hidden` ; le jeu s'est ferme tout seul apres 23 s (dernier pas `quit`).
Journal (LogHOLMatch) :
- `RpcCrusade: slot 0 call made true troops 10 gold 500` (deux Citadelles debout ; 8 troupes avec une seule : la taille suit les citadelles, D139)
- `RpcCrusade: slot 0 target -12500.0 -7500.0 rally -12800.0 -6000.0 citadel true` : le rassemblement est a la Citadelle B (la plus proche de la cible), pas a la Citadelle A (-12800 2400) ni au centre (-16300 0).
PNG OUVERT et vu :
- crusade_call_made : deux Citadelles Templieres (blocs bleus, gauche et droite de l'image), le centre en bas ; le panneau du scenario affiche la note 1/2 (note 2/2 non rafraichie a la capture). L'appel lui-meme n'a pas d'effet visible a l'ecran (aucun appel de grille, aucun croise a l'image).
NON VERIFIE : bouton / touche de l'appel au geste reel (a faire), spawn et marche des croises vers le rassemblement (lot C++ Templiers), preflight.ps1 ; les Citadelles sont des formes du moteur (Placeholders.txt).

Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Sauron\Tools\Scenarios\play.ps1 crusade_call -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Recette RECETTE-1435 (2026-11-29 17:2x, agent RECETTE-1435, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, branche recette-1435 = main a173da7, binaire reconstruit 17:17 (build PASS 158 s, Get-StaleBinaryProblem vide)) : `preflight.ps1 crusade_call -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` PASS (35 s, Sanity OK) ; PNG crusade_call_made OUVERT et vu : deux Citadelles Templières (blocs bleus, gauche et droite, formes du moteur), la note 1/2 seule (la 2/2 n'est pas rafraîchie à la capture), l'appel n'a aucun effet à l'écran. Journal : « RpcCrusade: slot 0 call made true troops 10 gold 500 » et « RpcCrusade: slot 0 target -12500.0 -7500.0 rally -12800.0 -6000.0 citadel true » (rassemblement à la Citadelle B). Le .look disait encore « rally 3500 2500 » : corrigé en -12800 -6000. RESTE LOGIQUE SEULEMENT (GESTE interne, aucun bouton) : jamais compté prêt, aucune commande donnée à l'utilisateur.
Rejeu croisade ARWEN-1726 (2026-12-01 17:3x, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen) : NON REJOUE. session_gate -Phase Essay -Essay crusade_call = FAIL : FAIL E-crusade_call.md : le -Root de la commande differe du -Root du gate (HeroesOfLiberty-Sauron / HeroesOfLiberty-Arwen) : la commande donnee n est pas celle du worktree verifie. Regle : FAIL = rien n est rejoue (crusade_button non lance). GESTE reste interne, SON sans objet, aucune branche gardee vue ici. Pour lever le FAIL : remplacer le -Root Sauron de la commande de cette fiche par celui du worktree qui rejoue (decision de la principale).
