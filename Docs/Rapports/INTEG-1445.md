INTEG-193 PRETE 35cf85591 (integ-193 dans C:\Users\baudo\Documents\HeroesOfLiberty-Haldir ; build PASS, quick_check -Full PASS tests 2885/2885, gate Merge 0 FAIL ; pas fusionne dans main)

# INTEG-1445 (Haldir, integ-193)

Impact joueur : rien n'entre dans main ; la branche prete porte Aube/Monastere (Lices), bois-plancher (sieges), Forum qui tire a vide, Paladin juge (duel), Rampart beni, art provisoire, et deux tests rouges herites remis a la regle de main (corps 75 s, clic droit = suivre un allie).

APPELS_DECLARES: ~38 (arret a 45 vus)
HEURE_DEBUT/HEURE_FIN: 14:47 / 15:23 (Get-Date)
PREMIER_BUILD: 14:49 (main, 116 s)   BUILD: PASS (3 builds groupes : main detache 116 s ; tip des 6 merges + main 132 s ; apres le gel de Abomination 29 s)   LAUNCHCHECK_DEBUT: sortie de build.ps1 = binaire plus vieux que les sources juste apres le switch / merges (attendu, build lance dans la foulee)
TEST_ROUGE: 2 rouges herites VUS a 14:50 sur main bc1fea321 (sides "fight rightclick", combat bodies) ; 1 rouge introduit VU a 15:11 sur 9ae8cc24f (tests 2884/2885 : HeroesOfLiberty.Art.Visual.MigrationKeepsEveryType) + assertit l'effet : oui (tests existants)   TEST_ROUGE_SEPARE: oui (le rouge est le tip 9ae8cc24f / main, le correctif est un commit a part : 9ae8cc24f pour les 2 herites, 35cf85591 pour l'introduit)
COMMITS: 9 sur integ-193 depuis 62eb1b45d (6 merges --no-ff des branches, merge main 41b0388dd, 9ae8cc24f, 35cf85591), dernier a 15:12, merge_main_fait: oui (main bc1fea321 est ancetre du tip ; aucun conflit)
TESTS: quick_check -Parts sides,combat sur main : sides FAIL, combat bodies FAIL (le reste de combat PASS) ; quick_check -Full sur 9ae8cc24f : tests 2884/2885 FAIL (MigrationKeepsEveryType), tout le reste PASS (dont sides et combat bodies) ; quick_check -Full sur 35cf85591 (tip exact) : tests 2885/2885, victory, fogclick, sizes, menu, camera 2p/8p, production, move, sources, gather, build (tous), anims, formation, combat (tous), net, aiserver, netai, net signals 3 clients : PASS, 577 s, 0 FAIL/KO (Docs\Rapports\INTEG-1445-full2.txt) ; gate Merge : 0 FAIL, 2 WARN (11 docs non commites de la copie principale = autres sessions ; rappel regenerer les .uasset) ; TESTS_TAUTOLOGIQUES: 0 (aucun test neuf)
ESSAIS: aucun (integration)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

VERDICT DES 2 ROUGES DE integ-192 : HERITES de main, pas introduits.
- Preuve : worktree Haldir en detache sur main bc1fea321 (docs seules apres 3f0e8a7a8), build PASS 14:49, `quick_check.ps1 -Parts sides,combat` a 14:50 : `sides : FAIL`, `combat bodies : FAIL` (Docs\Rapports\INTEG-1445-main-sides-combat.txt).
- sides "fight rightclick" : cause vue au journal : `FollowBridge: follow started, 4 units follow #22` / `Order: 4 units follow #22` ; le test comptait un `Order: N units to (` (Move). Correctif = le test attend maintenant un follow (1), 0 attaque, 0 move (quick_check.ps1, 9ae8cc24f). Vert dans le -Full de 35cf85591.
- combat bodies "bodies gone at 31 s (4 removed, longest kept 76 s, oldest left 73.7 s)" : cause vue : 59555c28d (GALADRIEL-1351, D1007) a passe HOLCorpse::HoldSeconds de 30 a 75 s (HOLCorpse.h:36) sans toucher le test. Correctif = le test attend 76 s (75 + 1 de descente) et ajoute `wait 33` (temps de jeu, pas de temps reel : le jeu tourne ~15x plus vite que le mur) avant le rapport d'expiration, pour que le corps de la chute ait bien l'age voulu (quick_check.ps1, 9ae8cc24f). Vert dans le -Full de 35cf85591. known_reds.txt : inchange (rien a ajouter, les deux corriges).

ROUGE INTRODUIT PAR UNE BRANCHE (rampart-blessed-1330 n'etait pas en cause ; les tests de rampart-blessed-1330 passent dans le -Full) : art-placeholders-1330 (0e7268bc7 / b30227353) donne a DA_Art_Abomination un Mesh provisoire (/Engine/BasicShapes/Cylinder, ArtVisuals.csv "Provisoire") ; HOLArtMigrationFrozen.inl:628 figeait Mesh vide ; `Abomination: Mesh: /Engine/BasicShapes/Cylinder.Cylinder, frozen None` (HOLArtMigrationTests.cpp:146). Correctif 35cf85591 : la valeur figee devient le Cylinder (test C++, un seul build de 29 s) ; rejoue : tests 2885/2885.

FAIT:
- git switch -c integ-193 62eb1b45d ; merges --no-ff sans conflit : aube-monastere-1345 (553739729), bois-plancher-1345 (249f31ff9), forum-tire-vide-1330 (d66cb4cd1), paladin-juge-1400 (cdd1f5189), rampart-blessed-1330 (d5e255f87), art-placeholders-1330 (31ecd20af), puis main.
- regen_tables NON lance : BuildingTypes.csv (forum-tire-vide) a deja son .uasset regenere dans la branche, fusion propre, et les tests tables passent (2885/2885).
- Les 2 corrections de test vivent sur integ-193 (9ae8cc24f, 35cf85591), pas sur main.
RESTE:
- La principale fait le ff-only de integ-193 (35cf85591) dans main.
- Placeholders.txt : la ligne Abomination (Cylinder provisoire) vient d'art-placeholders-1330 ; non touchee ici.

NON VERIFIE: regen_tables (assets .uasset non regeneres ici) ; aucun essai a l'ecran ; GESTE/SON non evalues. Attente du -Full faite par une boucle de lecture du fichier (Start-Sleep 15 s dans un appel borne), contre la regle 3d, faute d'alternative pour attendre un quick_check de 10 min dans un appel.
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Haldir
ANOMALIES_PROCESSUS: quick_check -Full a attendu 303 s l'editeur (5 en file, 2 editeurs au plus) ; un Edit sans Read refuse : 0 (EDITS_REFUSES: 0) ; le 1er build a signale un binaire plus vieux que les sources (attendu apres switch)
GIT_STATUS_PRINCIPALE: 11 fichiers modifies hors de mon fait (Auto_Journey_File.md, Auto_Journey_Jour.md, GDD Necromancien / Specialisations / AppelDeCroisade / 10_DuelDeHeros / Palier3, VisuelEtAnimations.md, EtapeDefini.md, Placeholders.txt, Retours/Q-forge-cinq-lignes-1330.md) et 2 Retours/Q-*-1445.md neufs : ce sont d'autres sessions, je n'ai rien ecrit dans la copie principale hors Docs\Rapports ; inchange par moi : oui
