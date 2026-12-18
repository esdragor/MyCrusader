# [À RÉPONDRE] Mesh provisoire des 6 bâtiments aux DA_Art vides (ARWEN-1330)

Contexte : les 6 bâtiments (BloodAltar, Citadel, CursedCemetery, DamnedPit, FieldChapel, Necropolis) ont un DA_Art vide et s'affichent par la forme bloc et tour de leur ligne `BuildingTypes.csv` (`Shape`). `AHOLBuilding::BuildFinalMesh` (HOLBuilding.cpp) pose le mesh du DA_Art SANS le mettre à l'échelle de l'empreinte (800 à 1600 cm) : un cube du moteur (100 cm) y deviendrait une petite boîte, pire que la forme actuelle. Seule l'Abomination (unité) reçoit un cylindre du moteur dans ce lot.

Options :
- A. Les bâtiments gardent la forme bloc et tour ; seul le DA_Art de l'Abomination a un mesh (défaut codé : `BUILDING_MESH = None` dans `Tools/Editor/make_art_placeholder_meshes.py`).
- B. Un cube du moteur dans chaque DA_Art de bâtiment (`BUILDING_MESH = "/Engine/BasicShapes/Cube.Cube"`) : visible mais 1 m de côté, il faut d'abord un lot C++ qui met le mesh du DA_Art à l'échelle de l'empreinte et de la hauteur.
- C. Un mesh de bâtiment dimensionné à l'empreinte, fabriqué par un script d'éditeur (un StaticMesh par taille d'empreinte : 800, 1200, 1600), puis posé dans les 6 DA_Art.
- Autre : à préciser.

Conséquences visibles : A = rien ne change à l'écran ; B sans C++ = bâtiments minuscules ; B avec lot C++ ou C = bâtiments à la taille de l'empreinte, sans le toit à la couleur du joueur de la forme actuelle.

Recommandation : A maintenant, puis C quand un bâtiment reçoit son vrai modèle (les 6 DA_Art vides ne causent que l'avertissement « no mesh » côté unités, pas d'erreur côté bâtiments).

Valeur par défaut codée : A (`BUILDING_MESH = None`, une ligne à changer).

Reponse (utilisateur, 2026-12-18 11:5x) : A = les 6 bâtiments gardent la forme bloc et tour (BUILDING_MESH = None). Décision D1074 (Docs/Sujets/VisuelEtAnimations.md).
