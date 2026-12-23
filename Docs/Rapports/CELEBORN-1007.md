# CELEBORN-1007 : p142 melee_stuck_8, rejeu N=16 via ab_matrix sur fb98d5567

APPELS_DECLARES: 27 (arret dur 10:37 respecte)
HEURE_DEBUT/HEURE_FIN: 10:08 / 10:34
PREMIER_BUILD: sans C++   BUILD: sans objet (binaire de after_commit de CELEBORN-0943)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: a1aefd957 (CELEBORN-0943, deja commite) + assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (aucun commit neuf)
COMMITS: 0, merge_main_fait: non necessaire
TESTS: after_commit non relance (aucun commit) ; derniere ligne connue : PASS build 79 s, tests 2795/2795 (CELEBORN-0943) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: ab_matrix.ps1 -Configs default= -Scenarios melee_stuck_8 -N 16 -Root HeroesOfLiberty-Celeborn (lance 10:09) : passes 1-4 = Sanity OK (911, 922, 921, 911 pas, 16 unites suivies, 0 spin, 0 shake) ; passes 2 a 4 espacees de 1 a 6 min (machine chargee, 80 s habituelles) ; pass 5 coupee par l'arret dur. Le tableau de ab_matrix n'est ecrit qu'en fin de cellule : non produit. Journaux : Saved_Tests\Logs\scenario_melee_stuck_8_run1..4.log (10:11, 10:12, 10:18, 10:24).
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- FAIT : rejeu lance par ab_matrix (et non play.ps1 : repeat_scenario/check.ps1 terminent bien le scenario, 47 a 49 s de jeu par passe), 4 passes valides, 4 OK.
- VERDICT : NI VERT NI ROUGE (N=4 < 8, la regle d'ab_matrix refuse de conclure sous 8). Tendance favorable : 4/4 contre 4/8 avant fb98d5567 (CELEBORN-0918), 6 % de chance d'avoir 4 OK de suite a 50 %.
- Aucun Edit de C++ (regle : pas de nouveau test rouge).
- RESTE : rejouer N=16 avec un budget d'au moins 25 min (ab_matrix.ps1 -Configs "default=" -Scenarios melee_stuck_8 -N 16 -Root C:\Users\baudo\Documents\HeroesOfLiberty-Celeborn, en un agent qui n'a que cette tache) ; cocher prio:142 si >= 14/16 ; sinon lire SlideTurn de l'unite en echec (seuil 60 deg).
NON VERIFIE: verdict N=16 ; effet en jeu reel (hors scenario) ; si les 4 OK sont dus au correctif ou a la variance (le defaut variait de 4/8 a 5/8).
PROCESSUS_DETACHES: 3 processus powershell (ab_matrix et repeat_scenario) arretes par stray_processes.ps1 -Stop, aucun reste
ANOMALIES_PROCESSUS: premier Edit apres le 6e appel (lecture de brief/regles/rapport puis lancement du rejeu) ; attente par boucle until Bash (le harnais a refuse Start-Sleep ; regle 3d du brief non respectable pour attendre un rejeu de 20 min) ; ab_matrix ne livre son tableau qu'en fin de cellule, passes lues dans les journaux ; AFTER_COMMIT: sans objet (aucun commit neuf ; ligne de CELEBORN-0943 : PASS build 79 s, tests 2795/2795)
GIT_STATUS_PRINCIPALE: non inchange hors docs voulus (depot deja modifie avant ; mes ecritures : MeleeEtMarcheEnBloc.md, EtapeDefini.md/File generes, ce rapport)
