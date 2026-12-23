# CELEBORN-1040 : melee_stuck residu #2, SlideShutZero site 2 (NON COMPILE, rouge NON VU, correctif NON commite)

Joueur : le spin de melee (soldat qui tourne en cercle) du residu #2 n'est pas encore corrige ; le test rouge est livre, le correctif est prepare mais pas commite.

APPELS_DECLARES: ~38 (arret a 45 vus ; le seuil de 80 se juge sur tool_uses de la principale)
HEURE_DEBUT/HEURE_FIN: 10:37:51 / ~11:03 (arret dur 11:06)
PREMIER_BUILD: 10:41 (after_commit.ps1 lance en UN appel, NON TERMINE a l'arret : file derriere des builds d'autres agents, cl/dotnet de 10:50 a 11:01+)   BUILD: NON COMPILE   LAUNCHCHECK_DEBUT: non lance (non demande)
TEST_ROUGE: 319d5198 (test Sanity.Stall dans HOLSanityTests.cpp, assertit l'effet : oui, la valeur ForgotAt / ShutSeconds est CALCULEE par AdvanceSlideStand) ; rouge NON VU a l'execution   TEST_ROUGE_SEPARE: oui (commit du test seul, fonction = ancien comportement)
COMMITS: 1 (319d5198, 10:40), merge_main_fait: non (364c4225 deja merge de main, rien a ajouter)
TESTS: aucun resultat vu (after_commit en attente de build) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- CAUSE (par lecture, pas par run instrumente) : le chemin « a l'arret » de UHOLFullSpeedProcessor (HOLSimulationProcessors.cpp ~1327-1345) remettait SlideWay et SlideShutSeconds a 0 apres RearSlideForgetTime 0,5 s d'arret meme quand SlideShutSeconds < 0 (tour engage, RearSlideTurnCommit 1 s) ; AdvanceSlideFree (marche sur libre) protege deja ce cas, pas le chemin a l'arret. C'est exactement le site 2 vu par CELEBORN-1010 (shut < 0 coupe a -0,70 / -0,65 / -0,85).
- Commit 319d5198 : regle extraite en `HOLCombat::AdvanceSlideStand(FSlideFreeState&, bKeepStand, Dt, ForgetTime)` dans Simulation/HOLCombatRules.h (comportement ANCIEN : FreeSeconds += Dt ; oubli si !bKeepStand ou Free >= Forget) ; le processeur l'appelle (meme comportement) ; test dans Sanity.Stall : engage -1 s, arret 12 pas de 0,05 s : ne doit pas etre oublie (rouge attendu : oublie au pas 9) + ShutSeconds < 0 apres ; 2 controles qui passent deja (kept sans commit oublie ; non garde oublie a l'instant).
- CORRECTIF PRET, NON COMMITE (pour ne pas toucher aux sources pendant le build en file) : dans AdvanceSlideStand, apres `State.FreeSeconds += Dt;` ajouter
  `if (bKeepStand && State.ShutSeconds < 0.f) { State.ShutSeconds = FMath::Min(0.f, State.ShutSeconds + Dt); return false; }` (meme regle qu'AdvanceSlideFree). Script exact : C:\Users\baudo\AppData\Local\Temp\claude\s\679800769021\scratchpad\CELEBORN-1040_fix.ps1 (patch par chaine exacte, CRLF gardes ; a relancer s'il existe encore, sinon appliquer le snippet).
- RESTE (session principale) : laisser finir after_commit.ps1 (ou le relancer : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn\Tools\AutoJourney\after_commit.ps1 C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn`), VOIR le rouge Sanity.Stall (2696/2697 attendu), appliquer le correctif, 2e commit (`Fix: ...`, derniere ligne `Agent: CELEBORN-1040`), re-tester, puis rejouer melee_stuck 9/10/11/12/15 (-Hidden -Root le worktree).
NON VERIFIE: tout (rien compile ni execute dans l'agent) ; l'hypothese que le site 2 est LA cause du spin n'est prouvee que par la coincidence du shut < 0 coupe (CELEBORN-1010), pas par un run ou le correctif change le verdict ; effet du correctif sur le cas shut = -1 qui s'ecoule pendant l'arret (le tour engage s'ecoule maintenant aussi a l'arret) non joue.
PROCESSUS_DETACHES: after_commit.ps1 (build en file, PID du powershell 10:40:47/10:40:48) lance par moi, laisse tourner ; mes moniteurs ne gardent rien.
ANOMALIES_PROCESSUS: file de build longue (plusieurs agents C++ en parallele), 20 min sans resultat pour after_commit ; le sandbox bloque `sleep N` mais accepte une boucle until en Bash (timeout 540 s = passe en arriere-plan).
GIT_STATUS_PRINCIPALE: non relu ; je n'ai edite dans la copie principale que ce rapport et la ligne de journal du document de sujet.
