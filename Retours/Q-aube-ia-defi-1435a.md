# [RÉPONDU 2026-11-30] L'IA lance le Défi du Chevalier : à partir de combien d'ennemis ? (FARAMIR-1435a, 2026-11-29)

Contexte : l'IA de l'Aube lance maintenant le Défi du Chevalier Vertueux (règle `Script\AI\HOLAIKnightChallenge.as`, même ordre que le bouton du joueur : `HOLKnightChallenge::CastChallenge`). Le déclencheur n'est pas au GDD : il est codé en une ligne (`FHOLAIKnightChallengeData.MinEnemies`).

## Question : déclencheur du Défi

- **A (recommandée, codée)** : au moins 2 ennemis vivants dans le rayon du Défi (8 m) ; la recharge est celle de la table (45 s), comptée depuis le dernier lancer.
- **B** : 1 ennemi suffit (l'IA lance plus souvent, souvent sur un seul soldat).
- **C** : 4 ennemis ou plus (l'IA garde le Défi pour les grandes mêlées).
- **Autre**.

Valeur par défaut codée : A (`MinEnemies = 2`). Rien n'est retiré au joueur.

Reponse: A (2 ennemis, 8 m) (2026-11-30 ; D946).
