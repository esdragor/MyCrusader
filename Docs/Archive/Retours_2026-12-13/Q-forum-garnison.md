# [À RÉPONDRE] Forum et Centre secondaire : places de garnison et tir (D384, D693 (1))

Contexte : le Forum (`MainCentre`) et le Centre secondaire (`SecondaryCentre`) avaient `GarrisonSlots 0` et `BuildingAttack 0` : aucune unité n'y entrait, aucun ne tirait. La garnison (`HOLGarrisonSubsystem::GetSlots`) et le tir (`HOLCombatProcessor::ReleaseBuildingArrows`, 1 + un tir par occupant, D899) lisent la ligne du tableau sans test de type : tout se règle dans `Tools\Data\BuildingTypes.csv` (colonnes `GarrisonSlots`, `BuildingAttack`, `BuildingAttackInterval`, `BuildingAttackRange`, `BuildingFiresEmpty`), puis `Tools\AutoJourney\regen_tables.ps1`.

## Question 1 : combien de places et quel tir ?

- **A (défaut codé, branche garnison-1120)** : Forum 10 places, Centre secondaire 5 places ; flèche de la tour de guet en bois (5 dégâts, un tir toutes les 1,625 s, portée 3000 cm). Un centre vide ne tire pas ; avec 10 occupants le Forum décoche 11 flèches par volée.
- **B** : Forum 20 places, Centre secondaire 10 places, même flèche. Le Forum devient un point fort très dur à prendre ; le prix : la volée à 21 flèches peut faire fondre une première vague.
- **C** : places comme A, mais flèche réduite (3 dégâts) : la garnison protège sans punir une attaque.
- **Autre** : à préciser.

Recommandation : **A** (valeurs de la tour de bois et de la Citadelle, les seules références du jeu ; D693 (1) dit que le forum reprend la garnison générale, pas qu'il devient une forteresse).
Valeur par défaut codée : A (une ligne à changer par centre dans `BuildingTypes.csv`, puis régénérer les tableaux).

## Question 2 : un centre vide tire-t-il ?

- **A (défaut codé)** : non (`BuildingFiresEmpty False`) : le Forum ne tire que garni, comme la Citadelle.
- **B** : oui, comme la tour de guet en bois : un tir toutes les 1,625 s même sans personne (`BuildingFiresEmpty True`).
- **Autre** : à préciser.

Recommandation : **A** (D384 dit « a une garnison et tire » : le tir suit la garnison ; un Forum qui tire seul rend l'attaque d'une base de départ presque impossible).
Valeur par défaut codée : A.

Reponse: Q1 A (Forum 10 places, Centre secondaire 5, flèche de la tour de guet en bois ; défaut déjà codé) ; Q2 B (un centre vide tire : BuildingFiresEmpty True pour MainCentre et SecondaryCentre, comme la tour de guet en bois ; diffère du défaut, tâche prio:4 de GarnisonEtTirDesTours.md) ; D1054 (2026-12-13, utilisateur, session principale).
