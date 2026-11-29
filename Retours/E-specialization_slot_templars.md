# [À ESSAYER] E-specialization_slot_templars : le bouton « Spécialisation : à choisir » est là, dans le panneau de faction, chez les Templiers qui n'ont aucune jauge

STATUT : VU À L'ÉCRAN   (3 PNG ouverts et vus par ARWEN-1435c ; le pre-vol PASS lui-meme est celui d'ELROND-1435b, sortie non lue par ARWEN-1435c)
GESTE: réel      (vrais clics souris `hol.Mouse.Click SpecButton` puis `SpecOption0`, comme specialization_slot)
SON: sans objet   (aucun son)
branches: spec-voie-1435

Avant le correctif (cc8c533 -> e765f11, ELROND-1435a) : hors Aube le panneau de faction etait cache faute de jauge, donc le bouton de voie (SP3, D823 = B) aussi ; le test rouge cc8c533 (SlotHasButton) a ete vu rouge 15:04 (2542/2543), vert avec e765f11 (`HOLSpecializationSlot::SlotHasButton` nourrit `HOLFactionSlot::FromGameState`, `Script\UI\HOLGameScreenScript.as` RefreshFactionSlot).

Scenario : `specialization_slot_templars` (.txt .json .look), commite par ELROND-1435b sur spec-voie-1435 (faa6108, e0ebade 15:23) ; Templiers slot 0 humain, `hol.Cheat.Tier 1`, vrais clics SpecButton puis SpecOption0, attente reelle de 30 s, 3 captures ; environ 1 min.
PNG OUVERTS et vus (C:\Users\baudo\Documents\HeroesOfLiberty-Elrond\Saved_Tests\Screenshots\WindowsEditor\HOL\) :
- specialization_slot_templars_before.png : forum Templier bleu ; en bas a gauche, le bouton gris « Spécialisation : à choisir » (texte entier) dans le panneau de faction, SANS jauge ni ligne de pouvoir au-dessus (seule une barre vide fine au-dessus du bouton) ; aucun panneau de voies ouvert ; panneau Heros « Niveau 1 » dessous.
- specialization_slot_templars_during.png : le bouton, la barre bleue de progression (debut), « 28 s », puis « Voie A du palier 1 (annuler) » (bordure doree), « Voie B du palier 1 », « Voie C du palier 1 » ; toujours aucune jauge.
- specialization_slot_templars_after.png : la ligne « Spécialisation : Voie Fer (palier 1) » dans le panneau de faction, le bouton, la barre et les voies ne sont plus affiches. ECART : le .look de `specialization_slot_templars` dit « Voie A (palier 1) », l'ecran dit « Voie Fer (palier 1) » (nom de la voie A des Templiers) : a corriger dans le .look par ELROND-1435b si pas deja fait (e0ebade parle de « Voie Fer »).
Note : le panneau de scenario recouvre le haut de l'image (texte de la note) ; l'IA adverse est « Normal » (`IA Normal 2` en haut a droite), pas gelee : elle ne gene pas la minute de l'essai.
NON VÉRIFIÉ : le preflight PASS (non lu), la Voie B / C, le palier 2 (un seul palier forcé), les Templiers en partie complete (palier 1 forcé par triche).
Recette RECETTE-1435 (2026-11-29 17:2x, agent RECETTE-1435, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel, branche recette-1435 = main a173da7, binaire reconstruit 17:17 (build PASS 158 s, Get-StaleBinaryProblem vide)) : `preflight.ps1 specialization_slot_templars -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel` PASS (53 s, Sanity OK, aucun panneau de HUD ne se recouvre) ; les 3 PNG du .look OUVERTS et vus : before (bouton gris « Spécialisation : à choisir » entier, SANS jauge, aucun panneau), during (barre bleue, « 28 s », Voie A (annuler) bordure dorée, Voie B, Voie C), after (« Spécialisation : Voie Fer (palier 1) », bouton, barre et voies disparus ; l'écart Voie A / Voie Fer de la fiche d'avant est corrigé dans le .look).
Ce qu'il faut regarder : chez les Templiers (aucune jauge) le bouton de spécialisation est là, un clic ouvre les 3 voies, un clic sur la Voie A lance le déblocage de 30 s, puis la voie choisie reste affichée en ligne.
Verdict attendu : OK si le bouton est là sans jauge, les 3 voies s'ouvrent et la voie choisie reste affichée ; BUG sinon.
Commande complète (règle 13, copiable telle quelle, RECETTE-1435) : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel\Tools\Scenarios\play.ps1 specialization_slot_templars -Root C:\Users\baudo\Documents\HeroesOfLiberty-Glorfindel`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
