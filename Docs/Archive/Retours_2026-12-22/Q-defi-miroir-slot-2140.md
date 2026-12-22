# [À RÉPONDRE] Défi du Chevalier : un joueur avec plusieurs Chevaliers, que montrent la case et l'anneau ? (SAURON-2140, tâche prio:58 Aube)

Contexte : la recharge (45 s) vit sur chaque Chevalier côté serveur, mais le miroir client est UN seul jeu de trois nombres par emplacement (`PowerCooldownEndMs` index 5 rayon, 6 fin de provocation, 7 fin de recharge ; `HOLKnightChallenge::NoteCast`, `HOLRpcPlayer.as:1578`) : le DERNIER Défi lancé écrase les deux autres. Aucun lecteur script de la recharge d'un Chevalier n'existe (`HOLUnitAbilityReadLibrary` : seul `CastKnightChallenge`), donc tout autre choix est du C++.

Cas vu par lecture du code : Chevalier A lance à 0 s (prêt à 45 s), Chevalier B lance à 10 s. La case affiche 55 s alors que A peut relancer à 45 s ; l'anneau de 8 m est dessiné autour de TOUS les Chevaliers du joueur (`HOLSelectionMarkers.cpp:784-789`) alors que seul celui qui a lancé provoque.

## Question 1 : quelle recharge montre la case avec plusieurs Chevaliers ?
- **A.** Celle du dernier lancé (comportement actuel). Conséquence : la case peut annoncer un délai plus long que celui d'un autre Chevalier prêt avant.
- **B.** La plus proche parmi les Chevaliers vivants (0 s si l'un n'a jamais lancé). Conséquence : la case dit « prêt » dès qu'UN Chevalier peut lancer ; il faut un lecteur C++ de la recharge par Chevalier (lot C++).
- **C.** La recharge du Chevalier sélectionné. Conséquence : la case change quand on change de sélection ; C++ (lecture par unité côté client).
- **Autre.**

Recommandation : **B** (la case répond à « puis-je lancer un Défi ? »). Valeur par défaut codée : **A** (rien ne change).

## Question 2 : l'anneau de 8 m
- **A.** Garder : l'anneau entoure tous les Chevaliers du joueur pendant les 8 s (comportement actuel).
- **B.** Seulement le Chevalier qui a lancé : le miroir doit porter son identifiant (un index libre de `PowerCooldownEndMs`, lecture dans `HOLSelectionMarkers.cpp`, lot C++).
- **Autre.**

Recommandation : **B** (l'anneau montre la zone réelle de provocation). Valeur par défaut codée : **A**.
Reponse (utilisateur, 2026-12-22, par l'interface de choix, REPONSES-2212) : Q1 = « B : la plus proche (Recommandé) » ; Q2 = « B : seulement le lanceur (Recommandé) ». PAS le défaut A. La case montre la recharge la plus proche parmi les Chevaliers vivants (0 s si l'un n'a jamais lancé) ; l'anneau de 8 m n'entoure que le Chevalier qui a lancé. Non codé : lot C++ (lecteur de recharge par Chevalier, identifiant du lanceur dans le miroir, `HOLSelectionMarkers.cpp:784-789`) ; d'ici là le comportement actuel (A) reste. Décision D1091 (Docs/GDD/Factions/OrdreDeLAube/ChevalierEtMoine.md) ; tâche ChevalierEtMoine.md prio:57, prio:58 (LegionsNoires.md) y renvoie (REPONSES-2212).
