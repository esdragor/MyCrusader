# [À ESSAYER] E-deploy : D monte puis démonte le Mangonneau (la case D change de libellé avec une barre de progression), un clic droit au sol le démonte puis le fait marcher et le remonte tout seul, un clic droit sur la Maison ennemie le monte puis il tire (-45 PV par coup)

STATUT : VU À L'ÉCRAN (ARWEN-0932c, 2026-11-29 10:15, rendu cache 1066x600 SUR main 1192fe5 avec le correctif D939 ; les 21 PNG du .look ouverts, un par tuile de planche-contact)
GESTE: réel (sélection du Mangonneau par vrai clic hol.Mouse.Click 0.5 0.5 puis glisser de boîte hol.Mouse.Drag, vraie touche D hol.UI.Key D, vrai clic droit hol.Select.RightClickGround, PV de la Maison lus par vrai clic hol.Mouse.Click 0.5 0.32 : ARWEN-1329a, fractions du viewport donc indépendantes de la taille de fenêtre ; restent internes : caméra hol.Camera.FocusNear et mise en place par triche, comme neutrals_qground)
SON: non entendu
branches: main
D939 (ELROND-0932a, 2026-11-29) : correctif 0809932 (test a3e47e8) DANS main (git merge-base --is-ancestor 0809932 1192fe5 = oui), binaire de Haldir a jour ; rejeu ARWEN-0932c 10:15 : deploy_target_mounted (D = Demonter, activite Attaque) puis deploy_target_unmounted (D = Monter, plus d'activite, meme place : le Mangonneau ne marche pas vers la Maison), log 'Deploy: #13 phase 3 -> 0 (delay over)', waitlog 'Unit orders #13 None' passe. branches: main seul.

Pre-vol (2026-11-29 10:13-10:16, ARWEN-0932c, C:\Users\baudo\Documents\HeroesOfLiberty-Haldir = integ-127 a main 1192fe5, binaire a jour ; la copie principale a une DLL du 11-28 15:27 plus vieille que Source\HeroesOfLiberty\Tests\HOLDeployButtonTests.cpp : build d'abord) : preflight.ps1 deploy -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir PASS (21 PNG, 0 warning, 18 HUD report sans chevauchement, sanity OK ; sortie Docs\Rapports\ARWEN-0932c-preflight-deploy.txt).
PNG OUVERTS et vus :
- deploy_packed : Mangonneau (mannequin gris, provisoire) sélectionné, grille de droite D = Monter, Maison ennemie rouge en haut à gauche non touchée.
- deploy_deploying : 0,3 s après D, D = Montage... avec barre [#-------] ; deploy_deployed : D = Démonter, activité Attaque.
- deploy_fire : Maison sélectionnée 555/600 sans aucun ordre ; deploy_fire_hit : 510/600 (-45 par coup, un coup toutes les 5 s).
- deploy_packing : D = Démontage... + barre ; deploy_packed_again : D = Monter, plus d'activité.
- deploy_move_start / unmounting / walked : monté, clic droit au sol, l'engin se démonte (Démontage...) puis marche, D = Monter.
- deploy_arrive_mounting / arrive_mounted : arrivé au point sans nouvel ordre, il se monte tout seul (Montage... puis D = Démonter).
- deploy_attack_mounting / attack_mounted / attack_hit : clic droit sur la Maison, l'engin démonté se monte, la ligne d'attaque part vers la Maison, PV 465/600.
- deploy_far_start / walking / midway / end : engin démonté loin de la 2e Maison (hors portée 3000) : marche, se monte à portée (D = Démonter, Attaque), même résultat que E-deploy_far.
- deploy_target_mounted (D939) : Mangonneau monte, D = Demonter, activite Attaque, la 2e Maison (rouge) a gauche ; deploy_target_unmounted : apres D et 4 s, D = Monter, plus d'activite, Mangonneau a la meme place (pas de marche vers la Maison). Defaut mineur vu : la note du panneau dit encore 13. (l'engin est monte et tire) a la 2e capture ; la note 14 n'est pas encore affichee.
NON VÉRIFIÉ : le son ; la caméra et la mise en place sont internes ; rendu 1066x600 caché, pas la fenêtre du joueur (les clics sont en fractions) ; le mannequin gris du Mangonneau est un provisoire (Placeholders.txt) ; PV de la Maison lus au clic, pas en continu.

Lancer UNE commande (main 1192fe5, binaire a jour : worktree de Haldir tant qu'il reste sur integ-127 ; la copie principale demande d'abord Tools\build.ps1) : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 deploy -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir`
Durée : environ 2 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.

Reponse: BUG: quand tu demontes alors que tu as une cible, il va se rendre a cette cible en deplacement au lieu de clear l ancien ordre (RETOURS-1128s, session principale, 2026-11-28 21:1x, main 7ab5ebc) ; GDD D939 ; ligne [ ] en tete de Auto_Journey_File.md ; fiche gardee jusqu au rejeu apres correctif ; aucune remarque sur le reste (montage, marche puis montage, clic sur la Maison, deploy_far_*)
