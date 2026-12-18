# FARAMIR-1155

APPELS_DECLARES: ~22 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 11:52 / ~12:18
PREMIER_BUILD: 11:54   BUILD: PASS (6 s, rien a recompiler : le C++ de ee20b59f9 etait deja dans la DLL, compile par FARAMIR-1530)   LAUNCHCHECK_DEBUT: vide (each dll newer than its sources)
TEST_ROUGE: 99e523820 (Test_SuccessDoorGivesTwoHundredTwentyFiveXp, ApplyDoors reel + HOLHero::GetHeroXP lu dans la fiche du heros) assertit l'effet : oui   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (99e523820 test, 365b19e37 correctif 150 -> 225), dernier a 12:09, merge_main_fait: non (main = docs seulement depuis b314a2045)
TESTS: rouge VU 12:09 : quick_check -Parts tests 2982/2983 (seul le nouveau test rouge) ; les tests Door des portes C++ (Test_SuccessDoorGivesTheHeroXp, Test_FailureDoorWritesTheLongCooldownInC) PASSENT ; VERT VU 12:16 : tests 2983/2983 PASS (336 s) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- prio:2 FAITE : hol.Crusade.SuccessHeroXP 150 -> 225 (HOLCrusadeOutcome.as:41), D1070.
- prio:21 : les portes C++ ee20b59f9 / 72fc0104b / d63fb3188 compilent (build PASS) et leurs 2 tests Door passent a l'execution ; .generated.h est bien le dernier include des 2 headers (HOLCrusadeSubsystem.h, HOLHeroSubsystem.h). La ligne de file prio:21 est PERIMEE (journal d'AppelDeCroisade.md : FARAMIR-1530/1600 avaient deja fait rouge + vert) : a cocher / retirer par la principale.
- RESTE : prio:81 (Paysan repart recolter apres reparation) et prio:166 non commences (moins de 10 min restantes apres la tache 1).
NON VERIFIE: aucun essai en jeu (logique seule) ; merge main non fait ; branche faramir-libre-1915 prete, rien fusionne dans main ni pousse.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Faramir
ANOMALIES_PROCESSUS: build mis en file derriere HeroesOfLiberty-Sauron ~8 min (normal) ; quick_check est dans Tools\Tests\quick_check.ps1 (pas Tools\) ; sorties : Docs\Rapports\0-BUILD-FARAMIR-1155.txt, 0-QC-FARAMIR-1155-red.txt, 0-QC-FARAMIR-1155-green.txt
GIT_STATUS_PRINCIPALE: docs seulement (AppelDeCroisade.md, Auto_Journey_File.md genere) : oui
