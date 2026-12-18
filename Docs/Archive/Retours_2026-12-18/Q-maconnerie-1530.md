# [À RÉPONDRE] Maçonnerie : de combien la réparation par les Paysans est plus rapide et moins chère

Contexte : la Maçonnerie (Masonry, Academy, Technologies.csv l.19, 300 Bois + 200 Pierre) améliore déjà les murs et tours (+20 % de PV) ; D694 / D1057 veulent qu'elle améliore aussi la réparation par les Paysans (vitesse plus grande, coût moindre), sans toucher à la permission. L'utilisateur n'a pas donné les valeurs. Base actuelle : 2 % des PV par Paysan et par seconde (5 Paysans au plus), 50 % du coût du bâtiment pour tous les PV.

## Question 1 : vitesse de réparation avec la Maçonnerie
- A : +25 % (2,5 % par Paysan et par seconde) : gain discret.
- B : +50 % (3 % par Paysan et par seconde) : un mur à moitié détruit se répare en 17 s à 5 Paysans au lieu de 25 s. **Défaut codé.**
- C : +100 % (4 %) : la Maçonnerie double la vitesse, les sièges longs deviennent plus faciles à tenir.
- Autre.

## Question 2 : coût de réparation avec la Maçonnerie
- A : -10 % du coût de réparation (45 % du coût du bâtiment au lieu de 50 %).
- B : -25 % (37,5 % du coût du bâtiment). **Défaut codé.**
- C : -50 % (25 % du coût du bâtiment).
- Autre.

Recommandation : B et B (vitesse +50 %, coût -25 %) : la Maçonnerie coûte 500 ressources et ne doit pas rendre le siège inutile ; 0 sur un réglage = comme avant.

Valeurs par défaut codées (cvar, Script/Buildings/HOLRepairRules.as, une ligne chacune, entier en pour cent, 0 = comme avant) :
- `hol.Repair.MasonrySpeedPercent` = 50
- `hol.Repair.MasonryCostPercent` = 25 (réduction du coût de réparation)

Branchement : la règle est en script ; la lire pour le joueur propriétaire demande de passer son état au pont C++ (voir le rapport SAURON-1530, TYPES_A_EXPOSER) : tant que ce lot C++ n'est pas fait, le jeu répare comme avant.

Reponse (utilisateur, 2026-12-18 11:5x) : Q1 = B (+50 %, 3 % par Paysan et par seconde) ; Q2 = B (-25 %, 37,5 % du coût du bâtiment) : les valeurs codées sont confirmées. Décision D1073 (Docs/GDD/Systemes/06_ConstructionEtBase/Fortifications.md).
