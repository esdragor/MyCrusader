# 13.7 Sénéchal *(D135, D136, D185)*

[GDD](../../../../GDD.md) > [Templiers](../Templiers.md) > Sénéchal

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

  - ***Sénéchal*** *(D135)* (officier unique, second du Grand Maître) : **exception à la règle du contingent : il n'entre pas dans la croisade.** Son pouvoir : ***Mini-croisade*** *(proposition de l'utilisateur)* : il prend avec lui **une partie de l'armée** et lance sa propre croisade ; les troupes engagées deviennent autonomes ; **en cas de victoire, elles redeviennent contrôlables**. Distinction avec *Prendre la croix* (héros, D97) : celle-ci rejoint la croisade en cours, le Sénéchal en crée une seconde, plus petite.
    - **Règles *(décision D136)* : une croisade en miniature.** **Taille :** au plus **~30 % du maximum d'une croisade** *(précision de l'utilisateur ; indicatif, à régler en test)*. Les troupes de la mini-croisade **restent dans la population du joueur** (D139) : ce sont ses propres unités. **Annonce :** cible annoncée à l'adversaire, comme l'appel (D88). **Succès :** or réduit, **sans rang de gloire** (réservé à l'appel principal, D90) ; troupes de nouveau contrôlables. **Échec** (délai écoulé ou Sénéchal tué) : troupes **rendues au joueur** avec *Désillusion*, longue recharge. **Recharge propre**, indépendante de l'appel : deux fronts possibles.
    - Conséquence : choisir le Sénéchal au palier 3, c'est échanger un contingent de plus dans la grande croisade contre un second front.
    - ***Contre-croisade*** *(décision D185, « les cloches »)* : quand les Templiers **repoussent un assaut** contre une citadelle ou leur base, la mini-croisade du Sénéchal est **aussitôt disponible** (recharge remise à zéro), avec pour cible le camp ou la base de l'attaquant. Déclencheur : un succès défensif, jamais un retard (pas de *rubber band*, D179).

## Valeurs actuelles (lues dans le code)

Valeurs provisoires du code au 2026-12-23 (« indicatives » dans les fichiers) ; une valeur change à une seule ligne. Le Sénéchal n'existe pas encore en partie : seules les règles de la mini-croisade sont codées (script pur), sans appelant de jeu.

  - **Officier** : aucune unité, aucun héros ni aucune ligne `Tools/Data/*.csv` ne porte le Sénéchal ; les seuls fichiers de script qui le nomment sont `Script/Factions/HOLCrusadeRules.as` et `HOLCrusadeCooldowns.as`. Le pouvoir n'a ni bouton, ni commande, ni annonce à l'adversaire dans le code.
  - **Taille (D136)** (`Script/Factions/HOLCrusadeRules.as:22`, `:47`, `:51-57`) : `MiniCrusadePercent = 30`, `PerCommanderyMax = 10`. Troupes = min(commanderies x 10 x pourcentage / 100 en entier, armée disponible du joueur) ; 0 si commanderies, armée ou pourcentage valent 0 ou moins. À 1 commanderie : 3 hommes ; à 4 commanderies : 12. Les troupes restent dans la population du joueur : la borne par l'armée disponible le dit.
  - **Succès** (`HOLCrusadeRules.as:60`, `:75-85`) : or = 40 % de l'or de l'appel principal (entier, jamais négatif), 0 rang de gloire (réservé à l'appel principal, D90), troupes de nouveau contrôlables, recharge normale de 240 s (`:62`).
  - **Échec** (`HOLCrusadeRules.as:61`, `:63`, `:86-91`) : 0 or, troupes rendues au joueur et contrôlables, Désillusion de 120 s, recharge longue de 480 s.
  - **Recharges propres (D136, D138)** (`Script/Factions/HOLCrusadeCooldowns.as:7-53`) : deux compteurs, `MainCooldown` et `MiniCooldown`, en secondes entières ; lancer l'un ne démarre, ne raccourcit ni ne bloque l'autre ; le pas de temps les fait descendre ensemble sans jamais passer sous 0 ; un lancement exige un compteur à 0 ou moins.
  - **Contre-croisade (D185)** (`HOLCrusadeCooldowns.as:38-43`, `Source/HeroesOfLiberty/Simulation/HOLCrusadeSubsystem.cpp:532-541`) : `ResetMini` remet à 0 la recharge de la mini-croisade seule ; la règle existe, mais rien ne la déclenche sur un assaut repoussé.
  - **Chaîne d'appel** : `UHOLCrusadeSubsystem::ResolveMiniCrusade`, `LaunchMini`, `ResetMiniCooldown` (`HOLCrusadeSubsystem.cpp:473`, `:527`, `:532`) passent par `UHOLCrusadeBoard` (`HOLCrusadeBoard.cpp:58-82`) jusqu'au script `HOLCrusadeBoardScript.as:72-112`. Leurs seuls appelants sont les tests (`Source/HeroesOfLiberty/Tests/HOLCrusadeSubsystemTests.cpp:128`, `:148`, `:153`). `MiniCrusadeTroops` n'a aucun appelant hors tests de script (`HOLCrusadeRules_Test.as`).

### A valider

  - Les trois nombres de l'issue (or 40 %, Désillusion 120 s, recharges 240 s et 480 s) et le pourcentage de 30 % sont indicatifs ; aucune décision D ne les fixe (D136 dit « or réduit » et « longue recharge » sans chiffre).
  - Le pourcentage s'applique au maximum de la croisade (commanderies x 10), sans le contingent maltais de palier 3 (hors enveloppe, D189) : intention à confirmer.
  - L'or du succès se calcule sur l'or de l'appel principal passé par l'appelant ; avec une recharge de l'appel principal en cours, quelle base prendre n'est pas dit.
  - Il reste à écrire le lot C++ du branchement (choix du Sénéchal au palier 3, bouton, annonce D88, détection du succès et de l'échec, Désillusion sur le moral, déclencheur de la Contre-croisade).

## Avancement

- SAURON-1127m7 (2026-11-27 18:4x-18:5x, branche crusade-next-1127m7 depuis crusade-size-1127m6, sans C++) : Templiers, taille de la mini-croisade du Senechal (D136) en regle pure script (HOLCrusadeRules::MiniCrusadeTroops : 30 % de l enveloppe, plafonne par l armee disponible, pourcentage en parametre), rouge 75c6df6 vu 18:52 (tests 2379/2381), correctif 7b730c0 ; reste : or reduit, Desillusion, recharge propre, branchement = lot C++ Templiers ; a integrer
- SAURON-1127m8 (2026-11-27 19:1x-19:3x, branche crusade-next-1127m8 depuis crusade-next-1127m7, sans C++) : Templiers, issue de la mini-croisade en regle pure script (HOLCrusadeRules::ResolveMiniCrusade : succes = or reduit 40 % de l'appel principal, 0 gloire, troupes controlables, recharge normale ; echec = 0 or, Desillusion, recharge longue) et recharges propres (HOLCrusadeCooldowns.as : appel principal et mini-croisade independants, Tick borne a 0, ResetMini de la Contre-croisade D185) ; rouge 6996bef vu 19:23 (2381/2384), correctif 8717814 ; rouge 81bb3c5 vu 19:29 (2384/2389), correctif 2eae2c9, tests 2389/2389 ; valeurs indicatives en parametres ; reste : branchement (Senechal, Desillusion moral, or reel) = lot C++ Templiers ; a integrer
- FARAMIR-0830 (2026-12-23 08:3x, faramir-v6-0800 cf05636b6, sans C++) : section « Valeurs actuelles (lues dans le code) » ecrite dans la branche (taille 30 %, issue, recharges, chaine d'appel jusqu'au premier .cpp) ; le Senechal n'existe pas en partie (aucune unite, aucun appelant hors tests) ; reste : lot C++ du branchement, a integrer

## Tâches
- [ ] {prio:340 wt:libre} (C++, Templiers, D135 / D136 / D185, FARAMIR-0900 2026-12-23) Lot C++ du branchement du Senechal : choix au palier 3, bouton, annonce a l'adversaire (D88), detection succes / echec, Desillusion sur le moral, declencheur Contre-croisade (D185) ; aujourd'hui seuls les tests appellent ResolveMiniCrusade / LaunchMini / ResetMiniCooldown (voir Avancement FARAMIR-0830).

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-23 08:3x FARAMIR-0830 (faramir-v6-0800 cf05636b6, docs, sans C++, rouge sans objet) : chapitre non commence choisi = Senechal.md (aucune section de valeurs ; domaine pris dans Domaines_pris.md). Valeurs lues dans HOLCrusadeRules.as (30 %, or 40 %, Desillusion 120 s, recharges 240 / 480 s), HOLCrusadeCooldowns.as, HOLCrusadeSubsystem.cpp:473-541. Reste : A valider (4 points), lot C++ du branchement du Senechal ; ligne EtapeDefini perimee de ControleEtOrdres.md l.63 retiree (verifiee : HOLFollowOrders_Test.as 2e trajet et doublon, 8 follow_*.txt avec waitlog).
