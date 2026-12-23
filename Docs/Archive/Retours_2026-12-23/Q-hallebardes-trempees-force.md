# [À RÉPONDRE] Hallebardes trempées : de combien le Hallebardier frappe-t-il plus fort l'infanterie lourde ?

Agent : ARWEN-0200 (2026-12-23). Contexte : le GDD dit seulement « Hallebardier : bonus contre l'infanterie lourde accru » (Docs\GDD\Systemes\11_Technologies.md, ligne Aube ; D393 ne donne aucun chiffre). Le code prend 10 % (Tools\Data\Technologies.csv, ligne TemperedHalberds, colonne Percent) ajoutés à l'attaque (HOLTechnology::GetVersusAttackPercent -> HOLCombat::GetDamage). Mesuré en jeu (ARWEN-0130) : Hallebardier -> Homme d'armes 12 puis 12,8 (+0,8, soit +6,7 % du coup) ; le Hallebardier a Attack 8 et un bonus de catégorie HeavyInfantry de 8, donc « +10 % de l'attaque de base » et « +10 % du bonus » donnent le même +0,8.

Options :
- A. Garder 10 % (+0,8 sur 12, coup à 12,8). Effet discret : la recherche de 30 s (100 nourriture, 100 or) bloque la file de la Caserne pour un gain de 6,7 %.
- B. 10 % du coup final contre l'infanterie lourde (12 -> 13,2, +1,2). Plus lisible pour le joueur (« +10 % » = +10 % de dégâts visibles) ; même ligne de la table, autre point d'application dans le calcul.
- C. 25 % du bonus de catégorie (bonus 8 -> 10 : 12 -> 14, +2,0, +16,7 %). Vraie technologie de contre, le Hallebardier devient net contre les Hommes d'armes.
- Autre : un chiffre de votre choix.

Recommandation : B si l'attente du joueur est « +10 % de dégâts », C si la technologie doit changer les matchs ; A seulement si elle doit rester mineure.

Valeur par défaut codée : A (10 %, colonne Percent de TemperedHalberds dans Technologies.csv ; une ligne à changer pour la valeur, le point d'application B demande un changement de script/C++ dans GetVersusAttackPercent).
Reponse (utilisateur, 2026-12-23, par l'interface de choix, REPONSES-1026) : « B : +10 % du coup (Recommandé) ». +10 % du coup final du Hallebardier contre l'infanterie lourde (contre un Homme d'armes : 12 -> 13,2), même colonne Percent = 10 de TemperedHalberds, autre point d'application (`HOLTechnology::GetVersusAttackPercent` / `HOLCombat::GetDamage`). PAS le défaut A : non codé. Décision D1105 (Docs/GDD/Systemes/11_Technologies.md) ; tâche 11_Technologies.md prio:131 (Hallebardes trempées, test rouge d'abord) (REPONSES-1026).
