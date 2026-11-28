# [À RÉPONDRE] Paysan : détour résiduel vers une source du bosquet quand les places proches sont toutes prises (GLORFINDEL-1128c)

Contexte : depuis e2faa6c (cvar `hol.Gather.ShortestSpot` 1), un Paysan envoyé à une source prend la place libre dont la marche (chemin navmesh) est la plus courte. Il reste un détour : au rejeu `ai_tower`, le Paysan 12 (source 73) marche 2234 cm pour 1295 cm en ligne droite, parce que c'est la moins coûteuse des places LIBRES de CETTE source (rang 7 sur 11, les proches étant prises ou fermées au navmesh). Le choix de la place ne peut plus rien : la règle à décider est de changer de SOURCE.

| Option | Règle | Conséquence en jeu |
|---|---|---|
| A (défaut codé) | Garder la source choisie, place de coût minimal | Le Paysan peut encore faire un détour autour du bosquet (jusqu'à ~1,7x la ligne droite vu sur ai_tower) mais récolte toujours l'arbre qu'on lui a désigné ; aucun changement de comportement |
| B | Si le coût de la meilleure place libre dépasse un seuil (ex. 1,5x la distance droite), prendre la source voisine du même massif dont la place libre coûte le moins | Moins de détours et de marche à vide ; le Paysan peut récolter un autre arbre que celui visé (le joueur voit un ordre « dévié » sur un arbre voisin du même bois) |
| C | Le Paysan attend à la lisière jusqu'à ce qu'une place proche se libère | Plus de détour mais des Paysans à l'arrêt, risque de blocage si les occupants ne partent jamais |
| Autre | Au choix de l'utilisateur | |

Recommandation : B pour les ordres de l'IA seulement (l'IA ne désigne pas un arbre précis), A pour les ordres du joueur ; à coder derrière un cvar (`hol.Gather.SwitchSource`, 0 = A), C++ dans `HOLGatherProcessor.cpp` (lot C++ de la séance suivante).

Valeur par défaut codée : A (rien de plus à faire ; `hol.Gather.ShortestSpot 1` déjà en place, `0` rend l'ancienne règle « première place de l'anneau »).

Mesure (GLORFINDEL-1128c, rejeu `ai_tower` joué jusqu'au bout des 330 s, Sanity OK 2687 pas) : 264 lignes `Gather spot`, coût de marche total 174850 cm pour 134015 cm en ligne droite (x1,30), pire cas x3,36 (unité 10, source 70, place de rang 8 sur 11 : 2167 cm pour 645), 99 lignes `Gather zig`, 0 `Gather miss`. Les pires cas sont toujours des places de rang 8 à 10 sur 11 (les proches sont prises ou fermées au navmesh).

Données : voir `Docs\Rapports\GLORFINDEL-1128b.md` et `GLORFINDEL-1128c.md` (rejeu `ai_tower`, lignes `Gather zig` / `Gather spot ... cost`).
Reponse: B pour les ordres de l'IA seulement, A pour les ordres du joueur (2026-11-28 12:4x ; reporte en D936 du GDD ; C++ HOLGatherProcessor.cpp, cvar hol.Gather.SwitchSource ; ligne [ ] section Glorfindel)
