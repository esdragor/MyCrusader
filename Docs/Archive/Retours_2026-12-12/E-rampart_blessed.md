# [À ESSAYER] E-rampart_blessed : poser le Rempart béni de l'Aube sur trois palissades (case du panneau de faction puis clic sol) et voir l'Honneur baisser et la case passer en recharge
Reponse: OK (utilisateur, 2026-12-12 ; essai joue, reporte dans Auto_Journey_Retours.md ; REPONSES-1322)

STATUT : LOGIQUE SEULEMENT   (le halo du sort n'existe pas : seul le panneau et le journal prouvent le sort ; pas de rendu de l'effet sur les murs ; l'effet (murs sans dégâts 8 s) est branché mais aucun scénario ne frappe un mur protégé)
GESTE: réel      (vrai clic sur FactionBox1 par hol.Mouse.Click, puis vrai clic sol hol.Select.LeftClickGround ; la touche de la case n'est pas pressée)
SON: non entendu   (lancé sans son ; aucun son attendu pour ce sort)
branches: aube-1520

Ce que tu regardes (1 min, le scénario joue seul ; les étapes sont numérotées à l'écran) :
1. Trois palissades du joueur au sol près du Forum de l'Aube ; le panneau de faction (bas gauche) montre deux cases, « Lumière sacrée : coût 25, prêt » et « Rempart béni : coût 40, prêt », jauge d'Honneur 100 / 100.
2. La case du Rempart béni passe en visée (surbrillance, curseur de visée au sol) : le prochain clic au sol pose le sort.
3. Après le clic : la jauge tombe à 60 / 100 et la case affiche « Rempart béni : coût 40, recharge 60 s ». Aucun halo sur les palissades (non codé).
Remarque : dans une vraie partie la case n'apparaît pas encore : la ligne du Rempart béni n'est dans le livre que si `hol.Dawn.BlessedRampart` vaut 1 (défaut 0, HOLDawnPowers.as:7) ; le scénario le met à 1.

Pré-vol (2026-12-10 14:23, agent FARAMIR-1418, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, aube-1520 @ a8c32fcb5) : `preflight.ps1 rampart_blessed -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` PASS (32 s de scénario, 3 PNG).
Vérifié par ARWEN-1700 (2026-12-11 17:0x, sans jeu) : tip de aube-1520 = c31e28a6f (scripts d'IA ajoutés depuis) ; le worktree Faramir (fort-aube-1700) le contient, binaire du 12:41 à jour, `session_gate.ps1 -Phase Essay` : commande exacte valide, branche contenue. Les 3 PNG sont dans `Saved\Screenshots\WindowsEditor\HOL` du worktree Faramir, datés 13:15 le 2026-12-11 (un rejeu plus récent que celui du 12-10).
Chaîne de l'effet (lue, pas jouée) : le sort pose des fenêtres de protection dans le tableau de script (`HOLBlessedRampart.as`, durée 8000 ms, longueur 1200 cm, portée du clic 300 cm) ; `UHOLConstructionSubsystem::DamageBuilding` (HOLConstructionSubsystem.cpp:714-720) demande au tableau `UHOLConstructionBoard::AskProtected` et rend 0 dégât si le mur est couvert ; l'effet a un test de script (`Script/Tests/HOLBlessedRampartEffect_Test.as`, FARAMIR-0918) et `bEffectCoded = true` (HOLBlessedRampart.as:130). L'en-tête du même fichier (lignes 4-5) dit encore « effet NON codé » : commentaire périmé, à corriger par l'auteur.
PNG OUVERTS et vus :
- rampart_blessed_before : trois palissades (poteaux bleu et blanc) au sol à droite du centre de l'Aube, sous les soldats ; panneau de faction bas gauche avec « Lumière sacrée : coût 25, prêt » et « Rempart béni : coût 40, prêt », jauge 100 / 100. Vu (par FARAMIR-1418).
- rampart_blessed_aim : mêmes palissades ; la case « Rempart béni » est en surbrillance (visée) et un curseur de visée ovale blanc est au sol. Vu (par FARAMIR-1418).
- rampart_blessed_after (rouvert par ARWEN-1700, daté 13:15) : le Forum de l'Aube, cinq soldats et le héros devant, trois palissades bleu et blanc à droite ; panneau de faction : jauge 60 / 100, « Lumière sacrée : coût 25, prêt », « Rempart béni : coût 40, recharge 60 s » ENCORE ENCADRÉE d'un cadre jaune (le cadre de visée reste après le lancer, ou c'est l'état de recharge : à trancher à l'œil) ; le texte en haut montre les étapes 1 et 2, pas la 3 (la note 3 est écrite après la capture). Aucun halo sur les palissades. Vu.
NON VÉRIFIÉ : effet du sort sur les murs en jeu (PV d'un mur protégé frappé pendant 8 s puis non protégé : aucun scénario ; seul le test de script et le journal « Blessed Rampart put down by slot 0, Honor now 60 » le disent) ; le cadre jaune encore présent sur la case après le lancer ; son ; partie contre une IA active ; le visuel de l'effet est absent ; un clic au sol à plus de 3 m d'un mur (refus) ; le sort sur des murs de pierre (le scénario n'a que des palissades) ; `session_gate.ps1 -Phase Essay` : nombre de fichiers différents de main non relevé pour ce worktree (aube-1520 non fusionnée : 90 fichiers à 17:01).

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Faramir\Tools\Scenarios\play.ps1 rampart_blessed -Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
