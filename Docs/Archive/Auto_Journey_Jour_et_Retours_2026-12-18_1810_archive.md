# Auto_Journey_Jour.md et Auto_Journey_Retours.md : 4 passages archives le 2026-12-18 18:1x par REPONSES-1745 (copie telle quelle, rien supprime)

Reponse de l'utilisateur du 2026-12-18 17:4x a `Retours\Q-0a-jour-1130.md` : « Archiver les 4 » (option B des lignes 1 a 4 du tableau). Fiche archivee dans `Docs\Archive\Retours_2026-12-18\`. Les fiches `Retours\E-*.md` citees au passage 4 ne sont pas touchees.

## J1 : Auto_Journey_Jour.md, bilan du 2026-12-15, puce « Autres branches pretes non fusionnees » (L191)

- **Autres branches prêtes non fusionnées** : comment-jouer-1200 (Celeborn, tests 2923/2923 vus 13:03, puis 2922/2923 dont Localization.Translations rouge, voir leçon e), objectifs-1245 et escarmouche-1400 (Faramir, autre session), maconnerie-1530 (Sauron, retard 157, fusion impossible : zombie), factions-page-1215 (Legolas, étrangère).

## J2 : Auto_Journey_Jour.md, bilan du 2026-12-13, puce « Rouges restants » (L173)

- **Rouges restants** : (1) net 2 clients « Peasant of slot 0 ... 496 cm off » vu une fois dans le -Full d'integ-195, puis `-Parts net` PASS deux fois sur le même tip = flake présumé, non prouvé ; (2) `secondary_centre` : timeout au pas 65 (« Selection: none » après `Camera.Focus -16400 -4400`) sur main 22ee9cc2b, alors que b5bbb9a82 est dans HEAD (RECETTE-1630) : à corriger en deux commits, pas de prio:65 en file ; (3) spectre-1530 (485f7fcf8) et maconnerie-1530 (a8ea331cb) NON PRÊTES (code non compilé, 2884/2885) ; (4) bug C++ de `GetStandingBuildingCells` (HOLConstructionReadLibrary.cpp:594-606) : il ne rend pas l'Autel de sang posé par cheat, donc la levée est refusée (ELROND-1600, lot C++ TYPES_A_EXPOSER) ; (5) fusion de clôture : Glorfindel CONFLIT (spectre-1530 contre main : BuildingTypes.uasset, UnitTypes.uasset, ArtVisuals.csv) et Sauron ECHEC (code 2, maconnerie-1530, retard 130 ; l'éditeur figé PID 40852 tient ses DLL, non tué).

## J3 : Auto_Journey_Jour.md, puces « Restes (prochaine seance) » des bilans du 2026-12-07 (L23), 2026-12-08 (L112), 2026-12-09 (L123) et 2026-12-10 (L134)

### Bilan du 2026-12-07

- **Restes (prochaine séance)** : `melee_stuck_8` toujours FAIL en scénario (cause vue, correctif partiel de walls-1520, hors suite de tests) ; `.locres` des murs non régénéré (pas d'outil gather) ; `{prio:260}` rochers D802 (régénération des cartes non faite : UnrealEditor d'une autre session, `VisuelEtAnimations.md`) ; questions ouvertes `Q-soin-ou-suivi-1157` (défaut A : le Soin gagne si un Moine est dans la sélection), `Q-fosses-labeur-1157` (défaut A : deux cvar, valeurs au choix de l'utilisateur), `Q-deploy-scene-1240` (défaut : A probable, Mangonneau, ligne prio:152 à fermer).

### Bilan du 2026-12-08

- **Restes (prochaine séance)** : `melee_stuck_8` instable (2 FAIL sur 5 après 8194638f ; cause du clignotement de cible NON vue, hypothèse H1 `Step.bMoves` `HOLSimulationProcessors.cpp:1164`, aucun correctif sans test rouge) ; rouge NON vu pour ELROND-1520 (4006afae, tir de la tour de bois) ; essais prêts non joués : `E-wall_free_angle_mouse`, `wall_gate_45` (refus de porte sur mur non droit), Défi du Chevalier en partie ; `E-monk_luminous` NON REPRODUIT deux fois (1er lancement ~95 s) ; tri des fiches [À ESSAYER] (8 pour un plafond de 6 au 2026-12-08 16:0x ; `lay_brother_name` et `necro_tower_lane` sont jouées OK le 2026-12-08) ; lignes périmées de `Docs\Domaines_pris.md` (GLORFINDEL-2230, SAURON-2230) ; `prio:25` / `prio:26` de `Docs/Sujets/OutilsEtProcessus.md` à écrire par l'utilisateur ou la principale (règle 8 d'`Auto_Journey.md`, règle `-Integration` / `-AgentName` de `brief_commun.md` et de la Checklist : fichiers interdits aux agents).

### Bilan du 2026-12-09

- **Restes (prochaine séance)** : **essais-1520 fd8768ae5 ÉCARTÉE** de integ-179 (relance GatherText : le manifest passe à 770 textes et ramasse 4 clés de main sans en/ja : `HOLGameNames/TechStatCurseStrength`, `HOLGameNames/TechStatNecromancerRaiseSpeed`, `HOLGameNames/Stable`, `HOLGameScreen/AttackedElsewhere` ; correctif = ajouter ces 4 traductions dans `Content/Localization/Game/{en,ja}/Game.po`, rapport INTEG-1553) ; **walls-1520 20835374d ÉCARTÉE** (non prouvée fautive : rouge 1 de la passe 1, cvar melee à 0) ; `melee_stuck` **prio:142** (cause vue par CELEBORN-1229 : le signe du GoalSide change avec le blocker, main tenue 0,5-1 s à contre-sens ; cvar `hol.Combat.RearSlideGoalCommit` défaut 0) ; patrouille **prio:219** non faite ; **Rempart béni** (lot C++ listé par FARAMIR-1522 : `DamageBuilding` HOLConstructionSubsystem.cpp:706, invulnérabilité par segment, `StartBlessedRampart` HOLHeroSubsystem.cpp:772 ; `Q-rempart-beni-valeurs-1304`) ; **Seigneur Damné** (C++, `HOLFactionRules.cpp:28`) ; **Montage / Démontage en dur FR `HOLGameScreen.cpp:1061`** (C++) ; **GatherText des Templiers** à lancer (INTEG-1520 : « GatherText à faire ») ; 3 constantes `honor.*` de `HOLDawnValues.as` (value_consumers_test 17/18) ; `Q-escorte-camouflage-1352` à répondre. Worktrees avec commits hors main au gate Close (`+N/-0`) : Faramir +2, Elrond +2, Celeborn +12, Arwen +4 (non fusionnés : la fusion est l'affaire d'un intégrateur, jamais de CLOTURE).

### Bilan du 2026-12-10

- **Restes (prochaine seance)** : Glorfindel : le tir camouflage B en net (C++ : le filtre `SeenByStealthZones` empeche les tireurs de tirer a 2 clients) ; Faramir : l'essai du Rempart beni ; porte de palissade 22c62cca1 (lot C++ : compile + rouge a VOIR + correctif) ; `melee_stuck_8` correctif b229bdb37 **non verifie** (after_commit en file au moment de la cloture) ; prio:23 (C++ `BindDamageRuleByName`) ; Doom Rider en anglais accepte (D1051), tache prio:9 (`HOLGameNamesTests.cpp`, `legions_roster_gesture.txt` avant fusion de legions-int-2206).

## R1 : Auto_Journey_Retours.md, section 1, lignes d'essais forum_garrison / secondary_garrison / rampart_blessed / crusade_call (L25-L28)

- `forum_garrison` : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Elrond\Tools\Scenarios\play.ps1 forum_garrison -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond` : les 3 Lanciers entrent dans le Forum, puis tirent sur 2 Lanciers rouges. **A TRANCHER** : dans l'image « during », quatre grandes formes verticales immobiles sur le toit (manche de bois et fer blanc) au lieu d'une flèche en vol vers les ennemis ; placeholder de projectile ou échelle ? (fiche : `Retours\E-forum_garrison.md`).
- `secondary_garrison` : même commande avec `secondary_garrison` : Centre secondaire garni ; mêmes quatre formes verticales sur le toit à trancher (fiche : `Retours\E-secondary_garrison.md`).
- `rampart_blessed` : même commande avec `rampart_blessed` : visée du Rempart béni, jauge 100 puis 60, trois anneaux dorés ; la case affiche « recharge 60 s » alors que le .look parle de 8 s (le halo dure 8 s) : à valider avec le GDD.
- `crusade_call` : même commande avec `crusade_call` : une dizaine de croisés quittent la Citadelle B et marchent vers la Citadelle ennemie, population inchangée (fiche : `Retours\E-crusade_call.md`).
