# REPONSES-1620 (2026-12-21 16:2x, prolongation de l'Auto_Journey, copie principale, docs seules, sans C++, sans build)

Reponses de l'utilisateur aux essais de Retours\ESSAIS-A-JOUER.md, donnees a 16:17 : 4 OK, 2 BUG.

## OK enregistres et rangés
| Essai | Document du sujet (## Journal) | Fiche rangee (jamais supprimee) |
|---|---|---|
| forum_garrison OK | Docs\GDD\Systemes\06_ConstructionEtBase\GarnisonEtTirDesTours.md | Docs\Archive\Retours_2026-12-21\E-forum_garrison.md |
| biome_lobby OK | Docs\Sujets\VisuelEtAnimations.md (Biomes B4, D1082) | Docs\Archive\Retours_2026-12-21\E-biome_lobby.md |
| hero_cells_legions OK | Docs\GDD\Factions\LegionsNoires\SeigneurDamne.md (D1081) | Docs\Archive\Retours_2026-12-21\E-hero_cells_legions.md |
| hero_cells_dawn OK | Docs\GDD\Factions\LegionsNoires\SeigneurDamne.md (D1081) | Docs\Archive\Retours_2026-12-21\E-hero_cells_dawn.md |

Journal ecrit par edit_line.ps1 -Append (make_tracking : 94 taches ouvertes, rien a regenerer). Taches a cocher : aucune ligne ouverte ne portait ces essais (prio:1, 165, 166, 61, 263 deja [x]) ; prio:322 de OutilsEtProcessus.md reste ouverte (sauts hol.Tutorial.Chapter des celeborn_duel, hors de ces reponses). Chaque fiche archivee porte une ligne `Reponse: OK (utilisateur, 2026-12-21 16:17, REPONSES-1620)`.

## BUG (fiches E laissees en place, aucune fiche BUG ni tache creee ici)
- sites_gesture : « le scenario a timeout » ; Retours\E-sites_gesture.md : titre `[BUG EN COURS DE DIAGNOSTIC]` + ligne Reponse. Agent BUG-SITES-1620.
- celeborn_duel_en : « jamais eu de demande de duel » ; Retours\E-celeborn_duel_en.md : meme marquage. Agent BUG-DUEL-1620.
Le titre n'est plus `[À ESSAYER]` : essay_pending.ps1 ne les liste plus comme a rejouer tant que le BUG n'est pas corrige.

## Suivi
- Retours\ESSAIS-A-JOUER.md : ligne REPONSES-1620 en tete, items 1, 2, 5, 6 retires du bloc, items 3 et 4 marques « NE PLUS DONNER ».
- Auto_Journey_Retours.md : ligne « Mise a jour 2026-12-21 16:2x (REPONSES-1620) » en en-tete, ligne [À ESSAYER] des 6 essais passee en [RÉPONDU].
- Auto_Journey_Jour.md : une ligne REPONSES-1620 dans « Agents du 2026-12-21 ».
- Commit : commit_docs.ps1 -Only (noms de fichiers), jamais -A, aucun push, aucun message a une autre session.
