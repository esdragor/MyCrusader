# Visuel et animations

[GDD](../../GDD.md) > Visuel et animations

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Avancement

### Animations

- Variantes de chutes par type (2 ou 3, choisies par unité) *(après le prototype)*

### Biomes *(D651-D656, D660, `BiomeInProgress.md`)*

- Biomes : B0 à B3 avancés dans main ; coût S1 / S2 et B4 en tâches ; B5 et lecture des couleurs soleil / ciel / brume du monde (C++) à vérifier
- Forum, revue K à T (2026-11-08) : avis de l'utilisateur à vérifier

### Visuel des bâtiments (branche `visual`, Sauron, FUSIONNÉE dans `main` le 2026-11-06, 2eba156) *(`VisualInProgress.md`)*

- Visuel des bâtiments : Forum « K » retenu ; autres bâtiments, coût S1 et question ouverte sur les limites du kit pour la variété des factions : à vérifier

## Tâches

- [ ] {prio:97 wt:libre} (à décider par l'utilisateur, 2026-11-13 soir) voie de l'Arquebusier (les GIF n'ont ni lettres ni animation neuve : pas de choix, voir la ligne Sauron), projectile visible des engins de siège (C++ de présentation), largeur « proche » de BUILD LENT (N/2..2N).
- [ ] {prio:260 wt:Sauron} (sans C++) rochers D802 : FAIT EN PARTIE 2026-11-15 SAURON-1115a (visual 36a4be8, test rouge bf9d823) : ROCK_STYLE (A/C/D, defaut C) + FacetBoulder/FacetStone dans DECOR_KINDS + mapSize sur rocks_compare/resources_compare + resources_game.* au .gitignore ; reste : regeneration des cartes (editeur seul), Q-rocks-proportion REPONDU (Q1 C, Q2 C : D820)
- [ ] {prio:261 wt:Sauron} VOIE A VALIDEE par l'utilisateur 2026-11-14 ; DANS LE JEU sur `visual` (8fd7cef, scenario arquebusier_gestes preflight PASS, a essayer par l'utilisateur, a fusionner) ; FAIT 2026-11-14 SAURON-1114f (83396ea) : bras droit 0 cm, balle SM_Bullet, fumee (MuzzleSmoke), test MuzzleSmoke, test des soldats armes etendu ; ESSAI JOUE OK par l'utilisateur 2026-11-14 (apres reglage : fumee divisee par 5) ; FUMEE TRANSLUCIDE FAITE 2026-11-14 SAURON-1114h (cc69bac, ESSAI JOUE OK par l'utilisateur 2026-11-14) ; FUSIONNE dans main b61178a (2026-11-14) ; reste : son (attend le chantier audio de combat A4), corps propre (attend l'artiste), mort neuve (chute de l'Arbalétrier gardee par l'utilisateur) ; FAIT EN PARTIE 2026-11-14 SAURON-1114c (voie A : gestes neufs + GIF avec lettres `Saved\AnimPreviewrquebus_new_A.gif`, question à reposer, non commité ; reste : réponse de l'utilisateur, voie B/C si choisies, bras droit 4 cm dans le tronc image 56) ; ligne d'origine : (sans C++, hors jeu, 2026-11-14, Q-arquebusier-modele restée ouverte) Arquebusier : l'utilisateur dit que les GIF n'ont pas de lettres et ne montrent que les gestes de l'Arbalétrier ; créer de VRAIS gestes neufs (tir + recul + fumée, rechargement à la baguette ; marche arme sur l'épaule en option), refaire des GIF avec la lettre du candidat écrite à l'écran, puis reposer la question ; `AnimationsInProgress.md`.
- [ ] {prio:262 wt:Sauron} (sans C++, machine calme, HORS SÉANCE (créneau à part), Sauron/visual, ~25 min) Mesures S1/S2 du décor générique des Biomes (2128 pièces HISM sur la Plaine) : `biome_decor_cost.ps1 -Rounds 3` ; lancer seul, sans autre éditeur ; aucun chiffre le 2026-11-08 (machine jamais libre).
- [?] {prio:263 wt:Sauron} (attend l'utilisateur) Biomes B4 : colonne biome de Maps.csv après son jugement des cinq looks (Q2 = B) ; `E-biome_decor_tour.md`, `Q-biomes-look.md`.
- [ ] {prio:264 wt:Sauron} (2026-11-10, Sauron, apres le lot ressources et decor PQ-1) Modele de l'Arquebusier ET ses animations (marche, tir a poudre, rechargement, mort ; aujourd'hui celles de l'Arbalétrier) : corps propre, fumee de poudre, son de tir (Placeholders.txt ligne 27) ; dix echantillons vus dans le jeu, l'utilisateur dit aime / pas aime ; Palier3InProgress.md. **2026-11-13 Sauron-1113c : tour 1 HORS JEU fait (planche A-J, `Tools\Editor\arquebus_sheet.py`, branche visual), attend `Retours\Q-arquebusier-modele.md`. 2026-11-13 Sauron-1113d : GIF animes voies A et B faits (`Tools\Editor\arquebus_gif.py`, ebd758a sur visual ; chemins dans la fiche), attend toujours la reponse.**
- [ ] {prio:265 wt:Sauron} (sans C++, suite E8b, SAURON-1124sa, 2026-11-24 soir) mesures S1/S2 du décor des Biomes : HORS SÉANCE (machine calme, créneau à part, ligne 190) : ne pas lancer

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [AnimationsInProgress.md](../../Docs/Archive/Journaux/AnimationsInProgress.md).
Ancien journal (archivé tel quel) : [ArtistesInProgress.md](../../Docs/Archive/Journaux/ArtistesInProgress.md).
Ancien journal (archivé tel quel) : [BiomeInProgress.md](../../Docs/Archive/Journaux/BiomeInProgress.md).
Ancien journal (archivé tel quel) : [VisualInProgress.md](../../Docs/Archive/Journaux/VisualInProgress.md).
