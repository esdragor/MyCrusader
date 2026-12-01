# 15 Barre du bas et grille de commandes *(D340, D889, D934)*

[GDD](../../../../GDD.md) > [Interface](../15_Interface.md) > Barre du bas et grille de commandes

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- **En bas *(précisé par D340)* :** une rangée façon AoE4 **à positions fixes**, de gauche à droite : le bloc de la sélection (largeur fixe ; plusieurs unités en **pastilles** « Tous (N) » puis une par type, qui passent à la ligne), le **panneau de commandes** 3 × 4 (grille de raccourcis de D30 : ordres des unités, production d'un bâtiment ; cases vides visibles), puis le panneau secondaire (les **paliers** du Paysan) ; la **mini-carte en bas à droite**. Rien ne bouge d'une sélection à l'autre.

## Décisions

**D889** (Interface, état « Bientôt » d'une case de la grille de commandes, texte anglais ; 2026-11-22 soir, réponse de l'utilisateur dans la conversation) : **deux lignes** : « Coming soon » (55,8 px pour 47 px) passe sur deux lignes dans la case au lieu d'être coupé ou abrégé. Code : branche specialization-trial (`HOLGridCell`, test UI.GridCell.StatusFit). Écartés : couper ; abréger.

**D934** (Interface, unité réservée à une voie de spécialisation, essai `spec_voie_queue` joué par l'utilisateur = REGLAGE, 2026-11-28) : une case de production **impossible à obtenir** (ex. le Frère infirmier de la Chapelle templière tant que la voie requise n'est pas choisie) est **grisée** ; elle n'est plus cliquable pour se faire refuser. L'infobulle dit ce qui manque. Chantier `SpecializationInProgress.md` / grille de commandes.

**D340** (Interface — Grille du Paysan et barre du bas façon AoE4, 2026-10-21, § 7.3, § 15) : **Paliers côte à côte, deux touches, rangées par catégorie, barre du bas fixe** (demande de l'utilisateur sur captures d'AoE4, validée au 4e essai) : un **panneau de commandes 3 × 4 unique et fixe**, cases vides visibles : ordres des unités (**Q** attaque-déplacement, avec des soldats seulement ; **S** arrêt ; **V** maintien, au lieu de D), production et « Annuler » d'un bâtiment ; à sa droite, Paysans choisis sans soldat, les **4 paliers côte à côte** (I à IV, un médaillon non cliquable avec sa touche **A Z E R**), chacun de la largeur de ses bâtiments et **toujours 3 rangées : économie, militaire, technologie** (colonne `Category`) ; palier non atteint grisé (pour l'instant seul le palier 0 est atteint) ; **deux touches** : A Z E R choisissent le palier, puis une des 12 touches le bâtiment (Maison `A` `A`, Camp de bûcherons `A` `Z`, Camp de mineurs `A` `E`, Caserne `A` `Q`) ; le palier reste choisi **tant que rien n'est posé ni annulé** (une autre touche change le bâtiment du fantôme) ; Échap, la pose, le clic droit ou une autre sélection le referment, Maj + pose le garde ; un clic sur un bâtiment le pose directement. **Barre du bas** à positions fixes, de gauche à droite : sélection (pastilles « Tous (N) » et une par type, qui passent à la ligne ; un clic rend le sous-groupe actif, comme Tab), commandes, paliers ; **mini-carte en bas à droite** ; ressources et inactifs en haut. Écartés : onglets d'âge (1er essai), en-tête de palier cliquable, panneaux qui se déplacent selon la sélection, sélection centrée, paliers au-dessus des commandes, attaque-déplacement au Paysan seul. *Remplace la grille directe de D313, précise D30 et D201.*

> Note de lecture (découpage des docs, D340) : En partie périmée : « seul le palier 0 est atteint » était l'état du jeu au 2026-10-21 (D745 : des unités attendent le palier 1) ; « toujours 3 rangées » a des exceptions : Ferme sur W (D527), Porte de palissade sur C (D892), Nécropole case 11 (D957), Chapelle de campagne sur V (D960) ; ordres ajoutés au panneau : D Monter / Démonter (D777), F Patrouille (D818).

## Avancement

## Tâches

- [~] {prio:69 wt:libre} (DEMANDE DE L'UTILISATEUR 2026-11-24 22:2x, D839, priorité haute) Passer en Angelscript le choix de l'action d'une case de la grille de commandes : aujourd'hui en C++ dans `Source\HeroesOfLiberty\Player\HOLPlayerController.cpp` (switch `EHOLGridCommand`, ~2804-2840, armements type `bBannerArmed` / `bMonkSealArmed`, clic sol) et `Source\HeroesOfLibertyUI\HUD\HOLGameScreen.cpp` (libellés/recharges par case, ~1093 `ShownGridTypes`, ~1320-1350 `case NecroticRage` / `LightSeal`). Le C++ ne garde que le widget Slate de base et un appel au script (D839 : une seule source). Raison : chaque case neuve (Sceau du Moine ce soir) coûtait 2 builds C++ de 8 à 15 min. Plan en étapes de 15 min, premier test rouge script sur la case LightSeal. || PREP-1126m (main 5dc2318) : G-1 a G-4, G-5a et G-6 DANS main (3421414, c3765bd, 9ac8a67, 0ff98f8, 0cfbbde, a493984, ce38e14) ; RESTE G-5b/c : Produce / Research / Trade / Build encore dans le switch (HOLPlayerController.cpp:2755-2872) + market-quote-1125s (3436577) : C++ n3, voir TACHE-CPP3-1126m.md
- [ ] {prio:190 wt:Galadriel} (C++ Slate, GALADRIEL-1122h, recette 1122d) le badge de touche (W) chevauche la 1re ligne du nom d'une case a etat (WCloche, Wallebarde) : la bande haute NameTopBand = 12 px ne couvre pas le badge ; defaut PRE-EXISTANT (main : UnitSlot->SetPadding(FMargin(0, 12, 0, 0))). Correctif : bande haute = hauteur reelle du badge (mesuree comme la ligne du nom) ou nom decale sous le badge, borne par ComputeNameZone ; test : Top + NameHeight + StatusHeight <= case avec la bande mesuree.

## Journal

Détail daté, le plus récent en dernier.
