# [RÉPONDU 2026-11-30] Renforts de l'Aube : taille de l'escouade, coût, recharge, place perdue pendant l'annonce (ELROND-0932e, 2026-11-29)

Contexte : la règle script de A6b (`Script\Factions\HOLDawnReinforcements.as`, branche gdd-chap-0932) refuse l'ordre si la population ne laisse pas TOUTE l'escouade, sans coût (D689, D391), annonce l'arrivée ~5 s et ajoute +1 Chevalier avec *Renforts aguerris*. Les chiffres du jeu et un cas limite ne sont pas au GDD ; la règle les prend en paramètres (aucune valeur du jeu posée, bouton non ajouté au livre de pouvoirs).

## Question 1 : valeurs (taille de base, coût en Honneur, recharge)

- **A (recommandée)** : escouade de 4 Chevaliers Vertueux (5 avec Renforts aguerris), coût 60 Honneur, recharge 120 s (pouvoir de palier 2, plus cher que la Lumière sacrée : 25 Honneur, 20 s).
- **B** : escouade de 3 (4 avec le talent), coût 40, recharge 90 s : renfort plus léger et plus fréquent.
- **C** : escouade de 6 (7 avec le talent), coût 90, recharge 180 s : un seul gros renfort par bataille.
- **Autre** : une autre valeur.

## Question 2 : la place disparaît pendant les ~5 s d'annonce

La population est testée à l'ordre ET à l'arrivée (D391 : l'escouade « n'arrive pas » sans place).
- **A (recommandée)** : l'escouade n'arrive pas, l'Honneur est perdu (l'ordre était valide ; l'annonce visible de l'ennemi a servi).
- **B** : l'Honneur est rendu si l'escouade n'arrive pas.
- **C** : la place est réservée à l'ordre (la production ne peut plus la prendre pendant l'annonce).
- **Autre**.

## Valeur par défaut codée

Aucune valeur du jeu : taille, coût, recharge sont des paramètres ; `Arrive` refuse (A de la question 2) sans rendre l'Honneur. Rien n'est retiré au joueur : le pouvoir n'est pas encore dans `HOLDawnPowers::Rows()`.

Reponse: Q1 A (4 Chevaliers, 5 avec le talent, 60 Honneur, 120 s) ; Q2 A (Honneur perdu) (2026-11-30 ; D945).
