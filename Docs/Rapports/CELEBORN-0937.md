# CELEBORN-0937 (2026-12-09, worktree HeroesOfLiberty-Celeborn, branche walls-1520)

Tache 1 : prio:5 fantome de la porte refusee sur mur non droit. DEJA FAITE avant mon lancement (CELEBORN-1202 + CELEBORN-1213), aucun code a ecrire.
Tache 2 (repli) : prio:142 melee_stuck residu #2, run instrumente (regle 3g), aucun correctif, CAUSE vue en partie.

APPELS_DECLARES: ~38 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 09:26:01 / 09:45 (arret dur 09:54 non atteint)
PREMIER_BUILD: sans C++   BUILD: sans objet (aucun code)   LAUNCHCHECK_DEBUT: Get-StaleBinaryProblem vide (binaire a jour, 1ca4bbde ancetre de HEAD)
TEST_ROUGE: sans objet (aucun code neuf) ; assertit l'effet : sans objet   TEST_ROUGE_SEPARE: sans objet
COMMITS: 0, merge_main_fait: oui (walls-1520 contient main 57030ce8, ancetre verifie)
TESTS: aucun quick_check (aucun code) ; rejeux scenario melee_stuck_8 -Hidden : 7 passes valides = 1 FAIL (pass 1) / 6 OK ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: melee_stuck_8 : LOGIQUE SEULEMENT (play.ps1 melee_stuck_8 -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn), pas de PNG, pas de fiche E-*.md
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
AFTER_COMMIT: aucun commit, aucun after_commit lance

## FAIT
- prio:5 : prouve DEJA FAIT. Chaine d'appel (brief 3f) : fantome = HOLPlayerController.cpp:3561-3633 (UpdatePlacementGhost) -> UHOLWallLineBridge::NativeObliqueGate (HOLWallLineBridge.cpp:71) -> HOLWallLine::ObliqueGate (HOLWallLineRules.as:753, rend le yaw du mur meme refuse) ; message court = EHOLPlacementRefusal::GateNeedsPieces (HOLConstructionSubsystem.cpp:450, HOLGameScreen.cpp:168/220, Game.po fr/en/ja). Commits 78c943a6 (test rouge) + 72e82f80 (correctif), tous deux ancetres de main et walls-1520 ; CELEBORN-1213 a compile et vu le rouge (2743/2744) puis le vert (2744/2744). Ligne prio:5 de Fortifications.md cochee [x] (edit_line.ps1) + journal.
- prio:142 : melee_stuck_8 rejoue 7 fois valides (pass 1 09:28, pass 2 09:33, passes 5-9 09:39-09:44). 1 FAIL / 6 OK, toutes 907 pas.

## CAUSE (partielle) : ligne de journal qui la montre
FAIL pass 1 : `Sanity: FAIL unit #12 (slot 1) at (-10673, 436) spins over 8 s: path 1091 cm, net 522 cm, turn 23.3 rad (net -6.5, to and fro 11.3), 5 reversals` ; `SanityEnt: unit #12 is ent 12`. Journal : scratchpad CELEBORN-0937_pass1.log (C:\Users\baudo\AppData\Local\Temp\claude\s\538781958241\scratchpad\CELEBORN-0937_pass1.log).
- Le #12 combat le #4 immobile en (-10234,155) (pas 51-106). #4 mort, nouvelle cible #5 a l'ouest (-10611,265) avec les amis #13/#14 sur le chemin.
- SanityTrail #12 : nord jusqu'a (-10319,321), puis demi-tour sud jusqu'a (-10247,157) (point de depart), puis nord de nouveau et contournement jusqu'a (-10673,436).
- 08.28.52.4 a 08.28.53.0 : 12 lignes `SlideBlink: ent 12 ... touching 2 kept 1 shutL 1(by 14) shutR 0(by -1) shutAfter 0.05 -> 0.55` = l'attente voulue de 0,5 s (HOLCombatRules.h:509) puis retournement du cote tenu (L511, tour engage), l'ami #14 etant en combat donc immobile.
- 08.28.53.17 a 53.58 : 8 SlideTurn (out 317,-147 -> 3,-390, wanted constant ~(-600,-300), blocker 14) puis `blocker -1 sliding 0 free 0.05`, wanted post-AvoidBodies (-176,674) = vers le nord : l'unite remonte ; SlideForget why 3 (free 0.50) en (-10310,362).
- Aucun wanted a sens alterne, aucune cible (0,0) dans cette fenetre : ce n'est ni le residu SlideWantedWay (CELEBORN-1432) ni le clignotement de cible de CELEBORN-1415/1455. C'est un aller-retour nord-sud d'environ 170 cm sur place (attente + demi-tour autour de l'ami qui combat), compte comme spin par Sanity (to and fro 11.3 rad). Pas un tour sur soi-meme.
- CAUSE: non vue en entier : pourquoi le wanted post-AvoidBodies saute au nord a 08.28.53.575 (l'ami #14 sort-il du cone de 60 degres de Ahead ?).

## RESTE
- Instrumenter (UE_LOG) la sortie de glissade `blocker -1 sliding 0` : Ahead, cone, wanted avant/apres AvoidBodies, position de #14, pour ent 12 (HOLSimulationProcessors.cpp ~1456 / SlideAlongFriends). Lot C++ de la seance (code par unite et par pas du processeur Mass), un build.
- Hypothese a tester ensuite par un test rouge C++ : le retournement du cote tenu apres 0,5 s ne doit pas ramener l'unite a son point de depart ; un ami en combat (immobile) fait un obstacle permanent, donc ne se contourne qu'une fois.
- prio:142 et prio:144 restent NON cochees (6 OK / 1 FAIL sur 7 : residu #2 non clos, il passe de 2/5 FAIL a 1/7).
- Essai a la souris du refus de la porte (prio:5), a la charge de l'utilisateur.

NON VERIFIE: que le FAIL est le meme residu que celui de CELEBORN-1415 (unit #11) : ici unit #12, mecanisme different. 1 seul FAIL vu en 7 passes, donc la lecture repose sur un cas. Les passes 3 et 4 de mon script de relance ont relu le journal de la passe 2 (le jeu n'a pas demarre, un processus de la passe 2 tenait le journal) : ecartees.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn
ANOMALIES_PROCESSUS: au 1er rejeu, play.ps1 -Hidden a annonce fermer 10 processus (cl, cmd, crashpad_handler, CrashReportClientEditor, dotnet, powershell x3, UnrealEditor, zenserver) : cl et dotnet pourraient appartenir a un build d'un autre worktree ; non verifie, a surveiller.
GIT_STATUS_PRINCIPALE: `git -C C:\Users\baudo\Documents\MyCrusader status --short` : docs seulement (Auto_Journey_File.md, Fortifications.md, MeleeEtMarcheEnBloc.md modifies par moi, autres docs de sessions paralleles) ; inchangee hors docs voulus : oui
