# GLORFINDEL-1345 (prio:231, patrol-scenario-1330, sans C++)

APPELS_DECLARES: ~33 (une seule tache de code apres le quick_check ; 2e tache non prise faute de reste utile sans C++)
HEURE_DEBUT/HEURE_FIN: 13:47 / 13:58 (Get-Date)
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (sans C++)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: 1c7082edb (Test_PatrolBridgeCollectLegsGivesTheTurnedRoundLegsForAPureClient, stub CollectLegs qui ne collecte rien), vu 13:54 : tests 2860/2861 REGRESSION ; assertit l'effet : oui (unite arrivee en B recoit un trajet vers SON point A, unite en route aucun, unite morte quitte le livre)   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (1c7082edb rouge, 4c66f6ecc correctif), dernier a ~13:58, merge_main_fait: non (non demande)
TESTS: etape 1 = quick_check -Parts tests sur 4126f0432 : 2860/2860 PASS (Test_PatrolBridgeStepWithSendsAnIdleUnitBackWhenItStoppedShortOfB vert) ; etape 2 = rouge 2860/2861 puis vert 2861/2861 (13:58) ; TESTS_TAUTOLOGIQUES: 0
  Sorties completes : Docs\Rapports\GLORFINDEL-1345-qc.txt, -qc-red.txt, -qc-green.txt
ESSAIS: aucun (patrol_gesture deja joue par GLORFINDEL-1330 ; pas de rejeu reseau)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : tip 4126f0432 prouve vert (2860/2860). Preflight non lance (pas demande) donc 'Abomination has no mesh' (ARWEN prio:5) non rencontre.
- FAIT : client reseau pur de la patrouille. Chaine d'appel : HOLFollowBridge.as Step -> HOLPatrolBridge::StepAll ; trajet = RequestAttackMoveUnits (deja expose, HOLControllerCommandLibrary.cpp:549 -> AHOLPlayerController::RequestAttackMove, HOLPlayerController.cpp:3276, RPC via HOLRpcScriptRoute) : aucun .cpp a changer.
  StepAll quittait si !HasAuthority. Maintenant : autorite = StepWith (file de commandes) comme avant ; client pur = HOLPatrolBridge::CollectLegs (nouveau, utilise HOLPatrolOrders::StepLeg, decision pure partagee avec Step) puis RequestAttackMoveUnits par unite.
  Piege traite : RequestAttackMove appelle NativeManualOrder -> HOLPatrolBridge::OnManualOrder qui terminerait la patrouille a chaque trajet ; StepAll sauve l'etat de l'unite avant l'envoi et le remet apres.
- RESTE : curseur d'armement 104 (C++, lot C++), rejeu net_match d'une patrouille client reel.
NON VERIFIE: le chemin client pur n'a jamais tourne en reseau reel (seule la decision CollectLegs est testee ; l'envoi RPC, la remise d'etat apres NativeManualOrder et la lecture de GetUnitLocation / IsUnitIdle sur un client ne sont vus que par lecture de code). Diagnostics Angelscript editeur non relus (DIAGNOSTICS_AS: compilation des scripts par quick_check OK). Indentation de CollectLegs a deux tabs au lieu d'un (cosmetique).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel
ANOMALIES_PROCESSUS: Edit multi-lignes refuse 3 fois (indentation mal comptee) ; `git commit -F -` avec here-string PowerShell 5.1 echoue (utiliser -m -m).
GIT_STATUS_PRINCIPALE: docs seulement (Auto_Journey_Jour.md, ControleEtOrdres.md, EtapeDefini.md genere, AppelDeCroisade.md d'une autre session, Docs\Rapports) : oui
Doc de sujet : journal ajoute dans Docs\GDD\Systemes\07_UnitesCombatEtControle\ControleEtOrdres.md (edit_line.ps1). La ligne de tache prio:231 n'a pas ete modifiee (reste ouverte : curseur 104).
