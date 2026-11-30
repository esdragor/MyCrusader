# REPONSES-1200 (2026-11-30, enregistrement des réponses de l'utilisateur, clôture de l'Auto_Journey du jour)

Copie principale, docs seulement : aucun code, aucune donnée, aucun build, aucune fusion, aucun processus arrêté. Décisions D940 à D954 de `GDD.md` (prochain numéro : D955). Vérifié sur main au 2026-11-30 (HEAD b234fac + docs).

| # | Fiche | Réponse | Décision | État dans main / tâche de File |
|---|---|---|---|---|
| 1 | wall-smooth-default | A | D940 | PAS dans main (`HOLWallDiagonalRules.as:5` = 0) : tâche `[ ]` (intégrer `wall-smooth-default-1435d`) ; arrêt du Paysan #14 sans cause prouvée |
| 2 | voies-effets-valeurs-1329c | B | D941 | aucune règle d'effet dans main : tâche `[ ]` (l'agent propose la liste complète) |
| 3 | aube-valeurs-1329d | A | D942 | cvars encore -1 / 0 / 0 : tâche `[ ]` sans C++ |
| 4 | voies-chapelle-0953b | Q1 A, Q2 A | D943 | déjà dans main (`FieldChapelOption = 1`, noms en / ja dans `Game.po`) ; LOCTEXT de `HOLGameNames.cpp` = lot C++ existant |
| 5 | aube-batiments-valeurs-1435d | Q1 A, Q2 B | D944 | Q1 déjà dans main (ligne `FieldChapel`) ; Q2 Bastion : tâche `[ ]` C++ |
| 6 | aube-renforts-valeurs-0932e | Q1 A, Q2 A | D945 | déjà dans main (4, 60 Honneur, 120 s, Honneur perdu) derrière `hol.Dawn.Reinforcements` 0 ; pas de tâche neuve |
| 7 | aube-ia-defi-1435a | A | D946 | déjà dans main (`MinEnemies = 2`, rayon 8 m) |
| 8 | preacher-voie-foi-1329b | A | D947 | déjà dans main (`HOLSpecUnlock`, `HOLCommandGridFace.as:99`) |
| 9 | crusade-bouton-grille | « dans le forum » | D948 | aucun bouton sur la grille dans main : tâche `[ ]` C++ ; Forum = `MainCentre` (nom affiché « Centre principal ») ; cases libres probables 2 à 4 (non prouvé par faction) |
| 10 | necrotower-0953c | C | D949 | aucune ligne Nécropole ; `raise-0953` à reprendre : tâche `[ ]` ; nouvelle fiche `Retours\Q-necropole-valeurs-1200.md` |
| 11 | curses-1435b | Q1 A, Q2 B | D950 | Q1 déjà dans main ; Q2 : main lance sans visée (`ServerCastUnitAbility` ignore le Point) : tâche `[ ]` C++, `legions_necro_curse` à adapter |
| 12 | curses-0932f | A | D951 | affaiblissement déjà dans main (f7e9828) ; manquent ralentissement, `RaiseTimeMs`, Tour recherchable : tâche `[ ]` |
| 13 | altar-cadavres-0932e | A | D952 | déjà dans main (`CorpseHoldExtraOf`, Autels par siège, +50 %) |
| 14 | gate-refund-arrondi | A | D953 | déjà dans main (`GateRefundOf` par pièce, b87e7a3) |
| 15 | 15 fiches de doutes 0a | tout garder et archiver | D954 | 15 fiches déplacées par `git mv` dans `Docs\Archive\Retours_2026-11-30\` (aucun script de `Tools\` ne lit leur chemin) ; consigne ajoutée à l'étape 0a de `Auto_Journey.md` |

Autres : bilan du 2026-11-30 de `Auto_Journey_Jour.md` : mesure de clôture 201,1k (vers 12:00) et ligne « Réponses enregistrées » ; `Docs\Priorite_Socle_Factions_2026-11-16.md`, `EtapeDefini.md`, `Auto_Journey_Retours.md` mis à jour ; `Placeholders.txt` non touché (aucune ligne ne change ; la Nécropole ajoutera la sienne à sa création).

Doutes : (1) le mot « Forum » n'est affiché dans aucun nom de bâtiment du jeu (« Centre principal » / « Main Center ») : l'interprétation « grille du centre principal » reste à confirmer en jeu ; (2) D338 (Nécropole au palier 1) et D682 (Nécropole parmi les choix exclusifs) divergent : posé en Q2 de la nouvelle fiche ; (3) D950 : le cas d'un point visé hors de portée n'est pas dit ; (4) les 14 fiches de jeu répondues restent dans `Retours\` avec `Reponse:` et le titre `[RÉPONDU 2026-11-30]` (à archiver au prochain 0a, comme le dit `Retours\LISEZ-MOI.md`).
