# [À RÉPONDRE] Suivi : Maj + clic droit sur un allié, et vision des suiveurs

Origine : GLORFINDEL-1241 (prio:217, REVUE-1122 items 7 et 9). Aucun comportement changé : le défaut codé est le comportement actuel.

## Q1. Maj + clic droit sur un allié : que doit faire Maj ?

Contexte : `AHOLPlayerController::OrderAt` (HOLPlayerController.cpp:1412-1561) lit `bShift` pour les soins, bâtiments, sources, mais l'appel `UHOLFollowBridge::NativeRightClickOnUnit` (ligne 1554) ne le reçoit pas : Maj + clic droit sur un allié démarre un suivi immédiat, comme sans Maj, et le suivi remplace la file d'ordres des unités.

- A. Rien (actuel) : Maj est ignoré, le suivi remplace tout.
- B. Maj + clic droit sur un allié = déplacement mis en file vers l'allié (pas de suivi), le suivi reste au clic droit simple.
- C. Maj = suivi mis en file : l'escorte démarre quand la file est vide.
- Autre.

Conséquence en jeu : A garde les unités qui perdent leur file en cliquant ; B donne un moyen de « passer près d'un allié » sans escorte ; C est le plus riche mais touche la règle `HOLFollowOrders.as`.
Recommandation : B (le plus petit, aligné sur AoE4 où Maj met en file sans changer le sens de l'ordre).
Défaut codé : A (comportement actuel, aucun réglage à changer).

## Q2. `GetEnemiesNear` sans filtre de vision : les suiveurs attaquent-ils ce qu'ils ne voient pas ?

Contexte : HOLUnitScriptLibrary.cpp `GetEnemiesNear` renvoie tout ennemi du rayon (gather simulation, sans brouillard) ; l'escorte (HOLFollowOrders.as) attaque donc un ennemi caché par le brouillard ou le camouflage, ce que le joueur ne verrait pas.

- A. Aucun filtre (actuel) : l'IA de l'escorte voit tout dans le rayon.
- B. Filtre brouillard : l'escorte ne réagit qu'aux ennemis visibles du joueur.
- C. Filtre brouillard + camouflage (zones de camouflage comprises).
- Autre.

Conséquence en jeu : A fait réagir des gardes du corps à des ennemis invisibles (avantage « fantôme ») ; B / C coûtent une lecture de la vision par ennemi du rayon.
Recommandation : C (cohérent avec le brouillard de guerre du GDD 7.3), à brancher dans la boucle de `GetEnemiesNear` après la décision.
Défaut codé : A.

## Item 8 (pas une question)

`PickFollowAt` avec `hol.Follow.OwnUnits 0` saute l'unité à soi et prend le coéquipier derrière : c'est le comportement voulu et testé (HOLFollowOwnUnitsTests.cpp:41, « an own unit drawn in front of a teammate is skipped, the teammate behind it is followed », GLORFINDEL-1122g). Aucun correctif.

Reponse (utilisateur, 2026-12-08) :
- Q1 : B : Maj + clic droit sur un allie = deplacement mis en file vers l'allie (pas de suivi) ; le suivi reste au clic droit simple. GDD D1046.
- Q2 : C : `GetEnemiesNear` filtre par brouillard + camouflage pour l'escorte (suiveurs). GDD D1047.
(Docs/GDD/Systemes/07_UnitesCombatEtControle/ControleEtOrdres.md)
