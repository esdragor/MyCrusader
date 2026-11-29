# Archive 2026-11-29 09:3x (0a-JOUR-0932) : passages clos de Auto_Journey_Jour.md et Auto_Journey_Retours.md

Copie verbatim, avant nettoyage, de ce qui a été retiré des deux fichiers. Rapport : `Docs\Rapports\0a-JOUR-0932.md`. Numéros de ligne = ceux de la veille du nettoyage (HEAD 6e0f845).

# PARTIE JOUR

## J1. Séances du 2026-11-27 (Jour lignes 11-16)

## Séances du 2026-11-27 (archivées le 2026-11-28 par 0a-JOUR-1128)

- Tableau d'agents (séance 17:09 -> fin 23:00, 54 agents + CLOTURE-1127m), alertes, passes, « Bilan du 2026-11-27 », « Lecons appliquees 2026-11-27 » et « Axes d'amélioration du budget de la principale » (sept axes, devenus des lignes [ ] outils de `Auto_Journey_File.md`) : copiés tels quels dans `Docs\Archive\Auto_Journey_Jour_2026-11-27_archive_2026-11-28.md`.
- Intégrations : integ-112 (f796fdd), integ-113 (9520091), integ-114 (080a216) fusionnées dans main en avance rapide (Haldir, INTEG-1127m1 à m4) ; crusade-next-1127m8 (mini-croisade D136) rebasée sans conflit, ai-gather-spin-1127m (instrumentation seule du spin des Paysans de l'IA) fusionnée ; main = 5cac94b à la clôture 20:2x (tests 2457/2457), rien poussé (D888).
- Budget de la principale : 203.9k à 18:20, 264.7k à 19:50 (seuil 250k passé, plus de chantier neuf) ; leçons Q5 (recette indépendante) et L14-5 (geste réel : wall_gate_replace, duel_challenge_accept) non appliquées, le reste des L1-x à L29-x non vérifié.
- Ouvert à la reprise : essais E prêts (`Auto_Journey_Retours.md`) ; Q ouvertes Q-chevalier-defi-touche, Q-gate-refund-arrondi, Q-legions-l9-valeurs, Q-file-reste-1127m ; lot C++ à venir (branchement des Templiers : Citadelles, Prêcheur, gloire, Mass ; correctif du spin des Paysans de l'IA, ai-gather-spin-1127m) ; orbit-block-1126m3 (8 régressions build) hors main ; version launcher : latest.txt = 0.4.3 (2026-11-24 14:51), 902 commits de main depuis, verdict OUI, NON publiée (notes 0.4.4 fr/en/ja prêtes, `Docs\Notes\notes-0.4.4.txt`, commit 0280bc9), publication décidée par l'utilisateur (ligne [À RÉPONDRE] de `Auto_Journey_Retours.md`).

## J2. Renvoi 2026-11-24 au 2026-11-26 (Jour lignes 18-20)

## Séances du 2026-11-24 au 2026-11-26 (archivées le 2026-11-28 par 0a-JOUR-1329)

- Résumés des trois séances (tableaux d'agents déjà archivés, intégrations, restes) : copiés tels quels dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-11-28_1329_archive.md`. Ce qui y était « ouvert à la reprise » est soit fait (spin du Paysan, murs fins, porte, Chapelle, version 0.4.4 publiée), soit repris par les lignes de `Auto_Journey_File.md` et de `Auto_Journey_Retours.md`.

## J3. Agents du 2026-11-28, séance 10:06 : puces d ouverture (Jour lignes 24-30) et puces de suivi (lignes 83-85)

- fin et mode demandés à 09:15 : fin 18:00, mode autonome (Docs\SessionEnd.txt) ; priorité de l'utilisateur : `Docs\Priorite_Socle_Factions_2026-11-16.md`
- LEÇON L30-1 (remarque de l'utilisateur, 10:02) : la question fin/mode a bloqué le démarrage 45 min (posée avant tout lancement, réponse reçue vers 10:00). Désormais : 0a + veilleur + ETAPE0 lancés AVANT la question, qui ne bloque rien : sans réponse, défaut = autonome, 4 h depuis le lancement (consigne de l'utilisateur, 10:05). À reporter dans Auto_Journey.md / Auto_Journey_Resume.md (L25-6) par la clôture.
- Séance arrêtée à 10:08 à la demande de l'utilisateur (relance avec la règle L30-1) ; 0a fait : 8826d8f (Jour), f73fbee (procédure), Retours rien ; 0a-FILE arrêté sans modification.

- RELANCE 10:06 (L30-1 appliquée) : défaut autonome, fin 14:06 écrite dans Docs\SessionEnd.txt AVANT la question ; fin et mode demandés à 10:08 (confirmation, non bloquante) ; priorité : `Docs\Priorite_Socle_Factions_2026-11-16.md`
- 0a : seul 0a-FILE-1128 relancé (Jour, procédure et Retours\ faits à 09:xx : 8826d8f, f73fbee) ; veilleur créé (:13 / :43) ; ETAPE0-1128 lancé en parallèle (lecture seule) ; check-list lue par ETAPE0 (L30)
- Réponse fin/mode reçue : fin 18:00, autonome (Docs\SessionEnd.txt corrigé)

- 10:27 BUDGET : /context 110k signalé par l utilisateur ; désormais relances groupées aux ticks du veilleur, agents à 45 min, messages d une ligne ; ELROND-1128b (lot C++ porte) refusé par le plafond C++ (Faramir, Galadriel, Glorfindel en build), relancé quand une place se libère
- 11:16 DOUBLON : A10 Lices fait deux fois (GALADRIEL-1128d HOLLicesRules.as, 2470/2470 vu ; GLORFINDEL-1128e HOLTiltyardRules.as, non vu). Garder Galadriel ; NE PAS intégrer 580c0de / fc48324 de Glorfindel (à retirer de ai-gather-spin-1127m par un revert). Leçon proposée : la tâche « étape 6 » doit écrire Docs\Domaines_pris.md AVANT de coder.
- 11:59 BUDGET 247,9k (relevé utilisateur) : plus aucun lancement (règle 250k) ; veilleur et alarme supprimés ; clôture anticipée déléguée à un agent CLOTURE-1128 quand les 5 agents en cours (Haldir integ-119, Glorfindel, Sauron, Celeborn, Elrond) auront fini ; relance d une session fraîche conseillée pour l après-midi.

## J4. Tableau d agents du 2026-11-28, séance 10:06 : lignes 34-79 et 81-82 (restent : en-tête, ligne CELEBORN-1128g)

| FARAMIR-1128a | HeroesOfLiberty-Faramir | knight-challenge-btn-1127m | - | Defi du chevalier : scenario knight_defi au geste reel et effet reel (touche Q, 13ca144), puis reste de G-5b (CheckResearchAt, HOLGameScreen.cpp:1163) et essai de grille au vrai clic | C++ : raison dite dans la tache |
| ELROND-1128a | HeroesOfLiberty-Elrond | gate-refund-credit-1126m3 | - | Porte : rejouer wall_gate_replace sur main, puis empreinte de la porte orientee (ordre 4 du doc prioritaire) | C++ : raison dite dans la tache |
| GALADRIEL-1128a | HeroesOfLiberty-Galadriel | dawn-honor-sources-1127m | - | Moral : rejouer morale_look apres le retrait de RageMs (2af0317), puis R1 duree / immunite cote client (Mass) | C++ : raison dite dans la tache |
| GLORFINDEL-1128a | HeroesOfLiberty-Glorfindel | ai-gather-spin-1127m | - | BUG spin du Paysan de l IA : run instrumente et cause lue au journal AVANT tout correctif (L29-3), puis ai_tower avec audit Sanity | sans C++ |
| CELEBORN-1128a | HeroesOfLiberty-Celeborn | legions-pit-rules-1127m | - | D917 : regle de diagonale des murs en script + scenario wall_fine_diagonal | sans C++ |
| ARWEN-1128a | HeroesOfLiberty-Arwen | mouse-fraction-1127m | - | Cles VoieFer / VoieFaith / VoieStone dans les 3 Game.po (fr/en/ja), test spec_voie_queue, notes 0.4.4 en 3 langues sans publier | sans C++ |
| SAURON-1128a | HeroesOfLiberty-Sauron | crusade-next-1127m8 | - | Outils AXE 3, 4 et 6 du doc prioritaire (sans C++) ; le lot C++ Templiers attend une place C++ | sans C++ |
| ARWEN-1128b | HeroesOfLiberty-Arwen | mouse-fraction-1127m | - | Premiere tache [ ] encore a faire de ta file (Auto_Journey_File.md) qui sert C:\Users\baudo\Documents\MyCrusader\Docs\Priorite_Socle_Factions_2026-11-16.md, sans C++ ; verifie dans main qu elle n est pas deja faite avant de coder (ARWEN-1128a a trouve sa tache deja faite) | sans C++ |
| GLORFINDEL-1128b | HeroesOfLiberty-Glorfindel | ai-gather-spin-1127m | - | BUG spin du Paysan de l IA, cause lue (GLORFINDEL-1128a) : FindSourceSpot HOLGatherProcessor.cpp:1180. Test Mass ROUGE d abord (C++, D838), puis correctif : place libre la plus courte par GetPathLength ; un seul build, puis rejeu ai_gather -Hidden | C++ : raison dite dans la tache |
| SAURON-1128b | HeroesOfLiberty-Sauron | crusade-next-1127m8 | - | Templiers (doc prioritaire C:\Users\baudo\Documents\MyCrusader\Docs\Priorite_Socle_Factions_2026-11-16.md) : la partie SCRIPT du branchement (Citadelles, Precheur, gloire) en Angelscript avec tests script rouges puis verts ; liste dans ton rapport le reste C++ (Mass) a faire, sans l ecrire (plafond C++ atteint) | sans C++ |
| ARWEN-1128c | HeroesOfLiberty-Arwen | mouse-fraction-1127m | - | Suite de ARWEN-1128b : convertir en fractions du viewport les hol.Mouse.Drag en pixels de wall_fine_ghost, wall_line_long et wall_line_skip (PAS wall_gate_replace : Elrond y travaille) ; test rouge puis vert, preflight de chacun avec PNG vus | sans C++ |
| CELEBORN-1128b | HeroesOfLiberty-Celeborn | legions-pit-rules-1127m | - | Suite de CELEBORN-1128a (D917) : preflight puis calibrage du scenario wall_fine_diagonal (sonde hol.Wall.DiagonalProbe), PNG vus ; puis 2e tache : premiere [ ] sans C++ de ta file qui sert le doc prioritaire Docs\Priorite_Socle_Factions_2026-11-16.md | sans C++ |
| FARAMIR-1128b | HeroesOfLiberty-Faramir | knight-challenge-btn-1127m | - | after_commit de la principale : FAIL tests 0/0, quick_check exit -1073741502 (0xC0000142, lancement du processus), sans ligne rouge. Relance quick_check -Parts tests (seul, apres stray_processes) ; vert = rejouer forge_lignes au vrai clic sur la case Research (PNG vus) ; sinon diagnostic | sans C++ |
| HALDIR-1128b | HeroesOfLiberty-Haldir | integ-114 | - | Integrateur integ-115 : partir d integ-114 (6c47894), integrate.ps1 des branches pretes aux sha fixes crusade-next-1127m8@32fc89f, gate-refund-credit-1126m3@b8bd2ea, legions-pit-rules-1127m@e0a3481 ; build si C++ + quick_check -Parts tests sur le resultat ; vert + session_gate -Phase Merge sans FAIL = fusion locale dans main (D888, jamais de push) | sans C++ |
| ELROND-1128b | HeroesOfLiberty-Elrond | gate-refund-credit-1126m3 | - | Lot C++ de la porte orientee (suite ELROND-1128a) : CSV PalisadeGate 400x100, fantome UpdatePlacementGhost (HOLPlayerController.cpp:3445) et yaw dans OrderPlaceBuilding lisent GateFootprint ; un seul build, puis rejeu wall_gate_replace | C++ : raison dite dans la tache |
| SAURON-1128c | HeroesOfLiberty-Sauron | crusade-next-1127m8 | - | Lot C++ Mass des Templiers (suite SAURON-1128b) : citadelles vivantes, marche du Precheur, rangs de gloire, branchement ComposeCall / MainCallSuccess / DuelVictory / ResolveMiniCrusade / HOLCrusadeCooldowns ; tests Mass rouges puis verts (D838), un seul build | C++ : raison dite dans la tache |
| HALDIR-1128c | HeroesOfLiberty-Haldir | integ-115 | - | Integrateur integ-116 depuis main : integrate.ps1 de knight-challenge-btn-1127m@36dc797, dawn-honor-sources-1127m (tip, build PASS + tests verts de la principale), ai-gather-spin-1127m@54309f8, mouse-fraction-1127m@5c92058 (conflit faction_aim_free possible : garder la version fraction) ; build + quick_check -Parts tests sur le resultat ; vert + gate Merge sans FAIL = fusion locale dans main (D888) | C++ : raison dite dans la tache |
| ARWEN-1128d | HeroesOfLiberty-Arwen | mouse-fraction-1127m | - | D934 : case de production impossible grisee (Frere infirmier templier), face de grille en script ; test rouge puis vert, preflight avec PNG vus | sans C++ |
| FARAMIR-1128c | HeroesOfLiberty-Faramir | knight-challenge-btn-1127m | - | Defi du Chevalier case 4 = touche Q dans les commentaires (HOLCommandGridRules.as ; le .h au prochain lot C++), puis outil : sync_worktrees.ps1 verifie par git (ahead=0) avant de sauter un worktree PRETE, test rouge puis vert | sans C++ |
| GALADRIEL-1128b | HeroesOfLiberty-Galadriel | dawn-honor-sources-1127m | - | D933 : valeurs de L9 ecrites dans les donnees au branchement (lot C++ Legions) ; tests rouges puis verts, un seul build | C++ : raison dite dans la tache |
| GLORFINDEL-1128c | HeroesOfLiberty-Glorfindel | ai-gather-spin-1127m | - | Suite GLORFINDEL-1128b : groupe de tests Gather.* complet, rejeu ai_tower jusqu au bout du TimeoutSec ; le detour residuel du Paysan 12 (bosquet) va en fiche Retours\Q-gather-detour-1128.md avec valeur par defaut ; puis premiere [ ] sans C++ de ta file | sans C++ |
| CELEBORN-1128c | HeroesOfLiberty-Celeborn | legions-pit-rules-1127m | - | Suite CELEBORN-1128b : wall_fine_diagonal doit BATIR la ligne (plusieurs batisseurs ou chantier fini) avant de relire crossed= ; meme correctif pour wall_fine_block (GapProbe) ; preflight vert avec PNG vus | sans C++ |
| FARAMIR-1128d | HeroesOfLiberty-Faramir | knight-challenge-btn-1127m | - | Premiere [ ] sans C++ de ta file (Auto_Journey_File.md) qui sert le doc prioritaire ; verifier dans main qu elle n est pas deja faite avant de coder | sans C++ |
| ELROND-1128c | HeroesOfLiberty-Elrond | gate-refund-credit-1126m3 | - | D932 (BUG wall_gate_replace de l utilisateur) : la porte sur un mur ne detruit plus le mur ; fantome de mur remplace par le fantome de porte, pieces retirees sans ruine au debut du chantier (corrige le decalage : 1 piece sur 4 retiree), credit D921 garde ; test rouge d abord, un build, rejeu wall_gate_replace avec PNG OUVERTS, yaw 90 vu | C++ : raison dite dans la tache |
| ARWEN-1128e | HeroesOfLiberty-Arwen | mouse-fraction-1127m | - | Crochet C++ de D934 (suite ARWEN-1128d) : FName TypeName dans FHOLGridCellInfoView, brancher HOLCommandGridPanel.as Refresh sur GetProduceLockFace, cles Game.po fr/en/ja, scenario spec_voie_queue adapte ; un build, preflight avec PNG vus (case grisee). Ajouter le commentaire T->Q de HOLCommandGrid.h:54 | C++ : raison dite dans la tache |
| GALADRIEL-1128c | HeroesOfLiberty-Galadriel | dawn-honor-sources-1127m | - | quick_check -Parts values ROUGE (GALADRIEL-1128b) : 6 morale.* (Script\Morale\HOLMoraleRules.as absent), honor.start DEAD, value_sheet_test et make_effects_test ; verifier si c est aussi rouge sur main, cause lue, correctif sans C++ avec rouge puis vert. Ecart D933 levee 4->3 s vs code 3 s : fiche Retours\Q-legions-levee-1128.md avec valeur par defaut | sans C++ |
| GLORFINDEL-1128d | HeroesOfLiberty-Glorfindel | ai-gather-spin-1127m | - | Preflight puis rejeu de follow_short et follow_crowd (lignes 157-158 d Auto_Journey_File.md), PNG vus ; puis premiere [ ] sans C++ suivante de ta file | sans C++ |
| FARAMIR-1128e | HeroesOfLiberty-Faramir | knight-challenge-btn-1127m | - | Lot C++ Aube A5e (suite FARAMIR-1128d) : index du relais dans FHOLRelayBoardState (HOLRelaySubsystem.cpp:244) pour HOLHonorSources.ApplyHoldPoint, valeurs D345 ; git merge main d abord (main 8d856e9 a du C++ neuf) ; tests rouges puis verts, un seul build | C++ : raison dite dans la tache |
| SAURON-1128d | HeroesOfLiberty-Sauron | crusade-next-1127m8 | - | Templiers, partie sans C++ (suite SAURON-1128c) : git merge main (8d856e9) puis build si besoin ; appeler NoteDuelVictory depuis le script de duel, citadelle et Precheur en donnees (CSV / script), tests script rouges puis verts ; liste le C++ restant (commande d appel, spawn des croises) sans l ecrire | sans C++ |
| HALDIR-1128d | HeroesOfLiberty-Haldir | integ-116 | - | Integrateur integ-117 depuis main (8d856e9) : integrate.ps1 de dawn-honor-sources-1127m@1ae578d (values vert), crusade-next-1127m8@e0522bb (C++ Templiers), legions-pit-rules-1127m@9b48762 ; build + quick_check -Parts tests,values sur le resultat ; vert + gate Merge sans FAIL = fusion locale dans main (D888) ; le build passe apres les agents C++ en cours (file de build) | sans C++ |
| GALADRIEL-1128d | HeroesOfLiberty-Galadriel | dawn-honor-sources-1127m | - | Premiere [ ] sans C++ de ta file qui sert le doc prioritaire (le lot C++ Legions attend une place C++) ; verifier dans main avant de coder | sans C++ |
| GLORFINDEL-1128e | HeroesOfLiberty-Glorfindel | ai-gather-spin-1127m | - | File vide sans C++ (etape 6) : prends dans EtapeDefini.md « A faire » la premiere ligne sans essai ni decision, sans C++, qui sert Docs\Priorite_Socle_Factions_2026-11-16.md et qu aucun autre worktree ne tient (Docs\Domaines_pris.md) ; verifier dans main avant de coder ; rouge puis vert | sans C++ |
| CELEBORN-1128d | HeroesOfLiberty-Celeborn | legions-pit-rules-1127m | - | BUG joueur : un mur diagonal de palissade 1 m ne se batit pas a la main (batisseur arrete apres la 1re piece, « no spot around its site », HOLBuildProcessor.cpp:552). Run instrumente (journaux / cvars existants) et cause lue AVANT tout correctif ; correctif C++ ecrit seulement si une place C++ est libre, sinon test rouge + cause + fichier:ligne au rapport. Fiche Retours\Q-wall-fine-plan-1128.md (serveur PlanFromRequest vs PlanFromRequestFine, D917) avec valeur par defaut | sans C++ |
| FARAMIR-1128f | HeroesOfLiberty-Faramir | knight-challenge-btn-1127m | - | Suite A5e (build et tests verts de la principale) : scenario dawn_honor (tenir un relais donne l Honneur) preflight + PNG vus ; puis doubles A5a/A5c signales dans FARAMIR-1128e | sans C++ |
| SAURON-1128e | HeroesOfLiberty-Sauron | crusade-next-1127m8 | - | Templiers en donnees : lignes Citadelle (BuildingTypes.csv) et Precheur (UnitTypes.csv) avec stats provisoires, cles Game.po fr/en/ja, lignes Placeholders.txt, regeneration des .uasset (meme methode qu ELROND-1128b) ; test de donnees rouge puis vert | sans C++ |
| GALADRIEL-1128e | HeroesOfLiberty-Galadriel | dawn-honor-sources-1127m | - | Lot C++ Legions (D933) : brancher les valeurs de HOLLegionsValues.as (cadavres, cout du Guerrier, rage, levee, maledictions) dans le code de jeu ; tests rouges puis verts, un build ; retirer tes 6 lignes legions.* de orphan_values_known.txt | C++ : raison dite dans la tache |
| HALDIR-1128e | HeroesOfLiberty-Haldir | integ-117 | - | Integrateur integ-118 depuis main (411f768) : integrate.ps1 de knight-challenge-btn-1127m@30c5f1d (A5e, build+tests verts), gate-refund-credit-1126m3@de14835 (porte orientee C++, vert), dawn-honor-sources-1127m@c196f67 (A10 Lices, vert) ; build + quick_check -Parts tests,values ; vert + gate Merge sans FAIL = fusion locale dans main (D888). NE PAS prendre ai-gather-spin-1127m (doublon A10 580c0de/fc48324) | sans C++ |
| GLORFINDEL-1128f | HeroesOfLiberty-Glorfindel | ai-gather-spin-1127m | - | 1) git revert de fc48324 et 580c0de (doublon A10 Lices : Galadriel garde HOLLicesRules.as), tests verts apres. 2) Etape 6 : ECRIS D ABORD ta ligne dans C:\Users\baudo\Documents\MyCrusader\Docs\Domaines_pris.md, puis premiere ligne « A faire » d EtapeDefini.md sans essai ni decision ni C++, servant le doc prioritaire, absente de Domaines_pris.md ; rouge puis vert | sans C++ |
| CELEBORN-1128e | HeroesOfLiberty-Celeborn | legions-pit-rules-1127m | - | Suite CELEBORN-1128d (correctif 80e75ef, binaire a jour) : quick_check -Parts tests (regle de spot changee), puis rejouer wall_fine_hand (waitlog deplace), wall_fine_diagonal et wall_fine_block avec PNG ouverts ; wall_fine_block FAIL sanity = cause lue au journal | sans C++ |
| ARWEN-1128f | HeroesOfLiberty-Arwen | mouse-fraction-1127m | - | Etape 6 : ECRIS D ABORD ta ligne dans C:\Users\baudo\Documents\MyCrusader\Docs\Domaines_pris.md, puis premiere ligne « A faire » d EtapeDefini.md sans essai ni decision ni C++, servant Docs\Priorite_Socle_Factions_2026-11-16.md, absente de Domaines_pris.md (ni Lices A10, ni Templiers/Legions en donnees : pris) ; rouge puis vert | sans C++ |
| SAURON-1128f | HeroesOfLiberty-Sauron | crusade-next-1127m8 | - | Rendre crusade-next-1127m8 fusionnable (suite SAURON-1128e) : corriger Test_CGTables (19 types, case 9 page II), Art.Visual.MigrationKeepsEveryType (DA_Art_CrusadePreacher + HOLArtMigrationFrozen.inl), Match.Factions.RealChain (HOLFactionRulesTests.cpp:288, Citadelle hors grille Aube) ; LOCTEXT dans HOLGameNames.cpp ; Precheur dans Chapel.Produces (D683) ; un seul build, quick_check -Parts tests vert | C++ : raison dite dans la tache |
| GALADRIEL-1128f | HeroesOfLiberty-Galadriel | dawn-honor-sources-1127m | - | Q-legions-branchement-1128 defaut A (seance autonome) : Legions en donnees d abord : Fosse, Autel, Tour, Necromancien en BuildingTypes.csv / UnitTypes.csv (stats provisoires D345), cles Game.po fr/en/ja, lignes Placeholders.txt, regeneration des .uasset ; test de donnees rouge puis vert. Les tests anciens que tes lignes cassent (Test_CGTables, Art.Visual.MigrationKeepsEveryType, Match.Factions.RealChain) : liste-les avec cause, sans C++ | sans C++ |
| CELEBORN-1128f | HeroesOfLiberty-Celeborn | legions-pit-rules-1127m | - | BUG visible possible : les 5 PNG de wall_fine_hand / diagonal / block ne montrent AUCUN mur alors que 10 pieces sont finies. Run instrumente d abord : camera hors cadre ou pieces de 1 m non rendues (mesh, visibilite, LOD) ? cause lue (journal + PNG cadre sur une piece) avant tout correctif ; correctif sans C++ si possible, sinon fichier:ligne au rapport | sans C++ |
| ELROND-1128d | HeroesOfLiberty-Elrond | gate-refund-credit-1126m3 | - | D932 compile et tests verts (principale 12:3x) : rejouer wall_gate_replace et wall_gate_replace_y avec PNG OUVERTS (porte posee, mur garde jusqu au 1er travail, sans ruine, credit D921, yaw 90) ; fiche E wall_gate_replace a jour pour l utilisateur | sans C++ |
| HALDIR-1128f | HeroesOfLiberty-Haldir | integ-118 | - | Integrateur integ-119 depuis main (b1ad5ea) : integrate.ps1 de knight-challenge-btn-1127m@f77770b (dawn_honor, vert), mouse-fraction-1127m@98d1c84 (D934, vert), legions-pit-rules-1127m@e71ecaf (FindSpot C++ + scenarios murs, vert), ai-gather-spin-1127m@379c69a (spin + follow, doublon A10 deja reverte) ; build + quick_check -Parts tests,values ; vert + gate Merge = fusion locale dans main. Puis outil : integrate.ps1 lance la regen des tables APRES le build quand une branche touche du C++ (test rouge puis vert) | sans C++ |
| GLORFINDEL-1128g | HeroesOfLiberty-Glorfindel | ai-gather-spin-1127m | - | Aube A10 Lices, branchement C++ : git merge main (b1ad5ea, contient HOLLicesRules.as de Galadriel) puis appeler la regle pour le temps de formation du Chevalier dans la production ; test rouge puis vert, un build ; part redirigee / duree du Defi (HOLDamageRedirect) en 2e tache si temps | C++ : raison dite dans la tache |
| ELROND-1128e | HeroesOfLiberty-Elrond | gate-refund-credit-1126m3 | - | Suite D932 : porte tracee en ligne (ServerPlaceWallLine) garde le mur jusqu au 1er travail comme la porte posee ; puis mur en fantome sous la porte ; test rouge puis vert, un build, rejeu avec PNG | C++ : raison dite dans la tache |
| HALDIR-1128g | HeroesOfLiberty-Haldir | integ-119 | - | Integration FINALE integ-120 depuis main (ee77fd6) : integrate.ps1 de crusade-next-1127m8@9e92363 (Templiers, 2488 verts), ai-gather-spin-1127m@a87316f (Lices C++), legions-pit-rules-1127m@89e4331 (scenarios murs), gate-refund-credit-1126m3@13823a7 (D932 vu en PNG) ; build + quick_check -Parts tests,values ; vert + gate Merge = fusion locale dans main. NE PAS prendre dawn-honor-sources-1127m au-dela de c196f67 (Legions en donnees : 3 tests casses) | sans C++ |

## J5. Résultats des agents du 2026-11-28 (Jour lignes 91-146)

### Résultats des agents du 2026-11-28 (extrait des rapports, CLOTURE-1128 ; détail : `Docs\Rapports\<AGENT>.md`, énoncés : `Docs\Rapports\ENONCE-<AGENT>.txt`, 50 agents, un rapport et un énoncé chacun)

Colonnes : commits cités par le champ COMMITS du rapport ; comptes `quick_check -Parts tests` cités par le champ TESTS (rouge puis vert : `N-1/N` puis `N/N`), « aucun » = pas de test lancé, « voir rapport » = preuve d'une autre forme (preflight, scénario, Automation). Appels : les rapports qui les déclarent vont de 14 à 46 ; le relevé de la principale (`tool_uses`) a vu jusqu'à 103 (L31-4).

| Agent | Commits | Tests vus |
|---|---|---|
| ARWEN-1128a | 04ce662 b4559e3 d43fc39 | aucun |
| ARWEN-1128b | f1fb532 155538f | voir rapport |
| ARWEN-1128c | 334c447 5c92058 c0cb9f8 f1fb532 | voir rapport |
| ARWEN-1128d | b2ad2f7 58dfbea 7619ea4 | 2463/2464 2464/2464 |
| ARWEN-1128e | dd14602 3c329a7 947c793 070d44c f2dc263 35ebee3 d3cddfa b907e44 | 2464/2464 |
| ARWEN-1128f | f1a1930 98d1c84 | 2465/2465 2463/2465 |
| CELEBORN-1128a | - | 2457/2462 2462/2462 |
| CELEBORN-1128b | 9b48762 | voir rapport |
| CELEBORN-1128c | b7adc37 | voir rapport |
| CELEBORN-1128d | c9af1c6 80e75ef | voir rapport |
| CELEBORN-1128e | e71ecaf | 2462/2462 |
| CELEBORN-1128f | 615beee 9105f08 | aucun |
| CELEBORN-1128g | 528e93f 89e4331 | aucun |
| ELROND-1128a | 98c20e9 2af8615 250265d | 2457/2458 2458/2458 |
| ELROND-1128b | add8cc8 a9e1059 | 2458/2459 2459/2459 |
| ELROND-1128c | c5b21b1 ba83d50 7bc1836 | 2458/2460 2455/2460 |
| ELROND-1128d | ac0f6f3 900a4f1 13823a7 | 2460/2461 2461/2461 |
| ELROND-1128e | 7cfdb32 628ef4d 8e50585 7b8af84 | 2484/2485 2485/2485 |
| FARAMIR-1128a | eb40e2e 250265d | aucun |
| FARAMIR-1128b | 36dc797 f3fe735 eb40e2e | 2457/2457 |
| FARAMIR-1128c | b790ea7 bc1a66c e3ccbd7 a408917 c6821f0 | voir rapport |
| FARAMIR-1128d | d1a9be4 | aucun |
| FARAMIR-1128e | fca2517 30c5f1d 8d856e9 | aucun |
| FARAMIR-1128f | e193693 2ac5a79 77058f7 f77770b 8d856e9 | aucun |
| GALADRIEL-1128a | 804ea16 b3e36b5 b3c15d5 05a1811 250265d | voir rapport |
| GALADRIEL-1128b | 101225b ceab688 | 2467/2467 |
| GALADRIEL-1128c | ab66257 501e172 1ae578d | aucun |
| GALADRIEL-1128d | 2378a20 104d38c | 2468/2470 2470/2470 |
| GALADRIEL-1128e | 32a3560 4a6ff3b | aucun |
| GALADRIEL-1128f | a32c9a7 0da99cc 4a6ff3b | 2480/2484 2481/2484 |
| GLORFINDEL-1128a | 1a7d88a 250265d | aucun |
| GLORFINDEL-1128b | 554c9c4 e2faa6c 250265d | voir rapport |
| GLORFINDEL-1128c | - | 2464/2464 |
| GLORFINDEL-1128d | 1b9eb89 266a7e1 d36983f 97cb031 44ff830 | aucun |
| GLORFINDEL-1128e | 580c0de fc48324 154de68 | voir rapport |
| GLORFINDEL-1128f | 5a949d5 fc48324 6f67643 580c0de 379c69a | 2465/2465 |
| GLORFINDEL-1128g | 064b963 a87316f c25a161 | 2482/2483 2483/2483 |
| HALDIR-1128a | f422326 20176aa 0b7884e c0cb9f8 250265d | voir rapport |
| HALDIR-1128b | 318f835 0949ec7 32fc89f b8bd2ea e0a3481 cddcbf1 | 2463/2463 |
| HALDIR-1128c | 8d856e9 | 2465/2465 |
| HALDIR-1128d | cdb9287 63f5a1e 411f768 6ca3c00 ae9a071 0804e42 8d856e9 | 2477/2477 |
| HALDIR-1128e | b1ad5ea bf847b9 79a0acb 57f0905 ec8aeb3 411f768 | 2481/2482 2482/2482 |
| HALDIR-1128f | 4f9c45f ee77fd6 7244ca6 7f8b453 81a43b5 26e1853 a9f02c6 | 2477/2477 |
| HALDIR-1128g | 9f7db63 13823a7 17dd887 daad4ff 55c8946 2d009f0 652ad61 0f734e2 | 2486/2486 |
| SAURON-1128a | 458d2fa 509c932 a980eab 127cfe0 32fc89f | aucun |
| SAURON-1128b | f364593 6a832d6 | 2457/2463 2463/2463 |
| SAURON-1128c | 0a32970 83e058f e0522bb | 2466/2466 |
| SAURON-1128d | b8366ea 0dcb460 83caa23 | 1949/1949 1948/1949 |
| SAURON-1128e | 90829e9 167cc93 1d0d27e | 2476/2479 2476/2479 |
| SAURON-1128f | bba0306 f06e2a0 c46f09c 1d15eae 9e92363 | 2477/2480 2478/2480 2480/2480 |

## J6. Bilan du 2026-11-28 séance 10:06 (Jour lignes 175-192)

## Bilan du 2026-11-28

Séance 10:06 (relance L30-1) -> clôture anticipée ~12:30 (fin prévue 18:00 dans `Docs\SessionEnd.txt`, mode autonome) par CLOTURE-1128 : la principale a atteint 247,9k de contexte à 11:58 (règle des 250k), plus aucun lancement après 11:59. Rapport complet : `Docs\Rapports\CLOTURE-1128.md`. Aucun push (D888). main = daad4ff (fusion integ-120) puis 0ec5f8b (docs) puis le commit de docs de la clôture ; tests 2486/2486 au code de integ-120 (HALDIR-1128g), `quick_check -Parts tests` relancé par la clôture dans Haldir (code de main) : 2486/2486 PASS en 161 s.

- integ-115 (HALDIR-1128b) : PASS, main 341429c : crusade-next-1127m8@32fc89f (outils AXE 3 `after_commit` lancé par l'agent, AXE 4 `Domaines_pris.md`, AXE 6 diagnostic délégué, partie script des Templiers), gate-refund-credit-1126m3@b8bd2ea (empreinte de la porte orientée, script), legions-pit-rules-1127m@e0a3481 (règle de diagonale D917) ; tests 2463/2463.
- integ-116 (HALDIR-1128c) : PASS, main 8d856e9 : knight-challenge-btn-1127m@36dc797, dawn-honor-sources-1127m (moral R1 durée / immunité côté client, `values`), ai-gather-spin-1127m@54309f8 (spin du Paysan : place libre la plus courte, cvar `hol.Gather.ShortestSpot`), mouse-fraction-1127m@5c92058 (`hol.Mouse.*` en fractions) ; tests 2465/2465.
- integ-117 (HALDIR-1128d) : PASS, main 411f768 : dawn-honor-sources-1127m@1ae578d (values), crusade-next-1127m8@e0522bb (C++ Mass des Templiers), legions-pit-rules-1127m@9b48762 (calibrage wall_fine_diagonal) ; tests 2477/2477 ; `values` rouge corrigé.
- integ-118 (HALDIR-1128e) : PASS, main b1ad5ea : knight-challenge-btn-1127m@30c5f1d (A5e, Honneur de l'Aube par le relais), gate-refund-credit-1126m3@de14835 (porte orientée C++ : CSV 400x100, fantôme, yaw), dawn-honor-sources-1127m@c196f67 (A10 Lices en script) ; tests 2481/2482 rouge vu puis vert après correctif ; conflit `BuildingTypes.uasset` régénéré (L31-5).
- integ-119 (HALDIR-1128f) : PASS, main ee77fd6 : knight-challenge-btn-1127m@f77770b (scénario dawn_honor), mouse-fraction-1127m@98d1c84 (D934, case grisée), legions-pit-rules-1127m@e71ecaf (correctif « no spot around its site », scénarios murs), ai-gather-spin-1127m@379c69a (reverts du doublon A10) ; tests 2477/2477 ; outil : `integrate.ps1` régénère les tables après le build (4f9c45f).
- integ-120 (HALDIR-1128g) : PASS, main daad4ff (puis 0ec5f8b, docs) : crusade-next-1127m8@9e92363 (Citadelle et Prêcheur en données, tests de grille et d'art corrigés, SAURON-1128f), ai-gather-spin-1127m@a87316f (Lices A10 branché en C++ : temps de formation du Chevalier), legions-pit-rules-1127m@89e4331 (wall_fine_block stable), gate-refund-credit-1126m3@13823a7 (D932 : la porte sur un mur ne détruit plus le mur, vu en PNG) ; `quick_check -Parts tests,values` 2486/2486, gate Merge sans FAIL.
- Ce qui sert `Docs\Priorite_Socle_Factions_2026-11-16.md` : (1) essais fiables : deploy_far et faction_aim_free rejoués -Hidden VERT (HALDIR-1128a), commandes par `essay_command.ps1` ; (2) Défi du Chevalier : bouton et scénario `knight_defi` à la touche Q réelle faits, effet de simulation (provocation / ralentissement) non branché ; (3) moral : étape 3 rejouée (`morale_look` 7/7), R1 durée / immunité côté client lue (HOLUnitReceptionSubsystem.cpp:660) ; spin du Paysan : cause lue au journal (GLORFINDEL-1128a : 2254 cm marchés pour 1295 cm droits) puis correctif C++ `FindSourceSpot` (GLORFINDEL-1128b) et test rouge puis vert, détour résiduel en question ; (4) murs et portes : D932 fait, porte orientée, diagonale D917 (règle script, calibrage, spot du bâtisseur HOLBuildProcessor.cpp:552, caméra), wall_fine_block stable ; (5) IA : `ai_tower` rejoué, audit Sanity OK ; (6) grille G-5b/c : `CheckResearchAt` retiré du C++ (eb40e2e), D934 case grisée ; hors ordre : Templiers (Citadelle, Prêcheur, Chapel.Produces), Légions en données (Fosse, Autel, Nécromancien), Honneur de l'Aube A5e, Lices A10 (doublon retiré), notes 0.4.4 fr / en / ja déjà prêtes.
- Branches prêtes NON intégrées : gate-refund-credit-1126m3@628ef4d (D932 suite : porte tracée en ligne garde le mur jusqu'au 1er travail, ELROND-1128e, tests 2485/2485) ; dawn-honor-sources-1127m au-delà de c196f67 (GALADRIEL-1128f 0da99cc : Légions en données, 3 tests anciens cassés : Test_CGTables, Art.Visual.MigrationKeepsEveryType, Match.Factions.RealChain, à corriger comme SAURON-1128f l'a fait pour les Templiers). Autres branches : knight-challenge-btn-1127m, mouse-fraction-1127m, ai-gather-spin-1127m, legions-pit-rules-1127m, crusade-next-1127m8 = dans main.
- Écart de tests 2486 vs 2488 : SAURON-1128f annonce 2488/2488 sur crusade-next-1127m8 après `git merge main` (12:04), HALDIR-1128g mesure 2486/2486 sur integ-120 (cause « non cherchée ») ; piste la plus probable, NON prouvée : les deux mesures portent sur des arbres différents (le main fusionné par Sauron à 12:04 est b1ad5ea ; integ-120 contient en plus les reverts du doublon A10 de Glorfindel, qui retirent des tests de Lices, et la version finale des tests Templiers) ; aucun test rouge dans les deux cas ; le nombre qui fait foi est celui du code de integ-120, tête réelle de main, remesuré par la clôture : 2486/2486 (12:3x, Haldir).
- Alertes : doublon A10 Lices (L31-1) ; 3 agents au-delà de 45 appels (L31-4) ; `0xC0000142` de `quick_check` sous charge (L31-3) ; conflit `.uasset` à chaque fusion de données (L31-5) ; budget de la principale (L31-2) ; wall_fine_hand / diagonal / block : les PNG ne montraient aucun mur avant 9105f08 (défaut de caméra, corrigé par CELEBORN-1128f).
- Questions ouvertes (défaut codé appliqué, `Retours\`) : Q-gather-detour-1128, Q-legions-levee-1128, Q-legions-branchement-1128, Q-wall-fine-plan-1128, Q-0a-file-1128 (+ Q-file-reste-1127m, Q-retours-doutes-1126m, Q-gate-refund-arrondi). Essais à jouer : 6 fiches E (spec_voie_queue VU À L'ÉCRAN geste réel ; wall_gate_replace, dawn_honor, wall_fine_hand, wall_fine_diagonal, deploy_far LOGIQUE SEULEMENT) dans `Auto_Journey_Retours.md`.
- version launcher : latest.txt = 0.4.3 (`Saved\Manager\Versions\0.4.3\published.txt` = 2026-11-24T13:51:28Z) ; 1098 commits de main depuis cette date (`git log --since`), dont 177 du 2026-11-28 ; fonctions joueur entrées depuis (en plus de celles listées le 2026-11-27) : Templiers en données (Citadelle, Prêcheur de croisade), Honneur de l'Aube par les relais (A5e), Lices de l'Aube (A10, temps de formation du Chevalier), porte orientée et porte sur mur (D932), case de production grisée (D934), Légions en données (hors main) ; verdict « nouvelle version : OUI, 0.4.3 est périmée, le jeu publié ne contient ni la Chapelle ni les murs fins » ; non publiée, publication décidée par l'utilisateur (ligne [À RÉPONDRE] de `Auto_Journey_Retours.md` ; notes 0.4.4 fr / en / ja non vides dans `Docs\Notes\`).
- budget de la principale : /context ≈ 250k à la clôture (247,9k relevé à 11:58, 110k relevé à 10:27) ; une seule AskUserQuestion de la séance (fin / mode, 10:08, non bloquante, réponse : fin 18:00 autonome) ; 0 question de travail.
- Reprise conseillée : session fraîche pour l'après-midi ; premières lignes : intégrer gate-refund-credit-1126m3@628ef4d, corriger les 3 tests de dawn-honor-sources-1127m puis l'intégrer, lot C++ Légions (D933), effet du Défi du Chevalier.

## J7. Leçons appliquées 2026-11-28, lignes de la séance 10:06 (Jour lignes 198-221)

| T2-1, L3-12 | appliquee | ETAPE0-1128 (`Docs\Rapports\ETAPE0-1128.md`), nettoyage 0a (8826d8f Jour, f73fbee procédure) |
| L30-1 | appliquee | défaut autonome écrit dans `Docs\SessionEnd.txt` avant la question ; 0a, veilleur et ETAPE0 lancés avant ; AskUserQuestion fin/mode à 10:08 sans blocage |
| L21-1, L23-1, L25-6 | appliquee | 1 seule AskUserQuestion (fin/mode, 10:08), 0 question de travail ; 5 Q dans `Retours\` avec défaut |
| RÈGLE IMPÉRATIVE (budget 300k) | partiellement | 110k à 10:27, 247,9k à 11:58 : seuil de 250k atteint, plus de lancement dès 11:59, clôture déléguée ; relances une par une trop coûteuses (L31-2) |
| L8-9, L15-1 | appliquee | sync au début (ETAPE0 : 8 worktrees à 4 commits, docs) ; sync de clôture SANS -NoBuild avec -WaitBuilds (CLOTURE-1128 : 4 builds PASS : Arwen 83 s, Elrond 79 s, Faramir 75 s, Sauron 78 s) |
| L9-5, L27-5 | appliquee | `commit_docs.ps1` par nom de fichier, jamais -A (0ec5f8b à la clôture) |
| L3-1, L4-4, L14-2, L25-5 | appliquee | 10:27 : ELROND-1128b refusé par le plafond C++ (Faramir, Galadriel, Glorfindel en build), relancé quand une place s'est libérée |
| L3-8, L4-9, L1-14, L7-7 | appliquee | intégrateur nommé Haldir, integ-115 à integ-120 (HALDIR-1128b à g) |
| L16-3 | appliquee | `quick_check -Parts tests` vert au tip exact avant chaque avance (2463, 2465, 2477, 2481 puis corrigé, 2477, 2486) |
| L29-3 | appliquee | GLORFINDEL-1128a : run instrumenté, cause lue au journal (`Gather walk: to source, 2254 cm walked for 1295 cm straight`) avant le correctif e2faa6c |
| L29-4 (règle 3h) | appliquee | 46 rapports sur 46 : `RETRAIT_CAPACITE: aucune` (cvar `hol.Gather.ShortestSpot` garde l'ancienne règle) |
| L29-2 (règle 3f) | appliquee | GLORFINDEL-1128a a classé le spin « C++ » par la chaîne d'appel (HOLGatherProcessor.cpp:748, :1396) malgré « sans C++ » dans l'énoncé |
| L29-5 | appliquee | `essay_command.ps1` pour les fiches (HALDIR-1128a) ; commandes des fiches dawn_honor, wall_fine_hand, wall_fine_diagonal écrites par l'outil (CLOTURE-1128) |
| L29-6, L29-8 | appliquee | sync saute les 3 worktrees à journal non commité (Celeborn, Galadriel, Glorfindel : journaux commités par CLOTURE-1128 puis resync) ; FARAMIR-1128c : `sync_worktrees` vérifie par git |
| L29-7 | non appliquee | « premier Edit avant le 6e appel » non tenu (HALDIR-1128g), énoncés sans fichier:ligne du premier Edit pour les tâches « première [ ] » |
| L1-1, L3-6, L9-2 (45 appels / 30 min) | non appliquee | jusqu'à 103 appels (relevé de la principale), FARAMIR-1128e 46 et FARAMIR-1128f 45 déclarés (L31-4) |
| L18-c, L20-4 | sans objet | clôture à ~12:30, dernier lancement C++ prévu 13:06 jamais atteint |
| Q5 (recette indépendante) | non appliquee | pas de RECETTE-1128 : les rejeux sont ceux des agents ; fiches LOGIQUE SEULEMENT sauf spec_voie_queue |
| L14-5 (geste réel) | non appliquee | 5 des 6 fiches [À ESSAYER] au geste interne (wall_gate_replace, dawn_honor, wall_fine_hand, wall_fine_diagonal ; deploy_far réel mais PNG non rouverts) |
| L27-12 | appliquee | ligne « version launcher » au bilan (0.4.3, 1098 commits, verdict OUI, non publiée) |
| L19-1, L22-6 | appliquee | commits de CLOTURE-1128 dans les worktrees terminés par `Agent: CLOTURE-1128` ; `session_gate -Phase Close -End 18:00` lancé en fin (sortie : rapport de clôture) |
| L11-13, L16-5 | appliquee | chiffres du bilan issus de commandes du même tour (`git log --since`, `git worktree list`, `latest.txt`, comptes des rapports) |
| Doublon A10 Lices (nouvelle, L31-1) | non appliquee | `Domaines_pris.md` pas encore obligatoire pour l'étape 6 : GALADRIEL-1128d et GLORFINDEL-1128e ont fait la même ligne |
| autres L1-x à L29-x | non vérifié | non relevé : clôture déléguée à un agent après 250k |

# PARTIE RETOURS

## R1. En-tête (Retours ligne 3, avant nettoyage)

**MISE À JOUR 2026-11-28 21:1x (RETOURS-1128s)** : essais de la recette 1329 JOUÉS : wall_line_long, wall_gate_replace, talents_heal = OK (archivés) ; deploy = BUG (D939, ligne [ ] en tête de la file, fiche gardée) ; deploy_far clos (couvert par deploy, archivé). **Essais à jouer : 0.** **Précédent (0a-JOUR-1329, nettoyage 0a)** : question de travail ouverte du jour : `Q-0a-file-1128` (lignes de la file gardées par doute) ; `Q-gather-detour`, `Q-legions-levee`, `Q-legions-branchement` et `Q-wall-fine-plan` sont RÉPONDUES (D936 à D938, archivées). Branches prêtes NON intégrées : gate-refund-credit-1126m3@628ef4d (porte tracée en ligne) et dawn-honor-sources-1127m au-delà de c196f67 (Légions en données, 3 tests anciens cassés). Launcher : 0.4.4 PUBLIÉE le 2026-11-28 13:28:59 (PUBLISH-1128), item archivé. Index des fiches E : `Retours\ESSAIS-A-JOUER.md`. Bilan complet : `Auto_Journey_Jour.md`. Passages clos retirés ce jour : `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-11-28_1329_archive.md` (B1 à B9).**

## R2. Section 3 État de main (Retours lignes 25-26, avant nettoyage)

## 3. État de main
- main : tête = 0c1e42c au 2026-11-28 13:3x (docs ; dernière fusion de code daad4ff = integ-120, tests 2486/2486 ; 844677d = notes 0.4.4 ; rien poussé, D888) ; bilan : `Auto_Journey_Jour.md` (« Bilan du 2026-11-28 ») et le gate.

## R3. Section 2 Questions (Retours ligne 23, avant nettoyage)

Réponses du 2026-11-28 (PRIO-1128, DOCS-1128a et b) reportées dans le GDD (D933 à D938) et en lignes de la file ; leurs fiches Q sont archivées dans `Docs\Archive\Retours_2026-11-28\` (liste : archive B8). Questions ouvertes : `Retours\Q-file-reste-1127m.md` (lignes de la file gardées par doute, nettoyage 0a du 2026-11-27), `Retours\Q-0a-file-1128.md` (idem, 2026-11-28), `Retours\Q-retours-doutes-1126m.md`, `Retours\Q-gate-refund-arrondi.md` (remboursement de la porte : arrondi par pièce C++ ou sur le total script), `Retours\Q-0a-jour-1329.md` (doutes de ce nettoyage). La publication du launcher 0.4.4 est faite (PUBLISH-1128) ; la ligne [B] de `Auto_Journey_File.md` reste à clore par le bloc File.

