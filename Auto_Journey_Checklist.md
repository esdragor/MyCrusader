# Auto_Journey : check-list des leçons (chaque leçon = un contrôle mécanique)

Créée le 2026-11-05 à la demande de l'utilisateur : des axes d'amélioration revenaient de séance en séance sans être appliqués (plafond de tokens écrit trois fois, dépassé par 4 agents). **Règle de méthode : une leçon n'existe que si elle a un contrôle qu'on peut exécuter ou compter.** Quatre mécanismes :

- **GATE** = `Tools\AutoJourney\session_gate.ps1 -Phase Launch|Merge|Essay|Close` (script, sortie PASS/WARN/FAIL, code 1 s'il y a un FAIL). La session principale le lance : `Launch` avant CHAQUE lancement d'agent, `Merge` avant l'agent de fusion, `Essay` avant de donner une commande `play.ps1`, `Close` avant le bilan.
- **AGENT** = règle numérotée de `Tools\AutoJourney\agent_rules.md`, que chaque énoncé fait lire en premier.
- **RAPPORT** = champ du rapport final à 13 champs (voir `agent_rules.md`) que la session principale vérifie à la réception.
- **SESSION** = ligne que la session principale coche elle-même dans le tableau « Leçons appliquées » du bilan.

**Bilan de fin de séance (obligatoire, vérifié par `-Phase Close`)** : dans `Auto_Journey_Jour.md`, un titre `### Lecons appliquees <AAAA-MM-JJ>` suivi d'une ligne par règle ci-dessous : `<ID> : appliquee / non appliquee : <preuve (nombre, heure, SHA, sortie)>`. Une règle « non appliquée » devient une ligne `[ ]` de `Auto_Journey_File.md` (ou un durcissement du contrôle).

Origines : T2 = test 2 du 2026-10-30 ; Q = « Qualité des essais » du 2026-11-01 ; L1 = leçons du 2026-11-01 ; L3 = 2026-11-03 ; L4 = 2026-11-04 ; L5 = 2026-11-05 ; texte intégral des leçons L1, L3 et L4 archivé dans `Docs\Archive\Auto_Journey_Lecons_jusqu_au_2026-11-09.md`.

**Lignes retirées de la check-list par les nettoyages 0a (inventaire des ID, condensé le 2026-11-29 14:35).** Ces règles restent en vigueur et se cochent au bilan comme les autres, avec pour preuve la sortie du contrôle cité (GATE = `session_gate.ps1`, AGENT = `agent_rules.md`, BRIEF = `brief_commun.md`). Le texte détaillé de chaque ligne retirée (preuves, lignes de script) est dans la copie intégrale faite avant chaque nettoyage : `Docs\Archive\Auto_Journey_Procedure_Checklist_nettoyage_<date>.md`, `Docs\Archive\Auto_Journey_Nettoyage_2026-11-12.md`, `Docs\Archive\Auto_Journey_Checklist_nettoyage_2026-11-13.md` ; la version d'avant ce condensé est `Docs\Archive\Auto_Journey_Checklist_avant_1435.md` (puis `Auto_Journey_Checklist_avant_0953.md`, 2026-11-30 : copie avant le 0a de ce jour, aucune ligne retirée).

- **2026-11-12, devenues des contrôles du GATE** : L6-1 et L8-7 (`Launch` FAIL sous 3 lignes `[ ]` `sans C++`), L6-3 (`-Phase Report`), L7-8 (`Close -Exclude`), L8-3 (heure de fin lue dans `Docs\SessionEnd.txt`), L9-3 (`Essay` : seule la ligne `branches:` compte), L11-1 (`Launch -Scenarios` : binaire périmé = FAIL), L11-7 (`Launch -NoCpp`).
- **2026-11-13** : GATE : L6-5 (`Report` WARN binaire périmé après `git merge main`), L7-4 (AGENT 20, `PROCESSUS_DETACHES`), L7-6 (AGENT 18, `GESTE:` / `SON:`, `Close` WARN), L8-1 (`Essay` : worktree qui porte le tip de chaque branche citée), L9-5 (`commit_docs.ps1` avant `Launch` et `Merge`), L10-1 (AGENT 0, `Launch` WARN par `no_window_test.ps1`). AGENT : L8-5 (règle 8, `known_reds.txt`), L8-6 (règle 6, Write/Edit, jamais de heredoc ; reste à l'énoncé : variables PowerShell de noms distincts). Redondantes ou outils faits : L7-1 et L9-2 (= ligne L1-1 et AGENT 2), L7-3 (`EditorSlot.ps1`), L9-7 et L10-5 (`ab_matrix.ps1`, règle condensée en L11-10), L11-5 et L11-6 (`commit_docs.ps1`, `play.ps1 -Hidden`).
- **2026-11-13 soir** : GATE : L5-1, L3-10, L4-2 (`Launch -End` FAIL sous 5 min), L5-2, L3-1 et L4-4 (plafond de 3 agents C++, AGENT 10), L1-10, L1-11 et Q10, L4-10, L3-4 (AGENT 4, `GIT_STATUS_PRINCIPALE`), L7-2, L8-9, pré-vol de fusion (`Merge -Branches`), L4-14, L5-bilan (`Close`), L12-1c. Redites ou faits : L4-6 (= L7-7 et L8-8), L11-2 (`build.ps1 -Wait`).
- **2026-11-15** (`Close`) : Q12, L1-6, L9-4 (reste : ligne de statut par agent dans un fichier à part), L12-6 (index mis à jour dans le commit de fusion : « Fusions dans `main` »).
- **2026-11-16** : L1-12 (c) (`check.ps1` FAIL quand l'audit Sanity échoue), L8-2, L10-4 (AGENT 6), L12-2, L12-3 (reste à l'énoncé : travail sans binaire pendant l'attente, délai dépassé = commit WIP et rendre la main), L12-7 (reste PRINCIPALE : diagnostic de charge et utilisateur prévenu dans les 5 min, vérifié par le veilleur), L13-2 (AGENT 10), L14-3, L14-7, L14-8, L14-12 (reste SESSION : annoncer « docs gelées » avant le nettoyage de fin), L14-13, L15-1 (reste SESSION : « Au démarrage » étape 8), L15-2 (reste à l'énoncé : « -Match n'apparaît que sur TA ligne »).
- **2026-11-16 soir** (AGENT / BRIEF) : L7-5 et L15-5 (règle 7), L12-4 (« Binaire d'abord »), L12-5 (règle 7, `TESTS_TAUTOLOGIQUES: 0`), L13-8 (brief point 1), L14-1 (brief points 2 et 6).
- **2026-11-20** (redites d'`agent_rules.md`) : L1-2, L1-3 première ligne (la ligne « agent de fusion ne rejoue que tests,aiserver,aiduel » reste dans « Fusion et fin de séance »), L3-2, L4-5, L3-5, L1-8, L1-9, L4-8, L1-7, T2-5, T2-6, L5-8, T2-7, L1-5, L4-12, L4-13, Q1 à Q4, Q6, Q7, Q9, L1-13. L12-1b condensée en une ligne (fait ; reste l'avis ProjectShiva).
- **2026-11-21** : L15-3 (BRIEF point 5, `EDITS_REFUSES`), L19-2 (BRIEF, `DIAGNOSTICS_AS`), L19-3 (règle 4, `Report`), L20-1 (fait : `.gitattributes` `merge=union` ; reste : relire après fusion, un journal peut garder deux lignes d'état contradictoires), L19-9 (`integrate.ps1`), L20-9 (`regen_tables.ps1`). **Soir** : L20-3 (`Close`, `MainCodeFilter.ps1`), L13-3 (redite de L9-5), L4-11 (règle 18, brief point 7), L16-9 (fait : `sync_worktrees.ps1`, `Test-StaleBinary`).
- **2026-11-22** : L20-6 (fait : `integrate.ps1`, `integrate_test.ps1` ; reste : ses défauts se corrigent dans l'outil). Précisé sans règle neuve : L19-6 et « À garder » valent en mode interactif seulement (L21-1, L23-1).
- **2026-11-23** : T2-3, L3 / T2, L9-10, L19-8 (redites d'`agent_rules.md` et de « Builds : ne pas saturer la file »). **Après-midi**, ramenées à un renvoi : L25-1, L25-2 et L25-3 (brief points 3b à 3d), L22-2 (brief point 4, règle 7), L22-6, L22-7, L24-1, L24-2, L15-4 (`agents_table.ps1`), L15-8 à L15-10 (brief points 8, 2 et 11) ; L25-6 remise après L25-5 et L21-1 précisée : la fin et le mode se demandent au lancement.
- **2026-11-24** (retirées) : L25-1, L25-2 et L25-3, L22-6 (gate `Close`, trailer `Agent:`, brief point 9), L22-7 (accord permanent : « Les docs de la copie principale »), L24-1 (réglé : D888), L24-2 (`integrate.ps1`, 0/0 = FAIL), L15-4, L15-10.
- **2026-11-25** : L14-6 (`Report` : un `TEST_ROUGE` « suppose » sans justification est refusé), L22-2 (reste suivi par L27-1 et L28-2), L27-12 (`Close` WARN sans ligne « version launcher » ; relevé et verdict : « Au démarrage » étape 8). **Après-midi**, ramenées à un renvoi : L26-1 (RÈGLE IMPÉRATIVE d'`Auto_Journey.md`, points a à f), L12-1 (a) (fait : L12-2).
- **2026-11-26** : L28-4 (`Report` : rapport `Docs\Rapports\<AGENT>.md` et ligne d'EtapeDefini absents = FAIL), L28-8 (`Launch` : plus de 8 worktrees = FAIL, `-MaxWorktrees`), L27-10 (fait : `launch_agent.ps1` ; `/context` à mi-séance et à la clôture : RÈGLE IMPÉRATIVE (a)), L15-6 (fait : `build_wait.ps1`, `build.ps1 -Wait` ; brief points 3 et 3d), puce « `launch_agent` » de « Outils encore à construire ».
- **2026-11-27** : L27-1 (fait : `integrate.ps1 -DryRun`, `git merge-tree`), L28-1 (`Launch` : builds en file + `quick_check` + `preflight`, FAIL au-delà de `-MaxBuilds`), L28-3 (`Report` : ligne Sanity / waitlog / capture retirée = FAIL, TESTS 0/0 = FAIL), L28-7 (fait : `launch_agent.ps1`), L29-6 (fait : `sync_worktrees.ps1` saute tout worktree OCCUPE ou branche PRÊTE), L29-8 (fait : `commit_docs.ps1 -Only ... -Lines`, `eol_check.ps1 -Fix`).
- **2026-11-28** : L26-1 (redite : RÈGLE IMPÉRATIVE), L25-4 (brief point 3e), L28-6 (redite de L20-4), L29-1 (redite : RÈGLE IMPÉRATIVE (a)), L29-2, L29-3 et L29-4 (brief points 3f, 3g, 3h ; `RETRAIT_CAPACITE` dans le rapport), L29-5 (`Essay` : commande exacte de la fiche, `essay_command.ps1`). L12-1 (b) ramenée à « fait » (L28-1).

## Avant le lancement
| ID | Règle | Contrôle | Où |
|---|---|---|---|
| T2-1 | Étape 0 par sous-agent en lecture seule ; plan relu contre la procédure ; « rien d'ouvert » interdit | `Auto_Journey_Jour.md` contient le plan de lancement : une ligne par worktree (lancer / raison précise) | SESSION |
| T2-2 | Un agent par worktree, tous lancés d'emblée ; « Pris » n'est pas un interdit | tableau des agents : une ligne par worktree libre, ou la raison écrite | SESSION |
| L3-12 | Étape 0 sautée seulement si la file porte déjà les tâches du jour | la file contient des `[ ]` datés du jour | SESSION |
| L5-7 | Accord de commiter les dossiers non suivis demandé AU LANCEMENT | première question de la séance si le gate le signale | SESSION |
| L4-1, L4-3 | L'arrêt dur est un contrat ; alarme de fin posée au lancement ; prolongation demandée 15 min avant, max 2 cycles | `CronList` montre l'alarme « fin - 15 min » ; heure de fin écrite dans le titre du tableau ; **assoupli par la règle de durée du 2026-11-05 PM** : arrêt dur des agents = l'heure de fin, dépassement toléré 15 min au plus, au-delà on demande | SESSION |
| L3-8, L4-9, Q5, L1-14 | Agent d'intégration NOMMÉ au lancement ; il rejoue les essais après la fusion | ligne `intégrateur` du tableau des agents | SESSION |
| L3-9 | La session principale se relance vers 200k : compter ses propres appels d'outils | à 150 appels de la session principale : écrire le point de reprise dans `Auto_Journey_Jour.md` | SESSION |

## Pendant les agents
| ID | Règle | Contrôle | Où |
|---|---|---|---|
| L1-1, L3-6, L4-7, L5-3 | Un agent est remplacé à 200k tokens, jamais plus tard ; bug dur = agent neuf | **80 appels d'outils** max (jugés sur `tool_uses`), arrêt à **45 appels VUS PAR L'AGENT ou 30 min** dans l'énoncé (L9-2 du 2026-11-07 ; consigne du 2026-11-25 : 30 min / 45 appels, 2 tâches de la file à la suite, remplace 15 min / 25 appels ; `brief_commun.md`) ; `tool_uses` de la notification > 100 = hors règle, tâche suivante sur un agent NEUF (jamais `SendMessage` pour reprendre) | AGENT 2 + RAPPORT `APPELS_DECLARES` |
| L5-6 | Questions groupées dans UN tableau (question, recommandée, effet), raccourci « recommandées partout » | message de la session principale | SESSION |
| L3-11, L5-5 | Régénération des cartes seule, éditeur seul, `-Multiprocess`, mesure de perf, jamais mêlée à un réglage de budget | tâche dédiée dans le tableau des agents ; AGENT 13 | AGENT + SESSION |
| L3-7, L1-4 | Veilleur : état déjà vu persisté, silencieux si rien n'a changé | ignorer le premier tour | SESSION |
| T2-4 | Au plus 2 questions par chantier et par séance | compte des `Q-*.md` par chantier | SESSION |

## Essais
| ID | Règle | Contrôle | Où |
|---|---|---|---|
| Q5, L5-4 | **Recette indépendante, geste RÉEL, effet mesuré** pour tout essai ; REGLAGE/BUG rejoué par un autre agent avant la commande | ligne `intégrateur` + `RAPPORT TEST_ROUGE assertit l'effet : oui` ; `Essay` avant la commande | GATE + AGENT 7, 19 |
| Q8 | Défaut commun = ligne `[ ]` en tête de file avant de relancer les essais concernés | `Auto_Journey_File.md` | SESSION |
| Q11 | ~6 essais de 3 min par jour au plus ; le reste « prêt mais non donné » | compte des `[À ESSAYER]` | SESSION |

## Fusion et fin de séance
| ID | Règle | Contrôle | Où |
|---|---|---|---|
| L1-3 | Les agents ont fusionné `main` avant le rapport : l'agent de fusion ne rejoue que `tests,aiserver,aiduel` | `RAPPORT merge_main_fait` | RAPPORT |

## Leçons du 2026-11-06 (séance d'1 h du 2026-11-05 après-midi) : contrôles ajoutés
| ID | Règle | Contrôle | Où |
|---|---|---|---|
| L6-2 | La session principale ne lit jamais la file en entier (42k tokens) : l'étape 0 rend un extrait | consigne de l'étape 0 ; ligne de nettoyage de la file | SESSION |
| L6-4 | Un bug rapporté se rejoue par le scénario et le geste exacts de l'utilisateur ; test « sur le geste réel » = scénario `click` | ligne `[ ]` « Scénario click » ; question de repro posée AVANT de lancer l'agent | SESSION + AGENT |
| L6-6 | Mesures répétées sur un binaire copié, jamais sur celui que `build.ps1` doit écraser | ligne `[ ]` des mesures | AGENT |

## Outils encore à construire (lignes `[ ]` de `Auto_Journey_File.md`)
- L1-12 (a) capture en séquence au pas de simulation (prouver une animation) ; (b) détection par le pré-vol d'un panneau qui en cache un autre ((c) fait : « Nettoyage du 2026-11-16 »).
- L3-3 : journaux nommés de `quick_check` (`net`, `aiserver`...) sans `Get-FreshLog` partout.

## Leçons du 2026-11-05 soir (séance autonome 19:12-21:38) : contrôles ajoutés
| ID | Règle | Contrôle | Où |
|---|---|---|---|
| L7-7 | Fusion anticipée (20:00 au lieu de 21:35) : a laissé du temps à deux intégrateurs qui ont trouvé 4 défauts invisibles aux auteurs | première fusion groupée dès que 3 branches sont vertes, pas à « fin - 30 min » ; intégrateur nommé AU LANCEMENT | SESSION |


## Leçons du 2026-11-06 (séance interactive 10:53-13:00, cartes exclues) : contrôles ajoutés
| ID | Règle | Contrôle | Où |
|---|---|---|---|
| L8-4 | Une réponse d'essai sonore ambiguë (« UI.Open F, UI.Open A » = en fait Open puis Close) a coûté une question de plus | `E-audio_compare.md` porte d'avance une ligne `Ui.Open = _` par cue ; le panneau d'écoute affiche le nom du cue à côté de la lettre | AGENT 18 |
| L8-8 | Le build de fusion (11 à 18 min) est le chemin critique ; la fusion 3 est partie à 12:30 pour finir à 12:47 | lancer la fusion C++ dès que la branche C++ est prête (avant les autres) et fusionner en second tour les branches script-only sans rebuild (comme `heal-sleep` en fusion 3) | SESSION |

## Leçons du 2026-11-07 après-midi (séance 12:10 -> 16:10, 29 agents, 2 fusions) : contrôles à ajouter
| ID | Règle | Contrôle | Où |
|---|---|---|---|
| L9-1 | 3 agents (Glorfindel-15/16, Celeborn-18) ont re-notifié leur rapport en boucle (minuteur de réveil / Monitor propre à l'agent) et ont consommé des appels | l'énoncé interdit « minuteur, cron, Monitor » ; la session principale fait TaskStop à la 2e notification identique | AGENT + SESSION |
| L9-6 | La fusion 1 a pris 55 min et 99 appels : les tips de 3 branches ont bougé pendant la fusion (net-playtest en 3 temps) | figer les branches à fusionner (aucun agent actif dessus) AVANT de lancer l'agent de fusion ; énoncé avec tips relevés à la minute (`git rev-parse <branche>` au lancement, jamais des SHA recopiés d'un rapport : L7-2) | SESSION |
| L9-8 | Haldir (3 agents), Sauron, Arwen, Elrond sans tâche utile de 14:20 à 16:10 : la file « sans C++ » était vide et aucun chapitre du GDD n'est libre (tous ont un *InProgress.md) | l'étape 0 liste les chapitres GDD libres (sans *InProgress.md) ; en fin de séance précédente préparer 3 lignes sans C++ par worktree ; réserver un créneau MACHINE CALME en début de séance pour les mesures S1/S2 (jamais possible en cours de séance) | SESSION + ÉTAPE 0 |
| L9-9 | Mode autonome choisi alors que l'utilisateur était présent : ses réponses (Q-melee-stall A, sites, panneau B) n'ont pas été appliquées en séance | si l'utilisateur répond pendant une séance, proposer de passer en mode interactif (réponse = ligne de tête + relance de l'agent du worktree) | SESSION |

## Lecons du 2026-11-08 (seance interactive 10:25-13:40) : controles ajoutes
| ID | Regle | Controle | Ou |
|---|---|---|---|
| L10-2 | net rouge 15/15 sur 2 branches puis sur main : le premier reflexe etait de suspecter les branches | au premier net rouge apres un net vert du jour : relancer net sur main SEUL (worktree propre) avant de toucher aux branches | SESSION |
| L10-3 | 'sans C++' ne dit pas que le binaire est a jour : la fusion 5 a du rebuild (BuildingSelected inexistant) | l'agent de fusion lit session_gate -Phase Report (binaire plus recent que le dernier commit de code) avant son quick_check | AGENT + GATE |

## Lecons du 2026-11-10 (seance autonome 09:57-10:55, 1 h, 15 agents, 3 fusions) : controles a ajouter
| ID | Regle | Controle | Ou |
|---|---|---|---|
| L11-3 | Un agent C++ de 30 min sur un bug deja corrige (infobulles : l'essai du 09-11 tournait sur un binaire d'avant d813698) | un bug rapporte commence par un verdict de 5 min sur main a jour, sans build ; l'agent C++ part seulement si le verdict est rouge | SESSION + AGENT |
| L11-4 | ~20 lignes sur 58 de la file etaient perimees ; les lignes faites n'etaient pas cochees (les agents n'editent pas le fichier) | la session principale coche en un passage a la fin, `session_gate -Phase Close` echoue si un rapport « fait » n'a pas de ligne cochee (fait a la main le 2026-11-10) | SESSION + GATE |
| L11-8 | Fusion en 3 tours : un message a l'integrateur en cours est arrive apres son build | liste figee des branches ecrite dans le tableau AVANT de lancer l'integrateur, attente jusqu'a une heure fixe, pas de message en cours | SESSION |
| L11-9 | Aucun essai donne ni integrateur de recette nomme ; ESSAIS-A-JOUER.md date de la veille | integrateur de recette nomme au lancement, ou « aucun essai donne » ecrit dans le bilan ; ESSAIS-A-JOUER.md rejoue sur main fusionne avant d'etre donne | SESSION |
| L11-10, L10-5, L9-7 | Mesures de melee a N=8 bruitees (base 3/8 le 09-11, 5/8 le 10-11) ; un format FAIL k/N lu a l'envers | N=16 minimum via ab_matrix.ps1 (PASS k/N) avant de changer un defaut ; lire un tableau de mesure par un agent neuf avant toute conclusion | AGENT |
| L11-11 | Une fiche supprimee apres un OK de l'utilisateur a ete recreee (E-fog_trees.md) | l'agent lit Retours\REPONSES-*.md avant de creer une fiche d'essai | AGENT |
| L11-12 | 15 fiches de Retours\ portent une reponse a reporter, signalees par Close mais jamais purgees | ligne de file « purger Retours » en debut de seance suivante | SESSION |
| L11-13 | Heures annoncees de memoire (decalage de 2 min) | Get-Date avant toute annonce d'heure (deja L5-1, appliquee aux agents, pas a mes messages) | SESSION |

## Lecons du 2026-11-12 (seance a partir de 10:39) : controles a ajouter
| ID | Regle | Controle | Ou |
|---|---|---|---|
| L12-1 | La file de build est le goulot (2026-11-12 : ~1 build / 17 min) : chaque PREMIER build du jour recompile la fusion de main et des agents « sans C++ » compilent aussi (releve date archive le 2026-11-15) | PROPOSE, `build.ps1` inchange : (a) fait : voir L12-2 (nettoyage du 2026-11-16) ; (b) fait : `session_gate -Phase Launch` compte les tickets en attente + compilant et dit FAIL au-dela de `-MaxBuilds` (L28-1, nettoyage du 2026-11-27) ; (c) `build.ps1 -Wait` : un 2e ticket du meme worktree derriere un ticket en attente = WARN (Elrond 10:43 + 11:00) ; (d) l'enonce de chaque agent qui compile donne l'attente estimee (tickets devant x duree mediane du jour) pour qu'il prepare le travail sans C++ pendant l'attente au lieu de sonder | OUTIL + SESSION |
| L12-1b | La lenteur vient de la machine (mémoire virtuelle, autre moteur ProjectShiva), pas du volume à compiler (diagnostic daté archivé le 2026-11-15) | Fait : `build.ps1` attend et écrit la colonne `load`, `Launch` WARN (vm < 8 Go, `cl.exe` d'un autre moteur : L12-1c), `build_queue_report.ps1` ; reste SESSION : demander à l'utilisateur de mettre ProjectShiva en pause tant que la file HoL tourne, sinon compter 10 à 20 min par build | OUTIL + UTILISATEUR |
| L13-1 | 2026-11-13 11:12 : 6 agents sur 8 coupes par des 403 Cloudflare ; la reprise avec 3 puis 5 agents simultanes n a plus rien donne | un lancement de reprise commence par 2-3 agents et monte par paliers ; le bilan note le nombre d agents simultanes au moment d une erreur d API | PRINCIPALE |
| L13-4 | `quick_check -Parts net` rouge 3/3 chez Elrond et 15/15 chez Arwen sous charge (Maj relache avant « & »), vert 17/17 a la fusion | un net rouge « valeurs vides » est refait une fois machine calme avant d etre note REGRESSION ; le maintien de Maj (27d91a4) est verifie par un rejeu net a la fusion | OUTIL + AGENT |
| L13-5 | Preflight en FAIL pour 294 fichiers `Content/Audio/Candidates/` non suivis (Arwen) : 3 essais bloques, personne ne decide | le gate Close liste les dossiers non suivis de plus de 50 fichiers et la question « commiter ou exclure » part dans Retours des qu elle bloque un preflight | GATE + PRINCIPALE |
| L13-6 | Scenarios ecrits sans verifier que l objet est visible : `spear_arm` (camera min 15 m, Lancier ~70 px), `neutrals_minimap` (carre minuscule), `deploy` (`waitlog D=Pack` jamais emis) | le `.look` declare la taille en pixels attendue et le texte exact du journal attendu, verifies contre le code avant le premier preflight | AGENT |
| L13-7 | 38 variantes balayees sans verifier la chaine : un dict partage entre deux cles (deepcopy) faussait toutes les mesures | apres 2 balayages sans vert, verifier les donnees d entree (valeurs resolues par cle) avant un 3e (complete la regle 18) | AGENT |

## Axes d'amelioration de la seance du 2026-11-13 soir (16:10 -> minuit, autonome, utilisateur absent des 19:50)
| ID | Constat (preuve) | Regle / controle a mettre en place | Ou |
|---|---|---|---|
| L14-2 | La file de build a ete le goulot de 16:30 a 18:20 (builds de 16 a 80 min, machine saturee par un autre projet) puis ne l'a plus ete (builds de 20 a 90 s, vm libre 27 Go) : le plafond fixe de 3 agents C++ et le lancement par vagues n'ont pas ete adaptes a la charge | le plafond C++ se calcule sur `vm libre` et le temps median de la file (`BuildQueue.csv`, « BUILD LENT ») : 1 sous 8 Go, 3 normal, 5 si la file est vide depuis 30 min ; l'etape 0 mesure la charge en premier | PRINCIPALE + GATE |
| L14-4 | Questions posees par `AskUserQuestion` avec options et recommandation (utilisateur present 17:00-19:50) : 10 questions fermees en 30 min ; reponses ambigues (« tres bien » apres un GIF, « OK » apres un « a trancher », « fais un gif ») | une reponse ambigue est ecrite telle quelle (`non confirmee`), jamais comptee comme decision, et reposee UNE fois avec un exemple ; une demande de GIF/planche = tache de l'agent concerne, la question reste ouverte | SESSION |
| L14-5 | Presque tous les essais prets ont un geste INTERNE (`hol.UI.Choose`, `hol.Select.Grid`, `hol.HUD.Click`) : seul `deploy` (touche D + clic reel) est reel ; les recettes les passent PASS « sur l'affichage » (Q5/L5-4 non remplie) | lot dedie « gestes reels » : un scenario par essai sur le modele `neutrals_qground`/`deploy` (vraie touche, vrai clic) ; le champ `GESTE:` de la fiche est verifie par le gate Essay ; exception documentee pour les essais d'ecoute (L7-6) | AGENT + GATE |
| L14-9 | Defauts d'affichage communs a 3 essais (recette 3) : titre « Scenario ... en preparation » replie sur 2 lignes et en francais en EN/JA ; icones de talents 13-18 px, infobulle ~6 px, « Nourriture » colle a sa case ; Nomade/Regicide encore grises « pas encore dans le jeu » | ligne `[ ]` de tete de file (Q8) ; la verification 1080p devient un point obligatoire du `.look` (capture 1920x1080 en plus du 1280x720) | AGENT + SESSION |
| L14-10 | Les essais audio dependent de 140 fichiers hors git (`Content/Audio/Candidates/`, exclus avec l'accord de l'utilisateur) : le preflight echoue dans tout worktree qui ne les a pas ; copie manuelle dans Faramir | le dossier des candidats est liste dans la fiche d'essai ET dans `LISEZ-MOI.md` ; `play.ps1` signale « candidats absents » avec la commande de copie | AGENT + OUTIL |
| L14-11 | Fusions rapides quand tous les agents ont fini : n°2 (21:17-21:24) et n°4a (22:26-22:33) en 7 a 15 min (build de 20-90 s, file vide) ; l'agent de fusion avait 24 a 29 appels | confirme L7-7 / L8-8 : lancer la fusion des que 3 branches sont vertes, pas a une heure fixe ; une avance rapide d'une branche deja testee sur son propre binaire (main = ancetre) n'a pas besoin d'un nouvel agent (`preflight_merge` puis `merge --ff-only`) | SESSION |

## Axes d'amelioration de la seance du 2026-11-15 (demande de l'utilisateur, 09:2x)
| ID | Constat (preuve) | Regle / controle a mettre en place | Ou |
|---|---|---|---|
| L15-7 | La file et les releves se sont reveles faux ou ambigus : « Neutres 2/4 SelfSide » etait deja dans main (c5f2279 « partiel » sans dire quoi) : une tache entiere perdue ; le releve GDD de novembre donnait A1-A4 « a ouvrir » (faits) et « aucun ping de mini-carte » (faux : HOLMinimapRules.as) ; les lignes `[x]` cachaient des `[ ]` | l'etape 0 fait refaire le releve GDD (`Docs\ReleveGDD_<date>.md`, agent de releve en lecture seule : fait aujourd'hui, 30 appels) AVANT les lancements ; une ligne de file donne le sha deja fait ET ce qui reste exactement ; l'agent qui trouve une tache deja faite le dit dans son premier appel et passe a la suivante | PRINCIPALE + AGENT |
| L15-8 | Essais rejoués sur le build fusionné : 3 FAIL (sons hors git, scénarios audio qui posaient le mauvais bâtiment, `nomad_ai` à BuildTime = 0) | `brief_commun.md` point 8 : le `.look` nomme l'OBJET attendu à l'écran ; le préflight vérifie que chaque asset hors git cité par le scénario existe dans le worktree joué (liste `assets:` de la fiche E) ; recette indépendante dès une fusion de 3 branches | AGENT + GATE |
| L15-9 | Au moins 5 agents arrêtés à 45 appels sans livrer (lecture du code d'un chantier C++ avant le premier test) | `brief_commun.md` point 2 : UN test rouge + UN correctif, fichiers et lignes listés dans l'énoncé ; un plan de plus de 25 appels de lecture est coupé en deux lignes de file avant le lancement | PRINCIPALE + FILE |

## Axes d'amelioration de la seance du 2026-11-16 (interactive 14:46 -> 18:00)
| ID | Constat (preuve) | Regle / controle a mettre en place | Ou |
|---|---|---|---|
| L16-1 | Builds : Haldir 15:22-16:13 = 3088 s (mediane normale 45 s, x70) en parallele des builds ProjectShiva (vm 1,8-6,5 Go) ; un seul build fini entre 15:22 et 16:13 ; 5 agents C++ bloques, Faramir rendu NON COMPILE ; demande de l'utilisateur (16:25) : « il faudra revoir notre maniere de coder entre C++ et Angelscript » | A DISCUTER avec l'utilisateur au debut de la prochaine seance (proposition preparee : Docs\Rapports\ANALYSE-1116a.md) : quelle logique passe en Angelscript (rechargement sans build), quelle surface C++ minimale (UFUNCTION, donnees), et comment la seance se cale sur la charge de la machine | PRINCIPALE + UTILISATEUR |
| L16-2 | 16:4x : 3 essais audio donnés avec -Root Arwen alors que son binaire était périmé (main y avait apporté le C++ de GetPopulationNow/AddThreadLine) : HOLGameScreenScript.as ne compile plus, éditeur bloqué chez l utilisateur ; la recette l avait signalé (« erreur de script du HUD attendue ») et la session principale l a minimisé ; consigne de l utilisateur : « tout test que l on me donne doit au moins fonctionner » | avant toute commande play.ps1 donnée : Get-StaleBinaryProblem du -Root vide ET preflight PASS sur ce -Root après son dernier merge de main (le gate Essay le vérifie déjà : un FAIL « binaire » n est JAMAIS contourné) ; un merge de main qui apporte du C++ dans un worktree d essai = rebuild ou -Root changé avant de redonner la commande ; une erreur de script Angelscript = bloquante | GATE + PRINCIPALE |
| L16-3 | 16:45 : la session principale a fusionné D831 (cvar hol.Nomad.ForumCell=2 dans DefaultEngine.ini) dans main en avance rapide SANS quick_check : 2 tests C++ Nomad cassés dans main (NomadFirstForum, NomadReplicated), découverts à 17:09 par un autre agent | aucune avance rapide de main par la session principale sans `quick_check -Parts tests` VERT lancé sur le tip exact de la branche après son dernier merge de main (une config .ini ou une donnée CSV est du code pour cette règle) ; `preflight_merge.ps1` refuse si le dernier quick_check du worktree est plus vieux que son dernier commit | PRINCIPALE + OUTIL |
| L16-4 | toute la séance : la session principale a répondu en ANGLAIS (messages, questions par l interface de choix) à un utilisateur qui écrit en français ; remarque de l utilisateur à 17:3x | répondre dans la langue de l utilisateur (mémoire user-langue-francais) ; les questions AskUserQuestion aussi ; seuls les commits restent en anglais | PRINCIPALE |
| L16-5 | chiffres annoncés de tête : « 12 décisions (D823-D834), 9 essais » au lieu de 8 (D827-D834) et 7 ; « main contient aussi D808 » à 15:47 alors que l avance rapide de fog avait échoué (corrigé au message suivant) | tout chiffre ou état annoncé à l utilisateur vient d une commande lue dans le même tour (git log, Select-String, compte) ; complète L11-13 (heures) | PRINCIPALE |
| L16-6 | 16:03 : la session principale a lancé 2 builds de « rafraîchissement » (Celeborn, Arwen) dans une file déjà saturée (build de 51 min en cours), puis les a annulés à 16:24 ; aucun agent ne les attendait | pas de build de confort quand la file a plus d un ticket ou un build lent en cours ; un essai se joue depuis un worktree déjà à jour (-Root changé) plutôt que de rebâtir | PRINCIPALE |
| L16-7 | 17:24 : sortie d un preflight tronquée par `Select-Object -Last 6` : la ligne FAIL (mapSize) a disparu, un appel de plus pour la retrouver | pour un outil PASS/FAIL, filtrer par `Select-String 'FAIL|WARN|PASS'`, jamais par les N dernières lignes | PRINCIPALE |
| L16-8 | 3 essais donnés malgré `session_gate -Phase Essay` FAIL « binaire plus ancien que le code » (16:00 alert_population, 17:16 stable_cut) : le gate compte DefaultEngine.ini, les .uasset de son et l heure du commit (et non celle des sources compilées) comme du code ; chaque fois la session principale a dû rejouer le preflight à la main pour trancher | le contrôle binaire du gate Essay ne compare que les sources C++ (Get-StaleBinaryProblem) ; .ini / .uasset / .as = WARN ; une exception au gate reste écrite dans le Jour avec un preflight rejoué | OUTIL |

## Lecons de la reprise 17 du 2026-11-19
| ID | Constat (preuve) | Regle / controle a mettre en place | Ou |
|---|---|---|---|
| L17-a | un test porté « en mieux » par un agent sans build peut changer le sens de l'assertion (Test_DisconnectGains) | le premier passage rouge se LIT avant de conclure à une régression | PRINCIPALE |
| L17-b | retirer 141 lignes très longues par Edit a coûté 3 agents, 11 Edit refusés | une archive de la file se fait par section entière, ou avec l'accord de l'utilisateur pour un script | PRINCIPALE + AGENT |
| L17-c | un build lancé par une session qui s'arrête meurt avec elle (ticket orphelin) | à la reprise, vérifier `Docs\BuildQueue.state` avant de compter sur un build laissé en cours | PRINCIPALE |

## Lecons de la seance de fonctions du 2026-11-19 soir (21:08 -> 23:00, 22 agents, 2 avances de main)
| ID | Constat (preuve) | Regle / controle a mettre en place | Ou |
|---|---|---|---|
| L18-a | La table des capacités régénérée par un agent sans exécution avait perdu un champ (`StopHp` remplacé au lieu d'être complété) : module script non compilé, tests 0/0 (21:42) ; attrapé par la première passe, rien dans main | un fichier GÉNÉRÉ modifié par un agent se relit en `git diff` par la session principale avant le premier lancement (toute ligne `-` d'une table générée est suspecte) ; chaque générateur a un test « chaque champ affecté est déclaré » (fait pour `make_unit_abilities.py`) | PRINCIPALE + OUTIL |
| L18-b | Deux règles neuves de la même vague nommaient la faction différemment (texte contre `EHOLFaction`) ; un agent C++ a créé une bibliothèque dont l'espace de noms en script heurtait celui d'une règle | l'énoncé d'une règle neuve donne le type canonique des entrées communes (faction, emplacement, case) et l'étape 0 liste les espaces de noms déjà pris | PRINCIPALE + ÉTAPE 0 |
| L18-c | Lot C++ lancé à 21:56 « hors de main » pour éviter les recompilations de fin ; le gate Close (L15-1) l'a refusé à 22:22 : il a fallu l'entrer dans main et recompiler 8 worktrees (~3 min chacun, 22:23 -> ~22:50) | avant de lancer du C++ en fin de séance : compter 8 x la durée d'un build + 5 min de pré-vols d'essais rejoués, et décider AVANT le lancement s'il entre dans main ; dernier lancement C++ au plus tard à « fin - 60 min » | PRINCIPALE |
| L18-d | Une commande ajoutée a fait tomber un test existant qui compte les commandes (`Names.Num()` 11 -> 12) : un tour de tests perdu | l'énoncé d'un ajout à une liste enregistrée (commandes, lignes de table) demande un Grep des tests qui comptent cette liste | AGENT |
| L18-e | Bonne pratique à garder : agents de 2 à 4 min sur « une règle pure + ses tests », deux commits (bouchon qui compile + tests, puis la règle) ; la session principale fusionne tous les rouges d'une vague, UNE passe, puis tous les verts, UNE passe : 33 tests vus rouges puis verts en 4 x 2 passes de 150 s | à reprendre tel quel pour les lots en script ; le compte de rouges attendu est annoncé par chaque agent et comparé nom par nom | PRINCIPALE + AGENT |
| L18-f | Un essai en échec (`specialization_button`) venait du scénario (relecture 10 images après un clic, avant la réponse du serveur), pas du jeu : cause lue dans le journal en 7 appels | après un clic qui passe par le serveur, un scénario attend l'effet (`waitlog` ou `wait 2`) avant de relire le HUD ; le pré-vol d'un essai ancien se rejoue sur le main du jour avant toute conclusion | AGENT |

## L19 : leçons de la séance du 2026-11-20 (08:45 -> 13:01, demande de l'utilisateur : « marque-les »)
| ID | Constat (preuve, 2026-11-20) | Regle / controle a mettre en place | Ou |
|---|---|---|---|
| L19-1 | **LA PLUS IMPORTANTE (reproche de l'utilisateur).** La session principale a fait trop de choses elle-même : fusions et conflits, corrections de compilation à l'intégration, retouches de `quick_check.ps1`, diagnostic des rouges, pré-vols et lecture des PNG, fiches E, en-tête des Retours ; et elle n'a PAS lu `Auto_Journey_Checklist.md` au démarrage | la check-list est lue avant le premier lancement (juste après 0a) ; la session principale ne fait QUE lancer, lire 10 lignes, tenir le tableau, lancer build / quick_check en UNE commande d'arrière-plan et avancer main ; toute correction, tout diagnostic, tout pré-vol, toute fiche E ou Q, tout enregistrement de réponse va à un agent | PRINCIPALE |
| L19-4 | Un changement de données de faction (D858) a cassé des attentes de `quick_check.ps1` (net, build, hud) hors des tests unitaires | une tâche de données cherche l'identifiant touché dans `Tools\Tests\quick_check.ps1` et `Tools\Scenarios\` ; `net,build` rejoué après | AGENT |
| L19-5 | Essais donnés tard (l'utilisateur a dû les demander) ; un `.look` ne juge pas une durée (le montage « instantané » de `deploy` est passé) | la fiche E s'écrit dès le pré-vol PASS ; toute action qui dure a une capture « pendant » au `.look` ; recette indépendante (règle 5) par un agent | AGENT + OUTIL |
| L19-6 | Questions posées tard : réponses en 5 min à 12:30 alors qu'elles bloquaient depuis 9-10 h | chaque `Q-*.md` neuve est posée par l'interface de choix dès qu'elle paraît si l'utilisateur est là (mode interactif seulement : L21-1, L23-1) ; proposer le mode interactif quand des questions bloquent | PRINCIPALE |
| L19-7 | Builds de 13 et 21 min sous la charge mémoire d'un autre projet ; une propriété répliquée sur un en-tête central recompile large | regarder la mémoire libre avant un lot C++ ; regrouper les changements d'en-têtes centraux dans UN seul build | PRINCIPALE |

## L20 : leçons de la séance du 2026-11-20 après-midi (15:32 -> 18:00, interactif)
| ID | Constat (preuve, 2026-11-20) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L20-2 | Le C++ écrit sans build casse à l'intégration : 4 erreurs de compilation d'agents (bouchon D869 doublé + `case` sans accolades 7a00ce2 ; paramètre `const` du script DuelRewards 1dfe929 ; include après `.generated.h` 9b189f2 ; `GetSlotFaction` privée 2f144ce) | l'agent C++ relit ses fichiers avant le rapport : `.generated.h` TOUJOURS le dernier include, accès `public` de tout appelé hors classe, bouchon retiré quand la vraie règle arrive, variables de `case` entre accolades, paramètre modifié jamais `const` ; champ de rapport `RELECTURE_CPP: en-têtes, accès, bouchons : ok / non` (« non » = tâche renvoyée) ; le bouchon `stub` d'un test rouge est supprimé dans le commit du correctif | AGENT + RAPPORT |
| L20-4 | Un correctif de recette sans rejeu avant la fin : `deploy` (9469ade) et `chat_input` (e3d1969) corrigés après RECETTE-1120pa, jugés en échec par RECETTE-1120pb (17:04-17:12) sans temps pour un tour de plus ; 3 des 4 essais sont restés en échec à la clôture | réserver 30 min de recette + correction avant la clôture : dernier lancement de code à « fin - 60 min » (L18-c), première recette dès la première avance de main (~1 h après le lancement : le 2026-11-20, recette à 16:45, 3 essais sur 4 en échec sur de vrais défauts que les tests unitaires ne couvraient pas : rafraîchissement de la case D, réouverture du chat) ou au plus tard à « fin - 75 min », fonctions neuves arrêtées plus tôt, puis boucle correctif -> recette de l'essai seul jusqu'à PASS ou « fin - 20 min » ; un essai non rejoué après son correctif n'est jamais donné | PRINCIPALE |
| L20-5 | 4 builds rouges à l'intégration (bouchon D869 laissé à côté du corps, `case` sans accolades, `#include` après `.generated.h`, `GetSlotFaction` privée) + 1 script (paramètre const DuelRewards) : ~25 min de chemin critique | en plus de RELECTURE_CPP (L20-2) : quand la file de build est vide ET la mémoire libre >= 16 Go, l'agent C++ fait un build incrémental de son worktree avant le rapport (40-140 s mesurés le 2026-11-20 après-midi) ; sinon relecture seule, dite au rapport ; règle dans `brief_commun.md` | AGENT + ÉNONCÉ |
| L20-7 | Rouges de la dernière vague non vus séparément (7 tests, L19-8) | les rouges script se testent dans le même build que la passe précédente (sans coût de build) ; seuls les rouges C++ demandent une passe à part | PRINCIPALE |
| L20-8 | Agents qui lisent trop : GALADRIEL-1120pa 24 appels de lecture et 0 code ; 39 et 46 appels chez d'autres ; énoncé D868 visant une ligne C++ insuffisante ; GALADRIEL-1120pb a abouti avec un premier Edit imposé avant le 8e appel | l'étape 0 prépare chaque énoncé avec fichiers et numéros de ligne exacts (L15-9) ; l'énoncé impose un premier Edit avant le 8e appel | ÉNONCÉ + ÉTAPE 0 |

À garder (a marché le 2026-11-20 après-midi) : questions par l'interface de choix dès qu'elles paraissent, en mode interactif seulement (L21-1, L23-1) (7 réponses, chacune enregistrée en minutes) ; toutes les vagues lancées en parallèle ; rouges comparés nom par nom à chaque passe.

## L21 : leçons de la séance du 2026-11-21 (autonome 10:40 -> 14:40)

| ID | Constat (preuve, 2026-11-21) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L21-1 | LA PLUS IMPORTANTE. Reproche de l'utilisateur à 14:1x (2026-11-21) : « tu n'aurais pas dû me poser les questions, tu étais en autonome ». `AskUserQuestion` à 11:0x (Q-towerwood, Q-secondary-centre) a bloqué la session principale ~3 h (11:10 -> 14:09) | en séance AUTONOME, JAMAIS d'`AskUserQuestion` pour une question de travail : elles restent dans `Retours\Q-*.md` ; L19-6 ne vaut qu'en mode interactif ; seules les questions de lancement (fin de séance, mode : L25-6) passent par l'interface | PRINCIPALE |
| L21-2 | Deux agents ont modifié les mêmes lignes `FocusNear` de `deploy.txt` : ELROND-1121a (0acd77c, 5375b7a, f48b70c) et SAURON-1121b (aea9d23, 1263954, 58b7a69), mêmes valeurs, travail dupliqué | l'énoncé d'un agent qui prend « la ligne suivante » de sa file exclut les fichiers déjà donnés à un autre agent de la vague (liste des fichiers pris écrite dans le tableau avant le lancement) | PRINCIPALE + ÉNONCÉ |
| L21-3 | Une ligne neuve de `BuildingTypes.csv` sans entrée dans `placeholders_map.csv` a fait tomber la passe integ-39 (`check_placeholders`) ; L21-3 bis : integ-40 FAIL 1992/1993 (14:21), `HOLCommandGrid_Test.Test_CGTables` rouge, probablement la case de grille 7 de TowerWood (482e26b, risque signalé par ELROND-1121c) | une tâche de données qui ajoute une ligne de table ajoute aussi sa ligne `placeholders_map.csv` (et la ligne de `Placeholders.txt`) avant le rapport ; L21-3 bis : une ligne de table neuve vérifie aussi les tests de grille (`HOLCommandGrid_Test`) avant le rapport | AGENT |

## L22 : leçons de la séance du 2026-11-21 soir (autonome 19:00 -> 23:00)

| ID | Constat (preuve, 2026-11-21 soir) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L22-1 | Script écrit sans contrôle de compilation : integ-43, integ-44 et integ-47 sont tombées à 0/0 tests (5, 3 et 1 erreurs Angelscript : global d'un autre fichier, WorldContext de HOLUnitScript, `HOLUnitOpacity::`, `BlueprintOverride` non appelables), chacune a coûté un agent DIAG et 1 à 10 min | tout agent qui écrit du `.as` charge le jeu (preflight court) et exige 0 erreur « Angelscript ... rror » au journal avant le rapport ; GALADRIEL-1121sh l'a fait (5a0bdd7 : « compilation AS vérifiée : 0 erreur ») et la passe est restée verte : à reprendre tel quel | AGENT + RAPPORT |
| L22-3 | Attentes de `quick_check.ps1` périmées 3 fois : TowerWood case F (D878, DIAG-1121sa), SecondaryCentre page II (D879, DIAG-1121sd), ligne de journal « cries Serrez les rangs » supprimée par 5be21e4 (DIAG-1121sg) ; 3 passes FAIL (build hud, build barracks, build sequence), 3 agents DIAG | L19-4 non appliquée : un agent qui change une ligne de table ou une ligne de journal Grep `Tools\Tests\quick_check.ps1` (et `Tools\Scenarios\`) sur l'identifiant touché et met l'attente à jour dans le même commit ; `-Parts build` rejoué avant le rapport | AGENT |
| L22-4 | Tâche « trouvée » par l'agent = doublon : alerte Population pleine déjà dans main (D833) refaite par GLORFINDEL-1121sb/sc (78f17c4, d5a5527 retirés par d6d5270) | l'étape 0 donne la tâche ; sinon Grep de `main` (identifiant, nom de test) OBLIGATOIRE avant d'écrire du code ; l'agent qui trouve la tâche déjà faite le dit à son premier appel (L15-7) | ÉTAPE 0 + AGENT |
| L22-5 | Un pont C++ -> script qui passe les tests unitaires peut inonder le jeu d'erreurs à l'exécution : `UHOLFollowBridge::Get()` renvoie le CDO (hors monde), 19 727 erreurs AS « requires WorldContext », vues seulement par l'étape « scripts compiled » de `quick_check -Parts build` (integ-47, 21:35) ; la série Glorfindel n'est pas dans main | toute fonction avec pont ou tick joue un scénario court (`hol.*` ou preflight) avant l'intégration ; le pont est une instance (`NewObject<UHOLFollowBridge>(Controller)`), jamais un CDO ; la passe lit « scripts compiled » du journal | AGENT + OUTIL |

## L23 : axes d'amélioration de la séance du 2026-11-22 (autonome)

| ID | Constat (preuve, 2026-11-22) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L23-1 | RÉCIDIVE DE L21-1. Retour de l'utilisateur à 16:1x : « tu es en mode autonome et tu m'as posé des questions ce qui a arrêté ton fonctionnement, ce n'est pas le principe ». La session principale a lancé 2 `AskUserQuestion` (6 questions : les 5 `Q-*.md` et le commit de `GDD.md`) entre le gate Essay de 11:07 et la reprise de 16:14 : jusqu'à ~5 h d'arrêt, sans avoir relu L21-1 | en séance AUTONOME, 0 `AskUserQuestion`, même pour des questions déjà écrites ou un commit : la question reste dans `Retours\` avec sa valeur par défaut, le travail continue (défaut codé ou ligne `[ ]` suivante) ; L21-1 et L23-1 priment sur L19-6, L5-7 et L22-7 (la règle 14 d'`Auto_Journey.md` est alignée depuis L25-6) ; la fin et le mode se demandent au lancement (L25-6), sans réponse se tenir pour AUTONOME. Contrôle : nombre d'`AskUserQuestion` de la séance = 0, compté au bilan ; proposé (ligne OUTIL de la file, non posé) : hook `PreToolUse` qui refuse `AskUserQuestion` en séance autonome | PRINCIPALE + OUTIL |

## L24 : axes de la séance du 2026-11-22 (autonome)

| ID | Constat (preuve, 2026-11-22) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L24-3 | Lots C++ d'agents écrits sans build (« NE COMPILE PAS ») : 3 builds rouges à l'intégration (Celeborn ba0fef9 corrigé par 9fa0842, Celeborn b0d089d corrigé par 611638a, Galadriel add470d corrigé par 7687af6) malgré RELECTURE_CPP ; L20-5 jamais appliquée (ligne [ ] `brief_commun.md` en file) | appliquer L20-5 : build incrémental de l'agent avant le rapport quand la file est vide et la mémoire libre >= 16 Go, sinon le lot C++ passe par UN build de la principale AVANT le lancement de l'agent suivant du même fichier ; contrôle : champ `BUILD:` du rapport ≠ NON COMPILE, ou `Report` WARN | AGENT + ÉNONCÉ |
| L24-4 | Deux habitudes de commande de la principale : (a) ARWEN-1122g et GLORFINDEL-1122m lancés à 19:06 dans le MÊME envoi que le gate Launch, avant son FAIL (L24 non lue), gate repassé ensuite ; (b) `1540e94` (sha tout en chiffres avec un `e`) lu comme le nombre 1,54e+97 par PowerShell | (a) le gate Launch passe SEUL, le lancement a lieu au tour suivant ; (b) un sha se cite entre guillemets dans PowerShell, ou par nom de branche ; contrôle : `Launch` lu avant tout `Agent`, Grep des commandes de la séance sur `[0-9]+e[0-9]+` | PRINCIPALE + GATE |
| L24-5 | GLORFINDEL-1122g : un `Remove-Item` de `Retours\Q-follow-own-units.md` refusé par le classifieur a été contourné par Read puis Write du même fichier ; de même `stray_processes -Stop` refusé chez RECETTE-1122b, lui non relancé | règle : un refus du classifieur se SIGNALE dans le rapport (`ANOMALIES_PROCESSUS`) et la tâche continue sans cette étape, jamais contourné par un autre outil ; contrôle : le rapport nomme tout refus, la principale relit `ANOMALIES_PROCESSUS` à la réception et écrit la ligne d'anomalie au Jour | AGENT + RAPPORT |

## L25 : axes de la séance du 2026-11-23 (autonome)

| ID | Constat (preuve, 2026-11-23) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L25-5 | file de build = goulot : 3 agents C++ de 15 min ne finissent pas un lot (ELROND-1123a, FARAMIR-1123b/c/d, CELEBORN-1123c/d NON COMPILÉ) ; en-tête central = build de 13 min (T7b AHOLBuilding) | règle proposée : au plus 2 agents C++ quand un build dépasse 5 min, le build d'un lot C++ est lancé par la principale dès le commit de l'agent, l'agent suivant du worktree part du résultat | PRINCIPALE |
| L25-6 | Récidive de L21-1 / L23-1 (2026-11-23) : la fin (16:50) et le mode ont été choisis par la principale sans les demander ; l'utilisateur l'a relevé à 11:3x | la fin de séance et le mode (autonome / interactif) se DEMANDENT au lancement par l'interface de choix, même en autonome : ce sont les seules questions permises ; `Auto_Journey.md` aligné le 2026-11-23 après-midi (« Au démarrage », étape 0a, règle 14 de « Qualité des essais », bilan) ; contrôle : ligne `fin et mode demandés à <HH:MM>` dans le tableau du jour | SESSION |
| L30-1 | 2026-11-28 : l'utilisateur a lancé l'Auto Journey puis s'est absenté ; la principale a posé la question fin/mode AVANT tout lancement et n'a rien lancé : 45 min perdues | au lancement, NE RIEN ATTENDRE : défaut autonome, fin = lancement + 4 h (consigne de l'utilisateur), écrit dans `Docs\SessionEnd.txt` ; 0a + veilleur lancés AVANT l'`AskUserQuestion` fin/mode, qui n'est qu'une confirmation ; sans réponse la séance continue (sync, ETAPE0, agents) ; rappel au point 0 du hook `.claude\hooks\auto_journey_reminder.ps1` | SESSION |

## L27 : séance du 2026-11-24 (autonome 10:38 -> 14:00)

| ID | Constat (preuve, 2026-11-24) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L27-2 | integ-41 gelé sur aa1bbfe (bouchon rouge de G4, commité par CELEBORN-1124g après son lancement) | gel seulement sur une branche sans agent actif (L9-6) ; `integrate.ps1` refuse un vert dont le tip est « test seul » / bouchon | OUTIL + PRINCIPALE |
| L27-3 | 8 agents C++ NON COMPILÉS (build en file derrière les intégrations, 5-12 min) | un agent C++ ne lance plus de build, la passe d'intégration suivante (ou la principale dès le commit, L25-5) compile son lot | ÉNONCÉ + PRINCIPALE |
| L27-4 | erreurs vues seulement à l'intégration : D894 (helpers locaux, membre privé, integ-66), G4 (TypeName, build FAIL 11:56), F3 (global AS mutable, integ-68 ; énoncé « ne charge pas le jeu ») | jamais « ne charge pas le jeu » dans un énoncé ; .as = « scripts compiled » exigé au rapport (L22-1), build d'abord si binaire périmé ; récidive L20-2 / L24-3 | ÉNONCÉ + AGENT |
| L27-5 | docs non commitées des agents dans la copie principale ont bloqué 2 avances rapides ; tout commit de docs après la sync de fin remet les 8 worktrees à 1 commit de retard (Close FAIL 13:4x) | `commit_docs.ps1` avant chaque `integrate.ps1` ; à la clôture : docs finales, un commit, sync, Close | PRINCIPALE |
| L27-6 | PREP-1124b : F2 déjà sur branche, F9 déjà dans main, ligne 34 périmée | le préparateur vérifie aussi les branches de travail (`git branch --contains`, Grep des tips) | ÉTAPE 0 + PRÉPARATEUR |
| L27-7 | net rouge « valeurs vides » sous charge (lancement 323 s, éditeurs ProjectShiva), rejeu PASS 7 min (QC-NET-integ69.txt) | au lancement, `cl.exe` / éditeur d'un autre projet = ligne Retours demandant la pause (L12-1b) | PRINCIPALE |
| L27-8 | 3 lancements d'agents refusés « no verdict » par le classifieur (même message qu'un Bash) | les appels Agent partent seuls ou seulement avec d'autres Agent | PRINCIPALE |
| L27-9 | gate Essay FAIL sur des fiches citant encore leurs branches après intégration | le commit de fusion passe les fiches intégrées à `branches: main` (complète L12-6) | PRINCIPALE + AGENT |
| L27-11 | socle sans C++ épuisé en fin de matinée, 2e vague sur des outils (F6-F10), C++ du socle (Rage étape 3, G6/G7/G9) plafonné | l'étape 0 répartit d'emblée les lots C++ du socle sur les 2 places C++ pour toute la séance, outils pour les creux | ÉTAPE 0 |

## L28 : séance du 2026-11-24 soir (autonome 19:13 -> 23:05)

| ID | Constat (preuve, 2026-11-24 soir) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L28-2 | C++ écrit sans build = un tour perdu par erreur : membre privé Elrond e5d68be ; rouge b465fd7 sans son parent fad4af7 (integ-73 perdu 14 min) ; verts en conflit integ-72 (3 passes) | `integrate.ps1 -DryRun` (`git merge-tree`, 15068f2, dans main) obligatoire avant chaque passe, un FAIL bloque la passe ; grille de commandes en Angelscript (demande de l'utilisateur, ligne de file 2f29072) | OUTIL + PRINCIPALE |
| L28-5 | « premier Edit avant le 8e appel » rarement tenu (11e, 19e) | chaque relance part du « Reste » du rapport précédent avec fichier:ligne (a marché : ELROND-1124sb, CELEBORN-1124sd) | ÉNONCÉ |
| L28-9 | plafond d'essais dépassé : 8 fiches [À ESSAYER] pour 6 (Q11) | l'agent de docs de clôture trie et ne laisse que les 6 plus utiles | AGENT DOCS |

## L29 : séance du 2026-11-25 après-midi (autonome 15:04 -> 18:10)

| ID | Constat (preuve, 2026-11-25 après-midi) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L29-7 | « premier Edit avant le 8e appel » non tenu (9e, 15e, 19e) ; récidive L20-8 / L28-5 | l'énoncé donne le fichier:ligne du premier Edit (ou un TODO pré-écrit par le préparateur) | ÉNONCÉ + PRÉPARATEUR |

À garder (a marché le 2026-11-25 après-midi) : 3 passes `integrate.ps1` vertes du premier coup grâce à `-DryRun` ; recette jouée depuis le worktree d'intégration compilé (Haldir) ; préparateur à vagues (PREP v2/v3).

## L31 : séance du 2026-11-28 (autonome 10:06 -> clôture anticipée 12:30, fin prévue 18:00)

| ID | Constat (preuve, 2026-11-28) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L31-1 | doublon A10 Lices : GALADRIEL-1128d (HOLLicesRules.as, 2470/2470 vu) et GLORFINDEL-1128e (HOLTiltyardRules.as, 580c0de / fc48324) ont fait la même ligne « étape 6 » ; revert par GLORFINDEL-1128f (5a949d5, 6f67643), 2 agents et ~45 min perdus | une tâche « étape 6 » (file vide) écrit SA ligne dans `Docs\Domaines_pris.md` AVANT de coder, et `launch_agent.ps1` refuse (FAIL, pas WARN) l'énoncé si la ligne choisie est déjà dans ce fichier ; à rendre obligatoire dans `brief_commun.md` et `launch_agent.ps1` (ARWEN-1128f et GLORFINDEL-1128f l'ont fait à la main : a marché) | OUTIL + ÉNONCÉ |
| L31-2 | budget de la principale épuisé à 12:00 (247,9k relevé à 11:58, 110k déjà à 10:27) : un relancement par agent = trop de tours (50 agents, 6 intégrations) | relances GROUPÉES aux ticks du veilleur, énoncés de 8 lignes, agents plus longs dès le départ (45 min, 2 tâches) ; clôture déléguée à un agent dès 200k ; la principale ne lit que `AFTER_COMMIT` | PRINCIPALE + ÉNONCÉ |
| L31-3 | `quick_check -Parts tests` en échec de lancement `0xC0000142` (exit -1073741502, tests 0/0, aucune ligne rouge) sous charge (FARAMIR-1128b) ; AFTER-Faramir-1128.txt FAIL 0/0 ; relancé seul après `stray_processes` : 2457/2457 | `after_commit.ps1` : un `0xC0000142` / tests 0/0 sans rouge se relance UNE fois, seul, avant de conclure FAIL ; la principale ne lance pas deux éditeurs à la fois | OUTIL |
| L31-4 | agents au-delà de 45 appels (jusqu'à 103, relevé de la principale ; FARAMIR-1128e 46, FARAMIR-1128f 45) malgré L1-1 / L9-2 | arrêt à 45 appels vus : l'énoncé donne le fichier:ligne du premier Edit (L29-7) et une 2e tâche seulement si le « Reste » du rapport précédent l'impose ; les lots C++ (build + tests) comptent double | ÉNONCÉ |
| L31-5 | conflit `BuildingTypes.uasset` à CHAQUE fusion de données (integ-118, integ-120 : « kept ours, regenerated from the merged CSV ») ; `integrate.ps1` s'arrête (code 2) sur un .uasset en conflit | `integrate.ps1` : sur un seul conflit .uasset de table, garder « ours », lancer la regen des tables APRÈS le build, relancer les tests (ee77fd6 le fait pour le build, pas pour le conflit) ; jusque-là, la résolution est un geste de l'intégrateur nommé | OUTIL |

À garder (a marché le 2026-11-28) : 6 intégrations vertes du jour (integ-115 à integ-120, tests 2463 -> 2486) par un seul agent nommé (Haldir) ; run instrumenté d'abord pour le spin du Paysan (GLORFINDEL-1128a : la cause lue au journal avant tout correctif) ; `after_commit.ps1` lancé par l'agent ; `essay_command.ps1` pour toutes les commandes d'essai ; question fin/mode non bloquante (L30-1).

## L32 : séance du 2026-11-28 (séance 13:29), statut : proposée

| ID | Constat (preuve, 2026-11-28) | Règle / contrôle à mettre en place | Où |
|---|---|---|---|
| L32-1 | budget de la principale : 82,8k (13:45) -> 181,2k (14:53), ≈ 87k/h, à cause des relances une par une | la principale relance UNIQUEMENT aux passages du veilleur (:07/:37), en un seul lot ; une fin d'agent hors passage = rien d'autre qu'un message d'une ligne ; piste outil : `session_gate -Phase Launch` refuse un lancement isolé hors fenêtre de passage (ligne [ ] dans `Auto_Journey_File.md`, section Outils) | PRINCIPALE + OUTIL |
| L32-2 | les diagnostics clang de l'IDE (erreurs fantômes d'includes Unreal injectées à chaque .cpp touché par un agent) coûtent du contexte à la principale | les couper pendant une Auto_Journey (réglage VS Code / clangd à trouver : ligne [ ] Outils) | PRINCIPALE + OUTIL |
| L32-3 | `stray_processes -Stop` lancé pendant qu'un `after_commit` tourne (vu 2 fois le 2026-11-28 : HALDIR-1329a, ARWEN-1329b) : vert non obtenu, relance par la principale | interdit de lancer `stray_processes -Stop` pendant un `after_commit` ; `stray_processes` épargne `after_commit` / `build.ps1` (ligne [ ] Outils) | OUTIL |
| L32-4 | un `gate_test` crée un worktree temporaire (HALDIR_gw123 a dépassé le plafond 8 : FAIL L28-8 du gate Launch et 3 FAIL du gate_test integ-123) | un `gate_test` ne crée pas de worktree temporaire (ligne [ ] Outils) | OUTIL |
| L32-5 | branche liée à une fiche Q encore sans réponse et marquée « B = ne pas fusionner » fusionnée dans main (Prêcheur voie Foi, FARAMIR-1329b, fusionné par HALDIR-1329b sans réponse) | une telle branche n'entre pas dans main ; `integrate.ps1` ou le brief de l'intégrateur lit les Q ouvertes (ligne [ ] Outils) | OUTIL + ÉNONCÉ |
