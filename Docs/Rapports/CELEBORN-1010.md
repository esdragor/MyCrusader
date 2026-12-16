# CELEBORN-1010 : prio:142 melee_stuck residu #2 (SlideAlongFriends inverse la marche apres changement de cible)

NON COMPILE : aucun build lance par l'agent (la session principale lance le lot C++). Rouge NON VU a l'execution.

Impact joueur : en melee, un soldat qui glisse le long de ses amis ne devrait plus faire demi-tour (orbite) quand sa cible change.

APPELS_DECLARES: ~27 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 10:09:11 / 10:17 (Get-Date)
PREMIER_BUILD: sans build (code C++ par entite et par pas, build du lot par la principale)   BUILD: NON COMPILE   LAUNCHCHECK_DEBUT: lance apres coup (pas en premier geste) : "UnrealEditor-HeroesOfLiberty.dll (2026-12-13T17:07:46) is older than its C++ source HOLSimulationProcessors.cpp : Tools\build.ps1 first" (normal : source modifiee par cet agent)
TEST_ROUGE: 536d89103 (HOLSanityTests.cpp, Sanity.Stall, bloc CELEBORN-1010 ; stub HOLCombat::AdvanceSlideRetarget qui compile) ; assertit l'effet : oui (la marche de la main tenue, via la vraie AdvanceSlideSide) ; rouge VU : non (rien compile). Attendu : au rouge ChangedTargetTurn = 10 (le pas du changement) donc "no turn within 12 steps" FAIL ; au vert tour au pas 22-23.   TEST_ROUGE_SEPARE: oui (536d89103 test + stub, ec066e83c correctif)
COMMITS: 3 (536d89103 test, ec066e83c correctif, aeca5b7d3 merge main), dernier a 10:14 ; merge_main_fait: oui (aeca5b7d3)
TESTS: aucun lance ; TESTS_TAUTOLOGIQUES: 0 (le tour est calcule par AdvanceSlideRetarget + AdvanceSlideSide reels ; temoin meme cible : tour au pas 10)
ESSAIS: aucun (pas de build)
QUESTIONS: aucune ; defaut code derriere cvar hol.Combat.RearSlideRetargetHold = 0.6 s (0 = ancien comportement) ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Cause visee (journal 1115/1145/1448) : un changement de cible (retarget, recherche, aide) deplace le but a l'autre main (GoalSide change de signe) ; AdvanceSlideSide (seuil 0,5) inverse la marche tenue, puis la remet au changement suivant.
- HOLCombatRules.h : HOLCombat::FSlideRetargetState + AdvanceSlideRetarget(State, Target, Dt, HoldTime) : faux pendant HoldTime apres un changement cible A -> cible B (INDEX_NONE ignore).
- HOLSimulationFragments.h : FHOLCombatFragment::SlideTargetIndex / SlideRetargetSeconds. HOLSimulationProcessors.cpp : cvar + appel en tete de SlideAlongFriends, passe `bHandKept && bGoalRuleOpen` a AdvanceSlideSide.
- RESTE (principale) : `Tools\build.ps1 -LiveCoding=0 -Wait` dans HeroesOfLiberty-Celeborn (lot C++, branche necro-drain-1445 @ aeca5b7d3), `quick_check -Parts tests` (rouge attendu sur 536d89103 seul, vert sur ec066e83c ; un test neuf dans Sanity.Stall), puis `ab_matrix.ps1 -Configs default= -Scenarios melee_stuck_8 -N 12 -Root <Celeborn>` ; cocher prio:142 si >= 11/12 ; sinon balayer hol.Combat.RearSlideRetargetHold 0 / 0,3 / 1,0.
- La ligne prio:143 (meme cause) n'a pas ete prise : pas de build possible, doublon de prio:142.
BUILDS_DEMANDES: 1 (lot C++)   TESTS_SCRIPT_AJOUTES: 0   TYPES_A_EXPOSER: aucun
NON VERIFIE: compilation, rouge a l'execution, vert du correctif, effet sur melee_stuck_8 (aucun rejeu) ; la cause (tour du a un changement de cible) est lue des journaux 1115/1145/1448, pas rejouee ; le bloc test a 3 tabulations (indentation un cran trop profonde, sans effet).
PROCESSUS_DETACHES: voir derniere ligne de ce fichier
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: docs seuls modifies par cet agent (MeleeEtMarcheEnBloc.md, EtapeDefini.md genere) : oui
