# [À RÉPONDRE] Navigation du chemin de ronde (remparts praticables, Fortifications F12, prio:251)

Contexte : la règle des remparts (qui monte, qui descend, chute, siège) est en script et verte ; l'état « sur le rempart » (tag Mass) et le bonus de hauteur sont en C++ (lot GLORFINDEL-1329). Reste à décider comment une unité MARCHE sur le mur : le navmesh Recast n'a qu'un seul niveau, et la navigation touche `HOLUnitOrderProcessor.cpp`, que Celeborn (walls-1520, portes) tient.

Options :
- **A. Polyligne propre sans Recast** : `UHOLRampartSubsystem` tient la chaîne des segments de pierre contigus (sommet = hauteur du mur) ; une unité avec le tag suit cette polyligne en 1D, les tours et portes sont les points d'accès. En jeu : l'unité monte par la tour, marche visiblement le long du mur, redescend par une tour ; testable en script par les distances ; 1 build.
- **B. Deuxième agent / NavData Recast avec liens aux tours** : fidèle au moteur, mais lourd (2e NavData, reconstruction à chaque segment posé ou détruit), long à stabiliser.
- **C. Pas de marche réelle** : l'unité est téléportée en haut / en bas par la tour. Le moins cher ; le joueur ne voit pas l'unité marcher sur le mur.
- **D. NavArea posée sur le dessus des segments + liens aux tours** (procédé des places de porte de walls-1520, `HOLGateNav.h`) : à évaluer APRÈS la fusion de walls-1520.
- **Autre**.

Recommandation : **A** (minimal, un build, testable sans éditeur). À ne lancer qu'après la fusion de walls-1520 (conflit sur `HOLUnitOrderProcessor.cpp`).

Valeur par défaut codée : aucune navigation sur le mur (le tag est posé par `SetOnRampart`, rien ne déplace l'unité sur le mur) ; la valeur A est le défaut proposé quand le lot navigation sera ouvert.

Reponse: A (polyligne UHOLRampartSubsystem, montee et descente par les tours ; apres la fusion de walls-1520) (2026-12-11, utilisateur, interface de choix).

Reponse 2 : la Porte de pierre (StoneGate) est AUSSI un point d acces au chemin de ronde, comme les tours (IsAccessPoint(n"StoneGate") + 1 test ; point 3 de PLAN-251-RAMPART-NAV.md) (2026-12-11, utilisateur, interface de choix).
