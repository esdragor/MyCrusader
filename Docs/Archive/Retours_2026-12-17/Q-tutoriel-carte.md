# [RÉPONDU] Tutoriel scénarisé : quelle carte ? (prio:311, CELEBORN-1322, 2026-12-17)

**Contexte.** Le tutoriel se lance par le chemin de l'Escarmouche guidée (`hol.UI.NewGame.Launch <fichier>`). Ce chemin n'accepte que les cartes de la table (`UHOLNewGameScreen::SetConfig`, `HOLNewGameScreen.cpp:549` : une carte inconnue devient Plaine) ; une carte de la table (`Tools/Data/Maps.csv`, reflétée en C++ `HOLMapRules.cpp` et dans le gestionnaire `LobbyRules.cs`) doit exister dans les **cinq tailles** (test `Map.Table`), entre dans la liste de cuisson, et **apparaît dans la liste de l'écran Nouvelle partie et dans les salons multijoueurs**.

**Options.**
- **A. Plaine, petite taille, comme l'Escarmouche guidée (valeur codée)** : rien de neuf à générer ni à cacher ; la carte du tutoriel est déjà listée comme provisoire (Placeholders.txt). Le joueur ne voit aucune différence aujourd'hui (la carte « dédiée » serait une copie de Plaine).
- **B. Carte « Tutoriel » dans la table** : ligne dans `Maps.csv` (recette de Plaine), C++ (`HOLMapRules.cpp`) et gestionnaire (`LobbyRules.cs`) en miroir, cinq fichiers générés (~30 Mo), et « Tutoriel » visible dans Nouvelle partie et dans les salons, sauf à les cacher (C++ dans `HOLNewGameScreen.cpp` et C# dans le gestionnaire, à redéployer).
- **C. Carte « Tutoriel » hors de la table** : un fichier unique de petite taille fait par un script à part (comme `make_glade_sweep.py`), et une petite exception C++ dans `SetConfig` qui garde cette carte ; invisible dans les listes. Utile quand la carte aura un vrai dessin propre au tutoriel (zones guidées, ennemi placé pour le chapitre combat).
- **Autre** : à préciser.

**Recommandation : A maintenant, C au lot 2** quand le chapitre combat aura besoin d'une carte dessinée pour lui.

**Valeur codée : A.** Une seule ligne à changer : `HOLTutorialChapters::MapPath()` (`Script/UI/HOLTutorialChapters.as`). La reconnaissance du tutoriel en partie ne dépend pas de la carte (drapeau posé par `hol.Tutorial.Start` sur l'instance du jeu, avec l'IA Initiation).

Reponse: A au lot 1, C au lot 2 (« recommandé », utilisateur, 2026-12-17 13:5x) = D1066 (Docs/GDD/Systemes/15_Interface/Tutoriel.md).
