# [OK SAUF BUG] E-forum_garrison : 3 Lanciers entrent dans le Forum du joueur (garnison de 10 places) et le Forum tire des flèches sur trois ennemis proches
Reponse: OK SAUF BUG (utilisateur, 2026-12-12) : "ne tire qu une fleche alors qu il y a 3 hommes dedans (ca devrait etre 4 du coup)" -> Retours\BUG-forum_garrison-fleches.md ; fiche gardee dans Retours\ tant que le bug est ouvert (REPONSES-1322)

STATUT : LOGIQUE SEULEMENT   (LOGIQUE SEULEMENT n'est jamais listé prêt ; le clic droit réel sur le Forum est un dépôt de ressources, pas une garnison : HOLPlayerController.cpp:1579-1598, lot C++)
GESTE: interne      (commande `hol.Units.Garrison MainCentre`, même RequestGarrisonUnits que le clic droit d'une tour ; pas de vrai clic possible sur le Forum aujourd'hui)
SON: non entendu   (lancé avec -nosound)
branches: garnison-1120

Règle (L7-6) : un essai de GESTE ou de SON reste LOGIQUE SEULEMENT tant que la ligne dit `interne` ou `non entendu`.

Ce que tu regardes (1 min, le scénario joue seul ; les étapes sont numérotées à l'écran) :
1. AVANT : ton Forum au centre, trois Lanciers bleus sélectionnés juste à côté, dehors.
2. APRÈS : les trois Lanciers ont disparu de l'écran (entrés dans la garnison du Forum, 10 places), plus de cercle de sélection.
3. Trois Lanciers ennemis rouges arrivent à environ 15 m : le Forum, parce qu'il est garni, tire des flèches sur eux (le Forum vide ne tire pas).

Pré-vol (2026-12-11 13:13-13:20, agent SAURON-1304, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, branche garnison-1120 26c049a94, avant la fusion de main) : `preflight.ps1 forum_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (check 22 s, sanity audit OK, 3 PNG). Fiche écrite par SAURON-1329 après la fusion de main (70a0d1dc8) ; le pré-vol sur ce tip fusionné reste à relancer (voir NON VÉRIFIÉ).
Vérifié par ARWEN-1700 (2026-12-11 17:0x, sans jeu) :
- Pourquoi le clic droit réel ne garnit pas : `AHOLPlayerController::OrderAt`, branche des dépôts HOLPlayerController.cpp:1579-1588 (bâtiment du joueur fini, `TakesDeliveries()` et `Accepts` non vide) rend la main AVANT la branche de garnison :1591-1598 (`HOLPlayerOrders::TakesGarrisonOrder`, cvar `hol.Garrison.RightClickEnters` 1) ; le Forum (`MainCentre`, BuildingTypes.csv) accepte (Food, Wood, Stone, Gold) : un clic droit de soldats sur ton Forum est donc un ordre « dépôt » (les non-porteurs marchent vers le point du sol), jamais une entrée. C'est la règle Q-garrison-ui Q2 défaut A (« les dépôts d'abord »), pas un oubli : mais pour un joueur, des soldats que l'on veut abriter dans le Forum ne peuvent pas y entrer à la souris. Question de design (garnir si les unités ne portent rien) : un fichier `Retours\Q-garrison-clic-droit.md` existe déjà (créé par un autre agent, non relu ici) ; rien n'est tranché par cette fiche.
- Valeurs du Forum dans BuildingTypes.csv de garnison-1120 : GarrisonSlots 10, BuildingAttack 5, intervalle 1,625 s, portée 3000 cm (30 m), BuildingFiresEmpty False : conformes au commentaire du scénario. Centre secondaire : 5 places.
- Le worktree Sauron (branche fort-garnison-1700) contient le tip de garnison-1120 (71b28402d, qui ajoute un test d'IA, pas du jeu) ; binaire du 15:46 à jour (Get-StaleBinaryProblem vide) ; `session_gate.ps1 -Phase Essay` : branche contenue ; la commande est reformulée ci-dessous (sans -Hidden, forme générée par essay_command.ps1) ; la forme de la commande était FAIL (corrigée ici : sans `-Hidden`, maintenant PASS) ; `session_gate.ps1 -Phase Essay` (17:05) reste à 2 FAIL qui ne viennent pas de la fiche : 54 fichiers de code différents de main (garnison-1120 non fusionnée : `git merge main` + build par l'intégrateur) et 1 fichier non commité dans le worktree Sauron (autre agent, non touché).
PNG OUVERTS et vus (par SAURON-1304 ; forum_garrison_during rouvert par ARWEN-1700, `Saved_Tests\Screenshots\WindowsEditor\HOL` du worktree Sauron, 13:19) :
- forum_garrison_before : le Forum du joueur au centre, 3 Lanciers bleus sélectionnés (cercles blancs) au nord du Forum, panneau Lancier (3) en bas à gauche.
- forum_garrison_after : le même Forum, les 3 Lanciers ont disparu (entrés dans la garnison), plus de cercle ni de panneau Lancier.
- forum_garrison_during (rouvert, vu) : le toit du Forum vu de dessus, une flèche blanche et brune sur le toit (en vol), DEUX Lanciers rouges visibles au nord (le troisième est hors cadre), aucune barre de vie lisible sur eux (la fiche d'origine parlait d'une barre de vie visible : corrigé) ; panneau « Inactifs : 0 », Population 3 / 175. Le chiffre « 4 flèches par salve = 1 + 3 occupants (D899) » vient du journal du scénario, pas de l'image.
NON VÉRIFIÉ : geste réel (clic droit sur le Forum = dépôt, jamais garnison) ; son ; scénario non rejoué avec play.ps1 ni preflight sur le tip fusionné avec main (DLL du 15:46 postérieure aux PNG du 13:19) ; la barre de vie des ennemis touchés et le nombre de flèches par salve à l'écran ; les valeurs (10 places Forum, 5 places Centre secondaire, flèche de tour) sont le défaut de Q-forum-garnison (A + A), pas validées par l'utilisateur ; sortir la garnison (case « Sortir tous ») non rejoué dans ce scénario ; Forum détruit avec garnison à l'intérieur.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Sauron\Tools\Scenarios\play.ps1 forum_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
