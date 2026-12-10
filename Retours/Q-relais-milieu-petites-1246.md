# [RÉPONDU] Relais du milieu des cartes Petites Fords et Couronne : égale distance impossible

Contexte (D1016, option B) : le relais du milieu sort des coulées de lave sur toutes les cartes (rouge puis vert dans `Tools\Tests\relay_middle_test.py`, branche integfix-2050, SAURON-1246) et, sur une carte à 2 places, se met à égale distance des deux bases. El Dorado Petite le fait. Les Gués Petite et la Couronne Petite n'ont pas de point libre en travers de l'axe (rivière, cuvette) : le relais y est hors de la lave mais pas à égale distance (Gués Petite 143 m / 190 m des deux bases, Couronne Petite 132 m / 208 m). D1016 dit de te montrer le meilleur emplacement avant de changer la carte.

Options :
- A. Garder l'emplacement actuel (hors lave, un côté 30 % plus proche). Aucun changement de carte ; un camp atteint le relais plus vite.
- B. Dégager le point en travers de l'axe : réduire la marge de l'eau des Gués et de la cuvette de la Couronne pour ce seul relais. Égalité exacte, mais le relais touche le bord de l'eau ou de la cuvette (à regarder sur `relays_map`).
- C. Placer le relais sur l'axe, au milieu exact entre les deux bases, et déplacer l'eau ou la cuvette (carte à refaire).
- Autre.

Recommandation : A pour l'instant (rien ne casse, le test nomme les deux cartes dans NO_EQUAL) ; B si l'écart se sent à l'essai des cartes Petites.

Valeur par défaut codée : A (`NO_EQUAL` dans `Tools\Tests\relay_middle_test.py` ; le retirer de la liste dès qu'un point égal existe).

Reponse: A (utilisateur, 2026-12-10 14:57) : garder l'emplacement actuel, NO_EQUAL reste dans relay_middle_test.py.
