# GALADRIEL-1345 : prio:34 rejouer la croisade des Templiers en jeu (sans C++)

APPELS_DECLARES: ~27 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 13:47 / 13:53 (Get-Date) ; arret dur 14:16 non atteint
PREMIER_BUILD: sans C++   BUILD: sans C++ (aucun build)   LAUNCHCHECK_DEBUT: sans C++ (preflight : binaire pas plus vieux que les sources C++, OK)
TEST_ROUGE: 68470ee4c (crusade_call.look veut une capture crusade_call_wide que le .txt ne prend pas ; preflight FAIL "point 'crusade_call_wide' has no capture ... step", vu 13:50) + assertit l'effet : non (critere de capture, motif ARWEN-2210 ; l'effet a ete VU au PNG)   TEST_ROUGE_SEPARE: oui
COMMITS: 2 (68470ee4c rouge, 667030bf3 correctif), dernier a ~13:51 ; merge_main_fait: non (branche palier3-1330, branche prete)
TESTS: preflight crusade_call : check PASS (24 s), tous les points OK, seul FAIL = 24 lignes de warning (Abomination / Cannon / Trebuchet "has no mesh", hors tache, ARWEN prio:5) ; preflight crusade_button : check PASS (28 s), meme seul FAIL ; aucun quick_check (sans C++, pas demande) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: crusade_call : preflight FAIL (warnings hors tache), 3 PNG OUVERTS ET VUS, LOGIQUE SEULEMENT (geste interne hol.Crusade.Request), pas de E-*.md ; crusade_button : preflight FAIL (meme cause), PNG grid et crusaders OUVERTS ET VUS, geste reel OK (non liste). Commande : powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel\Tools\Scenarios\play.ps1 crusade_call -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Chaine d'appel (sans C++, 3f) : scenario .txt -> hol.Crusade.Request -> HOLRpcPlayer.as ServerCrusadeCall -> HOLRpc::CrusadeTargetRefusal (script), aucun .cpp touche.
- ECART VU au PNG avant correctif : crusade_call_made / _march ne montraient aucun croise (seule une fine bande bleue). Cause : depuis D1033 le scenario pose une Citadelle ennemie a 1500 cm de la Citadelle B ; les 10 croises restent coinces entre les deux batiments (~800 cm de marche, journal "slot (-12800, -6821) at 107 cm").
- Correctif 667030bf3 (crusade_call.txt / .look) : Citadelle ennemie en decalage 3500 -12500 (6500 cm de B), Request -12800 -12500, camera 3600 -7500, capture crusade_call_wide (Zoom -8), notes et .look a jour.
- Apres correctif, PNG vus : made = 10 croises bleus hors de B ; march = groupe deplace vers la Citadelle ennemie ; wide = B a droite, croises au milieu, Citadelle ennemie rouge a gauche. Journal : call made true troops 10, target -12800.0 -12500.0 rally -12800.0 -6000.0 citadel true ; HUD report population 3/70 avant et apres ; distance moyenne point de formation -> cible 5149 cm (made) -> 1850 cm (march).
- crusade_button (geste reel : clic Forum, Q arme mode 103, 2 refus, clic Forum ennemi) rejoue : call made true troops 6, 6 croises devant le Forum (PNG vu), Q "Croisade 297 s" grise, Population 3/70.
- RESTE : pas de fiche Retours\E-*.md tant que le pre-vol echoue sur les warnings "no mesh" (Abomination deja ARWEN prio:5 ; Cannon et Trebuchet sont NOUVEAUX dans la liste, a ajouter a cette tache) ; ligne prio:34 gardee [ ] ; l'ennonce demandait Galadriel (palier3-1330), pas le -Root Haldir de la ligne de la file : a rejouer sur Haldir si le feu vert l'exige. Ancien .look "made/march" parlait de -12500 -13500, mis a jour.
NON VERIFIE: marche vue sur 2 images seulement (made, march, +wide) ; la valeur 5149 -> 1850 cm est la moyenne calculee par moi sur les lignes "Unit orders" ; contingents ArmedPilgrim non distingues des autres croises a l'ecran (formes du moteur) ; aucun test script / quick_check lance.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel
ANOMALIES_PROCESSUS: aucune ; warnings "has no mesh" Cannon et Trebuchet (palier 3) vus au journal du scenario, non corriges (hors tache).
GIT_STATUS_PRINCIPALE: hors docs voulus inchange : oui (M Auto_Journey_Jour.md, M Docs/GDD/Factions/Templiers/AppelDeCroisade.md et M EtapeDefini.md (genere), ?? .vscode/ et rapports)
