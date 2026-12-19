# [À RÉPONDRE] IA volcan Difficile : comment attirer l'armée ennemie sur un tracé ? (ELROND-2215, prio:62, D427)

Contexte : le GDD (Volcan.md, « L'IA et le volcan », D427) dit « en Difficile, elle attire l'armée ennemie sur un tracé juste avant l'éruption » sans dire QUI sert d'appât, QUAND il part ni COMMENT il se sauve. Les ordres existent déjà en script (`HOLAIOrder::IssueAIMoveOrder`, `IssueAIVolcanoEvacuation` ; tracés lus par `HOLVolcano::GetSiteLayout`), mais `HOLAIBrain.Think` finit par l'évacuation de TOUTES les unités du couloir : un appât y serait rappelé tout de suite.

## Question 1 : qui sert d'appât ?
- **A.** Un seul soldat rapide (cavalerie légère si l'IA en a, sinon un fantassin), choisi parmi l'armée de l'IA ; départ à l'alerte (Warning) quand une armée ennemie est à moins de 60 m d'un tracé ; il se place sur le tracé, au bord de la vue ennemie, puis repart à 15 s de la lave. Conséquence : peu de risque pour l'IA ; l'ennemi suit ou non.
- **B.** Un petit groupe (3 soldats) avec le même déroulé. Conséquence : l'ennemi y croit plus (une vraie escarmouche) ; l'IA peut perdre le groupe si l'évacuation arrive trop tard.
- **C.** Un Paysan (appât peu cher). Conséquence : jamais de perte militaire ; l'ennemi poursuit moins volontiers un Paysan.
- **Autre.**

Recommandation : **A**. Valeur par défaut à coder (un réglage `FHOLAIVolcanoData`, une ligne à changer) : **A**, `BaitUnits` = 1, `BaitLeaveSeconds` = 15, Difficile seulement.

## Question 2 : l'appât et l'évacuation
- **A.** L'appât est exempté de l'évacuation d'alerte jusqu'à `BaitLeaveSeconds` avant la lave (demande un paramètre de plus à `EvacuateOwner`, donc du C++ : lot C++).
- **B.** L'évacuation reste la même ; l'appât est envoyé APRÈS elle, à `BaitLeaveSeconds` + 5 s avant la lave, sur le début du tracé (dehors de la corne) : tout en script, mais la fenêtre d'appât est plus courte.
- **Autre.**

Recommandation : **B** (sans C++). Valeur par défaut codée : **B**.

Par ailleurs, faire repartir les Paysans DÉJÀ au travail vers le gisement neuf demande du C++ : aucun appel ne dit à quelle source un Paysan travaille (`FHOLAISummary` ne porte que `Occupants` par source et `PeasantIds` / `IdlePeasants`). A exposer (lot C++) : la source courante par Paysan (`FHOLAIUnit.GatherSourceIndex`, lu dans `HOLAISummary::Make`).

Reponse (utilisateur, 2026-12-19 09:33, par l'interface de choix) : Q1 = « A : un soldat rapide (Recommande) », Q2 = « B : appat apres l'evacuation (Recommande) ». BaitUnits 1, BaitLeaveSeconds 15, Difficile seulement, tout en script ; deja la valeur codee (ELROND-2240, elrond-appat-2240). Decision D1083 (Docs/GDD/Systemes/12_EvenementsMondiaux/Volcan.md) ; aucun code (REPONSES-0933).
