# [RÉPONDU 2026-11-30] Malédictions des Légions : elles n'existent pas encore en jeu (GALADRIEL-0932f)

Contexte : la règle « la Tour des nécromanciens renforce les malédictions de 25 % » (HOLNecroTower::CurseStrength, D933) n'avait aucun appelant, et le jeu n'a pas encore de malédiction : le Nécromancien (UnitTypes.csv ligne 23) n'a aucune capacité (ni affaiblissement d'attaque, ni ralentissement, ni drain, ni levée), et la Tour n'est pas non plus une technologie recherchable (aucun état « Tour recherchée » par siège). Posé cette séance : le crochet C++ `UHOLSpecializationSubsystem::CurseStrengthOf(World, Slot, Base, bTourRecherchée)` -> `ScriptCurseStrength` -> règle script, testé ; rien ne l'appelle encore, donc aucun effet visible pour le joueur.

Options pour la suite :
- A (défaut codé, recommandée) : un lot « Nécromancien » dédié : lignes UnitAbilities.csv / Effects.csv des deux malédictions (affaiblissement d'attaque, ralentissement ; durée courte, recharge), lancer par la grille de commandes comme la rage, force lue par CurseStrengthOf ; la recherche de la Tour vient dans le même lot (état par siège, option du palier 2).
- B : d'abord la Tour (technologie recherchable + levée plus rapide, RaiseTimeMs), les malédictions ensuite.
- C : mettre les Légions en attente et passer à autre chose.
- Autre : à préciser.

Conséquences visibles : A donne au joueur Légions ses deux premières capacités de soutien (valeurs à proposer, LQ-9) ; B ne montre rien tant que la levée n'existe pas ; C laisse le crochet sans appelant.

Recommandation : A. Valeur codée : +25 % (HOLLegionsValues::TowerCursePercentMore, une ligne à changer).

Reponse: A (lot Nécromancien) (2026-11-30 ; D951).
