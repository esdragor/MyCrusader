# CELEBORN-0943 : p142 melee_stuck residu #2, orbite autour du point but (SlideAlongFriends)

APPELS_DECLARES: 26 (arret dur 10:13 respecte)
HEURE_DEBUT/HEURE_FIN: 09:44 / 10:06
PREMIER_BUILD: 09:47 (via after_commit)   BUILD: PASS (79 s au 2e passage)   LAUNCHCHECK_DEBUT: non lance (binaire reconstruit par after_commit)
TEST_ROUGE: a1aefd957 (stub SlideTurnSpeed = vitesse pleine ; HeroesOfLiberty.Sanity.Stall) + assertit l'effet : oui (vitesse calculee par ArrivalSpeed, pas recopiee)   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (a1aefd957 rouge, fb98d5567 correctif), dernier a 09:53, merge_main_fait: non necessaire (bb50f5931 deja en tete)
TESTS: after_commit rouge 2794/2795 (Sanity.Stall) puis vert PASS build 79 s, tests 2795/2795 ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (3 play.ps1 melee_stuck_8 -Hidden : le scenario ne se termine pas par quit, 150 s sans verdict, non compte)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- CAUSE VUE (regle 3g) : journaux SlideTurn de ent 5 (scenario_melee_stuck_8_run1/3/4.log, lignes 2837-3442) : wanted 341,608 puis -679,-159 puis 211,-664 en 1,8 s, blocker -1, sliding 0 : la vitesse lissee (Last + Change borne) tourne trop lentement, le soldat contourne en orbite son point but a ~650 cm/s (meme defaut que bug #19 ai_tower), ce n'est PAS un flip de cote du glissement.
- FAIT : HOLCombat::SlideTurnSpeed (HOLCombatRules.h) : vitesse pleine si la velocite reste a moins de 60 deg du but, sinon min(Speed, HOLGroupMove::ArrivalSpeed(Speed, distance au but)) ; appele en HOLSimulationProcessors.cpp ~1527 (Wanted et Speed passes a SlideAlongFriends).
- RESTE : rejeu melee_stuck_8 N=16 sur ce build (runs 1,3,4,6 de 0918 etaient rouges) non fait ; a lancer par repeat_scenario / ab_matrix. Si l'orbite persiste, le seuil 60 deg ou le but (MoveTarget.Center = place reclamee ?) est a revoir.
NON VERIFIE: effet en jeu (aucun verdict melee_stuck_8 sur ce build) ; risque de ralentir l'approche d'un melee qui se desaligne pres de sa cible (conforme a ArrivalSpeed, WalkerTurnDegrees 50).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn
ANOMALIES_PROCESSUS: premier Edit apres le 6e appel (lecture des journaux necessaire) ; 3 play.ps1 de 150 s perdus (scenario sans quit) ; Edit du test refuse une fois (indentation), remplace par PowerShell.
AFTER_COMMIT: PASS build 79 s, tests 2795/2795
GIT_STATUS_PRINCIPALE: non inchange hors docs voulus (depot deja modifie avant ; mes ecritures : MeleeEtMarcheEnBloc.md, EtapeDefini.md/File generes, ce rapport)
