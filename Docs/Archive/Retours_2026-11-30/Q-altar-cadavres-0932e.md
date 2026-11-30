# [RÉPONDU 2026-11-30] Autel de sang : quels cadavres durent plus longtemps ?

Contexte : la règle script `HOLBloodAltar::CorpseLifetimeMs` allonge de 50 % le temps où un cadavre reste couché s'il est à moins de 30 m d'un Autel debout (jamais cumulé). Le branchement (GALADRIEL-0932e) doit choisir de QUELS Autels et de QUELS cadavres on parle ; le GDD 13.3 dit seulement « les cadavres durent plus longtemps dans son rayon ».

- **A. Cadavres du joueur propriétaire de l'Autel seulement** (défaut codé) : les morts de tes propres soldats près de ton Autel restent 45 s au lieu de 30 s ; les cadavres ennemis ne sont pas allongés. Lecture « les Légions réutilisent leurs morts ».
- **B. Tous les cadavres dans le rayon d'un Autel du joueur** : les morts ennemis près de ton Autel durent aussi, ce qui sert au futur nécromancien (relever n'importe quel corps) mais allonge aussi les cadavres visibles chez l'adversaire autour de son front.
- **Autre.**

Recommandation : A (le plus petit effet, un seul propriétaire par cadavre) tant que le nécromancien n'existe pas ; B quand les corps ennemis servent à relever.
Valeur par défaut codée : A (le siège du cadavre est celui des Autels lus, `UHOLSpecializationSubsystem::CorpseHoldExtraOf`) ; passer à B = lire les Autels de tous les sièges, une ligne.

Reponse: A (cadavres du propriétaire de l'Autel, 45 s au lieu de 30) (2026-11-30 ; D952).
