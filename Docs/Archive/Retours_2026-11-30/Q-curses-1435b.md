# [RÉPONDU 2026-11-30] Malédiction du Nécromancien : valeurs et bouton (GALADRIEL-1435b)

Contexte : la règle (`HOLNecroCurse::Decide`), la ligne `UnitAbilities.csv` NecroticCurse et l'appel serveur (`ServerCastUnitAbility`, id `NecroticCurse`) sont faits côté script / données ; il n'y a pas encore de bouton : la grille de commandes dépend d'un enum C++ (`EHOLGridCommandKind`, `HOLCommandGridReadLibrary.h` / `HOLCommandGrid.h`) et d'un drapeau de contexte C++ (« unité Nécromancien »), donc le bouton est dans le lot C++ de la séance.

Q1 - Valeurs de la malédiction (défaut = proposées, une ligne à changer chacune : `Tools/Data/Effects.csv` ligne NecroticCurse, puis `python Tools/Data/make_effects.py` ; recharge dans `Tools/Data/UnitAbilities.csv`, puis `python Tools/Data/make_unit_abilities.py`)
- A (défaut codé, recommandée) : -20 % de dégâts infligés, 8 s, rayon 8 m, recharge 40 s (comme la rage et le Sceau), +25 % avec la Tour.
- B : -30 % / 6 s / 8 m / recharge 30 s (plus courte, plus faible à subir).
- C : -15 % / 12 s / 6 m / recharge 60 s (longue, locale).
- Autre : à préciser.
Conséquences visibles : un Nécromancien qui maudit une mêlée fait baisser les dégâts ennemis de la valeur choisie pendant la durée ; la recharge dit combien de fois par combat.

Q2 - Bouton : où et quelle touche (défaut = A)
- A (défaut, recommandée) : une cellule de la grille du Nécromancien, texte « Malédiction » avec les secondes de recharge dessous (comme « Défi » du Chevalier), touche de la case libre de la ligne des capacités ; icône provisoire (cellule à texte, aucune texture) listée dans `Placeholders.txt`.
- B : même cellule, mais un clic de sol arme le lancer (portée = rayon) au lieu d'un lancer immédiat.
- Autre : à préciser.
Conséquences visibles : A lance au clic, sans visée (la zone suit le Nécromancien) ; B demande un second clic.

Recommandation : A et A.

Reponse: Q1 A (-20 %, 8 s, 8 m, recharge 40 s, +25 % avec la Tour) ; Q2 B (viser au sol, portée = rayon) (2026-11-30 ; D950).
Reponse: Complément (2026-11-30 vers 13:00 ; D958) : point visé hors de portée = le Nécromancien s'approche jusqu'à être à portée puis lance ; un nouvel ordre annule le lancer ; la recharge ne commence qu'au lancer.
