# [À ESSAYER] E-deploy : D monte puis démonte le Mangonneau (la case D change de libellé avec une barre de progression), un clic droit au sol le démonte puis le fait marcher et le remonte tout seul, un clic droit sur la Maison ennemie le monte puis il tire (-45 PV par coup)
Reponse: OK (utilisateur, 2026-12-12 ; essai joue, reporte dans Auto_Journey_Retours.md ; REPONSES-1322)

STATUT : VU À L'ÉCRAN (ELROND-0947, 2026-12-09 10:02-10:05, rendu caché 1066x600, worktree Elrond templiers-1520 = main 57030ce8 + 915eaff6 ; les 21 PNG du .look ouverts sur 3 planches-contacts à mi-échelle, étiquetées ; état des cases D et PV de la Maison lus par les lignes HUD report du journal) ; remplace le statut d'ARWEN-1105 (gate Essay FAIL, Arwen non synchronisé)
- RECETTE FARAMIR-1229 (2026-12-09 12:3x, aube-1520 @ 24e42234, play.ps1 deploy -Hidden -Root Faramir) : PNG deploy_house2_hp OUVERT et VU : 2e Maison selectionnee par vrai clic, PV 510 / 600 ; comble le NON VERIFIE de SAURON-1146.
RECETTE INDEPENDANTE SAURON-1146 (2026-12-09 11:48-12:00, regle 19, worktree HeroesOfLiberty-Sauron voies-cpp-1455 @ 0bbf91e2 = main fusionne, sans C++, play.ps1 -Hidden, 1280x720) : VU sur le build a jour (21 PNG ouverts sur 3 planches-contacts a mi-echelle + deploy_target_unmounted en pleine taille) : case D Monter (packed, packed_again, move_walked, target_unmounted), Montage... avec barre (deploying, arrive_mounting, attack_mounting), Demonter (deployed, move_start, arrive_mounted, attack_mounted, far_midway, far_end, target_mounted), Demontage... avec barre (packing, move_unmounting) ; Maison 555/600 (fire) puis 510/600 (fire_hit) puis 465/600 (attack_hit) = coups de 45 ; far_walking -> far_midway : engin ~115 px plus a gauche, monte, ligne rouge vers la 2e Maison ; target_unmounted : engin demonte a la meme place que target_mounted, D = Monter. Journal : Mangonel hits a building for 45 x5, Sanity OK 1459 steps. NON VU : aucun projectile dessine (manque connu), PV de la 2e Maison (non selectionnee).
GESTE: réel (sélection du Mangonneau par vrai clic hol.Mouse.Click 0.5 0.5 puis glisser de boîte hol.Mouse.Drag, vraie touche D hol.UI.Key D, vrai clic droit hol.Select.RightClickGround, PV de la Maison lus par vrai clic hol.Mouse.Click 0.5 0.32 : fractions du viewport ; restent internes : caméra hol.Camera.FocusNear et mise en place par triche, comme neutrals_qground)
SON: non entendu
branches: main
Reprise de la fiche archivée Docs\Archive\Retours_2026-12-02\E-deploy.md (l'utilisateur avait répondu OK le 2026-12-02, D939 clos) : la nouvelle version du jeu (L27-12) attend ce rejeu avec crusade_button et knight_defi.

Pré-vol (2026-12-09 10:02, ELROND-0947, C:\Users\baudo\Documents\HeroesOfLiberty-Elrond templiers-1520 main 57030ce8, scénario deploy.txt avec le glisser de boîte et le clic réel d'ARWEN-1329a) : `preflight.ps1 deploy -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond` PASS (93 s de scénario, 21 PNG, 19 HUD report sans chevauchement, sanity OK, aucun warning du journal ; l'attente de l'éditeur a porté le temps total à 487 s).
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

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle ; gate Essay PASS pour ce worktree (ELROND-0947 10:05).
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Elrond\Tools\Scenarios\play.ps1 deploy -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond`
Durée : environ 3 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
