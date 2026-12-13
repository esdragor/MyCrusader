# [À RÉPONDRE] Quelles valeurs pour les Lices de l'Aube et le Monastère (palier 2, D124, D345) ?

Contexte : les cvar `hol.Lices.Option = -1` et `hol.Lices.KnightFasterPercent = 0` laissaient les Lices sans effet (le Chevalier Vertueux formé à la même vitesse). Le branchement existe déjà (HOLProductionSubsystem.cpp:152-161 -> HOLSpecializationBoardScript.ScriptTrainTimeMs -> HOLLices::KnightTrainTimeMs) ; il ne manquait que les valeurs (SAURON-1410, branche aube-lices-1410).

Question 1 : de combien le Chevalier Vertueux (22 s dans la table) est-il formé plus vite avec les Lices ?
- A : 25 % (22 s -> 16,5 s) ; le Paladin vaut 4 Chevaliers de plus par tranche de 66 s de Caserne.
- B : 15 % (22 s -> 18,7 s) ; effet discret, la voie de l'Acier se distingue peu de celle de la Foi.
- C : 35 % (22 s -> 14,3 s) ; la voie de l'Acier sort une armée de Chevaliers très vite.
- Autre : à préciser.

Recommandation : A (25 %, le chiffre déjà éprouvé par HOLLicesRules_Test.as).

Valeur par défaut codée : A. Option 0 (les Lices sont la première option du palier 2, le Monastère la seconde, hol.Honor.MonasteryOption = 1) et 25 %, dans `Config/DefaultEngine.ini` (hol.Lices.Option, hol.Lices.KnightFasterPercent) et `Script/Factions/HOLDawnValues.as` (LicesOption, LicesKnightFasterPercent) ; une ligne à changer chacune.

Question 2 : les deux autres effets du palier 2 (« Défi du Chevalier renforcé » des Lices, « soins meilleurs » du Monastère) : on les code avec quelles valeurs ?
- A : Défi +25 % de rayon (8 m -> 10 m) et durée inchangée ; Monastère : +25 % de PV soignés par les Moines Lumineux.
- B : Défi +4 s de durée (8 s -> 12 s) ; Monastère : +50 % de PV soignés.
- Autre : à préciser.

Recommandation : A (deux réglages en cvar, donnés par défaut, l'ancien comportement reste à 0 %).

Valeur par défaut codée : aucune pour l'instant (0 % = comme avant) ; le soin des Moines vit dans HOLHealProcessor.cpp (C++, lot C++ de la séance) ; le Défi se code en script (HOLKnightChallenge::CastChallenge passe déjà le rayon et la durée à la liaison C++) mais il lui manque l'état du siège (palier 2 appliqué) à l'appel (HOLRpcPlayer.as:1544 et HOLAIBrain.as:171 connaissent le Slot), travail non fait faute de binaire à jour (SAURON-1410).

Reponse: Q1 A (25 %, défaut de aube-lices-1410) ; Q2 A (Défi +25 % de rayon 8 m -> 10 m, durée inchangée ; Monastère +25 % de PV soignés par les Moines Lumineux ; aucun défaut codé : tâches prio:42 et prio:43 de Specialisations.md) ; D1058 (2026-12-13, utilisateur, session principale).
