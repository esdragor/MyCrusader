# [RÉPONDU] Rempart béni : longueur protégée, durée, coût en Honneur, recharge (D1009)

Contexte : D1009 (réponse A) fait le Rempart béni (palier 1 de l'Aube, « un segment de mur devient invulnérable quelques secondes », D85) sur les murs existants, et demande de te proposer les valeurs avant le code. La ligne du livre de pouvoirs et la règle « quels segments sont couverts » existent (FARAMIR-1304, `Script\Factions\HOLBlessedRampart.as`, derrière `hol.Dawn.BlessedRampart`, défaut 0) ; l'effet lui-même (segment invulnérable) demande un crochet C++ dans le processeur de combat, il reste « Bientôt » dans le livre.

Question (une seule, les 4 valeurs ensemble) : quel jeu de valeurs pour le Rempart béni ?

- **A (valeur codée par défaut)** : 12 m de mur protégés (9 segments de 1,5 m centrés sur le clic, clic à 3 m d'un mur au plus), 8 s d'invulnérabilité, 40 Honneur (la jauge de 100 en paie deux), recharge 60 s, palier 1. Effet en jeu : une brèche tenue le temps d'une salve de catapultes, deux fois de suite si l'Honneur est plein.
- **B (plus court, plus cher)** : 6 m, 6 s, 50 Honneur, recharge 90 s. Effet : un seul pouvoir par engagement, à garder pour la brèche.
- **C (plus long)** : 18 m, 12 s, 40 Honneur, recharge 60 s. Effet : un pan de rempart entier tient, le siège est plus long.
- **Autre** : donne les quatre nombres.

Recommandation : A (même coût que la Lumière sacrée x 1,6, même ordre de grandeur que les Renforts, rien d'extrême tant que le talent « Rempart éternel », durée +30 %, n'existe pas).

Valeur par défaut codée : A, dans `HOLBlessedRampart.as` (`LengthCm` 1200, `DurationMs` 8000, `ReachCm` 300, `Row()` : 40 Honneur, 60 s, palier 1), testée par `Script\Tests\HOLBlessedRampart_Test.as` ; une ligne à changer par valeur.

Reponse: A (utilisateur, 2026-12-10)
