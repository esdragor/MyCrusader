# Archive du nettoyage 0a-JOUR-1925 (2026-12-18 19:3x)

Passages copies TELS QUELS de Auto_Journey_Jour.md (J1 a J4) et Auto_Journey_Retours.md (R1 a R5) ; rien n'est supprime (D954). Copies completes avant : Auto_Journey_Jour_avant_1925_2026-12-18.md et Auto_Journey_Retours_avant_1925_2026-12-18.md.

## J1 : Auto_Journey_Jour.md, section Syntheses d'integration (10 lignes)

integ-187 : FARAMIR-1246, SAURON-1246, SAURON-1218, FARAMIR-1218 -> ba4f270, tests 2807/2807
integ-188 : SAURON-1135, CELEBORN-1135, GALADRIEL-1135, ELROND-1135, ELROND-1103, GALADRIEL-1103, ELROND-1030, GALADRIEL-1030, CELEBORN-1030, FARAMIR-1030, SAURON-1030, GALADRIEL-1707, CELEBORN-1544, GALADRIEL-1541, CELEBORN-1448, GALADRIEL-1448, FARAMIR-1418, FARAMIR-1345, GALADRIEL-1345, GALADRIEL-1317, CELEBORN-1317, ELROND-1246, CELEBORN-1218, GALADRIEL-1145, GALADRIEL-1115, CELEBORN-1115, GALADRIEL-1044, GALADRIEL-1007, GALADRIEL-0943, GALADRIEL-0918 -> 2a86d95, tests 2822/2822
integ-190 : INTEG-1517, CELEBORN-1421, ELROND-1329, CELEBORN-1329, FARAMIR-1329, GALADRIEL-1329, GLORFINDEL-1329, ARWEN-1329, CELEBORN-1315, ELROND-1304, CELEBORN-1304, CELEBORN-1213 -> 6ef53ad, tests 2843/2843
integ-191 : ELROND-1543, GLORFINDEL-1447, ELROND-1447, FARAMIR-1447, SAURON-1329 -> 9724992, tests 2852/2852
integ-198 : ARWEN-1428, GALADRIEL-1357, ELROND-1357, GALADRIEL-1245, GALADRIEL-1145, GALADRIEL-0950 -> 2e43a5e, tests 2921/2921
integ-202 : INTEG-SPECTRE-1155, ELROND-1125, GLORFINDEL-1605, GLORFINDEL-1600, GLORFINDEL-1530 -> c734764, tests 2937/2937
integ-204 : CELEBORN-1056, MAIN-SESSION, CHECK2-CELEBORN-1200, CHECK-CELEBORN-1200, CELEBORN-1200 -> 93c8449, tests 2944/2944
integ-205 : FARAMIR-1710, FARAMIR-1400, CHECK-FARAMIR-1245, FARAMIR-1245 -> 948ac89, tests 2956/2956
integ-206 : CELEBORN-1010, CELEBORN-0950 -> c4e918e, tests 2956/2956
integ-210 : GLORFINDEL-1453 -> cc98095, tests 2981/2981

## J2 : Auto_Journey_Jour.md, section Agents du 2026-12-12, puce Restes

- **Restes du 2026-12-12 (aucun CLOTURE-* ni section « Bilan du 2026-12-12 » écrits : la séance s'arrête à la ligne de 14:08)** : main = **cff8b5b7e** pour le code (integ-191, INTEG-1320 ; build PASS, 2858/2858 ; 0.4.6 publiée à 13:5x par PUBLISH-1345 ; fort-data-1700, legions-int-2206, fort-garnison / aube / nav-1700, essais-1520 et walls-1520 y sont fusionnées). Branches avec commits hors main au 2026-12-13 13:2x (`git rev-list --count main..<branche>`) : **integ-192 +34** (INTEG-1410, 9 branches, non fusionnée), cloche-1255 +5 (GLORFINDEL-1355, rouge AlarmBellButton), palier3-1255 +5 (GALADRIEL-1410), forum-fleches-1355 +3 (SAURON-1355, bug prio:1 : flèches du Forum garni), biome-recolor-1315 +3 (SAURON-1320), rempart-portee-1315 +3 (ELROND-1320), aube-lices-1410 +2 (SAURON-1410), launch-wave-1255 +2 (CELEBORN-1410), merge-integ-1255 +2 (ARWEN-1410), clic-droit-1255 +1 (FARAMIR-1320). État de la vague 2 non relevé : voir `Docs\Rapports\` et `git log integ-192`.

## J3 : Auto_Journey_Jour.md, bilan du 2026-12-13, puce Questions neuves

- **Questions neuves (autonome, défaut codé)** : `Q-art-mesh-batiments-1330` (défaut A), `Q-canon-aube-1330` (défaut A), `Q-forge-cinq-lignes-1330` (option A codée, provisoire), `Q-necro-drain-1445` (défaut B), `Q-croisade-fin-1445` (A : 600 s, 120 s, 150 XP), `Q-maconnerie-1530` (B et B), `Q-spectre-marquage-1530` (A) ; plus `Q-forum-final` (ancienne).

## J4 : Auto_Journey_Jour.md, bilan du 2026-12-13, puce Essais

- **Essais** : prêts (preflight PASS, PNG vus, RECETTE-1630) : forum_garrison, rampart_blessed, crusade_call, secondary_garrison ; pour forum_garrison et secondary_garrison, 4 formes verticales immobiles sur le toit au lieu d'une flèche en vol (à trancher : placeholder de projectile ou échelle) ; stealth_two_clients : logique seule (6/6, aucun PNG, pas de vrai clic) ; cloche : ni scénario ni fiche (prio:2 ouverte).

## R1 : Auto_Journey_Retours.md, section 1, Essais prets au 2026-12-18 (CLOTURE-1625)

**Essais prêts au 2026-12-18 (CLOTURE-1625, main a1718ebf0 ; détail et commandes : `Retours\ESSAIS-A-JOUER.md`, `Docs\Rapports\RECETTE-1500.md`, `Docs\Rapports\SCEN-1520.md`)** : `secondary_garrison` et `forum_garrison` (préflight PASS 15:07, 4 flèches vues, une par ligne ; la fiche forum reste ouverte, D1075), `patrol_gesture` (F puis clic gauche, patrouille aller-retour) et `stealth_zones` (Ctrl+A puis clic droit : l'unité devient translucide dans la zone), 3 PNG vus chacun, gate Essay PASS à relancer avant de donner. NON donnables : `crusade_outcome` et `crusade_outcome_forum` (corrigés, LOGIQUE SEULEMENT). Les 4 sont à jouer en un bloc : mots-clés Reponse: OK / BUG: / REGLAGE: sous chaque fiche `Retours\E-*.md`.

## R2 : Auto_Journey_Retours.md, section 1, bloc Essais prets CLOTURE-1705 (3 lignes)

**Essais prêts (CLOTURE-1705, 2026-12-13, main 346a37c28 ; preflight PASS et PNG vus par RECETTE-1630 sur main 22ee9cc2b, rendus cachés, jamais joués par vous ; détail : `Docs\Rapports\RECETTE-1630.md`, chaque commande est copiable, un seul essai à la fois ; remplacez `-Root` par la copie principale ou un worktree à jour une fois son build fini)** :
- Essais forum_garrison / secondary_garrison / rampart_blessed / crusade_call : 4 lignes archivées le 2026-12-18 (REPONSES-1745, réponse « Archiver les 4 » à `Retours\Q-0a-jour-1130.md`) : copie telle quelle dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-18_1810_archive.md` (R1) ; les fiches `Retours\E-*.md` restent ; commandes : `Retours\ESSAIS-A-JOUER.md`.
- `stealth_two_clients` : essai au geste réel ARWEN-0950 PASS 9/9 deux fois, File prio:129 [x] ; fiche archivée dans `Docs\Archive\Retours_2026-12-16\E-stealth_two_clients.md` (voir `Docs\Rapports\0a-RETOURSDIR-0954.md`). `cloche` : ni scénario ni fiche (prio:2 ouverte), pas d'essai.

## R3 : Auto_Journey_Retours.md, section 2, Questions neuves du 2026-12-13

- **Questions neuves du 2026-12-13 (CLOTURE-1705, autonome : valeur par défaut déjà codée, rien ne bloque)** : `Retours\Q-art-mesh-batiments-1330.md` (mesh des 6 bâtiments aux DA_Art vides, défaut A), `Retours\Q-canon-aube-1330.md` (Canon de l'Aube seule ou commun, défaut A), `Retours\Q-forge-cinq-lignes-1330.md` (Poudre raffinée sur la Forge, option A codée, provisoire), `Retours\Q-necro-drain-1445.md` (drain de vie du Nécromancien, défaut B codé), `Retours\Q-croisade-fin-1445.md` (fin de croisade : 600 s, 120 s, 150 XP codés), `Retours\Q-maconnerie-1530.md` (réparation Maçonnerie, B et B), `Retours\Q-spectre-marquage-1530.md` (marquage du Spectre, A) ; `Retours\Q-forum-final.md` reste ouverte (ci-dessus).

## R4 : Auto_Journey_Retours.md, section 2, CORRECTION ETAPE0-0945 et ligne REPONDUES 11:5x (2 lignes)

CORRECTION (ETAPE0-0945, 2026-12-15 09:4x, signalée par 0a-RETOURSDIR-0926) : la phrase « toutes les fiches Q ont reçu leur ligne Reponse: » qui suivait était FAUSSE. Restent OUVERTES 8 Q sans `Reponse:` (défauts codés, rien ne bloque) : `Q-forum-final` (réponse provisoire A) et les 7 de CLOTURE-1705 (`Q-art-mesh-batiments-1330`, `Q-canon-aube-1330`, `Q-forge-cinq-lignes-1330`, `Q-necro-drain-1445`, `Q-croisade-fin-1445`, `Q-maconnerie-1530`, `Q-spectre-marquage-1530`), plus le doute `Retours\Q-0a-retoursdir-0926.md` [A TRANCHER] : le correctif `8caeef041` (SAURON-1355, flèches d'une volée sur leurs propres couloirs, dans main) corrige le bug `BUG-forum_garrison-fleches` ; la fiche BUG, `E-forum_garrison` et la tâche `{prio:1}` restent jusqu'à votre rejeu de `forum_garrison` (réponse « corrigé » ou « encore 1 flèche » dans la fiche). Aucune ligne `Reponse:` neuve au 2026-12-15 09:4x. Les fiches Q plus anciennes ont reçu leur ligne Reponse: et sont archivées dans `Docs\Archive\Retours_*\` (dernières : `Retours_2026-12-13`) ; le récapitulatif détaillé des fiches archivées jusqu'au 2026-12-08 est copié tel quel dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-09_0917_archive.md` (R2).
RÉPONDUES le 2026-12-18 11:5x (REPONSES-1150, D1068 à D1075) : les fiches Q-canon-aube-1330, Q-forge-cinq-lignes-1330, Q-croisade-fin-1445, Q-necro-drain-1445, Q-spectre-marquage-1530, Q-maconnerie-1530, Q-art-mesh-batiments-1330 et Q-0a-retoursdir-0926 citées plus haut sont archivées dans `Docs\Archive\Retours_2026-12-18\` ; reste ouverte : Q-forum-final (réponse provisoire A).

## R5 : Auto_Journey_Retours.md, section 3, lignes main = a1718ebf0 et Nouvelle version 0.4.6 (2 lignes)

- main = **a1718ebf0** (CLOTURE-1625, 2026-12-18 ; auparavant dc13478de) ; 86 commits de main le 2026-12-18 (git log du 2026-12-18 11:0x, 0a-JOUR-1130) : toutes les branches de la ligne de CLOTURE-1343 (furtif-svpos-1134, integ-201 / spectre-1530, maconnerie-1530, comment-jouer-1200, ia-initiation-1710, necro-drain-1445) sont dans main ; dernière version publiée = 0.4.6 (`Saved\Manager\Versions\latest.txt`) ; le verdict « nouvelle version » (L27-12) est à refaire par la prochaine clôture (l'ancien, NON à cause de SvPosition, est périmé : copié dans l'archive, R1). Pas de ligne [À RÉPONDRE] version ouverte.
- Nouvelle version du jeu (L27-12) : **0.4.6 publiée le 2026-12-12 à 13:5x** (PUBLISH-1345, `Saved\Manager\Versions\latest.txt`) ; la ligne [À RÉPONDRE] de CLOTURE-1740 et ses trois lignes Reponse (APRES ESSAI du 2026-12-11, essais joués du 2026-12-12, doutes du relevé 7b) sont copiées telles quelles dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-13_1313_archive.md` (R3).
