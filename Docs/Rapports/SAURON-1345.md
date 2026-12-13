# SAURON-1345 (integfix-2050, a9485fa24, sans C++) : INCOMPLET
APPELS_DECLARES: ~38
HEURE_DEBUT/HEURE_FIN: 13:50:34 / 14:16
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (sans objet)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: 98594f6f0 (tache precedente SAURON-1246), assertit l'effet : oui   TEST_ROUGE_SEPARE: oui
COMMITS: 0 (rien a commiter : aucune carte regeneree), merge_main_fait: non
TESTS: relay_middle_test.py PASS (HEAD a9485fa24, 13:51) ; scenarios relays_map / relays non lances (cartes non regenerees) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune (Q-relais-milieu-petites-1246 reste a defaut A) ; RETRAIT_CAPACITE: aucune
FAIT / RESTE: FAIT : outil trouve (Tools\make_maps.ps1 -> Tools\Editor\create_match_map.py), 3 editeurs lances (Fords Small 13:53, ElDorado Small et Crown Small 14:00, en parallele). RESTE : aucune carte sortie a 14:16 (>20 min), arretes, .umap restaurees ; relancer seul, une carte a la fois (ElDorado Small+Normal, Fords Small, Crown Small+Normal), un seul -Sizes par appel, puis relay_middle_test.py et relays_map, commit "Maps: regenerate ...", merge main.
NON VERIFIE: duree reelle de generation d'une carte Small (journal de l'editeur non vide apres 20 min, CPU en hausse : peut-etre juste lent a cause des 6 editeurs concurrents) ; erreur Angelscript "HOLCampStateDoors_Test.as (17:14) No matching signatures to UHOLCampSubsystem::GetCampState(int)" dans ce worktree (binaire perime ?) vue au demarrage de l'editeur.
PROCESSUS_DETACHES: 6 arretes (editeurs 17772, 4652, 34172 + 3 scripts), aucun reste
ANOMALIES_PROCESSUS: 3 editeurs en parallele (regle 13 : seul) alors qu'un test de Haldir tournait ; le 1er appel avec -Sizes Small,Normal a echoue en 3 s (liste non liee sous -File)
GIT_STATUS_PRINCIPALE: docs seulement (journal 12_EvenementsMondiaux.md) : oui