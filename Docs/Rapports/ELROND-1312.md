# ELROND-1312

APPELS_DECLARES: 19 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 13:12:34 / 13:20:07
PREMIER_BUILD: sans C++   BUILD: PASS (after_commit : build 18 s)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: sans objet pour cette seance : le test Test_CGFCrusadeCallCooldown et son rouge (fb6bfa4a, vu 12:46 par GLORFINDEL-1240, 2710/2711) sont deja dans main ; assertit l'effet : oui   TEST_ROUGE_SEPARE: non (le seul changement du jour est un texte d'infobulle, aucun rouge possible sans test de texte)
COMMITS: 1 (0a043d5b, 13:15), merge_main_fait: non (HEAD de templiers-1520 est deja ancetre de main)
TESTS: after_commit PASS build 18 s, tests 2743/2743 ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (LOGIQUE SEULEMENT ; l'essai en jeu cote client n'a pas ete fait, ni preflight)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Verifie : script 49b887d9 (branche CrusadeCall de HOLCommandGridFace.as + HOLRpc::NoteCrusadeCall, index 7 libre pour un siege Templier) et C++ 7893a4ed (HOLGameScreen.cpp:1383-1393) etaient deja dans main.
- Fait : infobulle CrusadeCallEffect, « la recharge est fixee par le serveur » remplace par « le bouton se grise avec les secondes restantes pendant la recharge » en fr, en, ja (HOLCommandGridFace.as:177, Content/Localization/Game/{fr,en,ja}/Game.po, Tools/Localization/fill_po.py:521).
- Reste : essai en jeu cote client (appel, bouton grise + secondes, retour a Pret) ; les .locres/.archive/.manifest ne sont pas regeneres par moi (les commits de Game.po precedents n'y touchent pas non plus).
- Seconde tache de la file non prise (budget : un build after_commit de 4 min).
NON VERIFIE: rendu de l'infobulle en en/ja dans le jeu (locres non regenere ici) ; essai client.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond
ANOMALIES_PROCESSUS: une commande de balayage de Tools\ a depasse 120 s (passee en arriere-plan, sans effet) ; aucune autre.
AFTER_COMMIT: PASS build 18 s, tests 2743/2743
GIT_STATUS_PRINCIPALE: hors docs voulus inchange : oui (modifies : Auto_Journey_File.md, Auto_Journey_Jour.md, EtapeDefini.md, AppelDeCroisade.md, + docs deja modifies avant)
