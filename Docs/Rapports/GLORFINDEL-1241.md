# GLORFINDEL-1241 (prio:217 items 6 a 9, wallslots-1520)

APPELS_DECLARES: ~26 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 12:42 / 12:54
PREMIER_BUILD: 12:44 (after_commit, rouge)   BUILD: PASS   LAUNCHCHECK_DEBUT: non lance (le build d'after_commit recompile ; premier build incremental)
TEST_ROUGE: 20450deb (HeroesOfLiberty.Follow.NoScriptClassSearchesOnce) + assertit l'effet : oui (100 appels sans classe script = au plus 1 iteration UObject, compteur ScriptClassSearchCount)   TEST_ROUGE_SEPARE: oui (rouge vu 12:49 : tests 2744/2745, seul ce test rouge)
COMMITS: 2 (20450deb test + crochet, ee3eed7d correctif), dernier a 12:49 (seuil 30 min), merge_main_fait: non (le worktree etait deja fusionne avec main en 254f4c0c ; pas de nouveau merge)
TESTS: after_commit PASS build 28 s, tests 2745/2745 (vert apres correctif) ; TESTS_TAUTOLOGIQUES: 0 (le compteur est incremente par la vraie boucle de FindScriptClass, appelee par GetFor / NativeStep)
ESSAIS: aucun (logique seulement, pas de geste joueur change)
QUESTIONS: Retours\Q-follow-shift-et-vision.md (Q1 Maj + clic droit sur un allie, Q2 GetEnemiesNear sans filtre de vision ; defaut code = comportement actuel, rien change) ; RETRAIT_CAPACITE: aucune
AFTER_COMMIT: PASS build 28 s, tests 2745/2745
BUILDS_DEMANDES: 2 (after_commit apres le test rouge, puis apres le correctif) ; TESTS_SCRIPT_AJOUTES: 0 (le test est C++ : la liaison testee est C++ pur, FindScriptClass) ; TYPES_A_EXPOSER: aucun
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel
EDITS_REFUSES: 4 (premiers Edit sans Read, refaits apres Read)

## Detail
- Item 6 CORRIGE : HOLFollowBridge.cpp FindScriptClass : sans classe script, la reponse vide est gardee 1 s (NextSearchSeconds) au lieu d'une iteration TObjectIterator<UClass> par appel (NativeStep tourne a chaque Tick du controleur). Une classe script chargee plus tard est trouvee dans la seconde. Crochet de test : UHOLFollowBridge::SetScriptClassHiddenForTest + compteur ScriptClassSearchCount (HOLFollowBridge.h).
- Item 7 (Maj + clic droit sur un allie, bShift jamais passe a NativeRightClickOnUnit, HOLPlayerController.cpp:1554) : design, non tranche, Q1 (defaut A = actuel, recommandation B = deplacement mis en file).
- Item 8 : VOULU, deja teste (HOLFollowOwnUnitsTests.cpp:41, GLORFINDEL-1122g : "an own unit drawn in front of a teammate is skipped, the teammate behind it is followed"). Aucun correctif.
- Item 9 (GetEnemiesNear sans filtre de vision, HOLUnitScriptLibrary.cpp) : confirme par lecture (gather simulation, aucune lecture du brouillard) ; design, Q2 (defaut A, recommandation C).
- Suivi : ControleEtOrdres.md ligne prio:217 et Journal mis a jour (edit_line.ps1).
- Reste : repondre aux Q1 / Q2 de Retours\Q-follow-shift-et-vision.md ; item 12 toujours en question (Q-suivi-mutuel.md).
