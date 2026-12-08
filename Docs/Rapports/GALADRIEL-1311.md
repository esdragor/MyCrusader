# GALADRIEL-1311 (suite de GALADRIEL-1305) : case W de la Tour grisee a l'ecran

1. TACHE : HOLGameScreen.cpp case Research ignorait Command.bGreyed (pose par HOLCommandGridRules.as:248) ; correctif C++ d'une ligne (raison : Slate/widget de base).
2. BRANCHE / WORKTREE : legions-int-2206, C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel (aucun push, aucune fusion).
3. COMMITS : 30d52247 (scenario necro_tower_lane, rouge seul, par 1305) puis 27405855 (correctif, HOLGameScreen.cpp:1169 `(Feedback.IsNone() && !Command.bGreyed) ? Ready : Greyed`).
4. TEST_ROUGE: vu par 1305 a 13:08 (PNG grey et open identiques, W=NecroTower enabled) ; TEST_ROUGE_SEPARE: oui (commit 30d52247 anterieur au correctif).
5. TESTS_SCRIPT_AJOUTES: 0 (scenario necro_tower_lane deja livre) ; TESTS_TAUTOLOGIQUES: 0.
6. AFTER_COMMIT: PASS build 53 s, tests 2748/2748 ; BUILDS_DEMANDES: 0 (build fait par after_commit).
7. CHAINE D'APPEL : cellule Research -> HOLCommandGridRules.as:248 bGreyed -> HOLGameScreen.cpp SetCommand (Greyed) ; clic refuse HOLPlayerController.cpp:2864.
8. TYPES_A_EXPOSER: aucun.
9. DIAGNOSTICS_AS: aucun .as touche.
10. EDITS_REFUSES: 0 (un Edit refuse « fichier non lu », rejoue apres Read). PROCESSUS_DETACHES: aucun.
11. VU A L'ECRAN (13:20, rejeu play.ps1 necro_tower_lane -Hidden -Root <worktree>, 68 s) : necro_tower_lane_grey.png = case W « Tour des necromanciens » grisee ; necro_tower_lane_open.png = case W claire apres le choix du Forum. NON VERIFIE : infobulle de raison « Choisis la Tour au Forum (palier 2) » (non faite), effet de la Tour apres 45 s, refus serveur de bout en bout.
12. SUIVI : Docs\GDD\Factions\LegionsNoires\Necropole.md (Avancement, Journal 13:21) ; Retours\E-necro_tower_lane.md passee [A ESSAYER]. Placeholders.txt : rien d'ajoute ni retire.
13. 2E TACHE : non faite (reste : infobulle de raison, C++ + texte 3 langues).
