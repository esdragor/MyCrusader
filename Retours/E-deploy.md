# [À ESSAYER] E-deploy : D monte puis démonte le Mangonneau (la case D change de libellé avec une barre de progression), un clic droit au sol le démonte puis le fait marcher et le remonte tout seul, un clic droit sur la Maison ennemie le monte puis il tire (-45 PV par coup)

STATUT : VU À L'ÉCRAN (ARWEN-1105, 2026-12-07 11:09-11:12, rendu caché 1066x600, worktree Arwen essais-1520 f520bf6d ; les 21 PNG du .look ouverts sur 4 planches-contacts étiquetées, chacun lu contre son critère) ; GATE Essay en FAIL le 11:08 (voir plus bas) : ne pas donner la commande avant que Arwen soit synchronisé
GESTE: réel (sélection du Mangonneau par vrai clic hol.Mouse.Click 0.5 0.5 puis glisser de boîte hol.Mouse.Drag, vraie touche D hol.UI.Key D, vrai clic droit hol.Select.RightClickGround, PV de la Maison lus par vrai clic hol.Mouse.Click 0.5 0.32 : fractions du viewport ; restent internes : caméra hol.Camera.FocusNear et mise en place par triche, comme neutrals_qground)
SON: non entendu
branches: main
Reprise de la fiche archivée Docs\Archive\Retours_2026-12-02\E-deploy.md (l'utilisateur avait répondu OK le 2026-12-02, D939 clos) : la nouvelle version du jeu (L27-12) attend ce rejeu avec crusade_button et knight_defi.

Pré-vol (2026-12-07 11:09, ARWEN-1105, C:\Users\baudo\Documents\HeroesOfLiberty-Arwen essais-1520 f520bf6d, scénario deploy.txt identique octet pour octet à celui de main) : `preflight.ps1 deploy -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` PASS (105 s, 21 PNG, 19 HUD report sans chevauchement, sanity OK).
`session_gate.ps1 -Phase Essay -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen -Essay deploy` du 11:08 : 2 FAIL. (1) Arwen est à 72 commits de main (19 fichiers de code dont 8 C++ sans lien avec le déploiement : HOLCombatRules.h, HOLSimulationProcessors.cpp, HOLUnitScriptLibrary, HOLGameNames, tests) et son binaire n'est pas reconstruit : lancer `sync_worktrees.ps1` (merge main + build) puis relancer le gate. (2) Ce fichier n'existait plus dans Retours (rangé le 12-02), d'où « aucune fiche ne cite play.ps1 deploy » : il est recréé ici.
PNG OUVERTS et vus (planches ARWEN-1105, une tuile par PNG) :
- deploy_packed : Mangonneau (mannequin gris, provisoire) sélectionné, case D = Monter, Maison ennemie en haut à gauche intacte.
- deploy_deploying : case D = Montage... avec barre [##------], Maison intacte.
- deploy_deployed : case D = Démonter, activité Attaque, Maison inchangée à l'écran.
- deploy_fire : Maison sélectionnée, 555 / 600 PV. deploy_fire_hit : 510 / 600 (-45).
- deploy_packing : case D = Démontage... avec barre partiellement remplie. deploy_packed_again : D = Monter, plus d'activité.
- deploy_move_start : monté, D = Démonter. deploy_move_unmounting : D = Démontage..., l'engin n'a pas bougé. deploy_move_walked : l'engin est plus à gauche et plus haut (marche vers -13400 -1000 sans second clic), D = Monter.
- deploy_arrive_mounting : D = Montage... à l'arrivée sans ordre. deploy_arrive_mounted : D = Démonter.
- deploy_attack_mounting : ligne d'ordre vers la Maison, D = Montage... ; deploy_attack_mounted : D = Démonter ; deploy_attack_hit : Maison 465 / 600.
- deploy_far_start : D = Monter, Maison à gauche hors portée. deploy_far_walking : démonté, en marche. deploy_far_midway : monté (D = Démonter, activité Attaque), ~1650 cm plus à gauche. deploy_far_end : même place, monté, Attaque.
- deploy_target_mounted : D = Démonter, Attaque. deploy_target_unmounted : D = Monter, plus d'activité, même place (D939 tient).
Défaut mineur vu : la note 6 du panneau dit « clic droit sur le sol, plus bas » alors que l'engin part vers la gauche (texte de note du scénario, pas le jeu) ; aucun projectile dessiné pour le coup de siège (manque connu).
NON VÉRIFIÉ : son (-nosound) ; caméra et mise en place internes ; rendu 1066x600 caché, pas la fenêtre de l'utilisateur ; binaire d'Arwen plus vieux que main (le déploiement n'est pas touché par les 8 fichiers C++ de l'écart, non prouvé par un build).

Commande complète (règle 13), À LANCER SEULEMENT APRÈS `sync_worktrees.ps1` puis `session_gate.ps1 -Phase Essay -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen -Essay deploy` en PASS :
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 deploy -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 3 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
