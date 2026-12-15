# GALADRIEL-1245 (prio:60 Autel de sang : rejeu, corps prolonge 76-112 s) - rapport

PREUVE (journal du rejeu 13:07, slomo 4) : avec l'Autel du siege 1 a 18 m, le corps du siege 1 est encore AFFICHE a 78,0 s (au-dela des 75 s sans Autel), puis retire a "longest kept 113,8 s" (~112,5 s attendus) : l'Autel prolonge bien le corps, pas de vrai bug vu. La LEVEE (V) entre 76 et 112 s n'a PAS ete vue.

APPELS_DECLARES: ~27 (arret dur 13:19)
HEURE_DEBUT/HEURE_FIN: 12:49:55 / 13:15
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun build)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun nouveau test (le scenario est le test) ; rouge VU de l'etape : 12:52 "Test sequence: timeout at step 33: wait 22" (machine chargee) puis 13:06 corps retire a 113,8 s avant V ; assertit l'effet : oui (corps affiche > 75 s)   TEST_ROUGE_SEPARE: non (pas de correctif de jeu : seul le scenario est recale)
COMMITS: 1 sur palier3-legions-1530 (60dc0191c : scenario recale a 2 waits de 10 s sous slomo 4, .look mis a jour), dernier a 13:14, merge_main_fait: non
TESTS: aucun quick_check ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: legions_necro_raise_altar rejoue 2 fois (play.ps1 legions_necro_raise_altar -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel -TimeoutSec 600/420) : LOGIQUE SEULEMENT, preflight non lance, AUCUN PNG ouvert (arret dur) ; le scenario commite n'a PAS ete rejoue.
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : 1er rejeu (7 x wait 22) = timeout d'etape a 60 s : une etape expire apres 60 s d'horloge (HOLTestSequence.cpp:623) et la machine chargee (6 editeurs, ~1,7 i/s) fait avancer le jeu a ~0,3 s/s. 2e rejeu (slomo 4, 6 x wait 10 + CorpseReport apres chacun) : rapports 37,2 s puis 78,0 s (Autel prouve) puis corps retire 113,8 s. Scenario recale (2 waits de 10 s puis slomo 1, V a ~78 s) et .look mis a jour (Autel a 18 m hors cadre).
- RESTE : rejouer `play.ps1 legions_necro_raise_altar -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel -TimeoutSec 600` (machine moins chargee si possible) ; attendu : Corpse report oldest ~78 s, "raised body", aucun "Building destroyed: BloodAltar" ; ouvrir before/late/done. Si le rapport 2 donne un age proche de 112 s sur une machine plus rapide, passer a 1 wait de 10 s (le rapport donne l'age). Pour une preuve nette : meme scenario sans Autel doit donner "raise refused" a 76 s.
NON VERIFIE: la levee d'un corps de 76 a 112 s avec l'Autel (jamais vue) ; le scenario commite (non rejoue) ; PNG jamais ouverts ; levee avec un Autel CONSTRUIT ; DIAGNOSTICS_AS non relus (aucun .as touche).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: premier Edit au ~17e appel (lecture du brief puis 1er rejeu de 10 min bloquant) ; un rejeu de 600 s a consomme 10 min de la fenetre ; arret dur atteint avant le 3e rejeu ; les .txt GALADRIEL1245_play*.txt restent non suivis dans le worktree.
GIT_STATUS_PRINCIPALE: hors docs voulus : ajouts = ce rapport et les lignes LegionsNoires.md : oui
