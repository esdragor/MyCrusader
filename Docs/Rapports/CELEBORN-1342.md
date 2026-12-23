# CELEBORN-1342 (prio:144 melee_stuck / melee_stuck_8, puis prio:142 residu #2)

AFTER_COMMIT: PASS build 29 s, tests 2719/2719 (dernier, 14:03 ; le precedent PASS build 149 s, tests 2719/2719 a 13:49)
APPELS_DECLARES: ~36 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 13:41 / 14:11
PREMIER_BUILD: 13:43 (after_commit.ps1)   BUILD: PASS   LAUNCHCHECK_DEBUT: non lance (build par after_commit)
TEST_ROUGE: aucun nouveau (49178318 deja commite, rouge vu 09:52 par CELEBORN-0950) + assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (49178318 puis 6023034b)
COMMITS: 2 (db5f2ebf 13:43, 85718e83 14:03), merge_main_fait: non (aucun besoin, DLL a jour)
TESTS: after_commit 2719/2719 deux fois ; rejeux play.ps1 -Hidden -Root Celeborn ; TESTS_TAUTOLOGIQUES: 0 (aucun test neuf)
ESSAIS: aucun (audit Sanity, pas un essai)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

## FAIT
- prio:144 RESOLU : le build est a jour (6023034b + c19b4d0c AdvanceSlideStand), le site qui coupait le tour engage est nomme : site 2, HOLSimulationProcessors.cpp:1337 (stand path), ferme par c19b4d0c (CELEBORN-1132). Ligne cochee [x].
- Instrumentation (regle 3g, C++ Dev/HOLSanity.cpp + Simulation/HOLSimulationProcessors.cpp, logs seuls) : `SanityEnt: unit #N is ent E` a chaque Sanity FAIL spin/shake (lien ent -> unit # : ent 5 = unit #5 vu) ; `SlideTurn` (wanted / target / last / out / blocker / way) a chaque pas ou la vitesse sortante s'ecarte de plus de 60 degres du Wanted (ent <= 16).
- Rejeux : melee_stuck_8 13:52 FAIL (unit #5 7,1 rad 0 reversal, unit #6 645 deg) ; melee_stuck x3 = OK (914 / 919 / 913 pas) ; melee_stuck_8 14:05 et 14:08 (avec SlideTurn) FAIL identique (unit #15 slot 1, 667 deg en 3,0 s, 568 cm).

## CAUSE VUE (journaux copies : scratchpad CELEBORN-1342_melee_stuck_8_1.log / _2.log)
- unit #5 (13:52) : ent 5 n'a aucun SlideFlip ni SlideShutZero ; SlideForget why 3 au pas 32 puis boucle CCW de 20 pas (vitesse est -> nord -> ouest -> sud-est) ; le Slot du dump saute a chaque pas (ph 5).
- ent 15 (14:05) : le Wanted alterne a pas alternes entre deux directions opposees (t ...403.93 wanted -670,-193 ; ...403.98 wanted 460,523 blocker -1 ; ...404.03 wanted -685,-129), et SlideForget why 4 (attacking 0 approaching 0 mode 0) oublie la voie 3 fois en 1 s : un nouveau cote a chaque fois (blocker 16 puis 10). Ce n'est ni un flip du but ni un des sites SlideShutZero (un seul, site 1).

## RESTE
- Trouver l'appelant qui donne un Wanted oppose les pas ou approaching = 0 (why 4, HOLSimulationProcessors.cpp ~1470) ; puis test rouge C++ (D838, simulation Mass) sur cette regle et correctif, en deux commits.

NON VERIFIE: l'appelant exact du Wanted alterne ; ent = unit # verifie pour #5 seulement (ent 15 -> unit #15 par la meme ligne SanityEnt non emise, la faute #15 vient de la regle des 3 s de HOLSanityRules.cpp:90, sans SanityEnt) ; melee_stuck x3 seulement (3/3 OK), pas les passes 8-16.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn
ANOMALIES_PROCESSUS: Edit multi-lignes refuse (CRLF) x3, remplace par une chaine exacte PowerShell ; premier lancement du script de rejeu sans split des noms (sans effet). EDITS_REFUSES: 3. DIAGNOSTICS_AS: sans objet (aucun .as)
GIT_STATUS_PRINCIPALE: non-inchangee hors docs voulus (1699 lignes de status, tout hors docs deja la au depart ; mes seuls ecrits : MeleeEtMarcheEnBloc.md et ce rapport) : oui
