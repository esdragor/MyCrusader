# GALADRIEL-1145 (prio:60 Autel de sang, D1007) - rapport

CAUSE (une ligne) : l'Autel BloodAltar du siege 1 est DETRUIT par les 3 Lanciers du siege 0 (ennemis) : journal du run du 08:53 : 45 lignes "Building damaged: BloodAltar of slot 1 took 20 (20 EHOLAttackType::Melee)" de 880/900 a 0/900, puis "Building destroyed: BloodAltar of slot 1 at (-12400, 400)" a 08:53:55 (41 s apres la pose, 08:53:14) ; le corps (Lancier du siege 1, mort a ~8 s) etait encore affiche a 90,7 s mais plus relevable a 92,9 s (plus d'Autel, donc 75 s). Pas un bug du jeu (un ennemi attaque un batiment ennemi), defaut du SCENARIO. Le registre / la bibliotheque ne sont pas en cause (GALADRIEL-0950).

APPELS_DECLARES: ~32 (arret dur 12:41)
HEURE_DEBUT/HEURE_FIN: 11:41 / voir HEURE_FIN en bas
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun build, script et scenario seulement)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: d817e8b50 (instrumentation + scenario) : rouge VU au rejeu legions_necro_raise_altar 08:54 (journal : "raise refused for Necromancer 9: no body within range" a 92,9 s, Autel detruit a 08:53:55) puis 3 autres rejeux rouges de ce correctif (voir ci-dessous) ; assertit l'effet : oui (la levee du corps de plus de 75 s ; le scenario est le test, aucun test script neuf : le defaut n'est pas dans une regle)   TEST_ROUGE_SEPARE: oui (d817e8b50 puis le correctif c55c7d24f + suite)
COMMITS: 3 sur palier3-legions-1530 (c55c7d24f Autel a 18 m + retrait des 15 lignes Log GALADRIEL-0950 ; 3cad3e5ab Remove des Lanciers rayon 3000 + 5 x 22 s ; 16f696908 7 x 22 s), dernier a 12:40, merge_main_fait: non
TESTS: aucun quick_check (scenario seulement) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: legions_necro_raise_altar rejoue 5 fois (play.ps1 legions_necro_raise_altar -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel) : LOGIQUE SEULEMENT, preflight non lance, 1 seul PNG ouvert (before : le Necromancien et le cadavre, l'Autel hors cadre a 18 m, ce que le .look ne dit plus : a corriger). Run 12:04 (Remove rayon 800 : "Remove: 0 units", Autel detruit quand meme a 11:07:35, levee refusee). Run 12:15 (Remove rayon 3000 : 3 units removed, plus de "Building damaged", levee reussie "raised body 1 into a Skeleton" MAIS corps age de 70,0 s < 75 s : l'Autel n'est PAS prouve). Run 12:33 avec 7 x 22 s : timeout du play.ps1 a 400 s (mon -TimeoutSec trop court), levee non vue.
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : cause prouvee (journal), Autel protege des Lanciers (Remove) : l'Autel survit, la levee passe ; instrumentation retiree.
- Les `wait N` sont en secondes REELLES et la machine fait tourner la simulation a ~0,5 : 5 x 22 s donnent un corps de 70 s ; il faut un corps de 76 a 112 s : 7 x 22 s (commite 16f696908, NON REJOUE).
- RESTE : rejouer `play.ps1 legions_necro_raise_altar -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel -TimeoutSec 600` ; attendu au journal : "Corpse report ... oldest" entre 76 et 112 s juste avant la levee, aucun "Building destroyed: BloodAltar", "raised body"; PNG before/late/done a ouvrir ; mettre a jour legions_necro_raise_altar.look (Autel a 18 m, Lanciers retires). Pour une preuve nette de l'Autel : refaire sans Autel (cvar ou 2e scenario) et voir "raise refused" a 76 s.
- Note de conception (aucune question posee) : l'Autel detruit ne raccourcit pas le corps AFFICHE (fixe a la pose, HOLCorpse HoldExtraSeconds) : on voit un corps encore la a 90 s qui n'est plus relevable ; a trancher si cela gene.
NON VERIFIE: la levee d'un corps de 76 a 112 s avec l'Autel (jamais vue) ; levee avec un Autel CONSTRUIT (non cheat) ; DIAGNOSTICS_AS non relus ; 12:40 : arret dur atteint pendant le dernier rejeu.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: premier Edit au 11e appel (lecture du brief, du rapport 0950, du journal du bug d'abord).
GIT_STATUS_PRINCIPALE: hors docs voulus : seules ajouts = ce rapport et les lignes LegionsNoires.md : oui
