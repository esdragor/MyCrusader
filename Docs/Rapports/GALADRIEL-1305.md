# GALADRIEL-1305 (suite de GALADRIEL-1254) : scenario necro_tower_lane, ROUGE VU, correctif = lot C++

1. TACHE : scenario au geste reel de la cellule de recherche de la Tour (clic grise, puis apres le choix du Forum). Scenario FAIT ; la cellule n'est pas grisee a l'ecran : correctif C++ non fait.
2. BRANCHE / WORKTREE : legions-int-2206, C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel (aucun push, aucune fusion).
3. COMMITS : 30d52247 (necro_tower_lane.txt / .json / .look, le test rouge seul). Pas de commit de correctif.
4. TEST_ROUGE: vu 13:08 : HUD report `W=NecroTower enabled` avant le choix du Forum, PNG grey et open identiques (moyenne 94 93 102 sur la case W). TEST_ROUGE_SEPARE: oui.
5. TESTS_SCRIPT_AJOUTES: 1 scenario (necro_tower_lane) ; TESTS_TAUTOLOGIQUES: 0 (vrais clics GridCell08, SpecButton, SpecOption1, attente reelle de 45 s).
6. AFTER_COMMIT: non lance (aucun code touche) ; preflight.ps1 necro_tower_lane PASS (75 s, 3 PNG) ; rejeu play.ps1 necro_tower_lane -Hidden -Root Galadriel OK (66 s). BUILDS_DEMANDES: 0 ; 1 lot C++ a faire.
7. CHAINE D'APPEL (3f) : cellule Research -> HOLCommandGridRules.as:248 pose Command.bGreyed -> HOLGameScreen.cpp:1151-1167 (case Research) n'en tient pas compte : grise seulement si GetResearchFeedback non vide -> la case est dessinee Ready ; le clic (HOLPlayerController.cpp:2864) passe bGreyed a DecideCosted et est refuse en silence. Le correctif est donc dans un .cpp : tache C++.
8. TYPES_A_EXPOSER: aucun. Lot C++ propose (1 ligne + texte) : HOLGameScreen.cpp:1167 `GridCell->SetCommand(Name, (Feedback.IsNone() && !Command.bGreyed) ? Ready : Greyed)` et un effet d'infobulle « Choisis la Tour au Forum (palier 2) » quand bGreyed sans Feedback ; rejouer necro_tower_lane (le PNG grey doit montrer la case a 40 % d'opacite) ; test C++ d'UI possible.
9. DIAGNOSTICS_AS: non relus (aucun .as touche).
10. EDITS_REFUSES: 0. PROCESSUS_DETACHES: aucun.
11. NON VERIFIE : l'aspect grise (pas de correctif) ; refus serveur de bout en bout (le client refuse avant le RPC) ; effet de la Tour apres 45 s de recherche. Essai Retours\E-necro_tower_lane.md : LOGIQUE SEULEMENT (statut VU A L'ECRAN impossible tant que la case n'est pas grisee).
12. SUIVI : Docs\GDD\Factions\LegionsNoires\Necropole.md (Avancement ligne 33, Journal 2026-12-08 13:11) ; Retours\E-necro_tower_lane.md.
13. 2E TACHE : non faite (le correctif est C++, hors de la file sans C++ ; arret 13:35).
