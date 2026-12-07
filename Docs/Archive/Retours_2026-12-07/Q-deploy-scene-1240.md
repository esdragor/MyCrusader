# [RÉPONDU 2026-12-07 : fermer la tâche] Q-deploy-scene-1240 : scène exacte du bug D877 moitié A (engin démonté + clic lointain)

Contexte : RECETTE-1121se a vu en jeu « il marche mais ne se monte pas et ne tire pas (aucune ligne Deploy: ) ». ELROND-1216 (6a18c411, scénario `deploy_far_real`, vrai clic droit, cvar `hol.Siege.Deployable` à 0) ne le reproduit pas : « Order: 1 units attack House », « Mangonel hits a building for 45 », Sanity OK. L'absence de ligne `Deploy:` est voulue pour le Mangonneau (D999 A : seul le Trébuchet se monte).

## Question 1 : dans quelle scène as-tu vu le défaut ?
- A : un **Mangonneau** : alors ce n'est pas un bug (D999 A : il tire sans montage) ; on ferme la ligne prio:152.
- B : un **Trébuchet** (ou `hol.Siege.Deployable 1`) : donne la carte / le scénario, la cible (bâtiment, unité), la distance approximative et si un mur ou un obstacle barrait le chemin ; ELROND rejoue `deploy_far_*` avec cette scène exacte.
- C : une autre scène (Autre) : décris-la en une ligne.

Conséquences visibles : A = plus rien à faire sur D877 A, la ligne est fermée ; B / C = un scénario `deploy_far_<scène>` avec assertion d'effet (ligne `Deploy:` puis PV de la cible qui baissent) et un point `.look`, puis diagnostic instrumenté.

Recommandation : A si c'était un Mangonneau (le plus probable : la recette a été jouée avec le Mangonneau par défaut).

Défaut fermé (appliqué sans attendre) : **A**, la ligne de la file est passée `[?]`, aucun code changé ; le jeu garde `hol.Siege.Deployable` à 0 (Mangonneau mobile, Trébuchet monté), une ligne à changer dans le réglage si la réponse est B.
Reponse: « je ne vois pas de quoi tu parles, ferme la tâche, je remonterai le bug s'il y en a un » (2026-12-07 16:4x). Tâche prio:152 fermée. Reporté dans Docs\GDD\Systemes\07_UnitesCombatEtControle\EnginsDeSiege.md (D1041).
