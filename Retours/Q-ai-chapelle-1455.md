# [RÉPONDUE : selon le niveau, rien codé] L'IA de l'Aube choisit-elle la voie B (Chapelle de campagne) au palier 1 ?

Reponse: SELON LE NIVEAU. Citation de l'utilisateur (interface de choix), 2026-11-30 vers 17:13, REPONSES-2-1130 : « Selon le niveau (Recommended) : Facile et Normal : B [Chapelle de campagne], la plus simple à jouer pour l'IA. Difficile : A [Bastion de l'Aube], mais seulement quand les effets du Bastion existeront. D'ici là, aucune voie en Difficile, comme aujourd'hui. » PROVISOIRE : précision de l'utilisateur, citation : « IA de l'Aube : en fait, ca reste du temporaire car je te rappelle que l'IA plus tard sera revu selon les milliards de simulations » ; le choix vaut jusqu'à la révision de l'IA à partir des simulations ; seconde précision, citation : « normalement on a deja discuté sur le fait, que quand le jeu sera quasi fini, on lancera enormement de parties et recupererons la data et c'est son raffinement, sa vitesse d'execution...etc qui definira le niveau » ; le choix de voie est un PROVISOIRE, PAS le modèle final des niveaux (celui-ci viendra des données de ces parties) ; « Selon le niveau » reste le choix provisoire, non annulé ; trace de la discussion : `AIInProgress.md:63-69` (IA4 / IA5) et GDD D422 / D329. Enregistré en D961 (GDD.md). RIEN N'EST CODÉ : le choix côté serveur (`StartSpecialization`) et son réglage restent à écrire ; la cvar unique `hol.AI.DawnTier1Lane` proposée plus bas ne suffit pas pour un choix par niveau, forme à concevoir. `ai-chapel-1455` (702ffa4) n'est pas dans main. Les effets du Bastion ne sont ni dans main ni dans `lot-cpp-1455`. Fiche NON archivée (le prochain 0a s'en charge).

Contexte : depuis ELROND-1455 (branche ai-chapel-1455, c3da750), l'IA pose la Chapelle de campagne dès que son siège a la voie B du palier 1 (HOLAIChapel.as, branché dans HOLAIBrain.as, 3b6). Mais aucun script de `Script\AI` ne choisit une voie de spécialisation : l'IA de l'Aube ne prend donc jamais ni A ni B, et la règle reste inerte tant que rien ne choisit.

Question : que choisit l'IA de l'Aube au palier 1 (option A = Bastion de l'Aube, option B = Chapelle de campagne) ?

- A : toujours A (Bastion de l'Aube) : l'IA ne pose jamais la Chapelle, la règle est inerte (comportement actuel).
- B : toujours B (Chapelle de campagne) : l'IA pose une Chapelle (150 bois) et profite de la voie ; elle ne pose pas le Bastion.
- C : selon le niveau (Facile = B, Normal / Difficile = A ou l'inverse) ou au hasard par partie.
- Autre.

Recommandation : B pour Facile et Normal (la Chapelle est la voie la plus simple à jouer pour l'IA), A pour Difficile une fois que les effets du Bastion existeront (ils sont en C++, lot de la séance).

Valeur par défaut codée : AUCUN choix (l'IA ne choisit pas de voie, comportement inchangé). Le réglage (cvar `hol.AI.DawnTier1Lane`, -1 = pas de choix, 0 = A, 1 = B) n'est PAS encore codé : l'appel de choix (`StartSpecialization` côté serveur avec le palier du joueur et le Forum fini) reste à écrire après ta réponse.
