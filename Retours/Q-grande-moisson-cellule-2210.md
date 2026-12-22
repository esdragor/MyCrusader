# [À RÉPONDRE] Grande Moisson : recharge et coût de la cellule du kit niveau 10

Contexte : la Grande Moisson (Seigneur damné, niveau 10, D36, D55, D681 (2), D1089) est branchée en monde ; la commande serveur `ServerCastGreatHarvest` (CELEBORN-2150b) la lance avec une règle niveau 10 + vivant + recharge. La fiche ne donne ni recharge ni coût.

Question 1 : quelle recharge pour la Grande Moisson ?
- A : 120 s (comme le Dernier Rempart du Paladin) [défaut codé : `hol.DamnedLord.GreatHarvestCooldownSeconds` = 120].
- B : 60 s (plus fréquente, l'ultime sert à chaque bataille).
- C : 180 s (une fois par grande bataille).
- Autre : à préciser.
Conséquence en jeu : c'est le nombre de fois où le Seigneur peut exécuter les unités blessées pendant une même bataille.
Recommandation : A.

Question 2 : un coût en plus de la recharge (ressource ou PV du Seigneur) ?
- A : aucun coût, recharge seule [défaut codé].
- B : un coût en PV du Seigneur (identité « attrition » : il paie pour récolter).
- C : un coût en ressource (or).
- Autre : à préciser.
Recommandation : A (le soin des exécutions rembourse déjà le Seigneur).
