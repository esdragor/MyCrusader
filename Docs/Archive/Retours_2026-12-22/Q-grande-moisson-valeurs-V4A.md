# [À RÉPONDRE] Grande Moisson du Seigneur Damné : soin par exécution, élites, Moisson (GALADRIEL-V4A)

Contexte : la règle de sélection de la *Grande Moisson* (D36, D55 ; niveau 10) est écrite en script (`Script/Factions/HOLGreatHarvest.as`, branche `galadriel-v4-1345`) : les unités ENNEMIES ORDINAIRES sous 25 % de leurs PV maximum sont exécutées, jamais un héros. La fiche (`SeigneurDamne.md`) laisse trois chiffres ouverts (« valeurs à régler en test ») ; rien de ci-dessous n'est codé tant que tu n'as pas répondu.

Q1. PV rendus au Seigneur à chaque exécution (« le Seigneur se soigne à chaque exécution ») :
- A. 10 % de ses PV maximum par exécution, plafonné à 50 % par lancer.
- B. Les PV de la victime avant exécution (le vrai « drain »), plafonné à son maximum.
- C. Un chiffre fixe, 15 PV par exécution.
- Autre : à préciser.
Conséquence en jeu : A = soin lisible et borné quel que soit le nombre de victimes ; B = soin élevé contre de grosses unités blessées, peu contre des paysans ; C = simple, ne dépend pas de la victime.
Recommandation : A. Valeur par défaut retenue (soin non codé dans cette tâche, il vient avec le branchement du kit) : A, derrière `hol.DamnedLord.GreatHarvestHealPercent 10` et `hol.DamnedLord.GreatHarvestHealCapPercent 50` (une ligne chacune).

Q2. Les unités d'élite et emblématiques (D56 : Chevalier Vertueux, etc.) sont-elles « ordinaires » (donc exécutables) ?
- A. Oui : seul un héros est épargné (comportement codé aujourd'hui).
- B. Non : elles sont épargnées comme les héros (il faudra une colonne de données « Élite » dans `UnitTypes.csv`).
- Autre : à préciser.
Conséquence en jeu : A = la Grande Moisson achève aussi les élites blessées (très fort face aux Héritiers du Feu) ; B = elle ne fait que balayer les unités de base.
Recommandation : A (la fiche dit « unités ennemies ordinaires » et protège les héros seuls ; B demande une colonne neuve). Valeur par défaut codée : A.

La Moisson « portée au maximum » n'est pas touchée : elle dépend du kit (cumuls de Moisson, non commencé).
Reponse (utilisateur, 2026-12-22, par l'interface de choix, REPONSES-2212) : Q1 = « A : 10 % PV max, cap 50 % (Recommandé) » ; Q2 = « A : Oui, seul le héros épargné (Recommandé) ». Le Seigneur récupère 10 % de ses PV maximum par exécution, plafonné à 50 % par lancer (`hol.DamnedLord.GreatHarvestHealPercent` 10, `GreatHarvestHealCapPercent` 50, déjà écrits en script dans `HOLGreatHarvest.as` par GALADRIEL-V4B, 574e8859f dans main, mais sans appelant en monde) ; les élites et unités emblématiques sont exécutables, seul un héros est épargné (comportement codé). Décision D1089 (Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md) ; tâche de branchement du kit avec ces valeurs : SeigneurDamne.md prio:55 (REPONSES-2212).
