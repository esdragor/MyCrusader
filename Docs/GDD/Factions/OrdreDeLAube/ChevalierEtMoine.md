# 13.2 Chevalier Vertueux et Moine Lumineux *(D19, D687)*

[GDD](../../../../GDD.md) > [Ordre de l'Aube](../OrdreDeLAube.md) > Chevalier Vertueux et Moine Lumineux

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Défi du Chevalier *(décision D19)* : le Chevalier prend les coups à la place des autres.**

- Dans une zone autour du Chevalier, **une partie des dégâts subis par les unités alliées est redirigée vers lui**. Une version active peut rediriger **la totalité** des dégâts pendant quelques secondes.
- Effet complémentaire, dans la version active *(D687, D919)* : les unités ennemies proches sont **provoquées** et l'attaquent en priorité.
- **Les héros ne sont pas concernés**, ni comme protégés ni comme provoqués. Le héros est déjà résistant aux troupes (D17), et le protéger en plus le rendrait quasi intuable. Le duel reste aussi lisible.
- **Synergie :** les dégâts se concentrent sur l'unité la plus blindée, que le Moine Lumineux soigne.
- **Contre-jeu :** unités perforantes ou anti-lourdes, dégâts de zone (qui frappent aussi le Chevalier, plusieurs fois), et éliminer le Moine en priorité.
- À régler en test : le pourcentage redirigé (passif partiel contre actif total), le rayon de la zone et le temps de recharge.

## Décisions

**D687** (AQ-4, AQ-5, AQ-6 et AQ-12, § 13.2, précise D19, D82 et D428, réponses de l'utilisateur du 2026-11-04) : **Chevalier, *Défi* et Moine Lumineux.** (1) **Chevalier Vertueux** : produit à la **Caserne, au palier 1**, catégories **infanterie lourde + Lourd** (D428 : l'Arbalétrier le contre) ; écartés : sans Lourd, autre bâtiment. (2) ***Défi du Chevalier*** (D19) en **deux étapes** : d'abord le **passif** (une part des dégâts des alliés proches est redirigée vers lui, héros exclus), testé et réglé seul ; ensuite le **bouton actif** (redirection totale quelques secondes, provocation). **L'« aura défensive » du GDD est ce passif** : un rayon visible au sol à la sélection, aucun bonus d'armure en plus (pas d'empilement avec l'*Aura de l'Aube* du héros). Écartés : passif et actif d'un bloc, actif seul, aura d'armure en plus. (3) **Moine Lumineux** (D82, D134) : un **type propre `LuminousMonk`** (rôle « Moine » de l'Aube, produit à la Chapelle), même soin que le Moine commun, qui **produit de l'Honneur en soignant**, avec la capacité active ***Sceau de lumière*** (ralentit les ennemis dans une zone) ; elle passe par le cadre de capacités des Légions (L6a, D678) ; l'atténuation de moral (D125) attend le système de moral. Écartés : le Moine commun avec l'Honneur seul, aucune différence.

**D862** (Sceau de lumière, complète D687 et D859 ; 2026-11-20 ~12:30, réponse de l'utilisateur à `Q-sceau-cout`, option C) : le Sceau de lumière du Moine Lumineux ne coûte **aucun Honneur** ; c'est une capacité du Moine seule (cadre des capacités du Moine, un bouton par Moine, recharge 40 s, ligne `LightSeal` de `HOLUnitAbilityTable`), pas un pouvoir du livre de faction ni de la jauge. À corriger : `HOLFactionPowerCast` / `ServerCastFactionPower` paient aujourd'hui la ligne 0 du livre (accident) ; la pose du Sceau passe par les capacités d'unité. Fiche archivée `Docs\Archive\Retours_2026-11-20\Q-sceau-cout.md` ; `AubeInProgress.md`.

**D864** (Défi du Chevalier passif, cumul, complète D19 ; 2026-11-20 ~12:30, réponse à `Q-aube-a2-cumul`, option A) : avec plusieurs Chevaliers proches du même allié, **le Chevalier le plus proche seul** prend la part redirigée (`ECumulMode::Nearest`, égalité : le plus petit identifiant), pas de cumul. Fiche : `Docs\Archive\Retours_2026-11-20\Q-aube-a2-cumul.md` ; `AubeInProgress.md`.

**D865** (Défi du Chevalier passif, valeurs, complète D19 et D859 ; 2026-11-20 ~12:30, réponse à `Q-aube-a2-valeurs`) : le passif redirige **30 %** des dégâts de l'allié, dans un rayon de **8 m** (l'actif de D859 reste à 100 % sur 8 m) ; valeurs dans la table (`FHOLUnitTypeConstants`), réglables après essai (D345). Fiche : `Docs\Archive\Retours_2026-11-20\Q-aube-a2-valeurs.md` ; `AubeInProgress.md`.

**D873** (Chevalier Vertueux, ligne de la table, complète D864 et D865 ; 2026-11-20 ~15:5x, réponse à `Q-chevalier-ligne`, par l'interface de choix) : **A** : une ligne `VirtuousKnight` **provisoire**, calquée sur `ManAtArms` (Caserne, palier 1, faction Dawn), avec la redirection **30 % à 800 cm** (`DamageRedirectPercent` / `DamageRedirectRadius`) ; les stats propres du Chevalier restent à trancher plus tard (D345, réglable par la table) ; listée dans `Placeholders.txt`. Fiche : `Docs\Archive\Retours_2026-11-20\Q-chevalier-ligne.md`.

**D875** (Défi du Chevalier, ligne de la table, complète D859 n. 10 et D873 ; 2026-11-20 ~16:0x, réponse à `Q-chevalier-defi-ligne`, par l'interface de choix) : **A** : le Défi (8 s, rayon 8 m, recharge 45 s) vit dans une ligne `KnightChallenge` de `Tools\Data\UnitAbilities.csv`, `Target` = `Self` avec `RadiusCm` 800 (zone centrée sur le Chevalier, la règle `IsInZone` convient) ; la note du générateur « 0 pour Self » devient « 0 sauf aura » ; `HOLDawnValues.as` lit la ligne (une seule source, D839) et la ligne `knight.challenge_*` de `ValueSheet.csv` pointe vers le CSV. Pas de nouvelle valeur `Target`. Fiche : `Docs\Archive\Retours_2026-11-20\Q-chevalier-defi-ligne.md`.

**D919** (Aube, Défi du Chevalier, précise D875 ; Q-chevalier-defi-effet = A, 2026-11-25 13:0x) : l'effet est la **provocation seule** : pendant 8 s (aura de 8 m, recharge 45 s), tout ennemi à 8 m ou moins prend le Chevalier pour cible, même si un autre est plus proche ; **aucun ralentissement** (c'est le rôle du Sceau du Moine, 0,66). **Déjà le défaut codé** ; le travail C++ de A7 (plan GLORFINDEL-1124sh dans `AubeInProgress.md`) reste inchangé : aucune ligne neuve.

**D922** (Aube, Défi du Chevalier et héros ennemis, précise D919 ; Q-defi-chevalier-heros = A, 2026-11-25 18:1x) : les **héros ennemis ne sont pas provoqués** par le Défi du Chevalier : ils ignorent le défi et gardent leur cible (un héros qui choisit ses duels est déjà géré par le mode duel, § 10) ; le Chevalier protège donc contre les soldats, pas contre un héros adverse. **Déjà le défaut codé** (SAURON-1125e, a6ee4f4 test + fda4fe7 correctif : `FSeeker::bIsHero`, `HOLCombat::IsChallengedBy`, `HOLCombatRules.cpp`, branche knight-challenge-1125a) : aucun travail neuf, aucune ligne dans la file.

**D923** (Aube, bouton du Défi du Chevalier, précise D919 et D875 ; Q-chevalier-defi-bouton = case T et libellé « Défi », 2026-11-25 18:1x) : le Défi se lance depuis la **case 4 de la grille (touche T, juste après le Sceau R)** d'un Chevalier Vertueux et d'une sélection qui en contient un (jamais en conflit avec le Sceau du Moine, la Rage du Guerrier damné ni A Z du héros) ; **libellé court « Défi »** sur la case (recharge en secondes dessous, comme la Rage), nom complet « Défi du Chevalier » dans l'infobulle (ligne `KnightChallenge` de `UnitAbilities.csv`, 8 s, 8 m, 45 s). **Déjà le défaut codé** de la question (`HOLCommandGridRules::GetKnightChallengeCell()`, à vérifier libre par `HOLCommandGridSweeps_Test`) ; reste le **lot C++ du bouton** (enum `EHOLGridCommand`, switch `HOLPlayerController.cpp`, RPC ; plan SAURON-1125d dans `AubeInProgress.md`), déjà en file avec « réponse : T / Défi » ; la touche T n'est pas injectable par `hol.UI.Key` (ligne `[ ]` de la file). **Précision du 2026-11-28 (Q-chevalier-defi-touche = A)** : la grille n'a que 12 touches AZERTY (`A Z E R / Q S D F / W X C V`), la case 4 est donc la touche **Q** (pas T) ; on garde la case 4 = Q, aucun changement de code, seuls le mot « T » de cette décision et des commentaires (`HOLCommandGrid.h`, `HOLCommandGridRules.as`) sont à corriger.

**D946** (Aube, IA et Défi du Chevalier, précise D923 ; `Q-aube-ia-defi-1435a` = A, 2026-11-30, REPONSES-1200) : **l'IA lance le Défi à partir de 2 ennemis vivants dans le rayon du Défi (8 m)**, recharge de la table. **Déjà dans main** : `MinEnemies = 2` (`Script\AI\HOLAIKnightChallenge.as:9`), rayon lu de `HOLDawnValues::RadiusCm`. Aucune tâche.

**D1011** (Moine Lumineux : une unité à part pour l'Aube, ou le Moine actuel renommé, précise D687, D862, D920 ; 2026-12-01, `Q-ecarts-docs-1201` question 21, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : créer le Moine Lumineux de l'Aube (Honneur et Sceau) et donner le Moine commun, sans ces bonus, aux Templiers en plus du Frère infirmier. Les Templiers gagnent un soigneur en combat ; demande des données et l'adaptation du code qui reconnaît le Moine, et remplace le filtre du Moine de D920. Recommandation suivie : A, parce qu'elle suit D687 et D134 et rend aux Templiers le soigneur commun prévu ; D920 serait à préciser sur ce seul point.

## Avancement

- FARAMIR-1520 (2026-11-30 15:2x-15:4x, aube-1520 d18b09e, sans C++) : 2 tests du Defi IA (chaque Chevalier juge seul, rayon inclusif) ; tests 2591/2591 vert d'emblee, aucun rouge, pas de correctif ; journal AubeInProgress.md

## Tâches

- [ ] {prio:60 wt:libre} (données + script, C++ si une liaison manque, Aube et Templiers, D1011 ; `Q-ecarts-docs-1201` question 21) créer le Moine Lumineux de l'Aube (Honneur et Sceau) et donner le Moine commun, sans ces bonus, aux Templiers en plus du Frère infirmier ; adapter le code qui reconnaît le Moine. Test rouge d'abord.

## Journal

Détail daté, le plus récent en dernier.

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E10, D687, D862, D920) : QUESTION POSÉE. D687 (3) demande un type propre LuminousMonk et écarte le Moine commun ; D134 et le GDD 07 (ligne 41) donnent le Moine commun aux Templiers. D920, plus récente, garde pourtant Monk à l'Aube et donne le Frère infirmier aux Templiers, mais sa fiche ne portait que sur la Chapelle. Dans les données, Monk est réservé à l'Aube (UnitTypes.csv:13), porte le Sceau (UnitAbilities.csv:3) et s'affiche « Moine » (HOLGameNames.cpp:32) ; Placeholders.txt annonce encore le Moine Lumineux « à venir ». Factions.csv nomme quand même Monk comme unité sainte des Templiers, alors que la colonne Faction de Monk le réserve à l'Aube ; le test des unités saintes ne vérifie que l'Aube et les Légions (HOLSiteSubsystemTests.cpp:298). Non vérifié : une partie avec les Templiers.
- 2026-12-01 22:2x-22:3x FARAMIR-2210 (aube-1520, D1011, TACHE PARTIELLE) : test rouge af291db7 (HOLLuminousMonkData_Test, 2 tests) VU rouge 22:27 (tests 2624/2626) ; correctif DONNEES 4b10bea1 + 1 commit placeholders_map (LuminousMonk Aube, Monk Templiers, Chapelles) ; RESTE : tables .uasset a regenerer (regen_tables.ps1), Honneur + Sceau lies a LuminousMonk, et le lot C++ (HOLPlayerController.cpp:2649, HOLCommandGrid.cpp:120, HOLTechnologyRules.cpp:131, HOLGameNames.cpp:29, HOLFactionRules.cpp:26 + Factions.csv) ; detail dans Docs\Rapports\FARAMIR-2210.md.
