# [À ESSAYER] E-escarmouche-guidee : Apprendre > Escarmouche guidée : la partie guidée se lance, le panneau Objectifs se coche dans l'ordre, l'IA n'attaque pas avant 10 min

STATUT : LOGIQUE SEULEMENT   (écrans et premier objectif VUS À L'ÉCRAN par l'agent ; la partie jouée jusqu'à la victoire ne l'est pas : jamais listé prêt)
GESTE: interne      (le scénario ouvre l'écran par un vrai clic sur Apprendre, puis presse les boutons par `hol.UI.Learn <Bouton>` ; l'escarmouche seule par `hol.Tutorial.GuidedSkirmish`)
SON: non entendu    (-nosound)
branches: aucune

Ce qui reste à jouer (prio:310, Tutoriel.md) : les objectifs en partie longue (panneau Objectifs : paysans 8, puis les suivants ; objectif « palier 1 » = Summary.Tier), et l'IA Initiation qui n'attaque pas avant `hol.AI.InitiationAttackDelay` = 600 s. La carte est Plain (carte d'essai, provisoire) jusqu'à prio:311.

Pré-vol (2026-12-22 22:0x, agent GALADRIEL-2150, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel, main 3558e85a4) : `preflight.ps1 escarmouche_guidee -Root <worktree>` PASS (25 s, 1 PNG) ; `preflight.ps1 ecran_apprendre -Root <worktree>` PASS (22 s, 8 PNG).
PNG OUVERTS et vus :
- escarmouche_guidee_1_objectif : partie lancée (Ordre de l'Aube, Forum, 5 paysans + héros), panneau « Objectifs : Formez : paysans (8) 0/6 » à droite, « IA Initiation 2 » dans le tableau des vies.
- ecran_apprendre_titre : 6 boutons dans l'ordre Jouer, Multijoueur, Factions, Apprendre, Réglages, Quitter.
- ecran_apprendre_ecran : panneau centré « Apprendre » : Tutoriel (actif, doré), Escarmouche guidée, Comment jouer, puis Retour à part ; boutons de même largeur.
- ecran_apprendre_comment_jouer : « Comment jouer » plus grand que « Économie », « 1 / 6 » à la hauteur des boutons Précédent / Suivant ; zone grise vide sous « Économie » (emplacement d'image sans image).
- ecran_apprendre_retour : l'écran Apprendre revient (Comment jouer surligné).
- ecran_apprendre_ferme : l'écran titre seul, Apprendre surligné.
- ecran_apprendre_en : « Learn / Tutorial / Guided skirmish / How to play / Back », rien de coupé.
- ecran_apprendre_ja : « 学ぶ / チュートリアル / ガイド付き小競り合い / 遊び方 / 戻る », aucun carré, rien de coupé.
- ecran_apprendre_escarmouche : la partie guidée lancée depuis l'écran, même panneau Objectifs 0/6.
NON VÉRIFIÉ : aucun objectif coché au-delà du premier ; aucune partie jouée au-delà de 3 s ; le clic réel sur « Escarmouche guidée » (les boutons de l'écran Apprendre ne se pressent pas par `hol.Mouse.Click`, seulement par `hol.UI.Learn`) ; le son ; l'IA Initiation à 600 s ; le Tutoriel scénarisé (prio:311) non essayé ici. Les captures montrent le bandeau « Scénario ... en préparation » et le panneau Triches : propres au mode scénario.

Commande complète (règle 13) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel\Tools\Scenarios\play.ps1 ecran_apprendre -Root C:\Users\baudo\Documents\HeroesOfLiberty-Galadriel`
Durée : environ 3 min pour l'écran, puis jouer la partie guidée tant que tu veux (10 min au plus pour voir l'IA et les objectifs). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
RECETTE ARWEN-0900 (2026-12-23 09:12, worktree Arwen, main c2ed2d631) : preflight escarmouche_guidee PASS (journal Tutorial objectives: 1/6 Formez : paysans (8), notes 2 et 3 posees) ; PNG escarmouche_guidee_1_objectif OUVERT (1920x1080) : Forum Aube entier avec 4 tours et drapeaux bleus, 5 paysans bleus et le heros devant, buissons de baies rouges a droite, panneau Objectifs a droite Formez : paysans (8) 0/6, tableau des vies Vous 2 vies et IA Initiation 2 2 vies, Population 5 / 10, bandeau Scenario en preparation ; conforme a la fiche ; rien de plus joue (le jeu s arrete a 3 s ; objectifs suivants et IA a 600 s non vus) ; LOGIQUE SEULEMENT.
Reponse: OK (utilisateur, 2026-12-23 11:3x, REPONSES-1134 ; joue sur le worktree C:\Users\baudo\Documents\HeroesOfLiberty-Legolas, branche essais-2312 = main 07cb44620 (docs seuls depuis 71519eb76), binaire du 11:01, Get-StaleBinaryProblem vide ; pre-vol PASS d ESSAIS-2312 : Docs\Rapports\LEGOLAS-2312-preflight-escarmouche_guidee.txt et LEGOLAS-2312-preflight-ecran_apprendre.txt du worktree Legolas)
