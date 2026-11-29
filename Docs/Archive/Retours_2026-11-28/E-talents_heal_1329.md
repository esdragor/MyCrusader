# [À ESSAYER] E-talents_heal : la touche T ouvre l'arbre de talents du héros, la case Mains du guérisseur (rangée 3, Capitaine) se prend, et le trait de soin du Moine devient doré avec « ++ » (soins +20 %)

STATUT : VU À L'ÉCRAN (CLOTURE-1329, 2026-11-28 15:37, rendu caché 1066x600 ; les 3 PNG du .look ouverts)
GESTE: réel (vraie touche T hol.UI.Key T 0 0.1 pour ouvrir / fermer / rouvrir l'arbre, au lieu du clic interne du bouton de rappel : ARWEN-1329a ; clics de cases et bouton Fermer déjà réels ; restent internes : mise en place par triche et caméra)
SON: non entendu
branches: main

Pré-vol (2026-11-28 15:36, CLOTURE-1329, C:\Users\baudo\Documents\MyCrusader, main 7ab5ebc) : `preflight.ps1 talents_heal -Root C:\Users\baudo\Documents\MyCrusader` PASS (check 46 s, 3 PNG, 0 warning, HUD sans recouvrement, sanity OK).
PNG OUVERTS et vus :
- talents_heal_base : Paladin niveau 3 devant un grand bâtiment de pierre, « Talents à dépenser : 1 », Moine au milieu des Hommes d'armes blessés, « + » vert du soin au-dessus du Moine.
- talents_heal_cell : fenêtre « Arbre de talents » ouverte (touche T), « Talents à dépenser : 0 », case Mains du guérisseur (rangée 3, Capitaine) teintée or avec l'infobulle « Moines dans l'aura : soins +20 % ».
- talents_heal_boosted : mêmes blessés (PV du héros 261/522 sur le bloc de gauche), « ++ » doré au-dessus du Moine, « Talents pris (2) : Boucliers levés, Mains du guérisseur ».
NON VÉRIFIÉ : le son ; le trait de soin reste un DrawDebugString (D886, C++) ; la couleur dorée exacte (255, 215, 60) non mesurée au pixel ; rendu caché 1066x600.

Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 talents_heal -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.

Reponse: OK (RETOURS-1128s, session principale, 2026-11-28 21:1x, main 7ab5ebc)
