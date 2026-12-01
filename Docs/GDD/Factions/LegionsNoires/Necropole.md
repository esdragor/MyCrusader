# 13.3 Nécropole *(D338, D949, D957)*

[GDD](../../../../GDD.md) > [Légions Noires](../LegionsNoires.md) > Nécropole

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

- Les règles sont dans les décisions ci-dessous.
- Voir aussi : D338 (bâtiments des lanceurs de sorts, plusieurs factions), dans le [journal des décisions](../../Historique/21_JournalDesDecisions.md) ; D959 (test des cases de la grille, case 11 confirmée), dans les décisions ci-dessous ; [Nécromancien](Necromancien.md).

## Décisions

**D949** (Légions, où se recherche la Tour des nécromanciens, précise D682, D338 et D933 ; `Q-necrotower-0953c` = C, 2026-11-30, REPONSES-1200) : **C, la Nécropole, bâtiment à créer** (et non la Caserne de la recommandation A) ; **coût et durée de la recherche gardés : 200 nourriture, 200 or, 45 s**. Vérifié : aucune ligne `Necropolis` dans `Tools\Data\*.csv`, aucun bâtiment ne produit le Nécromancien ; la branche `raise-0953` (a7e0e29, 9f0f7c3, c2af81b) met la ligne `NecroTower` à la Caserne : **à reprendre, à ne pas fusionner telle quelle**. Les valeurs du bâtiment (PV, coût, durée, case, palier) sont posées dans `Retours\Q-necropole-valeurs-1200.md` ; D338 (palier 1) et D682 (spécialisation) ne disent pas la même chose sur le moment où elle se construit : posé dans cette fiche. Ligne `[ ]` en tête de la file, après la réponse à cette fiche.

**D957** (Légions, Nécropole : valeurs et moment, précise D949 et **lève la divergence entre D338 et D682** ; `Q-necropole-valeurs-1200` : Q1 = A, Q2 = A, 2026-11-30 vers 13:00) : (1) **Q1 A** : ligne `Necropolis` = empreinte 1200 x 1200, 1500 PV, 150 bois + 100 or, 30 s, produit le Nécromancien, âge 1, faction Legions, catégorie Military, **case 11 à vérifier** (c'est la case de la Chapelle de campagne de l'Aube : la grille se filtre-t-elle par faction ?) ; (2) **Q2 A** : la Nécropole est constructible **dès le palier 1**, en **plusieurs exemplaires** ; la **Tour des nécromanciens (palier 2) se recherche dans n'importe quel exemplaire debout**. **Divergence levée** : D338 (palier 1, bâtiment des lanceurs de sorts) est **retenu** ; la lecture de D682 qui rangeait la Nécropole parmi les choix exclusifs liés à une spécialisation est **écartée** pour la Nécropole (les Fosses de labeur / l'Autel de sang restent exclusifs, D07) ; D338 et D682 ne sont pas effacés, D957 les précise. Complète la tâche de D949 (coût et durée de la Tour inchangés : 200 nourriture, 200 or, 45 s).

**D959** (Légions / grille, test des cases, précise D957 ; `Q-necropole-case-test-1526` = A, 2026-11-30 vers 15:51, REPONSES-1553) : réponse de l'utilisateur, citation : « option A pour le test, et oui grise la case V ». **A** : `Test_CGSWTableCellsUnique` (`HOLCommandGridSweeps_Test.as`) cherche les cases en double **par faction**, avec le filtre du jeu (la colonne `Faction` du type lue par `FTable::Allows`, comme `GetBuildableTypes(FactionKey)`, HOLPlayerController.cpp:2450 -> HOLBuildingTypes.cpp:39-55) ; la Nécropole (Légions, case 11 âge 0) et la Chapelle de campagne (Aube) ne sont plus comparées, car jamais dans la même grille (réponse à la vérification que D957 laissait ouverte : oui, la grille se filtre par faction) ; **aucune paire n'est tolérée** (l'option B est écartée) : deux bâtiments d'une même faction, ou un bâtiment commun et un bâtiment de faction, sur la même case font toujours échouer le test ; les tolérances de la Citadelle / Fosse des damnés disparaissent (même cas, deux factions). Branche integ-144 (e369605), NON COMPILÉ, non lancé. La case 11 de D957 est confirmée.

> Note de lecture (découpage des docs, D959) : L'état « Branche integ-144 (e369605), NON COMPILÉ, non lancé » est périmé (suivi, aucun Dxxx) : d'après Docs/Sujets/OutilsEtProcessus.md, integ-144 est dans main (e98de7a) et le test est vert.

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D683, D684, D949, D957) : Tour des nécromanciens, choix gratuit ou recherche payante : D682 en fait une technologie de spécialisation, et D683 (4) avec le § 9.5 disent qu'une telle technologie est gratuite, appliquée après le délai de D684 (45 s au palier 2) ; D949 et D957, plus récentes, fixent une recherche à la Nécropole pour 200 nourriture, 200 or et 45 s sans citer D683 ni D684, et sans dire si la recherche remplace le choix exclusif contre la Fosse des damnés ou s'y ajoute. De plus, D957 la met au palier 2 alors que la ligne NecroTower de Technologies.csv a MinTier=1. Vérifié : ces décisions, la fiche Q-necrotower-0953c (elle rappelle que la Tour doit fermer la Fosse, lien à brancher), les données et le sens de MinTier (HOLTechnologyTypes.h:49) ; non vérifié : le jeu lancé.

- À VÉRIFIER (découpage des docs, rien changé ; D957, D959) : Âge de la Nécropole : D957 dit « âge 1 » et « dès le palier 1 », D959 écrit « case 11 âge 0 » mais ne confirme que la case ; les données ont Age=0 (BuildingTypes.csv), alors que HOLBuildingTypes.h:136 définit 0 = Fondation et 1 = Essor (palier 1). Vérifié : données, commentaire du code, fiches Q-necropole-valeurs-1200 (âge 1 = palier 1) et Q-necropole-case-test-1526 (dit que D957 a posé Age=0 ; page I choisie pour sa case libre). À trancher : constructible dès la Fondation ou seulement à partir de l'Essor ? Non vérifié : le jeu lancé.

## Tâches

- [ ] {prio:42 wt:libre} (C++ + données, D949, REPONSES-1200, Légions) créer la Nécropole (ligne `Necropolis` de `BuildingTypes.csv`, noms en / ja, produit le Nécromancien, icône provisoire dans `Placeholders.txt`) valeurs RÉPONDUES (D957, Q1 A : 1200 x 1200, 1500 PV, 150 bois + 100 or, 30 s, âge 1, case 11 à vérifier contre la Chapelle de campagne de l'Aube ; Q2 A : dès le palier 1, plusieurs exemplaires, la Tour dans n'importe quel exemplaire debout) ; reprendre `raise-0953` : `NecroTower` dans la Nécropole (200 nourriture, 200 or, 45 s), pas à la Caserne. **FUSION-144 : le travail d'integ-144 sur ce point est dans main e98de7a ; à relire point par point avant de cocher.**
  - (GALADRIEL-1106 2026-12-01) L26 relue : 1cc42f9 (legions-1520) ajoute la lecture .uasset + grille de la Necropole, a lancer ; L27 ralentissement : Retours\Q-necro-ralentissement-1106.md (valeur, marche ou cadence, un lancer ou deux), marche ralentie = lot C++ (levier de vitesse, HOLUnitOrderProcessor.cpp)

## Journal

Détail daté, le plus récent en dernier.
