# 0a-RETOURSDIR-1329 (Auto_Journey, 2026-11-28 13:30, bloc : dossier Retours\)

Resultat : RIEN ARCHIVE, aucun commit (aucun fichier de Retours\ modifie). Retours\ : 18 fichiers avant, 18 apres.

Critere : archiver seulement une fiche dont la Reponse est enregistree ou l'essai clos. Aucune fiche du dossier ne remplit ce critere.

| Fiche | Constat | Decision |
|---|---|---|
| E-art_editor_menus / E-art_gallery / E-art_icon / E-art_lab | essais artistes, aucune Reponse | gardees |
| E-deploy | LOGIQUE SEULEMENT, aucune Reponse | gardee |
| E-deploy_far | Reponse BUG (2026-11-25 18:3x) encore ouverte ; STATUT A REJOUER (HALDIR-1128a, PNG non rouverts) | gardee |
| E-playtest_hero_army, E-wall_fine_block, E-wall_fine_ghost | aucune Reponse | gardees |
| BUG-ai_peasant-spin | correctif dans main, replay ai_tower avec audit Sanity non prouve (DOUTE deja note) | gardee |
| BUG-melee-spin-sanity, BUG-playtest_hero_army-spin | D641 ouverts | gardees |
| Q-0a-file-1128 | creee aujourd'hui (0a-FILE-1128), Reponse vide | gardee |
| Q-file-reste-1127m | Reponse vide | gardee |
| Q-retours-doutes-1126m | partiellement suivie (0a-RETOURS-1127), la ligne deploy reste jusqu'a la recette deploy_far (encore A REJOUER) ; Reponse absente | gardee |
| Q-gate-refund-arrondi | pas de ligne Reponse ; ELROND-1127m8 a applique le defaut A sur la branche gate-refund-credit-1126m3 (non verifie dans main), mais aucune reponse utilisateur enregistree | gardee (DOUTE) |
| LISEZ-MOI.md, ESSAIS-A-JOUER.md | index, restent | gardes |

Doutes (aucune question posee a l'utilisateur) :
1. Q-gate-refund-arrondi : si l'utilisateur confirme A, archiver dans Docs\Archive\Retours_<date>\ ; le defaut est deja code sur branche.
2. LISEZ-MOI.md et ESSAIS-A-JOUER.md portent un etat date du 2026-11-26 (13 fiches E annoncees, il y en a 10 aujourd'hui, plus 4 fiches Q) : non touches (hors du perimetre archivage, fichiers d'index partages).
