# [À RÉPONDRE] Dans quel bâtiment des Légions s'entraîne l'Abomination ?

Contexte : la Fosse de suture (technologie du palier 3, `Technologies.csv`, bâtiment `Necropolis`) débloque l'Abomination (D184), mais l'Abomination n'est dans la colonne `Produces` d'aucun bâtiment de `Tools\Data\BuildingTypes.csv` : la file de production la refuse sans la Fosse (code 7) et la grille la grise (L11), mais aucune case n'apparaît jamais. Le GDD (`Docs\GDD\Factions\LegionsNoires.md`, ligne du palier 3) ne dit pas où elle sort.

Options
- A. Nécropole (`Necropolis`) : elle produit déjà le Nécromancien (cellule 0 de sa grille) et recherche déjà la Fosse de suture ; l'Abomination est sa 2e case (cellule 1), grisée tant que la Fosse n'est pas finie.
- B. Fosse des damnés (`DamnedPit`) : bâtiment du palier 2 (« la chair »), qui ne produit aucune unité aujourd'hui ; l'Abomination en deviendrait la seule case. Le palier 3 demanderait alors d'avoir bâti la Fosse des damnés.
- C. Autel de sang (`BloodAltar`) : bâtiment avancé loin de la base, qui forme déjà les Guerriers Damnés et la Lance ; l'Abomination y sortirait près du front (3e case).
- Autre : un bâtiment à préciser (Cimetière maudit, nouveau bâtiment...).

Conséquences visibles
- A : un seul bâtiment pour toute la ligne « chair » (Nécromancien, Abomination, recherche de la Fosse) ; l'Abomination sort au pied de la base, loin du front (le GDD dit « le tuer loin des Nécromanciens » : les Nécromanciens sont ici, donc l'éclatement en cadavres se nourrit tout de suite). La grille de la Nécropole passe de 1 à 2 unités (limite : 8).
- B : le joueur doit bâtir un bâtiment de plus pour finir ; la Fosse des damnés cesse d'être un pur bonus passif.
- C : l'Abomination sort près du front et bien en dehors de la base : plus agressif, mais l'Autel est fragile (règle anti-rush D22).

Recommandation : A (aucun bâtiment de plus, cohérent avec la recherche déjà placée à la Nécropole).

Valeur par défaut codée : A. Colonne `Produces` de `Necropolis` dans `Tools\Data\BuildingTypes.csv` : `("Necromancer","Abomination")` (une ligne à changer, puis `regen_tables.ps1`). Test : `Test_NecropolisGridHasTheAbominationCell` (`Script\Tests\HOLAbominationRules_Test.as`).

Reponse: A (Necropole, 2e case ; defaut deja code) (2026-12-11, utilisateur, interface de choix).
