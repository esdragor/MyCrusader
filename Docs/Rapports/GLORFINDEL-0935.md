# GLORFINDEL-0935 : recette des fiches E restantes (suite de GLORFINDEL-0900)

Worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, branche glorfindel-v6-0935 (base glorfindel-v6-0800 272c8c9a6), sans C++ (chaine d'appel : preflight.ps1 / play.ps1 / scenarios .txt et .json, aucun .cpp).

APPELS_DECLARES: ~40 vus (arret dur 10:05 non atteint ; fin a 09:51)
HEURE_DEBUT/HEURE_FIN: 09:35 / 09:51
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (sans objet)   LAUNCHCHECK_DEBUT: non lance ; preflight a affiche `OK user's launch: binary not older than any C++ source` (09:42, 09:49)
TEST_ROUGE: necropolis_build : rouge VU 09:44 (`FAIL pan exposure: line 19: 'hol.Select.ClickUnit 0' comes 128 frames after the camera was placed (max 10)`, preflight 0-GLORFINDEL-0935-preflight-necropolis_build2.txt, cause : mon 1er correctif bb0a06007) ; correctif d621f87d3 ; vert VU 09:49 (preflight PASS). playtest_hero_army : rouge VU par 0900 (09:12) puis encore FAIL ce tour pour la seule rotation Sanity. assertit l'effet : oui (Production: Necromancer done, Nourriture -90 Or -60)   TEST_ROUGE_SEPARE: non (le scenario est le test ; le rouge de pan exposure est un commit intermediaire de correctif, pas un commit de rouge seul)
TEST_ROUGE_VU: oui (necropolis_build, pan exposure)
COMMITS: 2 (bb0a06007, d621f87d3), dernier a 09:46 (seuil 30 min), merge_main_fait: non (sans C++)
TESTS: preflight.ps1 un lancement par scenario, pas de quick_check : necropolis_build PASS (358 s) apres FAIL pan exposure ; playtest_hero_army FAIL (2 : check.ps1 + sanity audit ; la ligne `map` est OK) ; ai_tower_sw0 PASS (298 s) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS:
- necropolis_build : preflight PASS ; 3 PNG ouverts (_ghost, _necromancer ce tour ; _done vu seulement au tour precedent, le PNG relu est celui du lancement de 09:42, pas du 09:49) ; journal du lancement 09:42 : Selection: Zombie #1, placed Necropolis foundation at (-17800, -200) payee Bois 5050 Or 5100, `Selection: Necropolis of slot 0 (own)`, HUD cells A: Nécromancien, `Production: slot 0 queued Necromancer (F 5110 ... G 5040)`, `Production: Necromancer of slot 0 done` ; _necromancer = Necropole bleue selectionnee, Population 4/70, Necromancien bleu au pied. Fantome de 12 m invisible sur _ghost (curseur masque / pas de fantome visible). LOGIQUE SEULEMENT (hol.Mouse.Click est un clic de scenario). commande : play.ps1 necropolis_build -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel (non lancee)
- playtest_hero_army : preflight FAIL (rotation Sanity unit #16 slot 0 (-17502, 132) 1850 cm / 27.2 rad, #40 slot 1 ; D641) ; PNG non rouverts ; LOGIQUE SEULEMENT
- gather_follow (ai_tower_sw0) : preflight PASS ; ai_tower_built OUVERT : aucune tour en bois visible (forum rouge, 4 maisons, lanciers) ; ai_tower_close NON ouvert ; LOGIQUE SEULEMENT
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Fait : playtest_hero_army.json : mapSize Small ajoute (la ligne `map` du preflight passe) ; necropolis_build : etape Necromancien jouee jusqu'au bout au preflight ; ai_tower_sw0 rejoue ; 3 fiches E-*.md + journal OutilsEtProcessus.md completes.
- Reste : spin D641 de playtest_hero_army (lot C++, decrit seulement) ; recalibrer les coordonnees de playtest_hero_army sur la carte Small et cadrer A/B sans chevauchement ; la tour de ai_tower_sw0 hors du cadre (4e constat, cadre 14800 -800 contre tour en -800 ou -1200) ; corriger la ligne « NON REJOUABLE » de l'en-tete de necropolis_build.txt et de la fiche ; la tenue du point de pose de necropolis_build (voir NON VERIFIE).
NON VERIFIE: la cause du point de pose variable de necropolis_build : le `wait 2` est mon hypothese (camera non posee au clic) et n'a ete vu qu'a 1 lancement sur 1 apres lui ((-17800, -200), 2e clic 0.48 0.68 touche la Necropole) ; pas de rejeu pour confirmer la stabilite ; play.ps1 -Hidden non lance (preflight seulement) ; les 4 PNG de playtest_hero_army de ce tour ; ai_tower_close ; le journal Gather zig de ai_tower_sw0 ; la carte Small pour les positions de playtest_hero_army ; aucun humain n'a joue ; le geste reste interne.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel (stray_processes.ps1 -Root <worktree> -Stop, 09:50)
ANOMALIES_PROCESSUS: file d'editeur (2 a 4 en file) au debut ; 1er lancement des 2 preflights echoue sur `user's launch: uncommitted file` (fichier modifie non commite) : arretes par taskkill de MES PID 30040 et 19492 (et fils) puis relances apres commit ; les 3 preflights suivants ont abouti en 4 a 6 min de mur.
GIT_STATUS_PRINCIPALE: seuls des docs bougent (Retours\E-*.md x3, Docs\Sujets\OutilsEtProcessus.md, Docs\Rapports\0-GLORFINDEL-0935-*.txt et ce rapport) ; aucun fichier de code modifie par moi dans la copie principale ; oui hors docs voulus.
DIAGNOSTICS_AS: sans Angelscript (scenarios .txt / .json seulement)
EDITS_REFUSES: 0

## Commits (branche glorfindel-v6-0935, tous `Agent: GLORFINDEL-0935`, scenarios seuls)
- bb0a06007 playtest_hero_army.json mapSize Small ; necropolis_build wait 2 apres le zoom (provoque FAIL pan exposure)
- d621f87d3 necropolis_build : wait 2 deplace apres le clic de selection (PASS)
Sorties completes : Docs\Rapports\0-GLORFINDEL-0935-preflight-*.txt (UTF-16).
