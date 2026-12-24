# [RÉPONDU 2026-12-24] Croisade face aux murs : que mesurer pour D141, et comment cadrer les scénarios

Contexte : ELROND-0235a a rejoué crusade_wall (enclos + porte posée par le propriétaire) et crusade_wall_far le 2026-12-24. Les croisés marchent (8 sur 8) : ils passent par la porte de leur propre camp (aucun mur ni porte ne perd de PV), donc D141 (« attaquer la porte ou le pan de mur le plus proche ») n'est pas exercé : une porte ennemie ne se pose par aucun cheat. De plus la caméra des deux scénarios ne montre pas les croisés (crusade_wall_t15/t30/t60 : seul le Paysan et le mur ; crusade_wall_far_* : le haut des deux Citadelles, croisés partis à 4500 cm dès t5).

## Question 1 : D141 (porte ou mur le plus proche) se mesure comment ?
- A. Enclos posé par le slot 1 (ennemi) sans porte : un cheat `hol.Wall.PlaceLine ... <slot>` à ajouter (C++, lot groupé), puis rejeu ; on voit si les croisés attaquent un pan.
- B. Garder le constat actuel (D141 non exercé), le noter dans le GDD comme « non testé en jeu » et passer.
- C. Test script sur la règle de choix (HOLWallLine::GatePassesUnit et chemin ennemi) sans monde.
- Autre.
- Recommandation : A (seul moyen de voir un croisé frapper un mur). Défaut codé : B (aucun code).

## Question 2 : cadrage caméra des scénarios de croisade
- A. Les scénarios suivent le groupe de croisés (`hol.Camera.Focus` sur la position lue au journal avant chaque capture ; zoom large pour `_far`).
- B. Captures au point d'arrivée seulement (cible), caméra fixe sur la cible.
- C. Laisser tel quel (le journal `Units report` fait foi, les PNG servent de décor).
- Autre.
- Recommandation : A. Défaut codé : C (scénarios inchangés).
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : Q1 = A : cheat `hol.Wall.PlaceLine ... <slot>` (lot C++) puis rejeu de `crusade_wall` avec un enclos ennemi sans porte ; Q2 = A : caméra qui suit le groupe (`hol.Camera.Focus`, zoom large pour `crusade_wall_far`), déjà faite (37f4b26e2, elrond-v13-0225). Décision D1124 (`Docs\GDD\Factions\Templiers\AppelDeCroisade.md`), tâche prio:18 (travail). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
