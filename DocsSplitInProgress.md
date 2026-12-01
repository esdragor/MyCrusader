# Découpage des docs (idée de l'utilisateur, 2026-12-01)

But : une règle est écrite dans un seul document ; les autres n'ont qu'un lien (GDD -> Templiers -> Frère convers).

- FAIT, DANS main a7f1a97 : pilote `Docs/GDD/Factions/Templiers.md` et `Templiers/FrereConvers.md` (3aeaaf4 test rouge, aac1ae3). Seules les lignes 312 et 1102, répétitions de la règle, sont devenues des liens. `make_value_sheet.py` lit aussi `Docs/GDD/**/*.md`. `value_sheet_test.py` 30/31 : `test_the_registry_of_the_day_passes` échoue comme avant (29/30), à cause de 5 orphelins du registre, NON corrigés ici : `Script/AI/HOLAIChapel.as`, `Script/Economy/HOLMarketRules.as`, `Script/Net/HOLRpcPlayer.as`, `Source/HeroesOfLiberty/Simulation/HOLCrusadeSubsystem.cpp` et `.h`.
- RÉPONSE de l'utilisateur (2026-12-01) : « oui / A ». Oui : fusionner le pilote et découper le reste du GDD de la même façon. A : chaque sujet garde ses règles, son avancement et ses tâches dans son document ; des scripts génèrent la file et `EtapeDefini.md`, et trouvent le prochain numéro de décision. À adapter APRÈS le découpage du GDD : la règle d'`EtapeDefini.md` dans `CLAUDE.md`, les consignes sur les journaux, les outils de l'Auto_Journey. Le plan de A est montré à l'utilisateur avant toute modification de `CLAUDE.md` ou des outils.
- FAIT, DANS main a7f1a97 (2026-12-01, avance rapide locale, rien poussé ; contenu 479819a ; sur a7f1a97 : build PASS, tests 2613/2613, `session_gate -Phase Merge` sans FAIL) : les 5 autres factions (`Factions/`), les systèmes § 5 à 12 et 14 à 16 (`Systemes/`), § 21 et 22 tels quels (`Historique/`) ; `GDD.md` 1 025 -> 22 Ko. Lignes non vides conservées mot pour mot, sauf le paragraphe de présentation (remplacé) et 2 liens relatifs (adaptés) ; 44 liens .md, 0 cassé ; `make_value_sheet.py --check` identique ; `value_sheet_test.py` 30/31 (même échec qu'avant). Compteur contrôlé : D966 est le dernier numéro utilisé, aucune branche locale au-delà de D967 ; il reste dans `GDD.md` jusqu'au script.
- À VALIDER par l'utilisateur : le plan de A ci-dessous. Rien n'est commencé, ni `CLAUDE.md` ni aucun outil n'est modifié.

## Plan de A (2026-12-01, proposé, à valider)

Forme : chaque document de sujet a `## Règles`, `## Avancement`, `## Tâches`. `Auto_Journey_File.md` et `EtapeDefini.md` deviennent des fichiers générés, jamais édités à la main. Avancement et tâches s'écrivent dans la copie principale avec `edit_line.ps1`, jamais dans une branche : pas de conflit de fusion. Les sujets hors GDD (outils, réseau, lanceur, audio...) ont leur document dans `Docs/Sujets/`.

1. **Outils, sur une branche, test rouge d'abord.** `next_decision.ps1` : plus grand numéro D lu dans `GDD.md` et `Docs/GDD` de main et des branches des worktrees, + 1, sans lire les lignes « Prochain numéro » (celle de l'historique dit encore D214) ; puis le compteur quitte `GDD.md`. `make_tracking.ps1` : génère la file et `EtapeDefini.md`, et `-Check` échoue si l'un d'eux a été modifié à la main. Chaque tâche porte sujet, priorité, worktree et étiquette. La file garde le format de ligne `- [ ] (... sans C++ ...)`, que lit `session_gate.ps1:250-253`.
2. **Outils existants.**
   - `commit_docs.ps1:25-31` : ni `GDD.md` ni `Docs/GDD` n'y sont acceptés ; y ajouter les documents de sujet et lancer la génération avant le commit.
   - `session_gate.ps1` : ajouter les documents de sujet aux listes de docs (282 : accepte `GDD.md`, pas `Docs/GDD` ; 342 : aucun des deux) ; adapter 246-247 (journaux non suivis), 331-337 (ligne d'agent) et 469-520 (« pas dans main »).
   - `edit_line.ps1` et `launch_agent.ps1:96` : viser le document de sujet.
   - `make_value_sheet.py:224` (`gdd_gaps`) : ne lire que `## Règles`, sinon une tâche « à régler en test » changerait la fiche de valeurs.
   - Tests : `commit_docs_test`, `gate_test`, `edit_line_test`, `launch_agent_test`, `value_sheet_test` ; relire `merge_union_test` (`*InProgress.md merge=union` de `.gitattributes`).
3. **Consignes, en même temps que la migration.**
   - `CLAUDE.md` : lignes 7 et 14, et la règle d'`EtapeDefini.md` (18-27), remplacée par « mettre à jour le document du sujet, puis lancer la génération ».
   - `Auto_Journey.md` : 3, 12, 28, 38-39, 47, 51, 56, 88, 97-101, 117, 136-138, 146, 161, 165, 168. `Auto_Journey_Resume.md` : 19. `Auto_Journey_Checklist.md` : relire les lignes qui citent la file, `EtapeDefini.md`, le GDD ou les journaux (dont 56 et 71).
   - `agent_rules.md` : 15 (interdit `GDD.md` mais pas encore `Docs/GDD`), 16, 44. `brief_commun.md` : 7, 24 et les autres lignes sur les journaux.
4. **Migration par script, en pause de séance.** Archiver tels quels `EtapeDefini.md` (596 Ko, dont 387 Ko avant le premier titre `##`), la file et les 54 journaux (4,8 Mo), puis ne reprendre que l'état ouvert. Pour les 168 lignes ouvertes de la file, une recherche simple du sujet dans la première étiquette n'en classe que 24 : écrire une table de correspondance, la relire, et mettre le reste dans « À classer ». Vérifier que chaque ligne ouverte se retrouve exactement une fois.
5. **Ordre.** Pilote sur Templiers (étapes 1 à 4 pour ce sujet, le reste de la file gardé tel quel) -> validation de l'utilisateur -> autres sujets. Même contrôle avant chaque fusion : build, tests, gate.

Questions : (1) plan et ordre validés, pilote Templiers d'abord ? (2) `Docs/Sujets/` pour les sujets hors GDD ?
