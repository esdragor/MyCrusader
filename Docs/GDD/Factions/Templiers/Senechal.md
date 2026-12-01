# 13.7 Sénéchal *(D135, D136, D185)*

[GDD](../../../../GDD.md) > [Templiers](../Templiers.md) > Sénéchal

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

  - ***Sénéchal*** *(D135)* (officier unique, second du Grand Maître) : **exception à la règle du contingent : il n'entre pas dans la croisade.** Son pouvoir : ***Mini-croisade*** *(proposition de l'utilisateur)* : il prend avec lui **une partie de l'armée** et lance sa propre croisade ; les troupes engagées deviennent autonomes ; **en cas de victoire, elles redeviennent contrôlables**. Distinction avec *Prendre la croix* (héros, D97) : celle-ci rejoint la croisade en cours, le Sénéchal en crée une seconde, plus petite.
    - **Règles *(décision D136)* : une croisade en miniature.** **Taille :** au plus **~30 % du maximum d'une croisade** *(précision de l'utilisateur ; indicatif, à régler en test)*. Les troupes de la mini-croisade **restent dans la population du joueur** (D139) : ce sont ses propres unités. **Annonce :** cible annoncée à l'adversaire, comme l'appel (D88). **Succès :** or réduit, **sans rang de gloire** (réservé à l'appel principal, D90) ; troupes de nouveau contrôlables. **Échec** (délai écoulé ou Sénéchal tué) : troupes **rendues au joueur** avec *Désillusion*, longue recharge. **Recharge propre**, indépendante de l'appel : deux fronts possibles.
    - Conséquence : choisir le Sénéchal au palier 3, c'est échanger un contingent de plus dans la grande croisade contre un second front.
    - ***Contre-croisade*** *(décision D185, « les cloches »)* : quand les Templiers **repoussent un assaut** contre une citadelle ou leur base, la mini-croisade du Sénéchal est **aussitôt disponible** (recharge remise à zéro), avec pour cible le camp ou la base de l'attaquant. Déclencheur : un succès défensif, jamais un retard (pas de *rubber band*, D179).

## Avancement

- SAURON-1127m7 (2026-11-27 18:4x-18:5x, branche crusade-next-1127m7 depuis crusade-size-1127m6, sans C++) : Templiers, taille de la mini-croisade du Senechal (D136) en regle pure script (HOLCrusadeRules::MiniCrusadeTroops : 30 % de l enveloppe, plafonne par l armee disponible, pourcentage en parametre), rouge 75c6df6 vu 18:52 (tests 2379/2381), correctif 7b730c0 ; reste : or reduit, Desillusion, recharge propre, branchement = lot C++ Templiers ; a integrer
- SAURON-1127m8 (2026-11-27 19:1x-19:3x, branche crusade-next-1127m8 depuis crusade-next-1127m7, sans C++) : Templiers, issue de la mini-croisade en regle pure script (HOLCrusadeRules::ResolveMiniCrusade : succes = or reduit 40 % de l'appel principal, 0 gloire, troupes controlables, recharge normale ; echec = 0 or, Desillusion, recharge longue) et recharges propres (HOLCrusadeCooldowns.as : appel principal et mini-croisade independants, Tick borne a 0, ResetMini de la Contre-croisade D185) ; rouge 6996bef vu 19:23 (2381/2384), correctif 8717814 ; rouge 81bb3c5 vu 19:29 (2384/2389), correctif 2eae2c9, tests 2389/2389 ; valeurs indicatives en parametres ; reste : branchement (Senechal, Desillusion moral, or reel) = lot C++ Templiers ; a integrer

## Tâches

## Journal

Détail daté, le plus récent en dernier.
