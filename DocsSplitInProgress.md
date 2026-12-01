# Découpage des docs (idée de l'utilisateur, 2026-12-01)

But : une règle est écrite dans un seul document ; les autres n'ont qu'un lien (GDD -> Templiers -> Frère convers).

- FAIT, sur la branche `gdd-split-templiers` (worktree Haldir, 3aeaaf4 test rouge, aac1ae3), HORS main : pilote `Docs/GDD/Factions/Templiers.md` et `Templiers/FrereConvers.md`. Aucune ligne perdue (seules les lignes 312 et 1102, répétitions de la règle, sont devenues des liens). `make_value_sheet.py` lit aussi `Docs/GDD/**/*.md` : sortie de `--check` identique avant / après. `value_sheet_test.py` 30/31 : l'échec `test_the_registry_of_the_day_passes` (5 orphelins du registre, dont `HOLAIChapel.as`) existait avant (29/30).
- À VALIDER par l'utilisateur : la forme du pilote, puis la suite et la règle sur `EtapeDefini.md` / la file (demande un changement de `CLAUDE.md`).
- PROPOSÉ, pas commencé : les 5 autres factions ; les systèmes (§ 5 à 16) ; le journal des décisions (435 Ko) et la reprise de la review (284 Ko) déplacés tels quels en archive consultable, par script ; numéro de décision suivant trouvé par script au lieu d'un compteur dans `GDD.md`.
