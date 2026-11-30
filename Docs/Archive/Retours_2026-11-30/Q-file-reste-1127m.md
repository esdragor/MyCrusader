# [À RÉPONDRE] Auto_Journey_File.md, nettoyage 0a du 2026-11-27 : lignes douteuses gardées

Mode autonome : aucune question posée, aucune ligne douteuse archivée (défaut : tout reste).

| Ligne (début) | Doute | Défaut appliqué |
|---|---|---|
| `[ ] (spin du Paysan, GALADRIEL-1126m)` et `[~] (C++, lot C++ ... BUG-ai_peasant-spin)` | 2608d69, 4f3c147, c113cf1, 60844cf sont dans main (INTEG-1126m4, build PASS) ; reste peut-être seulement le rejeu `ai_tower` (Sanity OK) | gardées |
| `[ ] (C++, ELROND-1125mf ... wall_fine_ghost)` (Celeborn) | correctif cb854ad dans main ; reste le rejeu du scénario (doublon de la ligne `wall_fine_ghost` de « Prochaine séance ») | gardée |
| `[ ] (sans C++, suite E3c ... G10 portes)` | règle et branchement `ServerPlaceWallLine` dans main (4ba5ec2, a99f9ad) ; reste l'empreinte orientée (C++) | gardée |
| `[ ] (D904, 2026-11-23 ... Q-murs-grille-fine question 2 = B)` | D904 précisée par D915 (faite, 2b402fd) | gardée |
| `[ ] (S2-a, C++ : Mass ; branche socle-ai ...)` | texte « NON dans main » périmé (05f4465, 9c515ca dans main), RESTE RageMs valide | gardée |
| `[ ] (agent précédent arrêté, reprendre depuis b65d591 ...)` | « tout dans main » mais build groupé, rouge et vert non vus | gardée |

Réponse :

Reponse: Tout garder et archiver (2026-11-30 ; D954). Les lignes douteuses restent en place ; fiche archivée dans Docs\Archive\Retours_2026-11-30\.
