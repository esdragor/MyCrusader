# [RÉPONDU 2026-11-30] Le Prêcheur de croisade exige la voie Foi au palier 2 (FARAMIR-1329b)

Contexte : D133 / D683 disent que le choix d'une commanderie débloque son unité. Le palier 1 est verrouillé (`HOLSpecUnlock`, D893), mais le Prêcheur de croisade (Foi, palier 2) se produit aujourd'hui à la Chapelle SANS avoir choisi la Foi au palier 2.
Le correctif (branche `faramir-next-1329b`, règle `HOLSpecUnlock::TierOfLaneUnit` + `CanProduce`) le verrouille comme les unités du palier 1 : il RETIRE donc au joueur Templier la possibilité de produire le Prêcheur sans choix de voie.

Options :
- A (défaut codé, recommandation) : le Prêcheur exige Foi au palier 2, case grisée avec l'infobulle « Voie Foi requise : à choisir au palier 2 » ; cohérent avec le palier 1 et avec D683.
- B : le Prêcheur reste libre à la Chapelle (D133 lu comme « contingent seulement » : la voie ne décide que du contingent de croisade). Il suffit de ne pas fusionner la branche.
- C : Autre (à préciser).

Conséquence en jeu (A) : un Templier qui choisit Fer ou Pierre au palier 2 ne forme plus de Prêcheur ; la croisade ne grossit plus en marchant sans la Foi.
Valeur par défaut codée : A sur la branche `faramir-next-1329b` seulement (rien dans `main` tant que la branche n'est pas fusionnée) ; revenir à B = ne pas fusionner, ou retirer la ligne `CrusadePreacher` de `LaneOfUnit`.

Reponse: A (voie Foi exigée au palier 2) (2026-11-30 ; D947).
