# CELEBORN-1304 : filtre par siege sur les Raycast COMPILE + quick_check tests 2809/2809 ; wall_gate_camps TOUJOURS ROUGE : la cause n'est PAS les Raycast (refutee), piste suivante = le vide a cote de la porte

APPELS_DECLARES: ~32 (arret a 13:12, hard stop 13:19 non atteint)
HEURE_DEBUT/HEURE_FIN: 12:51 / 13:13
PREMIER_BUILD: 12:54   BUILD: PASS (432 s, machine saturee) puis PASS (76 s, logs GATEDIAG)   LAUNCHCHECK_DEBUT: binaire du 12:19 plus vieux que HOLUnitOrderProcessor.cpp (attendu, lot ecrit avant) ; build fait
TEST_ROUGE: a7ae594de (scenario wall_gate_camps, CELEBORN-1213, commit du test seul) ; le rouge est VU au rejeu (coequipier #23 a (-16799, -425) et ennemi a l'est du mur) ; assertit l'effet : oui (positions des Paysans)   TEST_ROUGE_SEPARE: oui (a7ae594de avant 2f9846f2d et 6b2be2086)
COMMITS: 2 sur walls-1520 (6b2be2086 Fix : HOLGateNav::Raycast + 9 sites ; d50868f61 logs GATEDIAG area/filter), dernier 13:04, merge_main_fait: non
TESTS: quick_check -Parts tests = 2809/2809 PASS (213 s, 13:11) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: wall_gate_camps : play.ps1 wall_gate_camps -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn (2 passes, exit 0, Sanity OK) ; PNG gate, ally, enemy OUVERTS ET VUS (vides visibles de part et d'autre du bloc de porte) ; LOGIQUE SEULEMENT (rouge).
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
 FAIT 6b2be2086 : HOLGateNav::Raycast(NavData, siege, De, A, Hit) (meme GetUnitFilter, regle unique GatePassesUnit, ligne GATEDIAG si le filtre par defaut laisse passer et celui du siege bloque) sur 9 sites de HOLUnitOrderProcessor.cpp : 1929, 2340, 2850, 3648, 3669, 3670, 3831, 4030, 4055. d50868f61 : logs GATEDIAG area (aire donnee par GetObstacleArea) et GATEDIAG filter (aire id et passes par siege).
 RESULTAT 3g : HYPOTHESE 1 (Raycast au filtre par defaut) REFUTEE : 0 ligne `GATEDIAG ray` sur 225 lignes GATEDIAG ; la porte finie prend bien l'aire NavArea_GateSeat0 (`gate PalisadeGate owner 0 finished, area NavArea_GateSeat0`) ; filtres justes (siege 2 : aire id 2 du proprietaire 0, passes 0 ; siege 0 : passes 1). Pourtant le coequipier finit a l'est du mur (x -17950) a (-16799, -425).
 RESTE 1 : HYPOTHESE 2 (non prouvee) : le coequipier traverse par le VIDE a cote de la porte (les PNG montrent un jour de part et d'autre du bloc ; mesure du vide de 115 cm de 1213), pas par l'aire de porte. Prochaine etape : journal des points du chemin FindPathSync du siege 2 + mesure du navmesh aux deux bords de la porte (un build, 76 s).
 RESTE 2 : sites non traites (sans effet prouve) : Raycast par bloc 2693, 2988, 3071, 3166 et choix de places 579, 625 ; HOLGatherProcessor 941, 1305 ; BuildFromPath 377.
 RESTE 3 : le message de d50868f61 dit « NOT COMPILED YET » : perime, le build est PASS (76 s) ; les logs GATEDIAG sont a retirer quand la cause est corrigee.
NON VERIFIE: la trajectoire du coequipier (par la porte ou a cote) ; navmesh aux bords de la porte ; rejeu sur le build de main fusionne.
PROCESSUS_DETACHES: aucun (stray_processes.ps1 non necessaire : le play -Hidden et quick_check se sont termines seuls)
ANOMALIES_PROCESSUS: premier build 432 s (machine saturee, 7 actions) ; fichiers de travail non suivis du worktree : CELEBORN-1304_build.txt, _build2.txt, _play.txt, _qc.txt (+ .err)
GIT_STATUS_PRINCIPALE: inchangee hors docs voulus : oui (Fortifications.md journal ajoute par edit_line)
