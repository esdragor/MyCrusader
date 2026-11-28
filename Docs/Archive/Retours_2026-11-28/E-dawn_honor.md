# [À ESSAYER] E-dawn_honor : tenir un relais donne de l'Honneur à l'Aube (jauge 0 / 100 -> 1 / 100) même si des Lanciers ennemis sont dans le cercle

STATUT : LOGIQUE SEULEMENT   (geste interne : hol.Units.Spawn / Remove ; l'effet est VU À L'ÉCRAN sur 4 PNG, le geste de jeu non)
GESTE: interne
SON: non entendu
branches: aucune   (A5e, 30c5f1d, et le scénario, f77770b, sont dans main depuis integ-119 ; commande jouée depuis Haldir = main)

Pré-vol (2026-11-28 11:24, FARAMIR-1128f, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Faramir, avant et après le retrait des doubles A5a / A5c) : `preflight.ps1 dawn_honor` PASS x2, aucune erreur Angelscript.
PNG OUVERTS et vus :
- dawn_honor_before : le relais neutre (cercle sombre et mince) au centre ; jauge d'Honneur 0 / 100.
- dawn_honor_owned : le cercle du relais à ma couleur, 4 Hommes d'armes dedans, jauge encore à 0.
- dawn_honor_pressure : 3 Lanciers rouges dans le cercle, relais encore bleu, arc rouge qui monte.
- dawn_honor_paid : relais toujours bleu, jauge 1 / 100 avec un trait jaune (l'Honneur vient de la chaîne StepForRelay -> script -> Apply, pas d'un cheat).
NON VÉRIFIÉ : le geste (unités posées par commande, pas par production) ; le son ; le rythme réel (10 s x cadence = 1 Honneur calculé, pas ressenti) ; en réseau (le client n'a pas l'état du plateau).

Commande complète (règle 13, 2026-11-14) : copiable telle quelle (écrite par `essay_command.ps1`).
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 dawn_honor -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir -TimeoutSec 240`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Reponse:
Reponse: OK (2026-11-28 12:4x, joue par l'utilisateur ; fiche close et archivee par DOCS-1128b)
