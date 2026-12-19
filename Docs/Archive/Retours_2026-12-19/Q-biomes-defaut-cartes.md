# [À RÉPONDRE] Biomes B4 : quel biome « par défaut » pour chacune des huit cartes ?

Contexte : le premier choix de la liste des biomes du salon est « Défaut : <biome de la carte> » (D660, Q1 = B). Il faut donc un biome par carte dans la colonne `Biome` de `Tools/Data/Maps.csv` (ajoutée par SAURON-2250, branche `sauron-biomes-2250`). Les cinq biomes : `fresh_grass` (herbe fraîche), `dry_steppe` (steppe sèche), `autumn` (automne), `dark_forest` (forêt sombre), `snow` (neige). Ce choix ne change PAS le rendu : « Défaut » laisse la carte garder son ambiance actuelle (`ambience.py`) ; seul le LIBELLÉ du salon dit quel biome ressemble le plus à la carte.

Valeur par défaut codée (une ligne par carte à changer dans `Maps.csv`, le test `Tools/Tests/map_table_test.py` accepte n'importe quelle clé des cinq) :

| Carte | Biome proposé |
|---|---|
| Plaine | fresh_grass |
| La Steppe | dry_steppe |
| L'Arrière-pays | fresh_grass |
| El Dorado | dry_steppe |
| Les Cols | snow |
| La Forêt profonde | dark_forest |
| Les Gués | fresh_grass |
| La Couronne | autumn |

Options :
- **A** : garder cette table (proposition par le nom et l'ambiance de chaque carte). Le salon affiche par exemple « Défaut : Neige » sur Les Cols.
- **B** : tout en `fresh_grass` sauf la Steppe (`dry_steppe`) et la Forêt (`dark_forest`) : seules les cartes dont l'ambiance est franchement différente ont un libellé particulier ; Les Cols, El Dorado et La Couronne disent « Défaut : Herbe fraîche ».
- **C** : une autre table (dis laquelle).
- **Autre**.

Recommandation : **A** (le libellé annonce ce que le joueur verra ; Les Cols sont froides et bleues, La Couronne a une lumière chaude et dorée dans `ambience.py`, donc `autumn`).

Conséquence si on change d'avis : une cellule de `Maps.csv` par carte, aucun code.

Reponse (utilisateur, 2026-12-19 09:33, par l'interface de choix) : « A : table proposee (Recommande) » : option A. Table des huit cartes gardee, deja la valeur codee dans Tools/Data/Maps.csv. Decision D1082 (Docs/Sujets/VisuelEtAnimations.md) ; aucun code (REPONSES-0933).
