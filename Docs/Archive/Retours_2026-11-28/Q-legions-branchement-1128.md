# [À RÉPONDRE] Légions : par où commencer le branchement de L9 (les bâtiments n'existent pas encore)

Contexte : les 6 valeurs de D933 (`Script\Factions\HOLLegionsValues.as`) n'ont aucun lecteur de jeu : ni `Source\` ni `Tools\Data\` ne contiennent la Fosse des damnés,
l'Autel de sang, la Tour des nécromanciens, le Nécromancien, un magasin de cadavres de jeu (seul `Presentation\HOLCorpse` existe, décor) ni les malédictions.
`BuildingTypes.csv` n'a aucune ligne de ces bâtiments ; les règles script (`HOLPitEffectRules`, `HOLBloodAltar`, `HOLNecroTower`) n'ont donc rien à interroger.

Question : que fait le lot C++ Légions en premier ?

- **A. Données d'abord.** Un lot ajoute les 3 bâtiments (lignes de `BuildingTypes.csv` Légions, coût, textes fr/en/ja, lignes `Placeholders.txt`) puis le branchement
  suit dans un 2e lot. En jeu : le joueur Légions voit les bâtiments (provisoires) avant tout effet ; aucun effet cassé entre les deux.
- **B. Brancher à l'avance, par le nom de type.** Un pont C++ (modèle `HOLFollowBridge`) compte les bâtiments debout du joueur par nom de type (`DamnedPit`, `BloodAltar`,
  `NecroTower`) et applique le coût du Guerrier et la durée de rage via les valeurs. En jeu : rien ne change tant que les bâtiments n'existent pas ; dès leur ajout aux
  données, les effets marchent sans autre C++. Coût : plomberie inerte livrée avant sa raison d'être, test rouge sur un bâtiment de fixture.
- **C. Tout en un seul lot** (bâtiments + Nécromancien + magasin de cadavres + levée + malédictions + effets). En jeu : le palier 1 à 3 des Légions d'un coup ; build long,
  trop gros pour une séance de 45 appels.
- **Autre :** à préciser.

Recommandation : **A** (puis B comme lot suivant, une fois les noms de type fixés par les données) : un effet branché sur un bâtiment qu'on ne peut pas construire
ne se voit ni ne se teste en jeu.

Valeur par défaut codée : **A** (rien n'est branché en C++ ; les 6 lignes `legions.*` restent dans `Tools\Data\orphan_values_known.txt`, raison inchangée).

Auteur : GALADRIEL-1128e (2026-11-28).
Note (DOCS-1128b, 2026-11-28 12:4x, reponse a « pourquoi du C++ pour B ? » de l'utilisateur) : le cout du Guerrier damne se branche EN SCRIPT, comme l'override du cout des Lices (a87316f, via UHOLProductionSubsystem::GetCost) ; seuls la duree de rage et les maledictions (processeurs Mass par entite et par pas, D836) exigent du C++.
Reponse: A confirme (2026-11-28 12:4x : donnees d'abord, fait sur dawn-honor-sources-1127m ; reporte en D937 du GDD ; ligne [ ] section Galadriel : reparer les 3 tests casses + conflit de donnees avec main (comme SAURON-1128f), puis cout du Guerrier en script)
