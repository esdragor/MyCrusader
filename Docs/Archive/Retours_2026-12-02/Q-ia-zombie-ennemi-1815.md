# [À RÉPONDRE] IA : un Zombie ennemi est-il une menace ? (GALADRIEL-1815, DIAG-ZOMBIE-2305)

Contexte : l'IA ignore comme menace les travailleurs ennemis (`HOLAIWorker::IsEnemyWorker`, `Script/AI/HOLAIWorker.as`, lu par `HOLAIArmy::IsThreatening`) : jusqu'ici seulement le Paysan (Aube) et le Frère convers (Templiers). Le Zombie (travailleur des Légions, 35 PV, attaque 3, gratuit, D987) n'y figurait pas : une IA qui voit un Zombie ennemi près de sa base se défend, se regroupe et fuit comme devant un soldat.

- **A (recommandé, valeur codée)** : le Zombie est un travailleur ennemi comme les deux autres, donc pas une menace. En jeu : l'IA ne bat plus en retraite ni ne rassemble l'armée devant un Zombie isolé qui récolte ou éclaire ; un groupe de Zombies qui attaque sa base n'est pas non plus vu comme menace avant qu'un soldat arrive (comme pour des Paysans).
- **B** : le Zombie reste une menace (comportement d'avant). En jeu : l'IA réagit à chaque Zombie ennemi près de sa base, y compris un simple récolteur ; contre les Légions le rassemblement se déclenche très souvent (le Zombie est gratuit, il y en a beaucoup).
- **Autre** : seuil par nombre (menace seulement à N Zombies groupés).

Recommandation : A (cohérence avec les deux autres travailleurs ; un Zombie récolte, il ne mène pas une attaque).

Valeur par défaut codée : A (`IsEnemyWorker` couvre `TypeOf(n"Legions")`). Pour passer à B : retirer la troisième comparaison de `IsEnemyWorker` (une ligne). Retrait de capacité au joueur : aucun.
Reponse: A (utilisateur, 2026-12-02) : le Zombie est un ouvrier, pas une menace ; deja code (IsEnemyWorker) ; decision D1031 dans LegionsNoires.md (ENREG-1925)
