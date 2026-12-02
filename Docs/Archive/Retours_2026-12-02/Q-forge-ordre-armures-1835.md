# [À RÉPONDRE] IA : dans quel ordre recherche-t-elle les armures de la Forge (Maille / Barde I et II) ? (ARWEN-1835)

Contexte : l'IA recherche les quatre attaques de la Forge, puis (e8abe709, `HOLAITech::DefaultSettings`, `Script/AI/HOLAITech.as:78-82`, vert 2648/2648 le 2026-12-02 18:20) les armures *Maille* (infanterie) et *Barde* (cavalerie) niveaux I et II (II exige I). Le choix de l'ordre n'a pas été tranché par le projet : il est codé par défaut.

- **A (recommandé, valeur codée)** : Maille I, Barde I, Maille II, Barde II (les deux niveaux I avant les deux niveaux II). En jeu : l'IA protège vite ses deux types de troupes ; le niveau II (20 %, D756) arrive plus tard mais pour les deux.
- **B** : Maille I, Maille II, Barde I, Barde II (l'infanterie d'abord, à fond). En jeu : l'infanterie à pied (Lancier, Homme d'armes, Moine, tireurs, D755) encaisse nettement mieux tôt ; la cavalerie reste nue plus longtemps, ce qui la rend fragile contre un joueur qui vise ses cavaliers.
- **C** : Barde I, Barde II, Maille I, Maille II (la cavalerie d'abord). En jeu : utile pour une IA qui joue surtout par raids de cavalerie ; l'infanterie, plus nombreuse, reste sans bonus plus longtemps.
- **Autre** : ordre selon la composition de l'armée (armure de la catégorie la plus nombreuse d'abord).

Recommandation : A (étale le coût, aucune des deux catégories n'est laissée sans protection ; la Maille couvre déjà plus d'unités que la Barde, D755, donc elle passe en premier à chaque niveau).

Valeur par défaut codée : A (quatre lignes `Rule.Order.Add(n"InfantryArmorI")`, `CavalryArmorI`, `InfantryArmorII`, `CavalryArmorII` dans `HOLAITech::DefaultSettings`). Pour passer à B ou C : réordonner ces quatre lignes (une ligne à déplacer par changement) ; le test `Test_AIResearchesTheForgeArmourAfterTheAttackLines` (`Script/AI/HOLAITech_Test.as`) suit l'ordre codé et se met à jour avec. Retrait de capacité au joueur : aucun.
Reponse: Selon l'armee (utilisateur, 2026-12-02) : armure de la categorie la plus nombreuse de l'armee de l'IA d'abord (Maille si l'infanterie domine, Barde si la cavalerie domine), II exige I ; decision D1032 dans 11_Technologies.md (ENREG-1925)
