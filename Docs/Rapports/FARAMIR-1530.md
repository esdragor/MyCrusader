# FARAMIR-1530 : prio:21 liaisons C++ (XP du heros, recharge de croisade), branche croisade-xp-1530 (depuis croisade-fin-1445 16f23a52c)

BUILD COMPILE (PASS), TESTS NON LANCES : le rouge n'est PAS vu, le vert n'est PAS vu. Arret dur 15:56 atteint pendant l'attente de l'editeur (quick_check en file 590 s).

APPELS_DECLARES: ~60 (plus de 45 : une cinquantaine d'appels d'attente du build, la regle interdit sleep / Monitor et le sleep est bloque par l'outil)
HEURE_DEBUT/HEURE_FIN: 15:28:03 / 15:56:15
PREMIER_BUILD: 15:31:52 (build.ps1 -LiveCoding=0 -Wait, un appel ; la chaine cl n'a demarre qu'a 15:38, fin 15:45:47, 438 s)   BUILD: PASS   LAUNCHCHECK_DEBUT: non lance (worktree libre, DLL jugee a jour : build fait avant toute autre chose)
TEST_ROUGE: NON VU (commit du test d63fb3188 ; assertit l'effet : oui, XP du heros lu par HOLHero::GetHeroXP apres ApplyDoors ; cooldown C++ lu par GetMainCooldownSecondsForSlot)   TEST_ROUGE_SEPARE: oui (test + bouchon ApplyDoors dans d63fb3188, correctif dans 72fc0104b ; C++ dans ee20b59f9)
COMMITS: 3 (ee20b59f9 C++, d63fb3188 bouchon + tests, 72fc0104b correctif script), dernier a 15:45, merge_main_fait: non (branche neuve depuis croisade-fin-1445)
TESTS: aucun resultat. quick_check -Parts tests a attendu l'editeur de 15:45:57 a 15:55:54 (file de la machine), puis je l'ai arrete a l'heure (stray_processes -Stop, PID 15328 / 38104) ; Docs\Rapports\FARAMIR-1530-qc-red.txt est donc vide de resultat. TESTS_TAUTOLOGIQUES: 0
TESTS_SCRIPT_AJOUTES: 2 (Test_SuccessDoorGivesTheHeroXp, Test_FailureDoorWritesTheLongCooldownInC, dans Script\Factions\HOLCrusadeOutcome_Test.as)
BUILDS_DEMANDES: 1 (fait, PASS)
TYPES_A_EXPOSER: aucun reste ; exposes ici : UHOLHeroSubsystem::AwardCrusadeXP(Slot, XP) (UFUNCTION, appelle AddXP source Combat ; AddXP n'est pas exposable tel quel car EHOLXPSource n'est pas un UENUM), UHOLCrusadeSubsystem::StartMainCooldownForSlot(Slot, Seconds) (fixe le cooldown principal meme s'il court, via le board ; false client ou sans board), GetMainCooldownSecondsForSlot(Slot) const.
ESSAIS: aucun (logique seulement)
QUESTIONS: aucune neuve ; valeurs par defaut : Retours\Q-croisade-fin-1445.md (150 XP, 600 s, Desillusion 120 s / 6000 cm) ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : 3 UFUNCTION C++ (ee20b59f9) ; HOLCrusadeOutcome::ApplyDoors (script) appelle AwardCrusadeXP si HeroXP > 0 et StartMainCooldownForSlot(End.CooldownSeconds) sur un echec, appelee par ApplyEnd (72fc0104b) ; 2 tests en monde de test (SpawnTestHero + HOLHero::GetHeroXP ; UHOLCrusadeSubsystem::Get sous FAngelscriptGameThreadScopeWorldContext).
- RESTE (session principale, DLL deja a jour, aucun rebuild) : (1) rouge : `git -C C:\Users\baudo\Documents\HeroesOfLiberty-Faramir checkout d63fb3188 -- Script/Factions/HOLCrusadeOutcome.as` puis `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Tests\quick_check.ps1 -Parts tests -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` : attendu 2 rouges (les 2 tests Door) ; (2) `git -C ... checkout HEAD -- Script/Factions/HOLCrusadeOutcome.as` puis meme quick_check : attendu vert. Risques : le monde de test peut ne pas avoir de board script (StartMainCooldownForSlot renvoie alors false : le test Failure restera rouge, a corriger en creant le board dans le test) ou de feuille de heros (le test Success restera rouge) ; ApplyEnd n'est pas teste (Desillusion et GameState hors monde de test).
- Un essai en jeu reste a faire (delai court : hol.Crusade.DelaySeconds), non fait.
NON VERIFIE: tout le script (rouge, vert), le Disillusion en jeu, le masque de croisade, l'XP vue au HUD.
PROCESSUS_DETACHES: stray_processes.ps1 -Root HeroesOfLiberty-Faramir -Stop : arretes 15328 (quick_check), 38104 (UnrealEditor-Cmd), aucun reste
ANOMALIES_PROCESSUS: premier Edit apres ~19 appels (consigne : avant le 6e) ; attente du build par ~35 appels de lecture de build.log (sleep bloque par l'outil, Monitor interdit par le brief) ; quick_check est reste 590 s dans la file d'editeurs de la machine puis est passe a l'heure de l'arret ; 3 etapes de suivi : Avancement ecrit pendant le build (edit_line.ps1).
GIT_STATUS_PRINCIPALE: hors docs voulus, inchange par moi : oui (M Auto_Journey_File.md, EtapeDefini.md, Docs/GDD/.../AppelDeCroisade.md par edit_line ; le reste vient d'autres sessions)
