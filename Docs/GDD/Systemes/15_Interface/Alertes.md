# 15 Alertes *(D202, D624, D630, D804, D833)*

[GDD](../../../../GDD.md) > [Interface](../15_Interface.md) > Alertes

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Alertes *(décision D202)* : deux niveaux, doublés de signaux dans le monde** *(choix de l'utilisateur : options A et C)*.

- **Majeures** (ce qui vous vise directement : croisade ou mini-croisade contre vous, événement mondial, *Tour livrée* sur vos murs, attaque de votre centre) : **bandeau bref en haut de l'écran**, **voix d'un héraut propre à la faction**, **ping sur la mini-carte** ; clic ou raccourci pour centrer la caméra.
- **Mineures** (unité ou bâtiment attaqué ailleurs, recherche terminée, population pleine…) : **fil discret** sur le côté, ping (sauf « population pleine », qui n'a pas de lieu : D804) et **son court** propre à chaque type.
- **Signaux dans le monde et sur la mini-carte**, en plus des deux niveaux : icônes animées sur la mini-carte (cible de croisade, zone d'événement), et signaux visibles sur le terrain (colonne et bannières de croisade, fumée ou grondement d'un événement, signal de la *Tour livrée* sur la porte visée). Le joueur qui regarde la bataille perçoit l'annonce sans quitter le terrain des yeux.
- Le défi de duel garde sa fenêtre propre (D117).
- But : les mécaniques « annoncées, donc contrables » n'ont de sens que si l'annonce est perçue.

## Décisions

**D804** (Alertes mineures, § 7 / D202, 2026-11-15, réponse à `Q-alerts-minor`) : **B** : trois lignes dans le fil (population pleine, recherche terminée, bâtiment achevé), chacune avec un **son court propre au type** et un **ping sur la mini-carte** (bâtiment achevé et recherche : là où est le bâtiment ; population pleine : pas de lieu, donc pas de ping) ; « attaqué ailleurs » gagne une ligne « Vos troupes sont attaquées » + son, en gardant le point clignotant de la mini-carte ; une même alerte **au plus une fois toutes les 30 s** (`HOLAlertRules::PopulationRepeatSeconds`). C'est la lettre de D202 ; sons provisoires du moteur d'abord. B **déroge à D449** (« les lignes du fil restent muettes ») pour ces alertes, conformément à la lettre de D202. Journal : `AlertsMinorInProgress.md`.

**D833** (Alertes mineures, D202, D446, D449, D804 B, D829, 2026-11-16 17:1x, réponse de l'utilisateur à Q-alert_population_visible) : la ligne « Population pleine » du fil de messages reste **15 s** (au lieu des ~8 s de D446) et joue le **son court** prévu par D804 B (exception à « ligne muette » de D449 pour cette alerte) : l'utilisateur ne l'avait pas vue pendant l'essai alors qu'elle était entrée au fil.

**D630** (précise D624) : alerte de mini-carte = cercle de **24 px**, une passe de **0,75 s** en boucle, vie 6 s.

> Note de lecture (découpage des docs, D630) : D669, restée dans l'historique, dit 1 s ; 0,75 s est la réponse la plus récente (2026-11-02, voir le journal).

**D624** (Interface — L'alerte « attaque vue » de la mini-carte est un cercle qui se rétrécit, 2026-11-01, § 15) : **MM-Q1** (réponse de l'utilisateur, une forme qui n'était pas dans les quatre options, précisée : « cercle qui se rétrécit ») : quand une chose du joueur est frappée, un **grand cercle rouge se resserre vers le point frappé** sur la mini-carte (façon ping), à répétition tant que dure l'alerte. L'alerte vaut aussi pour les bâtiments ; un clic gauche sur l'alerte envoie la caméra (D386). **Valeurs provisoires**, non dites par l'utilisateur : départ 24 px vers 8 px, 6 s, derrière `hol.Minimap.AlertShape`, `AlertSize`, `AlertSeconds` et la période de rétrécissement. Écartés : A (carré avec cœur), B (carré plein), C (carrés emboîtés), D (croix). Journal : `InterfaceInProgress.md`.

> Note de lecture (découpage des docs, D624) : Valeurs précisées par D630 ; la durée d'une passe est celle de D630 (0,75 s, voir le journal).

## Avancement
- FARAMIR-0935b (2026-12-23 09:5x, faramir-v6-0935 745705467, sans C++) : section « Valeurs actuelles (lues dans le code) » ecrite dans la branche : mineures D804 B codees (30 s, 15 s, 8 s), bandeau majeur alimente par les seuls messages du forum (CrusadeCalled, forum tenu...) , pas de heraut par faction (ping moteur), Tour livree / evenement mondial / mini-croisade absents du bandeau ; reste : lot C++ des alertes majeures, a integrer

## Tâches
- [ ] {prio:343 wt:libre} (C++, Interface, D202, FARAMIR-0935 2026-12-23) Alertes majeures manquantes : evenements du forum pour mini-croisade contre soi, Tour livree sur ses murs, evenement mondial (hors Volcan) et attaque du centre, vers le bandeau (FHOLForumAlert) ; textes a ecrire (aucun dans le GDD), voix du heraut par faction a decider.

## Journal

Détail daté, le plus récent en dernier.

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E40, D669, D630) : RÉGLÉ. La réponse la plus récente de l'utilisateur tranche : « Autre : 24 px, 0,75 s » (`Q-minimap-alerts-vitesse`, 2026-11-02, citée dans `Docs/Archive/Journaux/InterfaceInProgress.md:230`) ; D630 l'écrit, tandis que D669 note après coup la réponse antérieure du 2026-11-01 (18:25, 1 s, même journal l. 228), donc son numéro plus grand ne la rend pas plus récente. Le code suit D630 : 24 px, 0,75 s et 6 s (`HOLMinimapView.cpp:29`, `:35`, `:37`, employés l. 170 et 222), et `HOLMinimapRules_Test.as:214` vérifie 0,75 s. D669 est remplacée pour la durée d'une passe.
- 2026-12-23 09:5x FARAMIR-0935b (faramir-v6-0935 745705467, docs, sans C++, rouge sans objet) : chapitre non commence choisi = Alertes.md (domaine pris 09:41). Chaine lue : HOLAlertRules.as (mineures), HOLAlertBanner.as + HOLForumMessages.h/.cpp (FHOLForumAlert, 4 s / 0,5 s / 1,5 s / 2 en attente), HOLMinimapView.cpp:29-38, HOLVolcanoBanner.as. Reste : A valider (5 points), tache prio:343.
