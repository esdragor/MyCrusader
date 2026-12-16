# [LANCÉ 2026-12-15, PASS, GESTE RÉEL] E-stealth_two_clients : sur un serveur dédié, Alice ne reçoit PAS l'unité de Bob cachée dans un bosquet ; après SON vrai clic droit (Paysan à 600 cm) elle la reçoit, après un 2e clic droit (1000 cm) elle disparaît

STATUT : VU À L'ÉCRAN   (ARWEN-0950, 2026-12-15 09:46 et 09:54 : stealth_two_clients_run.ps1 geste réel PASS 9/9 deux fois ; témoin -Witness 09:50 : b1-absent-before et b1-absent-after FAIL comme attendu ; PNG st2_alice_near / st2_alice_far OUVERTS et vus : B1 visible après le clic, disparu après le retour ; verdict = listes NetSample ; avant : ARWEN-1400 geste interne 2026-12-13)
GESTE: réel   (Alice sélectionne son Paysan A0 puis fait 2 vrais clics droits hol.Select.RightClickGround ; le serveur ne place que A0, B1, B2 ; -Internal garde le geste interne de ARWEN-1400)
SON: sans objet
branches: furtif-vue-1530   (ae21fd437 geste réel + 4b5cdc18c .look ; le filtre lui-même est dans main : rouge dabf72c51, correctif b1e4326b, test C++ 36544b0c)

## Ce que l'essai prouve (reste de la ligne `prio:129 wt:Arwen` de `Auto_Journey_File.md` : « reste : essai à geste réel deux clients »)
Le filtre est livré dans le code : `UHOLUnitReplicationSubsystem` -> `GetCampsSeeingUnit` -> `MaskCamps` -> `UHOLStealthRuleFilter` (`Script\Fog\HOLStealthFilter.as`, règle `HOLStealth::IsVisibleToCamp`, `Script\Fog\HOLStealthRules.as`). Il n'a été vu qu'en test unitaire script (`HOLStealthFilter_Test.as`, `MaskCamps` appelé à la main) et en solo (`stealth_zones`, id 11, ligne `StealthOwn`). JAMAIS vu sur un VRAI client distant : la chaîne serveur -> masque de camps -> paquet -> réception du client n'a pas été regardée de bout en bout. L'effet à voir : la liste des unités reçues par Alice.

## Montage (à écrire, modèle `Tools\Scenarios\tier_grid_client_run.ps1` : serveur dédié + 2 clients assis, journaux comparés)
- Serveur dédié, carte `/Game/Maps/Forest.Forest` en taille Small (les zones n'existent que sur les cartes `Forest*`, `ZonesForMap`), config à deux humains : slot 0 `Alice`, slot 1 `Bob`, `startingPeasants` 5, brouillard `Normal` ; une config JSON dans `$env:TEMP` comme `tier_grid.json` ; port libre (ex. 7993) pour ne pas heurter `tier_grid_client_run.ps1` (7994).
- Deux clients cachés (`-RenderOffScreen -nosound -unattended`, `Start-Process -WindowStyle Hidden`, règle 0 d'`agent_rules.md`) : une séquence par client (`.seq`), `waitplayers 2`, `hol.Net.Sample 1` (une ligne `NetSample client ... <id>:<x>,<y>` liste TOUTES les unités reçues ; sans cela un id sur N) ; le serveur écrit `NetSample server` avec le même réglage.
- Zone 0 de `Forest_Small` : centre (6600, 7700), demi-côté 2640, soit X 3960 à 9240 et Y 5060 à 10340 (lue au journal par ARWEN-1122e). Distance de dévoilement `hol.Stealth.RevealDistance` = 800 cm (défaut, D824 Q1 = A).
- Les positions de départ des camps ne sont PAS connues ici (la zone suit le centre des départs, `CenterOfCamps`) : lire d'abord le journal serveur `StealthGrove trees N` et refaire la mesure des bornes de la zone avant de fixer les coordonnées ci-dessous.

## Les 4 temps, chacun avec sa ligne attendue
1. Bob (camp 1) a une unité B1 posée DANS la zone 0, p. ex. (6600, 7700) ; Alice (camp 0) a ses unités loin, hors zone et à plus de 800 cm. Attendu : l'id de B1 est dans `NetSample server` (le serveur la simule) et ABSENT de `NetSample client` d'Alice ; présent dans celui de Bob (un allié voit toujours son camp). Si B1 est chez Alice : filtre non branché sur ce chemin = BUG, noter le journal.
2. Témoin hors zone : une unité B2 de Bob à découvert, en vue d'Alice (même case de brouillard que ses unités). Attendu : B2 présente chez Alice. Sans ce témoin, un client qui ne reçoit rien du tout passerait pour un succès (garde-fou contre le faux vert).
3. Une unité A1 d'Alice avance (geste réel : clic droit sur le sol) jusqu'à moins de 800 cm de B1, sans entrer dans la zone. Attendu : l'id de B1 apparaît dans `NetSample client` d'Alice dans les secondes qui suivent (le camp est un camp « proche »).
4. A1 repart à plus de 800 cm : B1 DISPARAÎT de nouveau de la liste d'Alice (ni fantôme figé, ni unité qui reste affichée). C'est le cas le plus à risque : une unité déjà reçue puis masquée. Si elle reste à l'écran, c'est un bug de retrait côté réception (`HOLUnitReceptionSubsystem.cpp`), à ouvrir en test script d'abord.
Variante, si le temps le permet : A1 ENTRE dans la zone (distance nulle) : B1 visible ; puis le même cycle avec la case de brouillard non explorée (la zone masque-t-elle plus que le brouillard seul ? voir `Q-escorte-camouflage-1352` : le combat n'utilise pas encore `GetCampsSeeingUnit`).

## Verdict mécanique (comme `tier_grid_client_run.ps1` : lignes `CHECK <nom> : ok|FAIL <pourquoi>`, code 0 / 1)
`b1-absent-before` (temps 1), `b2-present` (2), `b1-present-near` (3), `b1-absent-after` (4), `log-missing-<server|alice|bob>`. Un rouge témoin à prévoir : poser `hol.Stealth.RevealDistance 0` ou vider les zones côté serveur doit faire échouer `b1-absent-before`, pour prouver que le vert vient bien du filtre.

## Coût et risques
- 3 processus éditeur (1 serveur + 2 clients), ~3 à 5 minutes, un seul appel, arrêt propre par `stray_processes.ps1 -Root <worktree> -Stop`. Pas de C++ : tout en script PowerShell + `.seq`, sauf si `hol.Units.Spawn` n'est pas joignable sur le serveur dédié (alors liaison console serveur = lot C++ de la séance, à signaler, pas à compiler dans l'agent).
- Le build du lot doit contenir `essais-1520` (le test `session_gate.ps1 -Phase Essay -Root <worktree> -Essay stealth_two_clients` doit afficher PASS).

NON VÉRIFIÉ : tout. Le scénario n'existe pas encore ; aucune commande ci-dessous n'a été exécutée ; la possibilité de poser des unités de Bob par `hol.Units.Spawn` sur le serveur dédié, le nom exact du fichier de carte pour le serveur (`Forest_Small.umap` existe en `Content\Maps`, mais `stealth_zones.json` donne `/Game/Maps/Forest.Forest` + `mapSize: Small`), le format de la ligne `NetSample client` avec `hol.Net.Sample 1` et le retrait d'une unité masquée côté client n'ont pas été regardés dans le code de réception ; aucun PNG (un essai de liste d'ids n'en a pas besoin ; un PNG de la vue d'Alice sur la zone vide serait un plus).

Commande complète (à écrire par la tâche d'implémentation, aucune n'est encore copiable) :
`powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\stealth_two_clients_run.ps1 -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`   (fichier À CRÉER)
Durée : environ 4 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
