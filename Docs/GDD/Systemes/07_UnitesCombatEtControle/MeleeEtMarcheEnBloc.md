# 7.2 Mêlée et marche en bloc *(D412, D497, D577, D641, D855)*

[GDD](../../../../GDD.md) > [Unités, combat et contrôle](../07_UnitesCombatEtControle.md) > Mêlée et marche en bloc

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- Les règles sont dans les décisions ci-dessous.

## Décisions

**D412** (Technique — Porter secours, 2026-10-23, § 16.6) : **Comme AoE4** (essai `melee_reinforce_wave` : des renforts arrivés au repos à 10-15 m de la mêlée n'y allaient jamais ; choix C) : un soldat de **mêlée** au repos, en recherche libre (ni Garde ni attaque-déplacement, aucun ordre en cours, pas de cible ordonnée, pas les Paysans), qui voit un ami du même joueur **se battre** à **20 m** bord à bord (`hol.Combat.AidRadius`, 0 = coupé) va l'aider : il prend l'ennemi le plus proche parmi les cibles et les attaquants de ces amis. Écartés : rejoindre la mêlée à la fin d'une simple marche ; simple marche près d'une mêlée changée en attaque-déplacement. Essai : « super ».

> Note de lecture (découpage des docs, D412) : « Ami du même joueur » : le combat respecte les équipes depuis D514 ; le code compare le camp de combat, un coéquipier compte donc aussi. L'aide entre soldats Neutres a sa propre règle (D769).

**D497** (Combat — Portée de la mêlée contre un bâtiment, 2026-10-27, § 7.2) : **La portée contre bâtiment reste propre à chaque unité (colonne `BuildingAttackRange`) et vaut 1 case (400 cm) pour toute la mêlée** (Paysan, Piquier, Homme d'armes, Héros) : autour d'un bâtiment attaqué, les **trois anneaux de places** (bord de l'unité à ~95, ~215 et ~335 cm du corps) frappent, et une unité gênée frappe d'où elle s'arrête (choix de l'utilisateur, **contre la recommandation** « au contact, 160 cm, le 1er rang seul »). La « torche au contact » de D345 se lit donc « à une case ». Écartés : le contact pour toutes, une portée selon l'arme (Piquier au 2e rang). Question restée ouverte à la clôture de l'étape J (places autour du mur).

> Note de lecture (découpage des docs, D497) : Les anneaux de places autour du bâtiment sont retirés (D517 : une foule, chacun frappe dès qu'il est à portée) ; la portée de 1 case reste.

**D577** (Combat — Le rang glisse pour réunir les demi-places, 2026-10-30, § 7.2) : **Autour d'une cible, personne n'est une statue qui attend son tour** (réponse de l'utilisateur à l'essai `surplus`, après le correctif de changement de cible : « c'est mieux mais [...] s'il y a 2 demi-slots pour taper quelqu'un, personne ne va se pousser »). Un soldat de derrière qui voit **un début de place** pousse les lignes devant lui **sans prendre leur place** ; le rang **glisse à gauche ou à droite de la cible** et les deux demi-places deviennent une vraie place. **Garde-fou, l'utilisateur insiste : un soldat n'en pousse jamais un autre hors du combat** ; si le décalage de la première ligne l'empêche de taper (même en changeant de cible), elle ne se décale pas. **À réconcilier au codage avec D517** (« un frappeur n'est déplacé que vers le mur, jamais dehors ni de côté ») : le glissement latéral n'est permis que tant que chaque poussé garde une cible à portée. Réglages (ce qu'est un début de place, côté du glissement) laissés au test. Journal : `JourneyInProgress.md` (Clôture de J8), tâche en file de Celeborn, scénario `surplus`. **Codé le 2026-10-30 (`hol.Combat.RankSlide`, 1 par défaut, 0 = l'ancien mur)** : dans la séparation, un soldat qui marche vers un combat et appuie sur un ami qui frappe ne le pousse plus à travers l'ennemi (le front reste un mur dans ce sens) mais **le fait glisser le long de l'ennemi** (la part de la poussée perpendiculaire à la ligne vers l'ennemi) ; le poussé n'est déplacé que si, après le glissement, il touche encore un ennemi (10 cm de bord, jamais hors du combat, même pour changer de cible), et seulement tant que moins de 6 corps touchent cet ennemi (« début de place » = le cercle n'est pas plein, `MaxAttackers`) ; le pousseur garde la part vers l'ennemi (il ne prend pas la place). **Réconciliation avec D517** : D517 (« un frappeur n'est déplacé que vers le mur, jamais dehors ni de côté ») ne vaut plus que pour un **bâtiment** attaqué (un mur, une seule rangée de places, rien à réunir) ; contre une **unité** le côté est permis par D577 sous les garde-fous ci-dessus.

> Note de lecture (découpage des docs, D577) : « À réconcilier au codage » et la tâche en file sont réglées par la fin du texte (codé le 2026-10-30) ; « personne n'est une statue qui attend son tour » est précisé par D641 : sans place libre, un soldat attend derrière la ligne ou la longe d'un seul côté ; le contournement par l'arrière reste (D632).

**D632** (L114) : le contournement des soldats bloqués derrière la ligne est gardé (plafond 600 cm, seulement s'il y a un ennemi libre au bout) et l'audit de mouvement le tolère.

> Note de lecture (découpage des docs, D632) : précisée par D641 pour un soldat sans place libre.

**D636** (Q-sanity-motion = A) : les petites boucles de 25 cm au front de la mêlée et l'à-coup de 7 cm en marche de groupe se corrigent dans le jeu (recherche de place du combat contre séparation des corps ; glissement vers la file), l'audit de mouvement n'est pas abaissé ; l'essai `neutrals` n'est donné qu'une fois l'audit vert 3 fois sur 3.

> Note de lecture (découpage des docs, D636) : précisée par D641.

**D641** (Q-sanity-boucles = A, précise D636 et D632) : un soldat sans place libre autour de sa cible **attend derrière la ligne (ou la longe d'un seul côté sans revenir sur ses pas)** au lieu de la contourner en boucle ; les contournements par l'arrière acceptés (D632) ne changent pas.

**D855** (Mêlée, marche en bloc, modifie D815 ; 2026-11-19 ~12:05, réponse de l'utilisateur à `Retours\Q-march-files.md` : « A, passe à 2 ») : la mémoire du détour autour d'un membre du même bloc passe de 8 à **2 pas** (`hol.Units.MarchMemberDetourSteps 2`, défaut codé). Raison : avec 8, les files d'un bloc en marche s'écartaient jusqu'à 174 cm (contrôle `quick_check -Parts formation`, cas `backsteps`, seuil 60 cm, rouge dans `main` ; l'estimation « environ 25 cm » de D815 était fausse) ; mesures du 2026-11-19 : 0 = 44 cm, 1 et 2 = 58 cm, 3 = 78, 4 = 97, 6 = 136, 8 = 174 (`Docs\Rapports\SWEEP-1119.md`) ; tremblement de paire avec 2 : 0 passe sur 24 (`neutrals_trace`, comme avec 8 ; 3 sur 24 avec 0). Réserve : 2 cm de marge sur le seuil des files. Options écartées : revenir à 0, garder 8 en relevant le seuil à 180 cm, garder 8 et corriger la dérive dans le processeur de marche.

## Avancement

- Mêlée, `melee-stuck-attack` : corrigé, validé par l'utilisateur et fusionné (6a958c4) ; à trancher : `melee_stuck_gaps.py` doit-il tolérer l'attente légitime de la seconde ligne ? ; les résidus sont en tâche

## Tâches

- [ ] {prio:142 wt:Celeborn} (C++, lot, CELEBORN-1139 2026-12-01) `melee_stuck`, résidu #2 REPRODUIT (2 FAIL sur 7 passes ; la tâche suivante dit encore « non reproduit ») : `SlideAlongFriends` inverse la marche après un changement de cible (`HOLSimulationProcessors.cpp:463 / 972 / 1433`) ; test rouge d'abord ; passes 8 à 16 à jouer ; `melee_stuck_8`, `_8_cs0`, `_alloff`, `_nofix` et `_off` : waitlog périmé « attack-move to »
- [ ] {prio:143 wt:Celeborn} (C++) [2026-11-14 11:3x CELEBORN-1114c : residu #2 NON REPRODUIT (melee_stuck x16 = 8/16, 0 FAIL #2, 0 orbite) ; #3 deterministe et #11 revenus, 8/16 contre 15/16 le 11-11 ; RearSlideMaxTurn sans cas ; 12:2x CELEBORN-1114d : PAS de regression, variance : issue fixee par le pas de simulation de l'ordre (Arwen 4/16, ancien binaire 11/16, memes echecs au cm au meme pas)] D641 : soldats qui tournent en cercle en mêlée (playtest_hero_army, neutrals, diplomacy_qground) ; rejouer sur main fusionné ; mêmes causes que les lignes ci-dessus. 2026-11-11 : RearTurnLimit écarté, résidu #2 de melee_stuck non diagnostiqué (SlideAlongFriends). (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [x] {prio:144 wt:Celeborn} (C++) Mouvement de groupe à la vitesse du plus lent (D617) : audit group_march instable (3 Paysans de l'IA, shakes) ; eeaab39 partiel ; `DuelInProgress.md`. (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque) ; PÉRIMÉE : `group_march` 10/10 vert le 2026-12-01 (Docs\Rapports\CELEBORN-1106.md)
- [B] {prio:145 wt:Celeborn} (sans C++) Supprimer les scénarios de repro neutrals_d3, nv1, nv2, nv3, nvpb0, nvpw1, neutrals_trace quand la mêlée est close (`-Parts net` 2 fois).

## Journal

Détail daté, le plus récent en dernier.
