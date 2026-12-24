# [RÉPONDU 2026-12-24] Retour du heros de l'IA : qu'est-ce que "le front" ? (D1018 etape 3, ELROND-0115d)

Contexte : D1018 dit que l'IA ramene son heros au Centre secondaire le plus proche du front. Aucun document ni code ne definit le point de front.
Aujourd'hui l'IA revient seule a prix 0 (D540) au forum principal s'il est debout (HOLHeroReturnRule.DecideSlot -> HOLHeroReturnQuote::PlaceOf).
Fait : la regle pure `HOLHeroReturn::NearestPlaceToFront(bMainForumStanding, MainForum, OtherForums, Front)` (le forum le plus proche d'un point donne, egalite : principal puis plus petit index), testee, PAS branchee.

## Question : d'ou vient le point de front ?

- **A. Le lieu de mort du heros** : la ou il est tombe, c'est la ou se bat l'IA. Joueur : l'IA ramene son heros pres de la ou il est mort. Demande 1 champ C++ (position de mort dans la fiche du heros) ; deterministe, rien a scanner.
- **B. L'ennemi le plus proche des forums de l'IA** : le point ennemi (unite ou batiment) le plus proche de l'un de ses forums. Joueur : l'IA revient la ou elle est attaquee, meme si son heros est mort loin. Demande un balayage des ennemis a chaque decision (cout par pas, C++ ou pont a exposer).
- **C. Le centre de gravite de l'armee de l'IA** : moyenne des positions de ses soldats. Joueur : l'IA revient la ou son armee se bat, mais une armee en marche tire le point au milieu de nulle part. Demande un pont arme -> point (C++).
- **Autre** : a preciser.

Recommandation : **A** (le moins cher, deterministe, lisible dans les tests ; le heros revient la ou se jouait le combat).

Valeur par defaut codee : AUCUN changement de comportement (l'IA revient au forum principal s'il est debout, sinon au Centre secondaire le plus proche du principal) ; `NearestPlaceToFront` n'est appelee par personne. Le cvar `hol.Hero.AIReturnFront` (0 = comportement actuel) sera ajoute avec le branchement, apres la reponse.
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : A (Recommandé) : le front = le lieu de mort du héros (champ C++ position de mort, branchement de `NearestPlaceToFront`, cvar `hol.Hero.AIReturnFront`). Décision D1121 (`Docs\GDD\Systemes\09_LeHeros\MortEtRetour.md`), tâche prio:15 (travail). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
