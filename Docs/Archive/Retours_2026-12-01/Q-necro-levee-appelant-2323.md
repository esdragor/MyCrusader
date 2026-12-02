# [RÉPONDU 2026-12-01, D1029] La Tour des nécromanciens accélère la levée : la levée existe-t-elle déjà comme action du joueur ?

Contexte (PREP-2316, lecture seule 2026-12-01 23:2x) : D1026 (`Necropole.md:23`) veut `NecroTower` en MinTier=2 et Implemented=True EN MÊME TEMPS que son effet (stats, `RaiseTimeMs`). `HOLNecroTower::RaiseTimeMs` (`Script/Factions/HOLNecroTowerRules.as:16`) et `HOLRaiseRules::CanRaise` / `CompleteRaise` (`HOLRaiseRules.as:33/44`) n'ont aucun appelant hors tests ; GALADRIEL-0953c l'avait noté (« aucun ordre de levée », `Necromancien.md:32`). Aucune ligne du GDD lue (D679, D933, D937, D964, `Necromancien.md`, `GrilleDeCommandes.md`) ne place la capacité « lever un cadavre » en jeu : ni touche, ni case de la grille, ni portée.

Options :
- A. Brancher d'abord la levée comme capacité du Nécromancien (case de la grille, touche à choisir, canal de 3 s, cadavre le plus proche), puis la Tour l'accélère de 25 % (3 s -> 2,25 s, D937) : un lot plus gros (taille M à L, appelant non localisé).
- B. La Tour ne donne que +25 % de malédiction pour l'instant (déjà câblé, `CurseStrengthOf`) et passe à Implemented=True : petit lot, mais la levée accélérée reste sans effet visible, ce qui contredit la lettre de D1026 (« effet = stats + RaiseTimeMs ») ; à confirmer par vous.
- C. Attendre la levée : NecroTower reste `Implemented=False`, `Test_LegionsNecropolisGrid` reste rouge (état actuel, D1026).
- Autre : à préciser.

Conséquences visibles : A = le Nécromancien lève enfin des Squelettes en jeu et la Tour se voit (levée plus rapide) ; B = la Tour se recherche à la Nécropole mais ne change que la malédiction ; C = rien de neuf pour le joueur, la Tour reste grisée « Bientôt ».

Recommandation : C jusqu'à ce que la capacité de levée soit décidée (touche ou case) ; si vous voulez avancer, A (c'est le seul qui respecte D1026 sans exception).

Valeur par défaut : C (comportement actuel ; D1026 : jamais jouable sans effet). Rien n'est codé pour A ni B.

Sources : `Docs/Rapports/PREP-2316.md` §2 et §6 Q2 ; `Docs/GDD/Factions/LegionsNoires/Necropole.md:23` (D1026), `:14`, `:16` (D949, D957) ; `Necromancien.md:9`, `:32` ; `Script/Factions/HOLNecroTowerRules.as:16`, `HOLRaiseRules.as:33/44`, `HOLCorpseRules.as:128`.

Réponse (2026-12-01 23:58, conversation) : « Tour nécromancienne: faire la levée des cadavres en prio » = **A**, en priorité (D1029).
