# [À RÉPONDRE] Tour des nécromanciens : le test de la grille attend « palier 1 » et une technologie jouable (GALADRIEL-1726)

Contexte : `Test_LegionsNecropolisGrid` (Script\Tests\HOLLegionsData_Test.as:186, branche legions-1520) est ROUGE au lancement (after_commit, 2026-12-01 17:3x) sur deux assertions, L215 « tier 1, rich, a finished Necropolis: the Tower goes through » et L218 « tier 0: the Tower is refused (from tier 1) ». La donnée (Tools\Data\Technologies.csv:28) porte `NecroTower` avec MinTier=1 et Implemented=False (« Bientôt », bloc NotImplemented, HOLCommandGridAction.as:117) ; la fiche Necropole.md:28 et le journal du 2026-12-01 (D957, D1008) disent MinTier=2 (palier 2). Le test et la donnée se contredisent sur le palier, et la technologie n'est pas encore jouable : je n'assouplis pas le test et je ne change pas la donnée.

Question : que doit porter `NecroTower` pour que ce test passe ?
- A : MinTier=2 et Implemented=True ; le test est réécrit en « palier 2 passe, palier 1 refusé » (recommandé : suit D957 et D1008, les technologies de palier 2 ont MinTier=2).
- B : MinTier=1 et Implemented=True ; le test reste tel quel (le palier 1 ouvre la Tour ; contredit la note du 2026-12-01).
- C : Autre (à préciser).

Recommandation : A, avec la tâche prio 60 « Tour des nécromanciens, choix gratuit au Forum » (D1008) qui change de toute façon ce palier.
Valeur par défaut codée : la donnée reste MinTier=1 / Implemented=False et le test reste rouge (aucun changement par cet agent).

Note sur l'âge de la Nécropole (même tâche) : `Test_LegionsNecropolisRow` est VERT, la donnée (BuildingTypes.csv:25) et le test (HOLLegionsData_Test.as:176) portent tous deux Age=0 ; D957 (« âge 1, case 11 ») donnerait Age=1. Pas de rouge pour cette raison, donc rien changé ; l'écart reste signalé par Necropole.md:37.
Statut 2026-12-01 (GALADRIEL-1818) : D1008 tranche MinTier=2 mais la technologie reste non jouable sans C++ (effet stats et RaiseTimeMs = lot C++) ; rien change, test laisse ROUGE (valeur par defaut). Le MinTier=2 revient a la tache prio 60 Tour des necromanciens.
Réponse : A (l'utilisateur, 2026-12-01 vers 19:15, par AskUserQuestion) = D1026 ; reporté dans Docs\GDD\Factions\LegionsNoires\Necropole.md.
