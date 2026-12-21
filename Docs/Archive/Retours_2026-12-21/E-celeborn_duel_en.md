# [REPONDU OK 2026-12-21, CLOTURE-1655, ARCHIVE] E-celeborn_duel_en : en anglais, le heros ennemi te defie au centre de la carte ; la fenetre de defi est 100 % anglaise, tu cliques sur Accept et le duel commence

CORRECTION (BUG-DUEL-1620, INTEG-DUEL-1645) : ton essai de 16:07 est resté bloqué avant le duel : le scénario perdait de vue la vague repoussée quand ton héros se battait (repoussée à 51 s au lieu de 98 s), donc ni la marche vers le centre ni le vidage des notes ne partaient, et les notes cachaient la fenêtre de défi. Corrigé (`quiet hol.Camera.Focus`, dans main 3a8c1d300) ; rejeu sur main : pré-vol PASS 147 s, 2 PNG rouverts et vus (voir ci-dessous). Si ton héros se bat contre la vague, le scénario passe maintenant quand même au chapitre 7.

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu sur main 3a8c1d300 binaire du 15:45, les 2 PNG ouverts et vus par INTEG-DUEL-1645 le 2026-12-21 16:4x ; rien joué à la souris par un humain depuis la correction)
GESTE: réel      (F4 = hol.UI.Key, vrai clic droit sur le sol au centre = hol.Select.RightClickGround, vrai clic sur le bouton Accept = hol.Mouse.Click DuelAcceptButton, journal « Mouse click DuelAcceptButton x1 at 785,235: on SButton » ; toi tu fais F4, clic droit au centre, puis clic sur Accept)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (celeborn-duel-0950, bb4070834, est ancêtre de main)

Pré-vol REJOUÉ (2026-12-21 16:4x, agent INTEG-DUEL-1645, copie principale C:\Users\baudo\Documents\MyCrusader = main 3a8c1d300, DLL 15:45 plus récente que le dernier commit de code 14:09) : `preflight.ps1 celeborn_duel_en -Root C:\Users\baudo\Documents\MyCrusader` PASS (145 s, 2 PNG, sortie Docs\Rapports\INTEG-DUEL-1645-preflight.txt ; WARN seulement : pas de « HUD overlap: » ni « Sanity: »). PNG rouverts : `celeborn_duel_en_defi` = fenêtre « The hero of player 2 challenges you to a duel », barre jaune, « 7 s », Accept / Refuse, aucun mot français, panneau de notes vidé, panneau « Hero and duel ... Tutorial: chapter 7 / 8 » en anglais ; `celeborn_duel_en_started` = fenêtre fermée, cercle rouge d'arène, Paladin « Attacking ». Non vu par ce pré-vol : la vague repoussée tôt (il est seul, elle est repoussée à ~98 s) ; ce cas a été rejoué par BUG-DUEL-1620 sur copie zz (wait 55 + 50 : sans quiet FAIL timeout, avec quiet PASS 155 s).
Pré-vol précédent (2026-12-21 12:01, agent RECETTE-1155, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, HEAD détaché sur main 1c9f6c563) : `preflight.ps1 celeborn_duel_en -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (153 s, 2 PNG ; WARN seulement : pas de ligne « HUD overlap: » ni « Sanity: »), binaire à jour (Get-StaleBinaryProblem vide à 11:59). Journal : Saved_Tests\Logs\scenario_celeborn_duel_en.log du worktree.
PNG OUVERTS et vus :
- celeborn_duel_en_defi : fenêtre de défi en haut au centre, « The hero of player 2 challenges you to a duel », barre jaune, « 7 s », boutons « Accept » et « Refuse » ; aucun mot français dans la fenêtre. Le Paladin bleu (cercle blanc) et le héros rouge de l'IA sont l'un à côté de l'autre au centre, entourés d'arbres. Panneau de tutoriel à droite « Hero and duel ... Tutorial: chapter 7 / 8 » en anglais. Le panneau du scénario en haut (« Scenario celeborn_duel_en preparing... », Restart) est en anglais.
- celeborn_duel_en_started : après le clic sur Accept, la fenêtre a disparu, un grand cercle rouge marque l'arène, le Paladin (bleu) frappe le héros rouge, le bloc du bas dit « Attacking ». PV du Paladin 450 / 450 (le duel vient de commencer).
Réserve vue sur le PNG : la ligne de note du scénario (« 6. Le heros de l'IA a defie ... ») est en français sous un scénario `_en` : c'est le panneau d'outil du scénario, pas le jeu.
NON VÉRIFIÉ : la fin du duel (qui gagne, le perdant qui meurt) ; la fenêtre de défi ne dure que 7 s (6,5 s codées) : si tu tardes à cliquer elle expire (« Duel ended ... end 2 ») ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. Le scénario joue seul le tutoriel jusqu'au chapitre 7 (environ 2 min, la vague ennemie est repoussée) ; aucune main à mettre avant.
2. Quand ton héros est au centre, une fenêtre « The hero of player 2 challenges you to a duel » apparaît en haut au centre : tout est en anglais (titre, secondes, Accept, Refuse).
3. Clique vite sur Accept (7 s) : la fenêtre se ferme, un cercle rouge entoure les deux héros et ils se battent.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 celeborn_duel_en -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 3 min au plus (le scénario dure environ 2,5 min). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`

Reponse precedente (16:17, essai avant correction) : BUG: jamais eu de demande de duel (utilisateur, REPONSES-1620) ; corrige par BUG-DUEL-1620 (fiche Retours\BUG-celeborn_duel_en-logmark.md), dans main 3a8c1d300.
Reponse: OK (utilisateur, 2026-12-21 16:5x, CLOTURE-1655 : rejoue apres le correctif BUG-DUEL-1620, duel vu)
