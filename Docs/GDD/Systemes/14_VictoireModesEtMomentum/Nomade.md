# 14.3 Nomade *(D207, D354, D402)*

[GDD](../../../../GDD.md) > [Victoire, modes et momentum](../14_VictoireModesEtMomentum.md) > Nomade

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- **Nomade *(D207)*** (façon AoE2) : départ **sans centre principal** ; les cinq travailleurs sont **dispersés, chacun seul, à des endroits aléatoires de toute la carte** *(D786, D797)*, et chaque joueur a de quoi construire un centre : **comme AoE2, le prix d'un forum est ajouté au stock de départ *(D402)*** (pas de forum offert ; le joueur le pose où et quand il veut, ou dépense autrement à ses risques, D354 ; un forum détruit en chantier ne coûte pas de vie mais ses ressources sont perdues). **Le héros apparaît avec l'un des groupes.** Avec Régicide, **le Roi apparaît avec un travailleur** *(nuance de l'utilisateur)*, pas forcément avec le héros. ⚠️ Vigilance (surtout à 8 joueurs) : au moins 40 cases (4 000 cm) entre un groupe de départ et un groupe d'un autre camp *(D786)*.

  - **Nomade *(décision D354)*** : **tant qu'aucun forum n'est achevé, le joueur perd s'il n'a plus aucun Paysan.** Un forum détruit pendant sa construction ne coûte pas de vie (on le rebâtit). Dès le premier forum achevé, les règles normales s'appliquent (vies selon le palier). Avant lui, le héros réapparaît **auprès du groupe de Paysans le plus nombreux**.

## Décisions

**D786** (§ 14.1 et § 14.3, option Nomade, chiffre D207, 2026-11-12, réponse du 2026-11-12 à `Q-nomad`) : **Q1 B : 1 Paysan par groupe de départ (cinq Paysans seuls, comme le Nomade d'AoE2)** ; **Q2 A : 40 cases (4 000 cm) au moins entre un groupe de départ et un groupe d'un autre camp**. Écartés : Q1 A (2 au plus, recommandé et codé par défaut, à changer), C (3 + 2) ; Q2 B (25 cases), C (60 cases). Dossier : `NomadInProgress.md`.

**D794** (§ 8, Nomade, précise D204 et D207, 2026-11-14, réponse du 2026-11-14 à `Q-nomad-population`, comme recommandé) : **A : au départ Nomade le plafond de population vaut 0 jusqu'au premier forum ou à la première maison finis** ; la barre du haut affiche « 5 / 0 » (les 5 Paysans de départ sont comptés, corrigé 2bde715) ; construire ne coûte pas de population. Écartés : B (plafond = population de départ tant qu'aucun bâtiment), C (bonus fixe permanent). Aucun réglage à ajouter (comportement actuel). Journal : `NomadInProgress.md`.

**D797** (§ Nomade, précise D207, D402 et D786, 2026-11-14, réglage de l'utilisateur sur l'essai `nomad_start`) : (1) **le centre (forum) du Nomade doit apparaître dans le palier 2** (aujourd'hui il est proposé dès l'âge I, case C : ce n'est PAS ce que l'utilisateur veut ; à préciser au prochain essai : sens exact de « palier 2 » = case de grille du palier 2 ou palier de technologie ; rien n'est codé) ; (2) **« dispersé » = dispersé sur TOUTE la carte**, c'est le principe du mode Nomade : le disque de 60 m autour du départ (`hol.Nomad.ScatterRadiusCm` 6000, choix provisoire de HALDIR-1114c) est donc faux, les groupes doivent naître à des endroits aléatoires de la carte entière (hors zones de sites D702, loin de tout autre camp). Journal : `NomadInProgress.md`.

> Note de lecture (découpage des docs, D797) : point 1 clos par D803 puis D831 ; point 2 (dispersion sur toute la carte) valable, code fait (ScatterRadiusCm 0).

**D803** (Nomade, forum, 2026-11-14, réponse à `Q-nomad-forum-palier`) : **A** : le forum du Nomade est rangé page « Palier II », case C, toujours constructible dès le départ ; les autres bâtiments de la page II restent grisés tant que le palier n'est pas atteint (déjà codé : `hol.Nomad.ForumAge` 1, `hol.Nomad.ForumCell` 10). Clôt D797 point 1.

> Note de lecture (découpage des docs, D803) : en partie remplacée : D831 déplace le forum de la touche C à la touche E ; page Palier II et toujours constructible restent valables.

**D816** (Nomade, durée du premier forum, D402, 2026-11-15, réponse à `Q-nomad-forum-duree`) : **B : 150 s pour 1 Paysan** (valeur AoE pleine du Centre-ville, **non divisée par 2** : ce n'est PAS la recommandation de l'agent, qui proposait 75 s, D557) ; avec la courbe N^0,63 de D312 : 5 Paysans environ 54 s, 1 Paysan 2 min 30. Le départ Nomade est donc nettement plus lent qu'un départ standard et récompense le rassemblement des Paysans ; le chantier doit exister et peut tomber (D402). À changer : `BuildTime` de `MainCentre` dans `Tools\Data\BuildingTypes.csv` (0 aujourd'hui), puis la table `.uasset` ; ne touche que les forums **construits** (le forum de départ standard est posé fini) ; la reconstruction d'un forum en ruine reste à part (D418, `ForumRebuildTime`). Journal : `NomadInProgress.md`.

**D817** (Nomade, l'IA fonde son premier forum, N3 IA, 2026-11-15, réponse à `Q-nomad-ia`) : **Q1 A** : l'IA pose son premier forum **au groupe de Paysans le plus nombreux, dès que le stock couvre le prix** (en cas d'égalité, D786 : le premier groupe, celui du Roi en Régicide ; `hol.AI.NomadForumRule 1`). **Q2 A** : elle **ne rassemble pas** ses groupes avant de poser ; les autres Paysans marchent vers la fondation pour la bâtir ensemble (`hol.AI.NomadGroupRadius 700`) ; l'envoi des autres Paysans reste à coder. Journal : `NomadInProgress.md`.

**D831** (Raccourcis de la grille, Nomade, D816, 2026-11-16, REGLAGE de l'utilisateur sur l'essai nomad_start) : le Forum (town center, MainCentre) du Nomade se pose par la touche **E** (et non C) dans la page Palier II de la grille (Z puis E).

**D799** (Réseau Nomade, 2026-11-14, réponse à `Q-nomad-net`) : **A** : le serveur réplique l'état Nomade de chaque siège (un booléen par siège dans l'état de partie) ; le joueur distant voit la case Forum et son vrai prix comme l'hôte. Journal : `NomadInProgress.md`.

**D979** (Nomade, prix du forum ajouté au stock de départ, § 14.3, chiffre D402 ; 2026-11-13 ~17:10, réponse à `Q-nomad-forum` Q1, dans la conversation) : **A : « Le prix du centre secondaire, 150 bois + 400 pierre (D783) »** ; « poser son premier forum vide presque toute la pierre ; un seul chiffre à régler pour les deux forums ». Écartés : B (un prix propre, 300 bois + 100 pierre), C (stock reçu, mais premier forum gratuit).

## Avancement

### Option Nomade D207/D354/D402 *(`NomadInProgress.md`, dans main 4851635 (2026-11-12))*

- Nomade : IA du premier forum branchée (`HOLAIBrain.as:357`) ; D796 (couvert des forêts, sans lien avec le Nomade) : fait dans main

## Tâches

## Journal

Détail daté, le plus récent en dernier.
