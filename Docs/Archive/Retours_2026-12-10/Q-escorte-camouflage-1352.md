# [RÉPONDU] Une unité tire-t-elle sur un ennemi caché par une zone de camouflage ? (GLORFINDEL-1352 / 1422)

Contexte : le combat vise avec `IsSeenBy` = `Vision->IsVisible` (la case du brouillard seule, `HOLCombatProcessor.cpp`, tours incluses), alors que l'escorte (`GetEnemiesNear`) et le filtre réseau passent par `GetCampsSeeingUnit` (brouillard ET zones de camouflage). Résultat : une unité inactive à côté d'un ennemi caché en zone de camouflage l'attaque d'elle-même (agression), alors que le joueur ne le voit pas ; l'escorte (Suivre) ne le fait pas, d'où le scénario `follow_escort_stealth` inconclusif.

Changement de règle de jeu (une unité ne tire plus sur ce que son camp ne voit pas) : placé derrière le réglage `hol.Combat.SeenByStealthZones` (0 = comportement actuel, 1 = le combat respecte les zones de camouflage). Branche `wallslots-1520`, deux commits (test rouge, correctif).

- Option A : 0 (défaut codé) : les unités et les tours tirent sur un ennemi caché en zone ; la zone ne protège que de la vue du joueur adverse, pas des tirs d'unités déjà proches. Rien ne change en jeu.
- Option B : 1 : unités et tours ignorent un ennemi caché en zone tant que son camp ne le voit pas (ils ne le visent plus, ne le poursuivent plus) ; la zone devient un vrai camouflage, une embuscade fonctionne, mais une unité peut se faire frapper sans riposter si elle ne voit pas l'attaquant ; l'escorte et l'agression sont enfin cohérentes.
- Option C : 1 pour les unités seulement, 0 pour les tours (les bâtiments gardent la case du brouillard) : demande de scinder le réglage en deux.
- Autre : à préciser.

Recommandation : B (cohérence avec l'escorte, la minicarte et le filtre réseau ; sans elle une zone de camouflage ne cache rien aux unités déjà posées à côté).
Valeur par défaut codée : A (`hol.Combat.SeenByStealthZones 0`, une ligne à changer dans `HOLCombatProcessor.cpp`).
Reponse: B (utilisateur, 2026-12-10 11:43)
