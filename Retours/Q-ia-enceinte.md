# [À RÉPONDRE] Où l'IA pose-t-elle son enceinte (murs et portes) ? (prio:253 (2), D696)

Contexte : D696 veut que l'IA Normale et Difficile bâtisse « des murs et des portes », mais aucune règle de pose n'existe (FARAMIR-V4A, V4B : non codé, la géométrie de l'enceinte n'est pas tranchée). Les types existent (StoneWall, StoneGate / PalisadeGate dans BuildingTypes.csv), les engins de l'IA savent déjà viser les murs et portes ennemis (prio:253 (3), FARAMIR-V4B).

Options :
- A. Anneau autour du centre : un cercle de murs à rayon fixe autour du Centre principal, une porte face à l'ennemi le plus proche (bEnemyCentre). Coût en jeu : beaucoup de pierre tôt, l'IA ressemble à un joueur retranché ; ses paysans sortent par la porte.
- B. Goulot d'entrée : deux ou trois segments + une porte sur l'axe centre allié vers centre ennemi, à distance fixe du centre. Moins de pierre, enceinte ouverte sur les côtés (contournable) ; plus lisible à jouer contre.
- C. Rien de plus : l'IA n'a pas d'enceinte en D696 (elle garde ses tours et ses réparations) ; les murs restent au joueur.
- Autre : à préciser.

Recommandation : B (coût borné, lisible, réutilise la règle de ligne de mur existante HOLWallLine ; on le règle par un seul rayon).

Valeur par défaut codée : C (aucune enceinte posée par l'IA) tant que cette question n'a pas de réponse ; aucun code de pose n'a été écrit.
