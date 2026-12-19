# [À RÉPONDRE] Éclatement de l'Abomination : combien de cadavres, de quel corps ?

Contexte : à sa mort l'Abomination éclate en cadavres relevables par ses Nécromanciens (GDD Légions, palier 3, D184). GALADRIEL-1235 l'a codé
(`HOLCorpse::CollectBurst`, règle script `HOLAbomination::CorpsesOnDeath`) avec deux valeurs proposées, non tranchées par le GDD :
4 corps, posés sur un cercle de 150 cm autour de l'endroit de la mort, qui ont le corps d'un Lancier (l'Abomination n'a pas encore d'animation de chute).

## Options

- A (défaut codé) : 4 cadavres, corps de Lancier, cercle de 150 cm, sous le plafond de 60 cadavres par joueur. En jeu : une petite grappe de corps, un Nécromancien peut en lever jusqu'à 4 Squelettes de plus.
- B : 6 cadavres (même corps). En jeu : l'Abomination, lente et chère, rapporte plus à une armée qui a un Nécromancien ; les Squelettes levés pèsent plus dans le combat suivant.
- C : 2 cadavres. En jeu : l'éclatement est un bonus discret, la Légende n'est pas une usine à cadavres.

Recommandation : A (valeur de test du script depuis L11, plafond déjà prévu).
Valeur par défaut codée : A (`HOLCorpse::AbominationBurst = 4`, `HOLCorpse::BurstRadiusCm = 150`, `HOLCorpse.h`).
