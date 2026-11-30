# [À RÉPONDRE] Q-0a-proc-0932 : doutes du nettoyage 0a de la procédure et de la check-list (2026-11-29 09:3x)

Contexte : le nettoyage 0a n'a retiré que 4 redites prouvées d'`Auto_Journey.md` (archive : `Docs\Archive\Auto_Journey_Procedure_Checklist_nettoyage_2026-11-29.md`). Les points ci-dessous restent en place faute de preuve ; rien n'est tranché, valeur par défaut = la ligne reste.

| # | Point douteux | Option A (défaut : on garde) | Option B | Recommandation |
|---|---|---|---|---|
| 1 | Check-list, paragraphes « Nettoyage du 2026-11-12 ... 2026-11-28 » (lignes ~18-52, ~14 Ko) : historique déjà archivé, mais L1-12 (b) et L12-1 y renvoient et ils prouvent que les ID retirés restent en vigueur au bilan | garder | les condenser en un seul renvoi + mettre à jour L1-12 (b) / L12-1 | A tant qu'un agent de docs n'a pas fait le renvoi unique |
| 2 | Lignes « premier Edit avant le 8e appel » : L20-8, L28-5, L29-7 (et L31-4 pour le fichier:ligne) disent la même chose, sans contrôle du gate ; le bilan exige une ligne par ID | garder les 4 | fusionner en une ligne L29-7 et noter les 3 autres comme fusionnées | A (le bilan compte par ID) |
| 3 | L25-6 (fin et mode demandés au lancement) assouplie par L30-1 (défaut autonome, ne rien attendre) ; L21-1 / L23-1 renvoient encore à L25-6 ; la règle 14 et l'étape 0a de la procédure répètent « séance interactive ... L21-1, L23-1 » | garder | fusionner L25-6 dans L30-1 | A |
| 4 | L14-5 : `session_gate.ps1` ligne 611 fait un WARN sur les essais `GESTE: interne`, mais la ligne demande aussi un lot « gestes réels » (travail, pas règle) dont l'état est inconnu | garder | retirer la ligne comme contrôle du gate | A |
| 5 | L15-8 : `brief_commun.md` point 8 reprend l'OBJET du `.look`, mais le contrôle des assets hors git dans `preflight.ps1` n'existe pas (grep `assets:` vide) | garder | retirer | A |
| 6 | L15-9 / L15-7 / L27-3 / L31-4 : un morceau est dans `brief_commun.md` (UN test rouge, tâche déjà faite dite au 1er appel, pas de build dans l'agent, 45 appels vus), le reste est un comportement de la principale ou de l'énoncé (plan > 25 appels coupé, lots C++ comptés double) | garder | scinder chaque ligne | A |
| 7 | Procédure, ligne 172 (point 8 de « Au démarrage ») : relevé « version launcher » (L27-12) ; le gate Close fait seulement un PASS/WARN sur la ligne « version launcher » du bilan et imprime `latest.txt` / `published.txt`, pas le calcul « dernier commit de main avant la date UTC » ni le verdict oui/non | garder | ramener à un renvoi au gate | A |
| 8 | Procédure : le cadence du veilleur (30 min autonome / 5 min interactif) est écrite 3 fois (sections « Le veilleur » deux paragraphes, « Mode interactif ») et « pas de minuteur par agent » 3 fois : redite interne, pas une règle d'un autre fichier | garder | condenser | A |
| 9 | Procédure, « Qualité des essais » règles 1, 3, 4, 6, 7, 9, 13-15 : recoupent `agent_rules.md` règle 18 (qui cite d'ailleurs les règles 13-15 de la procédure comme source) | garder (source numérotée citée ailleurs) | remplacer par des renvois | A |
| 10 | `Auto_Journey_Resume.md` : aucune redite à retirer (c'est un résumé voulu) ; il ne reprend pas encore L32-3 à L32-5 | rien | y ajouter L32-3 à L32-5 | hors périmètre 0a |

Fichier : `C:\Users\baudo\Documents\MyCrusader\Docs\Rapports\0a-PROC-0932.md`.

Reponse: Tout garder et archiver (2026-11-30 ; D954). Les lignes douteuses restent en place ; fiche archivée dans Docs\Archive\Retours_2026-11-30\.
