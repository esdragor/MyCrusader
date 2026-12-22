# [À RÉPONDRE] Q-celeborn-duel-sauts : le scénario du duel du tutoriel (celeborn_duel_en / fr / ja) saute les chapitres 5 et 6 par une commande de développement ; que compte-t-on comme « geste réel » ?

Contexte : celeborn_duel_en joue le tutoriel jusqu'au défi du héros (chapitre 7) ; les clics (Apprendre, Tutoriel, Accepter) et, depuis GLORFINDEL-1915, la marche du héros (touche F4 puis clic droit au centre) sont réels, mais `hol.Tutorial.Chapter 5` et `6` (Script\UI\HOLTutorialChapters.as) sautent « Armée » (Caserne + 3 hallebardiers) et « Combat » (vague à repousser, ~100 s). Les jouer à la main dépasse les 3 min d un essai.

Options :
- A (recommandée) : le saut reste, déclaré dans la fiche (GESTE: interne pour les chapitres 5 et 6) ; l essai donné à l utilisateur est celui du chapitre 7 (défi, Accepter) ; conséquence en jeu : rien ne change, l essai reste court (~5 min de lecture du journal, 1 PNG de la fenêtre de défi).
- B : un second scénario `celeborn_duel_full` joue tout par gestes réels (Maison, Caserne, 3 hallebardiers, vague) avec `waitlog` ; conséquence : ~8 à 10 min de jeu, hors du plafond de 3 min des essais, mais il prouve le tutoriel de bout en bout.
- C : un réglage de développement (cvar) qui avance les chapitres 5 et 6 par les vraies conditions avec ressources données (Cheat.Resources) et temps de construction réduit ; conséquence : ~3 min, mais la file de construction n est plus celle du joueur.
- Autre : à dire.

Recommandation : A. Valeur par défaut codée : A (les sauts restent, `GESTE: interne` pour le saut, `réel` pour le défi).
Reponse (utilisateur, 2026-12-22, par l'interface de choix, REPONSES-2212) : « A : saut déclaré (Recommandé) ». Les sauts `hol.Tutorial.Chapter 5` et `6` restent, déclarés `GESTE: interne` ; l'essai donné est celui du chapitre 7 (défi, Accepter, `GESTE: réel`) : défaut codé, aucun changement. Décision D1095 (Docs/Sujets/OutilsEtProcessus.md) ; OutilsEtProcessus prio:322 fermée (REPONSES-2212).
