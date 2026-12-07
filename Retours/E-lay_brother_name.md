# [NE PAS DONNER : gate Essay FAIL] E-lay_brother_name : le nom et l'infobulle du Frère convers (ouvrier des Templiers) en français, anglais et japonais, avec la sélection d'un ouvrier seul

STATUT : LOGIQUE SEULEMENT (gate Essay -Root Arwen = 2 FAIL le 2026-12-07 13:07, voir ci-dessous ; les PNG du 2026-12-07 09:5x sont vus mais la commande ne peut pas être donnée tant que le gate n'est pas PASS)
GESTE: réel (sélection de l'ouvrier seul par un vrai clic sur son corps `hol.Select.ClickUnit 0`, le Forum par un vrai clic `hol.Mouse.Click 0.5 0.5`, le survol de la case A par le curseur virtuel `hol.Mouse.Hover` ; langue par `hol.UI.Language`)
SON: sans objet
branches: essais-1520

Réponse précédente de l'utilisateur (2026-12-03) : REGLAGE (le scénario a timeout, étape 18 jamais venue). CAUSE (ARWEN-0950, 2026-12-07) : l'essai était joué depuis le worktree Elrond (templiers-1520, scénario 74682bb3 = ancien clic `hol.Mouse.Click 0.5 0.66` qui tombe sur le Forum) ; le correctif 545a6f6e (clic `hol.Select.ClickUnit 0`) et bc2f40c0 (`hol.Test.Sanity`) est sur essais-1520. 545a6f6e est maintenant ancêtre de `main` ET de `essais-1520` (`git merge-base --is-ancestor`, ARWEN-1308, 2026-12-07 13:07).

Pré-vol (2026-12-07 09:5x, agent ARWEN-0950, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, scénario bc2f40c0) : `preflight.ps1 lay_brother_name -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` PASS (24 s, sanity audit passed).
PNG OUVERTS et vus : lay_brother_name_fr (bloc « Frère convers », ouvrier seul), lay_brother_tip_ja (infobulle 助修士 + effet ja) ; en/ja du nom et fr/en/ja de l'infobulle vus par ARWEN-1600 (2026-12-03).
Gate (ARWEN-1308, 2026-12-07 13:07) : `session_gate.ps1 -Phase Essay -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen -Essay lay_brother_name` : FAIL « 8 fichier(s) de code different de main (ex. Script/Factions/HOLLaborPitsRules.as) » (les 4 commits Fosses de labeur 46215f28, 0ea89e30, a8e90648, 6c55ad50 ne sont pas dans main : à intégrer avant) ; PASS worktree propre ; PASS binaire du 12:59 >= dernier commit de code du 12:57 ; (le second FAIL, fiche introuvable, est levé par ce fichier).
NON VÉRIFIÉ : rejeu depuis le build fusionné de `main` ; stats du bas après changement de langue (rouge 37e33f80) ; texte japonais non relu par un locuteur.

Commande complète (règle 13, 2026-11-14), À DONNER SEULEMENT quand `session_gate.ps1 -Phase Essay -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen -Essay lay_brother_name` affiche PASS (après intégration des commits Fosses de labeur dans main, `git merge main` dans Arwen et build) :
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 lay_brother_name -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
