# GLORFINDEL-0950 (prio:227 verification veille E5, prio:230 essai sites sacres) - sans C++

APPELS_DECLARES: ~42 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 2026-12-19 09:55 / 10:12
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun build demande)   LAUNCHCHECK_DEBUT: sans C++ (Get-StaleBinaryProblem lance par precaution : vide)
TEST_ROUGE: 18964727d (assertion de l'effet 'slot 0 takes it from slot -1' ajoutee a Tools/Scenarios/sites_option.txt) + assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (rouge reellement VU a 10:03 sur le scenario de HEAD : preflight FAIL 'timeout at step 22: waitlog sacred leader 0 left' ; diag 10:06 : Site report taker -1 held 0 apres 14 s ; le commit de l'assertion seule n'a pas ete rejoue separement)
COMMITS: 2 (18964727d rouge, 4fd1fad03 correctif), dernier a 10:09, merge_main_fait: non (branche partie de main 33a7998c8)
TESTS: preflight sites_option avant correctif FAIL(8) ; apres correctif check PASS (31 s), sanity audit OK, Site 0 pris au pas 89, Site 1 au pas 90, 'sacred leader 0 left 70' ; preflight reste FAIL(1) : sites_option.json sans mapSize (D820). TESTS_TAUTOLOGIQUES: 0
ESSAIS: sites_option : preflight FAIL(1) (mapSize), PNG sites_option_on et sites_option_box_off OUVERTS et VUS (bandeau 'Victoire sacree : Vous dans 1:10' ; liste 'Sites sacres' sur Non), box_on et 1080 non ouverts ; LOGIQUE SEULEMENT, pas de fiche E-. play.ps1 sites_option -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- 227 : kit Saved\Kit\HOLLauncher-kit.zip OK (61 221 891 o, 2026-11-24 18:18, exe = launcher\7 = LauncherInfo.Version 7, cle = access_key.txt, url duckdns:7700), pas de make_kit. Copie du bureau PERIMEE (2026-10-30, lanceur 1) remplacee par le kit frais (hash egal). DuckDNS = IP publique 90.55.168.58. Pare-feu : TCP 7700 et UDP 7777-7799 ouverts. Box : TCP 7700 et UDP 7777/7788/7799 passent en boucle par l'adresse publique (preuve LAN, pas d'hote exterieur). Journal ReseauEtLanceur.md ecrit.
- A SAVOIR AVANT E5 : le gestionnaire n'est pas lance (lancer Gestionnaire HOL.bat) ; une publication 0.4.7 (publish.ps1 + HOLPublish, Versions\0.4.7.tmp) etait EN COURS a 10:00, pas a moi : verifier latest.txt, Versions\0.4.7 et Servers\0.4.7 apres sa fin.
- 230 : scenario sites_option rouge (Monk non Holy pour la faction Aube depuis D702) corrige en LuminousMonk (sites_option.txt et sites_win.txt) ; journal ecrit dans 08_Carte.md.
- RESTE 230 : ajouter mapSize Small a sites_option.json (D820) puis preflight PASS ; scenario de la case grisee (hol.UI.Shown SacredSitesDropdown sur carte sans site, et salon non-chef) ; prise d'un site par vrais gestes ; rejouer sites_win. Tache 230 non cochee.
NON VERIFIE: sites_win.txt corrige sans etre rejoue ; ports UDP depuis un hote exterieur ; case grisee ; salon ; geste reel de prise de site ; PNG box_on et 1080 non ouverts.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel (lance SANS -Stop, interdit par l'enonce)
ANOMALIES_PROCESSUS: l'enonce porte deux arrets (10:51 et 11:15) : retenu 10:51. Ecouteurs TCP/UDP temporaires 7700 et 7777/7788/7799 ouverts puis fermes par l'agent. Un faux fichier diagnostic glorfindel_sites_diag.* cree puis supprime (non commite).
GIT_STATUS_PRINCIPALE: hors docs voulus inchange : oui (EtapeDefini.md modifie par make_tracking, genere ; Docs\Sujets\ReseauEtLanceur.md et Docs\GDD\Systemes\08_Carte.md edites par edit_line)
