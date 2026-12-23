# GLORFINDEL-0957 : recette suite (playtest_hero_army Small, gather_follow ai_tower_sw0, necropolis_build -Hidden)

Worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, branche glorfindel-v6-0935 (tip d621f87d3 -> 49f46690f), scenarios seuls, sans C++ (chaine d'appel : preflight.ps1 / play.ps1 / scenarios .txt .look, hol.Camera.Report deja dans HOLPlayerController.cpp, rien a changer).

APPELS_DECLARES: ~45 vus (arret dur 10:27 non atteint ; fin 10:22)
HEURE_DEBUT/HEURE_FIN: 09:57 / 10:22
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (sans objet)   LAUNCHCHECK_DEBUT: sans C++ (preflight : `OK user's launch: binary not older than any C++ source`)
TEST_ROUGE: ai_tower_sw0 : constat rouge du 0935 (tour absente du PNG) levé par la mesure hol.Camera.Report (360502927), puis correctif de description 49f46690f ; playtest_hero_army : rouge VU 10:08 (preflight FAIL 2 : Sanity spin #21 slot 1 + check.ps1) avec les coordonnees Small 67afa4297, encore FAIL 10:19 apres cb6ee0e0c pour la seule rotation D641 ; assertit l'effet : non (scenarios de recette, pas des tests de regle)   TEST_ROUGE_SEPARE: non (le scenario est le test ; pas de commit de rouge seul)
TEST_ROUGE_VU: oui (playtest_hero_army FAIL Sanity rotation, 2 lancements)
COMMITS: 4 (360502927, 67afa4297, cb6ee0e0c, 49f46690f), dernier a 10:12 (seuil 30 min), merge_main_fait: non (sans C++)
TESTS: preflight ai_tower_sw0 PASS (10:07) ; preflight playtest_hero_army FAIL (2) x2 (10:07 et 10:19, cause unique : Sanity rotation unit #21 slot 1 (-14193, 555) 1472 deg en 3 s, puis unit #33 slot 0 (-14700, ...) ; D641, lot C++, decrit seulement) ; play.ps1 necropolis_build -Hidden OK (54 s, Sanity OK) ; pas de quick_check ; TESTS_TAUTOLOGIQUES: 0
ESSAIS:
- gather_follow (ai_tower_sw0) : preflight PASS ; ai_tower_built, ai_tower_wide, ai_tower_close OUVERTS et VUS. hol.Camera.Report : focus (13600, 0) -> (14800, -800) apres hol.Camera.Focus, hauteur 3500 puis 1500 ; tour finie en (14800, -800). La Tour de guet en bois est le gros bloc placeholder a toit rouge et dessus gris AU CENTRE EXACT de l'image (plus gros que les maisons) : le cadre etait deja juste, le constat « aucune tour » du 0935 venait d'un objet attendu mal decrit. .look corrige, capture ai_tower_wide ajoutee. LOGIQUE SEULEMENT (geste interne). commande : play.ps1 ai_tower_sw0 -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel
- playtest_hero_army : preflight FAIL (2, Sanity D641) ; a_start (x2) et b_start OUVERTS et VUS : combat A a x -14900 / -14200 (centre de depart Small -16400, 0), Forum en bas de l'image, 6 Hommes d'armes bleus contre 10 Lanciers rouges, hero non distinguable ; B (sans hero, PV 0/522) en bandeau a y 6000 sans le Forum. Combat report A (step 908) population 0=11 1=7, kills 10 ; B (step 1842) population 0=17 1=7, kills 20 : aucune perte alliee dans les deux (a verifier par PNG a_end / b_end, NON OUVERTS). LOGIQUE SEULEMENT. commande : play.ps1 playtest_hero_army -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel
- necropolis_build : play.ps1 -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel lance (54 s), journal lu : Zombie #1, Necropole posee (-17800, -200) payee Bois 150 Or 100, finie, HUD cells A: Necromancien, Production Necromancer done (F 5110 G 5040), Sanity OK ; _done et _necromancer OUVERTS et VUS (Necropole bleue sous le Forum, Necromancien bleu au pied, Population 4/70) ; _ghost NON rouvert. Meme point de pose qu'au 09:06 : 2 sur 2. LOGIQUE SEULEMENT.
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Fait : ai_tower_sw0 recadre (en fait deja juste) et .look corrige, hol.Camera.Report + capture ai_tower_wide dans le scenario ; playtest_hero_army recalibre pour la carte Small (coordonnees des deux combats, camera A) ; necropolis_build rejoue en -Hidden, en-tete « NON REJOUABLE » corrige ; 3 fiches E-*.md + journal OutilsEtProcessus.md.
- Reste : spin D641 de playtest_hero_army (lot C++, preflight FAIL tant qu'il dure) ; heros invisible dans a_start (le cadrer par une commande de camera sur le heros, non cherchee) ; PNG a_end / b_end / necropolis_ghost a ouvrir ; TowerWood et son bloc rouge a ajouter a Placeholders.txt s'il n'y est pas (non relu) ; point de pose de necropolis_build : N=2, pas de preuve de stabilite.
NON VERIFIE: playtest_hero_army_a_end, b_end, a_start du 1er lancement (comparaison faite sur la capture du 2e) et necropolis_build_ghost non ouverts ; le heros dans le cadre de a_start non identifie ; la stabilite du point de pose de necropolis_build (2 lancements) ; ai_tower_sw1 non rejoue ; Placeholders.txt non relu ; la correction de la ligne « 17 survivants sur 17 » de la fiche E-playtest_hero_army.md (voir ci-dessous) ; aucun humain n'a joue, geste interne ; merge main non fait.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel (stray_processes.ps1 -Root <worktree> -Stop, 10:21)
ANOMALIES_PROCESSUS: file d'editeur (2 a 3 en file, 215 s d'attente) ; j'ai commis une erreur d'edition au 5e appel (replace_text remplacait les lignes Focus et capture de ai_tower_sw0.txt au lieu de les completer), reparee par Edit avant tout lancement ; un Start-Sleep isole (non en boucle) pour attendre les preflights.
GIT_STATUS_PRINCIPALE: seuls des docs bougent par moi (Retours\E-gather_follow.md, E-playtest_hero_army.md, E-necropolis_build.md, Docs\Sujets\OutilsEtProcessus.md, Docs\Rapports\0-GLORFINDEL-0957-*.txt et ce rapport) ; oui hors docs voulus.
DIAGNOSTICS_AS: sans Angelscript (scenarios .txt / .look seulement)
EDITS_REFUSES: 0

## Commits (glorfindel-v6-0935, tous `Agent: GLORFINDEL-0957`, scenarios seuls)
- 360502927 ai_tower_sw0 : hol.Camera.Report autour du cadrage + capture ai_tower_wide ; en-tete necropolis_build rejouable
- 67afa4297 playtest_hero_army : combats a 1500 cm a l'est du centre Small (-14900 / -14200), camera FocusNear 1850
- cb6ee0e0c playtest_hero_army : camera A FocusNear 1300 300 (le Forum et le combat dans le cadre)
- 49f46690f ai_tower_sw0.look : l'objet attendu est le bloc placeholder rouge au centre

## Correction a la fiche E-playtest_hero_army.md
La ligne ajoutee dit « 17 survivants sur 17 » pour le combat A ; le journal dit : A (step 908) population 0=11 1=7, kills 10 ; B (step 1842) population 0=17 1=7, kills 20. Les populations alliees ne baissent pas, les 10 Lanciers de A sont tues.
