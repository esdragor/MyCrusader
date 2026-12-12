# [À ESSAYER] E-stealth_groves : le bosquet de la zone de furtivité 0 de Forest_Small, arbres de 120 cm (cônes verts provisoires), est visible et lisible de loin, à distance moyenne et de près
Reponse: OK (utilisateur, 2026-12-12 ; essai joue, reporte dans Auto_Journey_Retours.md ; REPONSES-1322)

STATUT : LOGIQUE SEULEMENT   (arbres vus à l'écran sur les 3 PNG, mais geste interne, matériau sans opacité, cônes provisoires)
GESTE: interne
SON: sans objet
branches: essais-1520

Pré-vol (2026-12-09 11:48, agent ARWEN-1146, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, essais-1520 tip 0bbf91e2 qui contient c4f13faf) : `preflight.ps1 stealth_groves` PASS (38 s de scénario, 3 PNG, rejoué en cache sans build : script seul).
Geste : aucun, observation seule (`hol.Camera.Focus 6600 7700`, `hol.Camera.Zoom -7 / 3 / 8`, brouillard coupé). Les arbres sont posés à l'installation (journal `StealthGrove trees N`, 2320 arbres sur 4 zones).
PNG OUVERTS et vus (Read, horodatés 11:48:47 à 11:48:49) :
- sg_far : zone 0 de loin : un carré net de cônes verts clairs réguliers (grille 200 cm) sur le sol gris-vert, bien séparé des gros arbres de la carte (canopées vertes plus vives en haut à droite et à gauche) ; chaque cône est petit mais se compte, le carré se lit comme un bosquet.
- sg_mid : même zone à distance moyenne : cônes bas aux pieds au sol, alignement en grille décalée lisible, hauteur nettement sous les canopées de la carte.
- sg_near : de près : cônes de 100 cm de large sur 120 cm de haut, la base touche le sol (pivot au milieu relevé de la demi-hauteur), ombrage lisible, aucun cône flottant ni enterré.
Verdict ARWEN-1146 : les arbres de 120 cm sont visibles et lisibles aux trois distances ; aucun réglage de hauteur jugé nécessaire (pas de rouge ni de correctif). La hauteur reste le réglage `hol.Stealth.GroveTreeHeight`.
NON VÉRIFIÉ : pas d'unité du joueur dans la scène, donc le rapport 120 cm / unité de 1,80 m n'est pas vu à l'écran ; pas d'unité à demi transparente (matériau sans entrée d'opacité, prio:131) ; contour au sol non regardé (lignes de debug) ; aucun test avec le brouillard actif ; le panneau du scénario recouvre le haut de chaque PNG ; geste interne ; pas de son.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 stealth_groves -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 1,5 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
