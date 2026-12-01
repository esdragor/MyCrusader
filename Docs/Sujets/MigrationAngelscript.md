# Migration Angelscript

[GDD](../../GDD.md) > Migration Angelscript

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Avancement

### Notes de la file

- (MIG-C++-FINAL point 3 : tests C++ portes retires par E3-FIN SAURON-1116r 16613ce ; RESTE a retirer au point 3 : StartingPeasants.Count, FactionChoice.Bodies, MatchLossText, Map.Rules, GameNames x3, Market.Table (import UE), apres exposition des types manquants.)

### Historique encore ouvert

- Migration, REPRISE 11 du 2026-11-18 (16:5x, « continue migration auto journey », session principale, main 0691257 LOCAL, RIEN POUSSÉ) : gate Launch PASS (2 UnrealEditor présents = ProjectShiva, pas HOL ; mémoire virtuelle libre 3,7 Go) ; FAIT : colonne « reçu » de CancelBuilding dans rpc_orders_p3p4_run.ps1 = cause trouvée (un octet 0x08 parasite dans le motif, « \b » mal tapé), rouge reproduit hors jeu sur le vrai journal puis vert (recv=True, effet True), commit 0691257 dans maps puis main (ff-only, outils seuls, sans build)  ; sync_worktrees -NoBuild 16:59 : 7 worktrees à main 7a30ba0 (Faramir : conflit de doc ScenariosInProgress.md résolu à la main, fog 0640ba6 garde ses 4 fichiers à lui : WIP D827/D828 non fusionné), BINAIRES PÉRIMÉS partout sauf Haldir (aucun build lancé, machine saturée) ; aides CallN/CallEx/CallCheat : fusion jugée hygiène pure (84 sites, aucun effet joueur) et NON faite ; RESTE : Garrison (décision de données), Palier d'unité, Marché Sell/BuyWithGold, CommandGrid / Formation partiels, aides CallN/CallEx/CallCheat, sync_worktrees de fin, critère B de D846
- Migration pilote 1, le chat (GLORFINDEL-1116m/n, net-playtest, 2026-11-16 20:12-21:31) : **dans main 9622f8a** (FUSION-1116b 21:45, net-playtest 710decf) ; MIG-P1a VERT a9e8811 ; MIG-P1b VERT 0a3f09a (regle du chat serveur en script, HOLChatRules.cpp/.h supprimes) ; MIG-P1c FAIT (regle changee sans build) ; net-playtest PRETE pour la fusion (93d11b6) ; MIG-P1d RPC en script NON CONCLU (sonde 715158a sur try-as-rpc, jamais fusionnee)

## Tâches

- [ ] {prio:122 wt:libre} (agent précédent arrêté, reprendre depuis b65d591, tout dans main) (MIG-C-MatchConfig, C++ de liaison, CELEBORN-1117n/o, hero-j8-close c5d6938 + b65d591, NON COMPILE) 8 tests C++ retires (c5d6938) ; SubsystemFile, PlayerColors, NeutralUnitColor portes dans HOLMatchConfig_Test.as via 6 fonctions de liaison neuves (HOLMatchConfigReadLibrary) ; restent en C++ jusqu'au rouge vu puis vert : ces 3 (la verification du fichier absent de SubsystemFile reste C++) ; reste : build groupe, rouge vu, vert, retrait des 3

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [AngelscriptInProgress.md](../../Docs/Archive/Journaux/AngelscriptInProgress.md).
