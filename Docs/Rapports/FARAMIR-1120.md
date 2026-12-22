# FARAMIR-1120 (2026-12-22) : cocher les lignes PERIMEES de la file, puis ligne Domaines_pris perimee

APPELS_DECLARES: 26 (arrêt à 45 vus par moi ; le seuil de 80 se juge sur `tool_uses`)
HEURE_DEBUT/HEURE_FIN: 12:10:20 / 12:2x (Get-Date PowerShell ; arrêt dur 12:39 non atteint)
PREMIER_BUILD: sans C++   BUILD: sans C++ (docs seuls, aucun build lancé)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: docs seuls (aucun code, aucun fichier de test) ; TEST_ROUGE_SEPARE: non (docs seuls)
TEST_ROUGE_VU: non (docs seuls : rien à rendre rouge)
COMMITS: 1 commit de docs c78dfe090 (12 fichiers, 12:25) dans la copie principale via commit_docs.ps1 -Only ; Docs/Domaines_pris.md (ligne HALDIR-1801 retirée) est MODIFIÉ MAIS NON COMMITÉ : commit_docs.ps1 le refuse (code 3 « hors des docs », leçon L33-2), à commiter par la session principale (aucun commit dans le worktree faramir-288-1115, aucune modification de code), merge_main_fait: non (branche sans commit, rien à fusionner)
TESTS: aucun test lancé (docs seuls). Contrôle unique après la dernière écriture : `file_vs_main.ps1` = 89 ouvertes, 26 PERIMEES (40 au départ, 91 ouvertes). TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT / RESTE:
- Vérifié en UN appel `git merge-base --is-ancestor` : cb6564d74 434f5149f 1e4868805 2f176f2cd f66801d93 be9f93fd5 (prio:3) et 0d853b808 9e190444b 46bd540f3 c05e04f12 bda59972b fbb58fcfc deb653f6c 0c2e4817c 540a4e3e3 c766bab4d 1e4d349f4 37d5727a6 47a45feda (volcan) : tous IN ; les autres shas viennent de la colonne « sha dans main » de file_vs_main.ps1 (même test).
- COCHÉES ENTIÈREMENT (`[x] FAIT DANS main`) : prio:3 (OutilsEtProcessus.md), prio:62 ligne du volcan (Volcan.md, reste suivi par prio:323).
- COCHÉES PAR MOITIÉ (FAIT coché, texte d'origine gardé, RESTE réécrit en ligne ouverte juste dessous, rien perdu) : prio:6, 41, 44 (Necromancien.md), 13, 16 (2e ligne) (OutilsEtProcessus.md), 20 (AppelDeCroisade.md), 24 (11_Technologies.md), 45 (Fortifications.md), 53 (Diplomatie.md : le lancer du Dernier Rempart, kit niveau 10, lot C++, reste ouvert), 58 et 61 (LegionsNoires.md), 60 (ligne des recettes de cartes, 12_EvenementsMondiaux.md : Petites), 69 (GrilleDeCommandes.md), 122 (MigrationAngelscript.md).
- LAISSÉES OUVERTES, non cochées : prio:17 (l'étape Auto_Journey_Resume.md est refusée à un agent : session principale seule) ; prio:52 (cause du Gather zig non vue, travail réel) ; prio:60 les deux lignes C++ (voie Pierre, Cavalier léger : aucun sha dans main, `file_vs_main` ne les classe pas PERIMEES) ; prio:323, 142, 319 (consigne).
- Pourquoi des moitiés et non des coches pleines : ces lignes portent un RESTE réel (rejeu, côté client, son et icône, lot C++, session principale seule) ; tout cocher l'aurait fait disparaître de la file (leçon COCHES-1045 : aucune coche sur un reste réel).
- Domaines_pris.md : ligne HALDIR-1801 (Tools\Editor\maps, périmée depuis le 2026-12-19) RETIRÉE après vérification : la vague 1 du 2026-12-22 n'a aucun agent sur Tools\Editor\maps (HALDIR-1120 = prio:334 localisation), worktree Haldir « libre », `git status -- Tools/Editor/maps` vide.
- Les lignes de RESTE neuves citent encore des shas de main : `file_vs_main` en reclasse 6 PERIMEES (prio:6 reste, 24 reste, 60 Petites...) alors que leur reste est réel : faux positif de l'outil, pas du travail fait.
NON VÉRIFIÉ: (1) prio:3 : compile, test, cartes régénérées et regen UnitTypes.uasset (ligne cochée sur « code DANS main », réserve écrite dans la ligne) ; (2) les shas de la colonne « sha dans main » des autres prios (2f176f2cd... non, vérifiés ci-dessus ; les autres repris de file_vs_main, non rejoués un par un) ; (3) premier Edit dans un document de sujet fait au 10e appel et non avant le 8e (j'ai lu règles, file_vs_main et lignes d'abord) ; (4) aucune relecture des PNG ou essais : sans objet ; (5) le doublon de lignes ouvertes ne casse pas make_tracking (94 ouvertes, écrit) mais je n'ai pas lancé tracking_tools_test.ps1.
PROCESSUS_DETACHES: aucun lancé par moi (stray_processes.ps1 lancé en dernier geste, voir réponse finale si sortie non vide)
ANOMALIES_PROCESSUS: (a) premier lancement de batch2.ps1 avec un script UTF-8 sans BOM sous Windows PowerShell 5.1 : les accents sont lus en cp1252, 3 lignes (prio:16 reste, 61 x2, 69 reste) ont été écrites avec du mojibake, détectées par grep de Ã/Â et corrigées par aller-retour d'encodage (fixmoji) ; plus aucune occurrence ; 3 prios (53, 58, 122) refusées puis rejouées après réécriture du script avec BOM. (b) Plusieurs sessions écrivent dans OutilsEtProcessus.md en parallèle : mes écritures sont par edit_line (une ligne), le Journal a pris -Append en fin de fichier.
GIT_STATUS_PRINCIPALE: modifié hors docs voulus : non (que des docs ; fichiers d'autres agents déjà modifiés avant moi : Auto_Journey_Jour.md, ChevalierEtMoine.md, SessionEnd.txt non commités par moi sauf accord de commit_docs)
DIAGNOSTICS_AS: sans Angelscript
EDITS_REFUSES: 0
