# Auto_Journey_File.md : lignes faites ou périmées archivées le 2026-11-27 (dix-neuvième nettoyage, étape 0a, séance autonome 17:10, main = aba7f0c)

Copie telle quelle (ARCHIVER, jamais supprimer). Toutes les lignes [x] ont leurs shas dans main (`git rev-list main`, préfixe) ; deux lignes [ ] archivées parce que faites ou périmées : D920 Chapelle (dans main : CSV `Chapel` = `Dawn;Templars`, `spec-voie-1125m` fusionnée par INTEG-1126m3) et D904 « N x prix actuel » (remplacée par D915, 2b402fd dans main). Le reste de la ligne L29-5 (« commandes générées par un seul outil ») est repris en ligne [ ] dans la file.

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 18 avant nettoyage)
- [x] (sans C++, integration, D888) INTEG-1126m puis INTEG-1126m2 puis INTEG-1126m3 : integ-100b FUSIONNEE dans main 77b857a (14:14) : market-quote-1125s, tests-bindings-1125s, spec-voie-1125m, tools-l29-1126m, tools-l30-1126m2, gate-essay-cmd-1126m, 6 branches [x] ; tests 2339/2339, parts net,build PASS, gate Merge sans FAIL ; integ-100 (Haldir) abandonnee ; rapport Docs\Rapports\INTEG-1126m3.md

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 19 avant nettoyage)
- [x] (integration, D888, C++) INTEG-1126m4 : integ-101 FUSIONNEE dans main 45e2b80 (16:14) : gate-refund-1126m2, gate-refund-credit-1126m3, wall-footprint-1125m, morale-look-fix-1125m [x] ; build PASS, tests 2353/2353, net,build PASS ; reste : le credit de porte et le fantome restent a JOUER (essais), rapport Docs\Rapports\INTEG-1126m4.md

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 20 avant nettoyage)
- [x] (integration, D888, sans C++) INTEG-1126m6 : integ-102b FUSIONNEE dans main 5dbaae1 (16:55) : arwen-1126m7, integ-101 (ca46076), c38428d alert_population, sans orbit-block-1126m3 ; build PASS, tests 2353/2353, net,build PASS ; reste : orbit-block-1126m3 (C++) a corriger avant integ-103

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 21 avant nettoyage)
- [ ] (sans C++, D920, Q-chapel-faction = A, 2026-11-25 18:1x) `Tools\Data\BuildingTypes.csv` ligne `Chapel`, colonne `Faction` : `Dawn` -> `Dawn;Templars`, régénérer `Content\Buildings\BuildingTypes.uasset` (éditeur, file de build vide) ; PUIS intégrer spec-voie-1125m au-delà de c32f6a0 (743e78f, 6cbbdbe, fc3b85f), voir la ligne Chapelle plus bas

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 33 avant nettoyage)
- [x] (sans C++, L29-5, demande de l'utilisateur 2026-11-25) gate Essay valide la commande exacte de la fiche E : FAIT FARAMIR-1126m, rouge fed0ecd, correctif d5999f0 (branche gate-essay-cmd-1126m, prete) ; le point 'commandes generees par un seul outil' reste a faire

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 34 avant nettoyage)
- [x] (sans C++, L29-6, demande de l'utilisateur 2026-11-25) `Tools\AutoJourney\sync_worktrees.ps1` saute tout worktree « pris » par une autre session dans IN_USE.txt (tests-bindings-1125s de Faramir fusionné à tort) ; test dans `sync_worktrees_test.ps1` FAIT SAURON-1126m 11:42 (branche tools-l29-1126m : rouge 53acb56 vu 11:32 4 FAIL, correctif 5522077 sync_worktrees_test PASS ; Get-InUseTakenNote dans ForeignSession.ps1 ; question Retours\Q-sync-branche-prete-1126m.md, defaut A) : branche prete, a fusionner.

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 35 avant nettoyage)
- [x] (sans C++, L29-8, demande de l'utilisateur 2026-11-25) `Tools\AutoJourney\commit_docs.ps1 -Only` : diff limité à ses lignes (EtapeDefini, Jour d'autres sessions) et `eol_check` avant le commit d'EtapeDefini.md (passé en LF) FAIT SAURON-1126m 11:43 (branche tools-l29-1126m : rouge da485c8 vu 11:37 6 FAIL, correctif 1923508 commit_docs_test PASS ; -Lines t1||t2 + eol_check -Fix avant EtapeDefini.md) : branche prete, a fusionner.

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 36 avant nettoyage)
- [x] (sans C++, Templiers, ARWEN-1126m 11:28, spec-voie-1125m 3e268ca) D920 Chapelle Faction Dawn;Templars FAIT (rouge 7bfa015 vu 11:22, CSV + BuildingTypes.uasset regenere, test vert) ; la branche contient main 5dc2318 : avance rapide possible (fc3b85f, 743e78f, 6cbbdbe, spec_voie_queue) ; RESTE : preflight spec_voie_queue sur binaire a jour, passe d'integration || ARWEN-1126m3 11:58 : bug du clic sans voie CORRIGE (rouge 9cf6532, correctif 5c6259f sur spec-voie-1125m, tests 2335/2335, preflight spec_voie_queue PASS) ; RESTE : fiche E spec_voie_queue, passe d'integration

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 41 avant nettoyage)
- [x] (D915, Q-mur-prix-sous-case = B, 2026-11-25 13:0x, précise D904 B ; défaut codé A à changer, une ligne) prix des murs sur la grille fine : prix d'une case / 4 par sous-case de 1 m (palissade : 20 m = 25 Bois) : brancher la déduction dans `ServerPlaceWallLine` (HOLRpcPlayer.as:1540) derrière le cvar `hol.Wall.SubCellCostPercent` (défaut 25) passé comme CostPerCell à `HOLWallLine::StockAfterLine` (HOLWallLineRules.as:79) ; test rouge d'abord : une ligne de 20 m déduit 25 Bois, pas 100 ; les trous (D901) ne sont pas payés. Journal : FortificationsInProgress.md. || PREP-1126m 2026-11-26 (main 5dc2318) : FAIT, 2b402fd ; cvar HOLWallLineRules.as:21, LinePercent() passe a OrderPlaceBuilding (HOLRpcPlayer.as:1621) ; test HOLWallLineRules_Test.as:537

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 45 avant nettoyage)
- [x] (sans C++, 2026-11-24 soir, RECETTE-1124s FAIL) tower_wood : barres de vie des Lanciers illisibles à l'écran, `.look` périmé (~60 px) : refaire le cadrage ou le zoom, corriger `tower_wood.look`, rejouer le pré-vol, mettre à jour `Retours\E-tower_wood.md` || PREP-1126m : FAIT, .look reecrit (2ab9d77, 5a7fa30, 7823aeb, 9416e85 DANS main)

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 46 avant nettoyage)
- [x] (D908, 3a, 2026-11-24, réponse « Autre » à Q-lumiere-sacree-approche point 1, PAS le défaut codé A ; script d'abord) contrôle de l'Honneur dès l'ordre dans BeginApproach (HOLFactionPowerServer.as), refus immédiat, test rouge d'abord ; garder le paiement à l'arrivée ; journal AubeInProgress.md || PREP-1126m : FAIT, 5b7ddb6 (rouge 399989c) ; ApproachDecisionOf dans BeginApproach, HOLFactionPowerServer.as:221-240

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 47 avant nettoyage)
- [x] (D911, 3a2, 2026-11-24 apres la cloture, reponse « 4x4 de 1 m, et affiche un message de refus » ; script d'abord) message de refus a l'arrivee quand l'Honneur manque (TickPendingCasts, HOLFactionPowerServer.as), meme canal que les autres refus de pouvoir (Grep), texte NSLOCTEXT FR/EN/JA, test rouge d'abord ; journal AubeInProgress.md || PREP-1126m : FAIT, 0da0a6f (rouge bfe3fcd) + 985d6db (refus a l'ordre, RaiseRefusalNotice) ; cles VoieFer/VoieFaith/VoieStone restent a ajouter aux Game.po (ligne ARWEN-1125mc)

Section : ## Prochaine séance (par ordre de valeur ; détail dans les lignes ci-dessous) (ligne 48 avant nettoyage)
- [x] (D909, 3b, C++, 2026-11-24, réponse A à Q-lumiere-sacree-approche point 2) crochet C++ nouvel ordre du héros -> CancelPending (TYPES_A_EXPOSER de GLORFINDEL-1124e, lot C++ de la séance) ; tout nouvel ordre annule le lancer en attente ; journal AubeInProgress.md || PREP-1126m : FAIT en SCRIPT, sans C++ : 985d6db (rouge c80e562), CancelPendingOnOrder appele par HOLPlayerOrders.as:99,173,179

Section : ## Socle commun des factions (remis à jour le 2026-11-22 sur main 357a1fc ; ordre et état : `Docs\Priorite_Socle_Factions_2026-11-16.md` ; ancienne section : `Docs\Archive\Auto_Journey_File_socle_archive_2026-11-22.md`) (ligne 66 avant nettoyage)
- [x] (sans C++, D918, Q-ai-towers = B, 2026-11-25 13:0x ; défaut codé A à changer, une ligne) tours de guet de l'IA : Facile 1, Normal 1, Difficile 2 : `FHOLAITowerSettings` de `Script\AI\HOLAITower.as` (EasyMax 0 passe à 1, NormalMax 1, HardMax 2) ; test rouge d'abord : l'IA Facile pose une tour côté ennemi après MinSoldiers soldats. Journal : AIInProgress.md. || PREP-1126m : FAIT, d7b14d5 ; HOLAITower.as:11-13 EasyMax 1, NormalMax 1, HardMax 2

Section : ## Socle commun des factions (remis à jour le 2026-11-22 sur main 357a1fc ; ordre et état : `Docs\Priorite_Socle_Factions_2026-11-16.md` ; ancienne section : `Docs\Archive\Auto_Journey_File_socle_archive_2026-11-22.md`) (ligne 74 avant nettoyage)
  - [x] (S1-d) Sceau de lumière = bouton du Moine dans la grille (D862, ligne `LightSeal`, 8 m du Moine, 40 s, aucun Honneur) ; aujourd'hui seul le RPC sans appelant appelle `StartLightSeal` ; script d'abord, C++ si une liaison manque || GLORFINDEL-1123a 09:05 : texte LightSeal corrige (9d24958) ; HOLMonkSeal::Decide + RPC ServerCastUnitAbility faits en script (5d24b23, test 72db148) ; RESTE C++ : bouton Moine (EHOLGridCommandKind::LightSeal + bMonkUnit + clic -> ServerCastUnitAbility), NON compile/teste || GLORFINDEL-1123k 10:4x : rendu provisoire du Sceau (anneau bleu pale, DrawLightSealPlaceholder, ability-columns), LOGIQUE SEULEMENT (aucune commande ne lance le Sceau avant le bouton C++) || PREP-1126m : FAIT, bouton du Moine dans la grille (e5d68be) + clic sol (a4d6a48) DANS main ; G-5a passe par HOLCommandGridAction::Decide (a493984)

Section : ## Socle commun des factions (remis à jour le 2026-11-22 sur main 357a1fc ; ordre et état : `Docs\Priorite_Socle_Factions_2026-11-16.md` ; ancienne section : `Docs\Archive\Auto_Journey_File_socle_archive_2026-11-22.md`) (ligne 78 avant nettoyage)
    - [x] (S2-a, C++ : Mass, rage etape 2, GALADRIEL-1124b) FAIT sur socle-ai par GALADRIEL-1124c (test a371040, correctif 21facdc, build lance 11:25, a compiler/jouer : Docs\Rapports\GALADRIEL-1124c.md) : CastRage pose MakeEffectFromRow(NecroticRage), HOLCombatProcessor.cpp ne lit plus RageMs pour l'intervalle ; RESTE etape 3 (lectures de RageMs) || PREP-1126m : FAIT, a371040 + 21facdc DANS main

Section : ## Socle commun des factions (remis à jour le 2026-11-22 sur main 357a1fc ; ordre et état : `Docs\Priorite_Socle_Factions_2026-11-16.md` ; ancienne section : `Docs\Archive\Auto_Journey_File_socle_archive_2026-11-22.md`) (ligne 80 avant nettoyage)
  - [x] (S2-c, C++) sous-etapes 7 et 8 : attenuation FAITE (GALADRIEL-1123pd 4f688be / 905b6b8, Q-moral-attenuation) ; ClearMalusAround + immunite 5 s (D404) FAIT (GALADRIEL-1123pe e61a729 test rouge+bouchon / a3de24e regle, NON COMPILE : build + tests a lancer, test Morale.ProcessorClearsTheMalusAndProtects) ; RESTE commandes hol.Morale.Clear/Report (sous-etape 8, M9). Q-moral-attenuation : A confirmé D903 (pas d'estompe) || PREP-1126m : FAIT, 4f688be, e61a729, a3de24e DANS main ; hol.Morale.Report / Clear dans main

Section : ## Socle commun des factions (remis à jour le 2026-11-22 sur main 357a1fc ; ordre et état : `Docs\Priorite_Socle_Factions_2026-11-16.md` ; ancienne section : `Docs\Archive\Auto_Journey_File_socle_archive_2026-11-22.md`) (ligne 82 avant nettoyage)
  - [x] (S2-d, C++ réseau puis script) sous-étapes 9 et 10 : masque d'effets répliqué (absent), pastille, `HOLMoraleBlock` branché ; PARTIE SCRIPT FAITE par GALADRIEL-1123e (socle-ai : HOLMoraleView.as + crochet HUD + 4 tests non joués) ; RESTE masque C++ réseau (9) + corps de `HOLMoraleView::Read` + scénario `morale_look` || PREP-1126m : FAIT, masque reseau fad4af7 DANS main, HOLMoraleView bTimeKnown, scenario morale_look (essai OK 2026-11-25 14:3x)

Section : ## Arwen — `d751-root` — Audio, IA, Neutres (ligne 108 avant nettoyage)
- [x] (sans C++, suite E5c, ARWEN-1125mc 10:2x) traductions D911 : PowerRefusedHonor deja EN/JA dans 0da0a6f (verifie), entree FR source ajoutee (1b61d64 sur arwen-duel-1124sk) ; reste hors D911 : cles HOLSpecializationSlot VoieFer/VoieFaith/VoieStone absentes des 3 Game.po (voir ARWEN-1125mc)

Section : ## Celeborn — `hero-j8-close` — Mêlée et clôture de J8 (`NeutralsInProgress.md`, `DuelInProgress.md`) (ligne 116 avant nettoyage)
- [ ] (sans C++, suite E3a, CELEBORN-1124sa, 2026-11-24 soir) D904 coût des murs : ligne de N sous-cases = N x prix actuel déduit du stock (`HOLWallLineRules.as`, `Tools\Data\BuildingTypes.csv`)

Section : ## Celeborn — `hero-j8-close` — Mêlée et clôture de J8 (`NeutralsInProgress.md`, `DuelInProgress.md`) (ligne 117 avant nettoyage)
- [x] (sans C++, suite E3b, CELEBORN-1124sa, 2026-11-24 soir) G8 fantômes par sous-case et rouge de la sautée (`HOLWallLineBridge.as` ; `DragCells` rend 17 cases pour G1, compte lu par l'état du contrôleur) || FAIT CELEBORN-1125md/1125me : rouge ded45cd, correctif 1cf69e8 (pas fin Tile / SubDivision), tests 2241/2241 PASS 11:08 (walls-g8-1125m) ; RESTE : dessinateur a voir a l'ecran sur SubDivision 4

Section : ## Glorfindel — `net-playtest` — Légions, Sites, Déconnexion, Réseau (ligne 209 avant nettoyage)
- [x] (sans C++, suite E2c, GLORFINDEL-1124sa, 2026-11-24 soir) REGLAGE de l'aperçu hors de portée (ligne de file « aperçu de visée », `HOLFactionAim.as`, `DrawZoneCircles`) : autre couleur + marque de la position d'arrêt du héros (`ApproachPointOf`), scénario `faction_aim_free` à rejouer ; FAIT f94a172 (marque de l arret, rouge 09cee26 avant ; rejoue RECETTE-1125mb sur 7922539 : aim_far orange PASS, reserve : petit anneau blanc non explique) ; preuves Docs\Rapports\HALDIR-1125n-peri.md (GLORFINDEL-1125c)

Section : ## Sauron — `visual` — Biomes, Placeholders, Neutres (`BiomeInProgress.md`, `PlaceholdersInProgress.md`) (ligne 235 avant nettoyage)
- [x] (sans C++, suite E8a, SAURON-1124sa, 2026-11-24 soir) L14-5 / L14-6 : outil qui liste les essais au geste interne et les rouges jamais vus au bilan FAIT SAURON-1126m2 11:50 (branche tools-l30-1126m2 : rouge f226dda, correctif ba16900, Tools\AutoJourney\essay_audit.ps1 ; reste : le brancher dans session_gate Close) : branche prete, a fusionner.
