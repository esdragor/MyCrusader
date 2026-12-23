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

## Valeurs actuelles (lues dans le code)

Constat du 2026-12-23 (lecture seule, aucun test lancé) : les **deux niveaux existent**, mais la **voix du héraut par faction** et la plupart des **alertes majeures** de la règle n'existent pas.

  - **Majeures : un bandeau, alimenté par les messages du forum seulement** (`Source/HeroesOfLiberty/Match/HOLForumMessages.cpp:521-540` `FHOLForumAlert::Show`, `:119-141` pour `bAlert`) : une annonce devient bandeau si son message est marqué alerte pour le joueur qui regarde (même camp que le forum touché, ou attaquants alliés, ou, selon le type, un camp autre : lignes 119-141, règle non relue en détail). Types d'événements que le forum connaît (`HOLForumMessages.h:13-30`) : forum tombé, forum tenu, fondations rasées, joueur vaincu, Roi mort, **`CrusadeCalled`** (une croisade appelée est annoncée à l'adversaire, `CELEBORN-2245b`). Aucun type pour la **Tour livrée sur vos murs** ni pour **l'événement mondial** : ils ne passent pas par ce bandeau ; l'**attaque de votre centre** n'y arrive que par l'événement « forum tenu par un adversaire » (`HoldStarted`) (le Volcan a son propre bandeau, `Script/UI/HOLVolcanoBanner.as:37-43`, textes « Volcan : éruption dans {0} », « la lave avance », « la lave refroidit », autel ancien).
  - **Bandeau** (`Script/UI/HOLAlertBanner.as:20-70`, la machine à états reste en C++) : en haut au centre à 88 px du bord (`Top()`), marge 16 px, fond à 0,85 d'opacité, remplissage 16 / 6 px ; affiché **4 s**, fondu **0,5 s**, minimum **1,5 s**, **2 alertes en attente au plus** (la plus ancienne est jetée), **un seul son par rafale** (alertes à moins de 1 s l'une de l'autre) ; un clic sur le bandeau centre la caméra sur le forum touché (`FocusCameraOnForum`). **Voix : un simple ping moteur** (`HOLAlertBanner::SoundPath`, `/Engine/EngineSounds/1kSineTonePing`, aussi `HOLSignalSound.as:20`), le même pour toutes les factions : **le héraut propre à la faction n'existe pas** (valeur provisoire, `Placeholders.txt`). Pas de raccourci clavier d'alerte relevé ici.
  - **Mineures : les quatre lignes de D804 B sont codées** (`Script/UI/HOLAlertRules.as`) : population pleine (répétition 30 s `:17`, ligne **15 s** `:39`, D833), unités ou bâtiments attaqués hors de la vue (répétition **30 s** `:59`, test du point au sol dans le quadrilatère de la caméra `:86-97`), recherche terminée et bâtiment achevé (répétition **30 s par type** `:149`, ligne **8 s** `:151`, ping de mini-carte oui, son propre à chaque type `MinorResearchDone` / `MinorBuildingDone`, événements audio `AlertTechDone` / `AlertBuildingDone`) ; textes « Recherche terminée » et « Bâtiment achevé » (`:166-171`). La population pleine n'a pas de ping, conformément à D804.
  - **Mini-carte** (`Source/HeroesOfLibertyUI/HUD/HOLMinimapView.cpp:29-38`) : cercle d'alerte de 24 px qui se resserre vers 8 px (`hol.Minimap.AlertSize`), durée d'alerte **6 s** (`hol.Minimap.AlertSeconds`), forme 0 = cercle (`hol.Minimap.AlertShape`) : D624 et D630 sont suivies. Les **icônes animées de la mini-carte pour la cible de croisade et la zone d'événement** (« signaux dans le monde ») ne sont pas relevées ici ; `Script/Signals/` porte un son de signal commun à toutes les sortes, non un signal par type.

### A valider

  - **Alertes majeures manquantes** : mini-croisade ou croisade contre vous (seul `CrusadeCalled` est annoncé, et sans la mini-croisade), événement mondial hors Volcan, *Tour livrée* sur vos murs, attaque de votre centre avant qu'un adversaire tienne le forum : le texte de la règle les compte parmi les bandeaux ; aucune ligne de code ne les envoie au bandeau. À ouvrir en tâche, avec leur texte (aucun texte n'est écrit dans le GDD).
  - **Voix du héraut par faction** : un seul ping moteur provisoire ; les six voix ne sont pas décidées ni enregistrées.
  - **Raccourci** pour centrer la caméra sur l'alerte majeure : le clic existe, le raccourci clavier n'a pas été retrouvé dans cette lecture.
  - La règle dit « ping sur la mini-carte » pour les majeures ; le cercle d'alerte de la mini-carte est celui de l'attaque vue (D624) : on ne sait pas s'il se déclenche pour une annonce du forum.
  - **Lecture à refaire** : aucun test n'a été lancé ; les chiffres viennent des constantes lues, pas d'un essai en jeu.

## Avancement
- FARAMIR-0935b (2026-12-23 09:5x, faramir-v6-0935 745705467, sans C++) : section « Valeurs actuelles (lues dans le code) » ecrite dans la branche : mineures D804 B codees (30 s, 15 s, 8 s), bandeau majeur alimente par les seuls messages du forum (CrusadeCalled, forum tenu...) , pas de heraut par faction (ping moteur), Tour livree / evenement mondial / mini-croisade absents du bandeau ; reste : lot C++ des alertes majeures, a integrer

## Tâches
- [ ] {prio:343 wt:libre} (C++, Interface, D202, FARAMIR-0935 2026-12-23) Alertes majeures manquantes : evenements du forum pour mini-croisade contre soi, Tour livree sur ses murs, evenement mondial (hors Volcan) et attaque du centre, vers le bandeau (FHOLForumAlert) ; textes a ecrire (aucun dans le GDD), voix du heraut par faction a decider.

## Journal

Détail daté, le plus récent en dernier.

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E40, D669, D630) : RÉGLÉ. La réponse la plus récente de l'utilisateur tranche : « Autre : 24 px, 0,75 s » (`Q-minimap-alerts-vitesse`, 2026-11-02, citée dans `Docs/Archive/Journaux/InterfaceInProgress.md:230`) ; D630 l'écrit, tandis que D669 note après coup la réponse antérieure du 2026-11-01 (18:25, 1 s, même journal l. 228), donc son numéro plus grand ne la rend pas plus récente. Le code suit D630 : 24 px, 0,75 s et 6 s (`HOLMinimapView.cpp:29`, `:35`, `:37`, employés l. 170 et 222), et `HOLMinimapRules_Test.as:214` vérifie 0,75 s. D669 est remplacée pour la durée d'une passe.
- 2026-12-23 09:5x FARAMIR-0935b (faramir-v6-0935 745705467, docs, sans C++, rouge sans objet) : chapitre non commence choisi = Alertes.md (domaine pris 09:41). Chaine lue : HOLAlertRules.as (mineures), HOLAlertBanner.as + HOLForumMessages.h/.cpp (FHOLForumAlert, 4 s / 0,5 s / 1,5 s / 2 en attente), HOLMinimapView.cpp:29-38, HOLVolcanoBanner.as. Reste : A valider (5 points), tache prio:343.
