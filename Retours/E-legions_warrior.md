# [À ESSAYER] E-legions_warrior : tu cliques la Caserne des Légions, E produit un Guerrier damné, tu cliques son corps, la case Rage (E) lance la rage nécrotique (10 s, case grisée qui compte les secondes), puis la case compte les 40 s de recharge

STATUT : VU À L'ÉCRAN (ARWEN-0932c, 2026-11-29 10:14, rendu caché 1066x600 puis 1920x1080, SUR main 1192fe5 ; les 4 PNG du .look ouverts : 3 en planche-contact, le 1080 seul)
GESTE: réel (vraie touche E hol.UI.Key E pour produire puis pour la Rage, sélection de la Caserne hol.Select.ClickGround et du guerrier hol.Select.ClickUnit ; RESTE INTERNE : le clic souris sur la case Rage de la grille n'est pas rejoué, la touche E le remplace (aucun verbe de scénario pour un clic de grille, voir le .txt étape 5) ; caméra hol.Camera.FocusNear et mise en place hol.Cheat.* / hol.Units.SpawnHere internes)
SON: non entendu
branches: main (le recadrage 18364a9 de legions_warrior est DANS main : git merge-base --is-ancestor 18364a9 1192fe5 = oui)

Pré-vol (2026-11-29 10:14, ARWEN-0932c, C:\Users\baudo\Documents\HeroesOfLiberty-Haldir = integ-127 à main 1192fe5, binaire à jour) : `preflight.ps1 legions_warrior -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir` PASS (12 s d'attentes explicites, 0 waitkey, 4 PNG, 0 warning, HUD sans chevauchement sur 5 rapports, sanity OK ; sortie Docs\Rapports\ARWEN-0932c-preflight-legions_warrior.txt). Durée du scénario : environ 1 min (< 3 min).
PNG OUVERTS et vus :
- legions_warrior_button : Guerrier damné sélectionné (corps cliqué), bloc du bas « Guerrier damné / Vous / PV 130/130 », grille : case E « Rage » active (claire), les autres vides ; niveau 5 du héros et minicarte visibles.
- legions_warrior_rage : après la touche E, bloc « Guerrier damné », ligne verte « Rage nécrotique 9 s », case E grisée « Rage 10 s » ; le guerrier est minuscule à l'angle de la Caserne : la teinte rouge sombre n'est PAS distinguable à cette taille (voir NON VÉRIFIÉ).
- legions_warrior_after : « Rage nécrotique » disparue du bloc, PV 106/130 (le combat contre la Lance de l'Aube a eu lieu), case E grisée « Rage 22 s » (recharge qui décompte) ; la Lance de l'Aube morte (rouge) à côté du guerrier.
- legions_warrior_1080 : fenêtre 1920x1080, Guerrier damné toujours sélectionné, PV 106/130, case E grisée « Rage 27 s », grille 4x3 et bloc entiers, rien de coupé ni de chevauché (le journal dit : no HUD panel covers another).
NON VÉRIFIÉ : le son ; la teinte rouge sombre du guerrier pendant la rage (guerrier trop petit sur le PNG ; seuls la ligne « Rage nécrotique 9 s » et la case grisée la prouvent) ; le clic souris sur la case Rage (touche E à la place) ; rendu caché, pas la fenêtre du joueur ; mannequin du Guerrier damné et de la Lance provisoires (Placeholders.txt).

Lancer UNE commande (main 1192fe5, binaire à jour : worktree de Haldir tant qu'il reste sur integ-127 ; la copie principale demande d'abord Tools\build.ps1) : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 legions_warrior -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
