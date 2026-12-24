# [RÉPONDU 2026-12-24] Voie Fer : « sorti de la ligne des Sergents » et « distance au Maréchal » (CELEBORN-0253b)

Contexte : `HOLCombatProcessor.cpp` remplit maintenant `bEngagedByKnight` et `SinceEngagedSeconds` (Seconde vague : un Chevalier du Temple a frappé la victime, il y a N s). Deux entrées de `FHOLSpecDamageInputs` restent à leur défaut (aucun effet) faute de donnée dans le state Mass : `bLeftSergeantLine` (Ouvrir les rangs) et `DistanceToMarshal` (Escadron). Il n'existe ni type d'unité « Maréchal du Temple » (aucune ligne dans `UnitTypes.csv`) ni notion de « ligne de Sergents » dans les fragments Mass.

## Question 1 : qu'est-ce que « sortir de la ligne des Sergents » (Ouvrir les rangs) ?
- A : un Chevalier du Temple dont la position de départ de la charge était dans un rayon R d'un Sergent du Temple allié, et qui s'en éloigne de plus de R (R en cvar, 400 cm proposé) ; le premier coup suivant gagne +15 %.
- B : un Chevalier qui reçoit un ordre d'attaque alors qu'il se trouve dans la formation (FrontYaw) d'un groupe contenant des Sergents ; le premier coup suivant gagne +15 %.
- C : l'effet reste sans donnée tant que le GDD ne précise pas la « ligne » (aucun +15 % en jeu).
- Autre : à préciser.
Recommandation : A (lisible, calculable en O(1) par coup avec une estampille posée à l'ordre de charge). Valeur par défaut codée : C (`bLeftSergeantLine` toujours faux, rien ne change pour le joueur).

## Question 2 : qui est le « Maréchal » dont on mesure la distance (Escadron) ?
- A : un nouveau type d'unité héros `TempleMarshal` (palier 3 des Commanderies) ; DistanceToMarshal = distance au plus proche Maréchal allié vivant (lecture O(1) par coup via un registre par camp).
- B : le Maréchal est une capacité de héros existant, sans unité propre ; la distance se mesure au héros du joueur.
- C : l'effet reste sans donnée tant que l'unité Maréchal n'existe pas (aucun +20 % en jeu).
- Autre : à préciser.
Recommandation : A, quand l'unité existe. Valeur par défaut codée : C (`DistanceToMarshal` = 1000000, rien ne change pour le joueur).

Effets toujours derrière `hol.Spec.Effects.Enabled` = 0 par défaut.
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : Q1 = A : rayon R autour d'un Sergent du Temple allié (cvar, 400 cm), +15 % au premier coup après la sortie ; Q2 = A : nouvelle unité héros `TempleMarshal` (palier 3 des Commanderies), distance au Maréchal allié vivant le plus proche via un registre par camp. Décision D1129 (`Docs\GDD\Systemes\11_Technologies.md`), tâches prio:22 et prio:23 (travail ; la 2e dépend de l'unité). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
