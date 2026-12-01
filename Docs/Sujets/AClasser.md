# À classer

[GDD](../../GDD.md) > À classer

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Avancement

### Notes de la file

- 1. Mêlée (Celeborn) : A/B N=16 FAIT le 2026-11-10 (RearKeepBothFull 1 rejeté, 10/16 contre 14/16, défaut 0) ; D769 et D769c fusionnés dans main ; reste D641 secondes lignes : RearTurnLimit écarté le 2026-11-11 (pas sans 100 %), résidu #2 de melee_stuck non diagnostiqué (glissement arrière SlideAlongFriends).
  - CELEBORN-1139 2026-12-01 12:0x : residu #2 de melee_stuck REPRODUIT (2 FAIL sur 7 passes, journaux ms_2/ms_5 : SlideAlongFriends inverse la marche apres retarget) ; correctif C++ (HOLSimulationProcessors.cpp:463/972/1433) au lot C++ ; passes 8-16 non jouees ; melee_stuck_8/_8_cs0/_alloff/_nofix/_off : waitlog perime 'attack-move to' ; L126 (D617 group_march) PERIMEE (10/10 vert, CELEBORN-1106), a cocher.
   SAURON-1120sa : virtuous_knight selecteur du Chevalier corrige (hol.Select.Type VirtuousKnight, 318837f, a rejouer) ; L20-9 regen_tables.ps1 + test FAIT (DryRun, 318837f).
   SAURON-1121a (tool-known-reds 4387164, 2026-11-21 10:57) : virtuous_knight hol.Select.Hold rejoue 4 fois (garde tenue), cause 155 -> 151 = redirection D864/D865 prouvee par l'arithmetique du journal (0 coup direct) ; reste : ligne UE_LOG dans ApplyDamageRedirect (C++, lot groupe).
- 3. GDD : FAIT le 2026-11-10 (D753-D769 au § 22, prochain D770) ; reste à coder : Palier 3 G4 (G2 et G3 faits), ForgeArmorCategories B, SITES_CLEAR_SOURCES True, L4 et rage, valeurs orphelins, check_placeholders ; visual est dans main (48ae702).
- 4. Audio (Arwen) : [?] ARWEN-1113d 18:0x : fiches stone/metal [À ESSAYER] (pré-vol PASS 17:55 depuis Arwen, panneau VU À L'ÉCRAN, SON non entendu = à l'utilisateur d'écouter ; session_gate Essay 1 FAIL « code différent de main » = carré de camp 0dc1939 non fusionné) ; binaire frais depuis la fusion groupée 568627a (candidats `Content\Audio\Candidates\` exclus de git, seulement sur le disque d'Arwen) ; lancer pour l'utilisateur `audio_compare_buildings_stone` (Pierre : Centre principal, Caserne, Champ de tir, Écurie, Atelier de siège) et `audio_compare_buildings_metal` (Métal : Forge), 2 min chacun ; réponse = une lettre A-J, « muets » ou « aucune, dix autres » ; seuls cues audio encore à trancher.
- 5. Modèle et animations de l'Arquebusier (Sauron, après le lot ressources et décor PQ-1).
- 6. Régénération unique des 7 cartes (TÂCHE À PART, Haldir) : `bSitesLaidByMaps = true`, styles de `Q-glade-style.md`, puis tests, crossings, hinterland_paths, aiduel.
- 7. Mesures S1/S2 (machine calme, seules) : `biome_decor_cost.ps1 -Rounds 3` du décor générique des Biomes.
- (Galadriel : le reste de ses journaux est du C++ (code de L4, tribut vers un client distant) ou attend l'utilisateur ; rien d'autre de sans C++ n'en sort.)

## Tâches


## Journal

Détail daté, le plus récent en dernier.
