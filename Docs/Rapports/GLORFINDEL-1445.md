# GLORFINDEL-1445 : kit du Juge branche a HOLDuelLedger et a l'IA (prio:66 suite)

Impact joueur : aucun encore en jeu. Le Ledger et l'IA savent jouer le kit du Juge (script), mais le match n'appelle pas encore SetJudge ni les degats reels, et le cerveau IA ne joue pas encore le coup.

APPELS_DECLARES: ~30 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 14:47 / ~15:10 (arret dur 15:16)
PREMIER_BUILD: sans C++   BUILD: sans objet (script seul)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: d035e3818 (stubs qui compilent + tests, meme commit) ; assertit l'effet : oui (degats subis, contre-attaque, Fautes, exposition, interruption, Sentence jouee sur le Ledger)   TEST_ROUGE_SEPARE: oui (correctif = 530145a80)
COMMITS: 3 sur juge-ledger-1445 (d035e3818 rouge, 530145a80 correctif, merge de main), dernier ~15:08, merge_main_fait: oui (sans conflit, NON retesté apres la fusion)
TESTS: quick_check -Parts tests, rouge vu 14:54 = 2870/2879 (9 nouveaux en echec, les 9 seulement) ; vert vu 15:04 = 2879/2879. TESTS_SCRIPT_AJOUTES: 9 (Script/Duel/HOLDuelLedgerJudge_Test.as : Test_LedgerJudgeRiposteCountersAndPilesAFault, Test_LedgerParryOfANonJudgeHasNoRiposte, Test_LedgerJudgeFailedRiposteExposesThePaladin, Test_LedgerJudgeKitLivesOnlyInTheDuel, Test_LedgerJudgeSentenceConsumesTheFaults, Test_LedgerJudgeShieldBashInterruptsThenRecovers ; Script/AI/HOLAIDuelJudge_Test.as : Test_AIJudgeSentencesWhenTheFaultsArePiled, Test_AIJudgeFinishesAnOpponentWithOneFault, Test_AIJudgeShieldBashesAStrongAttackInPreparation). TESTS_TAUTOLOGIQUES: 0 (attendus calcules depuis les Preset ; la vue de l'IA est construite par le vrai Ledger apres de vraies Ripostes, puis le coup choisi est rejoue sur le Ledger)
ESSAIS: aucun (regles script ; LOGIQUE SEULEMENT)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
BUILDS_DEMANDES: 0
TYPES_A_EXPOSER: porte C++ pour que le match (a) appelle SetJudge au choix des heros (hero Paladin), (b) passe ses degats d'attaque forte par StrongHitOn et ses coups par ShieldBashBy / SentenceBy ; ordre IA HOLAIOrder::IssueAIDuelJudgeMove (coup de bouclier / Sentence) pour que HOLAIBrain::ThinkDuel (code 3 = duel en cours) joue HOLAIDuel::JudgeMove. Chaine d'appel : tout est script jusqu'au Ledger (UHOLDuelLedger herite de UHOLDuelSubsystem C++) ; le premier .cpp est UHOLDuelSubsystem, qui n'appelle aucune de ces nouvelles methodes.
DIAGNOSTICS_AS: 0 erreur (compile et passe a l'editeur)

FAIT :
- HOLDuelLedger.as : Judges + JudgeSlots par emplacement (EnsureBook), remis a neuf au debut du duel (ResetKitsOf, dans BeginDuelScript et AnswerChallenge), Tick du Juge dans AdvanceDuelsScript (exposition, recharge du coup de bouclier), methodes SetJudge, IsJudge, PressParry, StrongHitOn (Juge = Riposte ; autres = parade commune), ShieldBashBy, SentenceBy, FaultsOf, IsExposed, JudgeViewOf. Le kit n'existe que dans un duel actif.
- HOLAIDuel.as : FHOLAIJudgeView, EHOLAIJudgeMove, HOLAIDuel::JudgeMove (coup de bouclier d'abord, Sentence a SentenceMinFaults = 3 ou 1 Faute sous FinisherHealthPercent = 30 %, sinon attend).
- Suivi : 10_DuelDeHeros.md (Avancement, Journal, ligne prio:66 mise a jour).
RESTE : appel de SetJudge et degats reels par le match (C++), ordre IA vers le Ledger (C++), etat "attaque forte en preparation" (aujourd'hui donne par l'appelant), affichage des Fautes (UI), Verdict, reglage des valeurs.
NON VERIFIE : rien lance en match reel ; tests non rejoues apres `git merge main` ; Preset de l'IA par niveau identique pour les trois niveaux (SentenceMinFaults, FinisherHealthPercent).
PROCESSUS_DETACHES: voir la sortie de stray_processes.ps1 ci-dessous (dernier geste)
ANOMALIES_PROCESSUS: quick_check vert : 338 s d'attente de la file d'editeurs (627 s au total) ; rouge : 248 s.
GIT_STATUS_PRINCIPALE: seuls 10_DuelDeHeros.md, EtapeDefini.md et Auto_Journey_File.md (generes) sont de moi ; le reste vient d'autres sessions.
