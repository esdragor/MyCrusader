# [À RÉPONDRE] Sceau de lumière : le Moine commun (Templiers) le perd-il vraiment ?

Contexte : D1038 (Q-moine-commun-sceau-1110 = A) retire le Sceau de lumière au Moine commun ; seul le Moine Lumineux de l'Aube le garde. C'est un RETRAIT de capacité pour les Templiers (brief_commun 3h) : le code est derrière le cvar `hol.Monk.CommonCastsSeal` (branche aube-1520, FARAMIR-1155 : `IsSealCasterType`, HOLCommandGrid.cpp).

Options :
- A : retirer pour de bon (cvar à 0 par défaut) ; un Moine Templiers sélectionné n'affiche plus la case Sceau (R), le Moine reste un soigneur.
- B : garder le Sceau au Moine commun (cvar à 1, état actuel), le Moine Lumineux le garde aussi ; D1038 annulée.
- C : retirer aussi le Sceau côté script (`HOLCommandGridRules.as`) et les données, au lieu d'un simple filtre.
- Autre : ...

Recommandation : A (conforme à D1038) une fois le jeu d'essai du Moine Templiers revu.

Valeur par défaut codée : B (`hol.Monk.CommonCastsSeal` = 1, ancien comportement) tant qu'aucune réponse ; passer à A = changer le défaut de ce cvar à 0 (une ligne, HOLCommandGrid.cpp).

Reponse: A (utilisateur, 2026-12-08) : retrait definitif du Sceau de lumiere au Moine commun Templiers ; le cvar `hol.Monk.CommonCastsSeal` passe a 0 par defaut (HOLCommandGrid.cpp, branche aube-1520). Confirme D1038 ; GDD D1045 (Docs/GDD/Factions/OrdreDeLAube/ChevalierEtMoine.md).
