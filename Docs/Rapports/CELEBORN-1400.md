# CELEBORN-1400 (prio:142, melee_stuck residu 2)

APPELS_DECLARES: 20 (une seule tache ; le premier Edit est venu apres le 6e appel : lecture du code necessaire avant)
HEURE_DEBUT/HEURE_FIN: 13:56 / 14:15
PREMIER_BUILD: 13:58 (after_commit)   BUILD: PASS   LAUNCHCHECK_DEBUT: non lance (after_commit fait le build)
TEST_ROUGE: fdde9922 (stub AdvanceSlideOutOfFight qui oublie tout de suite + test dans Sanity.Stall, HOLSanityTests.cpp) ; assertit l'effet : oui (le cote et le tour engage gardes sur un trou de 0,2 s entre deux cibles) ; rouge VU a 14:08 : after_commit FAIL tests 2754/2755 HeroesOfLiberty.Sanity.Stall   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (fdde9922 test, 8194638f correctif), dernier a 13:58, merge_main_fait: oui (main cfbdafff deja fusionne a l'entree)
TESTS: after_commit sur 8194638f : PASS build 127 s, tests 2755/2755 (13:58-14:03) puis PASS build 112 s, tests 2755/2755 (14:08-14:13, apres le retour de la branche) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (melee_stuck_8 passes 1-16 non rejouees : temps)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- CAUSE (lue dans le journal de CELEBORN-1456, SlideForget why 4 attacking 0 approaching 0 mode 0 mayslide 1) : un changement de cible laisse l'unite hors combat quelques pas ; le else-if du pas plein vitesse (HOLSimulationProcessors.cpp ~1468) effacait SlideWay / SlideShutSeconds / SlideFreeSeconds a l'instant, la glissade rechoisissait un cote a la cible suivante (l'autre) = la marche s'inverse, cycle de 0,4 s.
- CORRECTIF : HOLCombat::AdvanceSlideOutOfFight (HOLCombatRules.h, = AdvanceSlideStand) : cote garde RearSlideForgetTime (0,5 s), tour engage mene a terme ; branche par bKeepWayThroughGap avant le if de la glissade (hors fantome, hors frappe, hors approche et attack-move : la frappe oublie toujours a l'instant).
- RESTE : rejouer melee_stuck_8 passes 1-16 (play.ps1 melee_stuck_8 -Hidden -Root Celeborn) pour voir si le tremblement disparait ; prio:142 NON cochee. Le journal est ecrit dans MeleeEtMarcheEnBloc.md.
NON VERIFIE: effet en scenario (melee_stuck_8) ; la grace de 0,5 s pourrait retarder l'oubli d'un cote devenu mauvais pour une unite qui change vraiment de mission (a 0,5 s pres) ; le rouge a ete vu sur le commit seul (checkout detache puis retour a walls-1520).
PROCESSUS_DETACHES: aucun (stray_processes.ps1 -Stop lance, rien liste)
ANOMALIES_PROCESSUS: aucune
GIT_STATUS_PRINCIPALE: non verifie (seuls MeleeEtMarcheEnBloc.md + generes via edit_line.ps1 et ce rapport ecrits)
AFTER_COMMIT: PASS build 112 s, tests 2755/2755
