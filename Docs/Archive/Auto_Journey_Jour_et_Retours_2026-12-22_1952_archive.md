# Archive 0a-JOUR-1952 du 2026-12-22 : Auto_Journey_Jour.md (deux puces périmées) et Auto_Journey_Retours.md (états d'en-tête du 2026-12-19 au 2026-12-22, demande CHEF-V1-1117, ligne détaillée des questions)

Copies TELLES QUELLES (rien n'est supprimé). Copies complètes avant le nettoyage : `Docs\Archive\Auto_Journey_Jour_avant_1952_2026-12-22.md` et `Docs\Archive\Auto_Journey_Retours_avant_1952_2026-12-22.md`.

## J1. Auto_Journey_Jour.md, « ## Bilan du 2026-12-07 » : puce « Essai en attente » (wall_gate_replace)

- **Essai en attente** : `wall_gate_replace` a donné REGLAGE à 15:15 (la porte ne se remplace que si on la vise au pixel ; murs limités à 8 directions) : lignes `{prio:1}` et `{prio:2 wt:Celeborn}` (REPONSES-1515, 52c81156) dans la file.

## J2. Auto_Journey_Jour.md, « ## Agents du 2026-12-21 » : puce « 0.4.8 pas publiée » (périmée : publiée le 2026-12-22 18:00, PUBLISH-048)

- **0.4.8 pas publiée** : notes fr/en/ja dans `Docs\Notes\notes-0.4.8*.txt` (japonais à relire), publication = décision et geste de l'utilisateur (`Docs\Rapports\NOTES-1045.md`).

## R1. Auto_Journey_Retours.md, ligne d'état d'en-tête du 2026-12-22 11:1x (0a-JOUR-1105)

**État au 2026-12-22 11:1x (0a-JOUR-1105, d'après REPONSES-2212 et REPONSES-1755) : version launcher publiée 0.4.7 (2026-12-19 09:00 UTC) ; 0.4.8 PAS publiée (notes fr/en/ja dans `Docs\Notes\notes-0.4.8*.txt`, japonais à relire ; publication = votre décision : `Tools\Package\publish.ps1 -Notes Docs\Notes\notes-0.4.8.txt`, commande complète `Docs\Rapports\NOTES-1045.md`) ; plus aucun essai à jouer (6 essais de la 0.4.8 tous OK) ; plus aucune fiche Q dans `Retours\` (REPONSES-2212, D1087 à D1096) ; fiches E restantes : voir `Retours\ESSAIS-A-JOUER.md` ; branche bug-sites-1620 gardée, non fusionnée (08_Carte.md). Les états du 2026-12-19 21:2x au 2026-12-21 17:0x sont copiés tels quels dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-22_1105_archive.md` (R1).**

## R2. Auto_Journey_Retours.md, mise à jour d'en-tête du 2026-12-21 18:3x (REPONSES-1755)

**Mise a jour 2026-12-21 18:3x (REPONSES-1755, apres CLOTURE-1655) : sites_gesture = OK (utilisateur 17:5x, rejoue sur le worktree Celeborn sans toucher souris ni clavier) : PAS de bug du jeu, la cause etait le clic de l utilisateur demande a tort par la fiche E ; texte d essai corrige (`Tools\Scenarios\sites_gesture.txt`, main 3095b087c) ; fiches E et BUG rangees dans `Docs\Archive\Retours_2026-12-21\` ; **plus aucun essai a jouer** ; branche bug-sites-1620 gardee, non fusionnee (08_Carte.md) ; worktree Celeborn libre.**

## R3. Auto_Journey_Retours.md, mise à jour d'en-tête du 2026-12-22 13:2x (CLOTURE-1310)

**Mise a jour 2026-12-22 13:2x (CLOTURE-1310, seance 11:04-14:00)** : [A REPONDRE] nouvelle version : OUI (0.4.7 publiee le 2026-12-19 09:00 UTC ; 481 commits dans main depuis, dont Defi du Chevalier a plusieurs Chevaliers, SuturePit recherchable, noms GarrisonLevy en/ja ; main = 3a017ac4c + docs) ; la publication (Tools\Package\publish.ps1 avec x.txt, x.en.txt, x.ja.txt) reste votre decision. A trancher : Retours\Q-nom-levee-garnison-en-ja.md (noms en/ja de la levee de la garnison). A integrer en tete de file a la prochaine integration : galadriel-55b-1240 et haldir-335c-1240 (C++, NON compiles, UN build, prendre ces tips a la place de galadriel-55-1120 et haldir-334-1120) et elrond-volcan-1240 (script seul, 3109/3109 vu). Essais : aucun donne cette seance (pas de recette) ; main non rejoue en essai.

## R4. Auto_Journey_Retours.md, section 2 : demande CHEF-V1-1117 du 2026-12-22 12:2x (éditeurs ProjectShiva, vague 2 finie à 13:10)

**Demande a l'utilisateur (CHEF-V1-1117, 2026-12-22 12:2x, L27-7)** : 4 UnrealEditor de ProjectShiva tournent (CPU 96-100 %, builds de plus de 5 min) : mettre en pause ces editeurs ProjectShiva pendant les builds / l'integration de la vague 2 si possible. Valeur par defaut sans reponse : on continue avec 2 agents C++ en meme temps au plus (aucun build dans les agents, l'integration compile le lot).

## R5. Auto_Journey_Retours.md, section 2 : ligne détaillée « Questions (2026-12-13, REPONSES-1158) »

**Questions (2026-12-13, REPONSES-1158)** : plus aucune fiche Q dans `Retours\` au 2026-12-22 11:0x : les 10 dernières (Q-abomination-eclatement-1235, Q-cimetiere-maudit-valeurs-1300, Q-grande-moisson-valeurs-V4A, Q-dernier-rempart-valeurs, Q-defi-miroir-slot-2140, Q-unites-meme-case-2037, Q-ia-enceinte, Q-rocks-regen-cartes, Q-celeborn-duel-sauts, Q-champs-rapport-obligatoires) sont RÉPONDUES le 2026-12-22 (REPONSES-2212, D1087 à D1096) et archivées dans `Docs\Archive\Retours_2026-12-22\` ; `Q-integfix-2050` (A, D1085) et `Q-d22-allie-2130` (A, D1086) sont RÉPONDUES le 2026-12-21 (REPONSES-0924) et archivées dans `Docs\Archive\Retours_2026-12-21\` ; les 4 fiches répondues par REPONSES-0933 (D1081 à D1084) sont archivées dans `Docs\Archive\Retours_2026-12-19\` ; `Retours\Q-forum-final.md` est RÉPONDUE le 2026-12-18 18:1x (« garde K », D1080, REPONSES-1815) et archivée dans `Docs\Archive\Retours_2026-12-18\` (auparavant : réponse provisoire « attendre l'essai pour comparer ; d'ici là, A », 2026-12-13). Répondues le 2026-12-13, le 2026-12-11 et avant (D1048 à D1061 ; fiches dans `Docs\Archive\Retours_2026-12-13\`, `Retours_2026-12-11\`, `Retours_2026-12-10\`) : liste détaillée copiée telle quelle dans `Docs\Archive\Auto_Journey_Jour_et_Retours_2026-12-15_0926_archive.md` (R1) ; copie complète avant : `Docs\Archive\Auto_Journey_Retours_avant_0926_2026-12-15.md`. Puis `Q-nom-levee-garnison-en-ja` (posée par HALDIR-1120, 2026-12-22 12:2x) est RÉPONDUE le 2026-12-22 14:1x (REPONSES-1410, A « Garrison Levy » / « 守備隊の徴集 », D1097, aucun changement de code) et archivée dans `Docs\Archive\Retours_2026-12-22\` : plus aucune fiche Q dans `Retours\`.
