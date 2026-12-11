# [À RÉPONDRE] Garnisonner un Forum ou un Centre secondaire au clic droit (D813 Q2 A, plan C++ de SAURON-1700)

Contexte : le Forum et le Centre secondaire acceptent les ressources, donc un clic droit d'unités dessus est toujours un ordre de DÉPÔT (`HOLPlayerController.cpp:1579-1588`, les dépôts passent avant la garnison, Q-garrison-ui Q2 A) : aucune unité n'y entre au geste réel (rouge vu : `secondary_garrison` 0df879da4, `forum_garrison` 6221d6c4d). D813 dit « on garnit par le bouton (ou Alt + clic droit, à confirmer) » ; il n'existe aujourd'hui ni bouton ni Alt.

## Question : quel geste garnit un bâtiment qui est aussi un dépôt ?

- **A (défaut du plan)** : Alt + clic droit garnit (avant la branche de dépôt) ; clic droit seul continue de déposer. Une ligne de C++ dans `OrderAt` (`IsInputKeyDown(LeftAlt/RightAlt)`), `hol.Select.RightClickGround <X> <Y> alt` pour le scénario.
- **B** : le clic droit garnit si aucune unité sélectionnée ne porte de ressource que le bâtiment accepte (sinon dépôt) : sans touche, mais le client doit connaître les charges (le serveur les connaît seul aujourd'hui) : plus de C++.
- **C** : un bouton « Entrer » dans la grille des unités, puis clic sur le bâtiment (mode de visée) : le plus visible, le plus de C++ et d'interface.
- **Autre** : à préciser.

Recommandation : **A** (une touche déjà annoncée par D813, aucun nouveau mode, le dépôt par défaut ne change pas).
Valeur par défaut codée : aucune (rien n'est codé : le geste interne `hol.Units.Garrison <Type>` reste la voie des scénarios jusqu'au lot C++).

Reponse: B (le clic droit garnit si aucune unite selectionnee ne porte de ressource que le batiment accepte, sinon depot ; sans touche ; le client doit connaitre les charges) (2026-12-11, utilisateur, interface de choix).
