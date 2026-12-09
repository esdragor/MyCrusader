# [À ESSAYER] E-crusade_cooldown : après l'appel de croisade, le bouton Croisade du Forum se grise avec les secondes restantes, puis redevient prêt à 0 s

STATUT : VU À L'ÉCRAN
GESTE: réel
SON: non entendu
branches: templiers-1520

Pré-vol (2026-12-09 09:52, agent ELROND-0947, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Elrond, main 57030ce8) : `preflight.ps1 crusade_cooldown -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond -AllowUncommitted` PASS (52 s de scénario, 3 PNG ; le temps de 191 s du pré-vol compte 137 s d'attente de l'éditeur).
Geste : vrai clic gauche sur le Forum (`hol.Mouse.Click`), vraie touche Q (`hol.UI.Key`, arme la visée, journal `Grid: armed mode 103`), vrai clic sur le Forum ennemi (journal `RpcCrusade: slot 0 call made true troops 6`), vrai clic pour reselectionner ton Forum. Seule la recharge de 300 s est accélérée par `console slomo 20` (16 s d'écran), puis `slomo 1`.
PNG OUVERTS et vus :
- crusade_cooldown_ready : Forum Templier sélectionné, case 4 (Q) = « Croisade » en texte seul, non grisée (journal : `Q=CrusadeCall enabled`, `Q: Croisade`).
- crusade_cooldown_grey : après l'appel, case 4 (Q) = « Croisade 296 s », grisée (journal : `Q=CrusadeCall greyed`, `Q: Croisade 296 s`) ; des croisés sont nés devant le Forum.
- crusade_cooldown_ready_again : après les 300 s de jeu, case 4 (Q) = « Croisade », texte seul, non grisée (journal : `Q=CrusadeCall enabled`, `Q: Croisade`) ; retour à Prêt à 0 s.
NON VÉRIFIÉ : l'infobulle (survol de la case) n'est pas capturée ; le bouton n'a pas été joué à vitesse normale pendant les 300 s (ralenti x20) ; le compte à rebours n'a pas été vu défiler entre 296 s et 0 s (trois états seulement) ; le panneau du scénario retarde d'une capture (note de l'étape précédente sur chaque PNG) ; pas de son ; une partie à deux slots, aucun coéquipier.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Elrond\Tools\Scenarios\play.ps1 crusade_cooldown -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
