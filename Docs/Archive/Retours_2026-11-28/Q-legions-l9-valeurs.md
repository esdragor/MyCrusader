[À RÉPONDRE] Légions L9 : valeurs des quatre spécialisations (règles pures déjà en script, valeurs en paramètres)

Contexte : les règles de L9 sont écrites (Script/Factions : HOLPitEffectRules.as, HOLBloodAltarRules.as, HOLNecroTowerRules.as) ; aucun chiffre n'est tranché, ce sont des paramètres de l'appelant. Valeurs ci-dessous = défauts proposés (aucun n'est codé dans le jeu tant que le branchement C++ n'existe pas).

Q1. Autel de sang et Fosse des damnés (bâtiments, plusieurs exemplaires, sans cumul, LQ-14)
- A (défaut proposé) : Autel : cadavres +50 % de durée dans un rayon de 30 m ; Fosse des damnés : Guerrier damné -20 % de coût, rage +50 % de durée (15 s au lieu de 10 s, comme LegionsInProgress L4).
- B : Autel +100 % dans 20 m ; Fosse -30 % et rage +100 %.
- C : Autel +25 % dans 40 m ; Fosse -10 % et rage +25 %.
- Autre.
Conséquences en jeu : A = Assaut visible mais pas décisif (un cadavre de plus d'une minute par vague) ; B = zone d'Autel à tenir absolument (fragile, risque voulu) ; C = effet quasi invisible.
Recommandation : A. Lecture LQ-14 « actif tant qu'un exemplaire tient, sans cumul » codée telle quelle (test : deux exemplaires = un seul effet, la destruction du dernier retire l'effet).

Q2. Tour des nécromanciens (technologie, gratuite, appliquée après 30 s / 45 s, D684)
- A (défaut proposé) : levée 25 % plus rapide (4 s -> 3 s) ; malédictions +25 % de force.
- B : levée 40 % plus rapide ; malédictions +15 %.
- C : levée 15 % plus rapide ; malédictions +40 %.
- Autel / Fosse : pourcentages dans le même fichier de données que A, une ligne à changer.
Recommandation : A. Arrondi codé : le temps de levée s'arrondit vers le bas, la force des malédictions aussi.

Valeurs codées par défaut : paramètres d'appel uniquement (rien dans les données avant le lot C++ de branchement).
Reponse: A et A (2026-11-28 ; reporté en D933 du GDD)
