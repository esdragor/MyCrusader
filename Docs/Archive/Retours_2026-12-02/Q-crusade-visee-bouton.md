# [RÉPONDU 2026-12-02 : ni A ni B ni C, la croisade vise un BÂTIMENT ennemi, jamais le sol (ARWEN-1940) ; à archiver] Q-crusade-visee-bouton : la touche Q de la croisade doit-elle viser une cible (clic sur le sol) ou appeler tout de suite ?

Contexte : l'utilisateur a dit sur l'essai crusade_button « le bouton existe mais le clic de cible ensuite ne fait rien ». Le code (D948) envoyait l'appel au clic sur Q, sans visée ; la règle du GDD (AppelDeCroisade.md : « Le joueur désigne une cible ») et D88 demandent une cible.

Option A (code, branche essais-1520 b363afb7) : Q arme la visée (mode 103), le clic sur le sol est la cible (`hol.Crusade.Request X Y`, rassemblement à la citadelle la plus proche, D96) ; l'appel n'est fait qu'au clic.
Option B : Q appelle tout de suite sans cible (ancien comportement, le serveur choisit le rassemblement) ; le clic ensuite ne fait rien.
Option C : Q arme la visée ET un second appui sur Q (ou clic sur le bouton) appelle sans cible.
Autre : ...

Recommandation : A (c'est la règle écrite du GDD et l'attente de l'utilisateur).
Valeur par défaut codée : A. Retour à B = une ligne : HOLCommandGridAction.as, Decide, branche CrusadeCall (`Result.Kind = Send`, sans AimMode).
Reste : le retour visuel de la visée (curseur, cercle de portée) n'existe pas pour le mode 103 (aucune portée) ; Échap / clic droit désarment comme pour les autres modes (SetArmedMode(-1), HOLPlayerController.cpp:750).

Reponse: ni A ni B ni C (D1033) : la croisade vise un BÂTIMENT ennemi, jamais le sol ; clic sur le sol refusé, visée gardée ; remplace D948 (utilisateur, 2026-12-02 ; trouvée en Docs/GDD/Factions/Templiers/AppelDeCroisade.md:40 et :107, ajoutée le 2026-12-10)
