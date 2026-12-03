# [À RÉPONDRE] Q-necro-levee-touche : touche et case de la levée des cadavres du Nécromancien

Contexte : la levée (D1029 = A) est codée sur la branche legions-int-2206 (GALADRIEL-2230) : un cadavre à 12 m au plus devient un Lancier squelette après 3 s de canal (2,25 s avec la Tour). La touche et la case ne sont pas décidées (D1029).

- A : case V (cellule 11, dernière de la 3e rangée W X C V), à côté de la Malédiction (X). DÉFAUT CODÉ (`HOLCommandGridRules::GetRaiseCorpseCell`, une ligne).
- B : case C (cellule 10).
- C : une autre case (à dire).
- Autre.

Conséquence en jeu : une seule case change, aucune autre règle ; la case est visible seulement avec un Nécromancien sélectionné.
Recommandation : A (V).
Deuxième point à confirmer : le « Squelette » levé est le Lancier de la faction (type `Spearman`, « Lancier squelette » de FactionOverrides.csv), faute de ligne `Skeleton` dans UnitTypes.csv (`HOLRaiseOrder::SkeletonType`, une ligne).
Reponse: A (case V ; Squelette = Lancier de la faction ; utilisateur, 2026-12-03 ; D1037, deja code)