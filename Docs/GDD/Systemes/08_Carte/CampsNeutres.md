# 8.4 Camps neutres *(D32, D611 à D613)*

[GDD](../../../../GDD.md) > [Carte](../08_Carte.md) > Camps neutres

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

Les créatures neutres peuvent protéger des ressources, occuper des ruines, bloquer des passages, devenir des objectifs, ou être exploitées par certaines factions :

- Enfants du Dragon : interaction avec les créatures **mise de côté *(D315)*** (la faction n'a plus de bêtes depuis D149 ; à reprendre avec les camps) ;
- Cercle de l'Ombre : utilisation de créatures comme diversion ;
- Légions Noires : réanimation éventuelle de certains cadavres.

**Présence légère et ciblée *(décision D32)* ; des brigands au prototype, de vraies créatures ensuite *(D613)* :**

- **Quelques camps par carte**, placés symétriquement, qui **gardent quelque chose de précieux** : gisement riche, passage stratégique.
- **Pas de réapparition :** un camp nettoyé l'est pour la partie.
- **XP modérée**, comptée dans la part « Exploration + Événements » (~15 %, D05).
- Point d'appui pour les mécaniques de faction : cadavres (Légions Noires), diversion (Cercle de l'Ombre) ; celle des Enfants du Dragon est mise de côté avec les camps *(D315)*.
- Pas de chasse aux monstres façon Warcraft 3 : le combat contre les neutres reste une décision ponctuelle, pas une voie de progression.

## Décisions

**D758** (§ 8 et § 14.4, camps neutres, précise D611 à D613, réponse du 2026-11-09 à `Q-neutrals-ia-camps`) : **option B : l'IA évalue les camps neutres** (`CampPolicy` 1, valeur déjà codée dans `FHOLAIArmyData`) : un camp vu compte comme n'importe quel ennemi dans la marge de la vague (1,5), la vague attend d'être assez forte pour battre adversaires et camps vus, sans aller au camp exprès. Rien à changer. **Option C (nettoyer d'abord, cible de vague en plus) : après le prototype**, avec les vraies créatures. Écartée : A (ignorer).

**D776** (§ 8.4 et § 15, indicateur des camps neutres N7, précise D381 à D383, 2026-11-12, réponse du 2026-11-11 à `Q-neutrals-camp-indicator`, comme recommandé) : **Q1 = C : un client ne reçoit l'état que des camps déjà vus par lui** (le camp entre dans sa liste quand son brouillard l'a découvert, puis suit comme un bâtiment vu ; B, hôte et solo seulement, reste en place tant qu'aucune carte ne pose de camp) ; **Q2 = B : un point sur la minicarte, rouge = vivant, gris = nettoyé**, à la position du camp, aucun point pour un camp non découvert ; libellé de survol à fixer. Écartés : réplication de tous les camps, ligne de texte sous les sites, les deux. Dossier : `NeutralsInProgress.md`.

**D789** (§ 8.4 et § 15, minicarte, complète D776, 2026-11-12, réponse du 2026-11-12 à `Q-neutrals-camp-hover`, comme recommandé) : **A : rien au survol d'un point de camp neutre pour le prototype** (la minicarte n'a pas de survol ; la couleur rouge / gris porte l'information). Écartés : B (infobulle « Camp neutre : N gardes »), C (survol de tous les points). Dossier : `NeutralsInProgress.md`.

**D863** (Brigands, complète D858 ; 2026-11-20 ~12:30, réponse à `Q-brigands-lancier`, option A) : les Brigands gardent le Lancier (`Camps.csv` garde `Spearman`), aucun changement. Fiche : `Docs\Archive\Retours_2026-11-20\Q-brigands-lancier.md` ; `NeutralsInProgress.md`.

**D611** (Neutres — Un camp charge à vue, 2026-11-01, § 8.4) : **NQ1 = A** (réponse de l'utilisateur, conforme à la recommandation) : **un camp neutre charge à vue** : dès qu'une unité adverse entre à ~15 m du poste, tout le camp charge, et rentre quand la menace est partie (laisse ~30 m) ; un camp est un obstacle actif, on l'évite ou on le prépare, l'éclaireur isolé se fait tuer, un passage gardé est vraiment fermé. Réglage `hol.Camp.Aggro` 0 (par défaut). Écartés : B (seulement quand on l'attaque) ; C (à vue pour les armées seulement). Précise D32. Journal : `NeutralsInProgress.md`.

**D612** (Neutres — L'XP d'un camp nettoyé est partagée au prorata des dégâts, 2026-11-01, § 8.4) : **NQ2 = C** (réponse de l'utilisateur, conforme à la recommandation) : l'XP d'un camp nettoyé (modérée, famille « Exploration + Événements », D05) est **partagée au prorata des dégâts** de chaque propriétaire (les points perdus à l'arrondi vont au plus gros) ; personne n'est volé ni ne perd tout ; la somme fait toujours l'XP du camp. Réglage `hol.Camp.Credit` 2 (par défaut). Écartés : A (le dernier coup) ; B (le plus de dégâts prend tout). Précise D32. Journal : `NeutralsInProgress.md`.

**D613** (Neutres — Des brigands au prototype, des créatures ensuite, 2026-11-01, § 8.4) : **NQ3 = C** (réponse de l'utilisateur, conforme à la recommandation) : au prototype, un camp neutre est fait de **« brigands »** : les types existants (Lancier, Homme d'armes, Archer, Arbalétrier) appartenant au neutre, de couleur grise ; **de vraies créatures** (loups, ogres...) viendront après le prototype, avec leurs stats et modèles. Les camps sont une liste de types dans une table `Tools/Data/Camps.csv` : on y met les créatures le jour où elles existent, sans rien refaire. Écartés : A seule (jamais de créatures) ; B seule (créatures avant le prototype). Précise D32. Journal : `NeutralsInProgress.md`.

> Note de lecture (découpage des docs, D613) : « Après le prototype » (ancien texte du § 8.4, D32) ne vaut plus que pour les vraies créatures ; les Brigands gardent le Lancier (D863).

## Avancement

### Unités neutres et camps *(`NeutralsInProgress.md`)*

- N1-N5 et table `Camps.csv` dans `main` ; NQ1 / NQ2 tranchés (D611-D612) ; reste N2 (placement dans les cartes), N7 (affichage)
- Camps neutres, N7 (indicateur) : `GetCampState` exposé au script (ELROND-1007, templiers-1520, rouge 9e40309c5, correctif 642842304, `EHOLCampBoardState`, sans jumeau) ; reste à vérifier : build + tests (after_commit) et pose des camps (N2)
- N2 recettes : `common.camp_sites` pose un camp de Brigands entre deux places voisines (40 tailles de cartes, symétrique, hors bases / relais / sites, sans ressource dessus) ; HALDIR-1415, haldir-libre-1920 ca4578eb8 (rouge 603b2b10c) ; reste : création au chargement (C++, lot) puis régénération des cartes

### Retours d'essai

- Neutres : `melee_loops` partiel, allers-retours #7 / #9 et rotations du siège 0 (2026-11-06) ; état plus récent dans les tâches de mêlée

## Tâches
- [ ] {prio:257 wt:libre} (C++ lot, raison : liaison à exposer au script / chargement ; recettes faites, Camps neutres, D32, D613) N2 reste : créer au chargement les camps que les recettes posent (common.camp_sites, HALDIR-1415, haldir-libre-1920 ca4578eb8, rouge 603b2b10c) : [CODE DANS main : cb6564d74 et 434f5149f ancetres de main, vu SAURON-2045 2026-12-19 20:45 ; AHOLCampLayout + UHOLCampSubsystem::LoadLayout + spawn_camps dans make_map ; compile et test C++ non verifies] acteur de carte HOLCampLayout (liste {type, x, y}) lu par UHOLCampSubsystem au chargement, qui appelle AddCamp ; make_map l'écrit alors (spawn_camps) ; régénérer les cartes (éditeur, seul) ; vérifier en vraie partie les points rouges / gris de la minicarte. Un camp ne garde pas encore un gisement riche (passage entre deux places seulement). Test rouge d abord.

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-10 10:1x ELROND-1007 (templiers-1520, C++ liaison) : `UHOLCampSubsystem::GetCampState` devient UFUNCTION(BlueprintPure) rendant `EHOLCampBoardState` (l'ancien accesseur C++ = `GetCampStateRaw`, static_assert sur l'ordre des deux énumérations) ; test `HeroesOfLiberty.Neutrals.CampStateDoorState` (porte trouvée par nom, rouge 9e40309c5 par construction : porte absente), correctif 642842304, `HOLCampStateDoors_Test.as` lit la porte. Build/tests : voir `Docs\Rapports\ELROND-1007.md`.
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 ajoutée (prio:257).
- 2026-12-18 14:3x HALDIR-1415 (haldir-libre-1920, sans C++) : N2 côté recettes. `Tools/Editor/maps/common.py` : `camp_sites(recipe, avoid)` (un camp `Brigands` sur l'angle médian de chaque paire de places voisines, premier cercle de `CAMP_FRACTIONS` libre de bases / relais / sites / bornes), `camp_avoid`, `reserved_discs` écarte les ressources des camps, `make_map` vérifie et compte. Test `Tools/Tests/camp_sites_test.py` (types de Camps.csv, rotation d une place, écart d équité calculé, distances, 40 tailles) : rouge 603b2b10c (40/40 FAIL, 0 camp), correctif ca4578eb8 (PASS). Reste : acteur HOLCampLayout + lecture au chargement par UHOLCampSubsystem (C++, lot de la séance, TYPES_A_EXPOSER), régénération des cartes (éditeur, seul), gisement riche gardé (non fait). Rapport : Docs\Rapports\HALDIR-1415.md.
- 2026-12-18 19:5x ELROND-1940 : acteur AHOLCampLayout + UHOLCampSubsystem::LoadLayout (un camp Brigands = 4 membres Spearman/ManAtArms/Archer/Crossbowman, AddMixedCamp), spawn_camps dans common.make_map (434f5149f) ; C++ non compile (cb6564d74). Liste des membres = jumeau de Tools/Data/Camps.csv tant que Camps.csv n est pas une table de donnees. Cartes non regenerees.
