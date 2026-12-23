# CELEBORN-1132 : validation de c19b4d0c (walls-1520, HOLCombatRules.h AdvanceSlideStand)

AFTER_COMMIT: PASS build 130 s, tests 2708/2708

APPELS_DECLARES: ~27 (arrêt à 45 vus)
HEURE_DEBUT/HEURE_FIN: 11:31 / 11:53
PREMIER_BUILD: 11:32 (after_commit.ps1, build 130 s)   BUILD: PASS   LAUNCHCHECK_DEBUT: non lancé (aucun code neuf, build par after_commit)
TEST_ROUGE: sans objet (validation ; rouge vu à 11:30 par CELEBORN-1105 sur 319d5198, tests 2707/2708 Sanity.Stall) + assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (319d5198 test, c19b4d0c correctif)
COMMITS: 0 (aucun code neuf), merge_main_fait: non (aucun changement de code ; branche prête)
TESTS: after_commit = quick_check -Parts tests 2708/2708 (attendu 2708/2708 : OK) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (rejeux de Sanity, pas un essai) ; commandes : play.ps1 melee_stuck_8 -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn -TimeoutSec 170 ; play.ps1 melee_stuck -Hidden -Root <idem> -TimeoutSec 85 (x8, passes 9-16)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Fait : build + 2708/2708 vert sur c19b4d0c.
- melee_stuck_8 (11:37) : FAIL (Sanity unit #9 slot 1, 672 deg en 3,0 s, 914 cm) ; SlideShutZero seulement site 1 (3 lignes), aucun site 2.
- melee_stuck passes 9-16 : OK 9, 10, 11, 13, 14, 15 (6/8) ; FAIL 12 (unit #4, 10,8 rad sur 8 s, 0 reversal, 0 site 2, 5 SlideShutZero) ; FAIL 16 (unit #11 slot 1, 73,0 rad, 20 reversals, 16 SlideShutZero dont 0 site 2).
- Avant c19b4d0c (CELEBORN-1010) : 3 OK / 5 FAIL / 1 sans verdict sur passes 8-16 : mieux, mais le site 2 fermé n'a pas fermé le résidu #2.
- RESTE : instrumenter (règle 3g) le lien ent -> unit # (aucune ligne ne le donne) et les SlideShutZero site 1 des unit #4 / #11, puis test rouge et correctif ; walls-1520 intégrable (tests verts).
- Journal et Avancement de MeleeEtMarcheEnBloc.md mis à jour (edit_line).
NON VÉRIFIÉ: la cause du spin restant (aucune ligne ne relie ent à unit #) ; melee_stuck_8 une seule fois (le spin est flaky : 6/8 sur melee_stuck) ; -TimeoutSec 85 coupe la partie après la séquence (47 s de jeu), verdict lu dans Saved\Logs\HeroesOfLiberty.log après chaque passe.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn
ANOMALIES_PROCESSUS: melee_stuck_8 sans `quit` tourne jusqu'au TimeoutSec (170 s) en dumpant SanityDump3 à chaque pas (log lourd) ; un script temporaire de passes dans le scratchpad (CELEBORN-1132_passes.ps1).
GIT_STATUS_PRINCIPALE: inchangée hors docs voulus : oui
