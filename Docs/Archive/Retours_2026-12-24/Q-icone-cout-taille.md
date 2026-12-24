# [RÉPONDU 2026-12-24] Q-icone-cout-taille : taille de l'icone de ressource dans la ligne de cout de l'infobulle

Contexte : la ligne de cout de l'infobulle d'une case (UHOLGridCell::ShowCost, Source/HeroesOfLibertyUI/Widgets/HOLGridCell.cpp) dessine l'icone T_Res_* de chaque ressource a la place du carre colore (8 px, MarkerSize) des que la texture est importee. Taille posee : 14 px (`CostIconSize`, HOLGridCell.cpp:30), a peu pres la hauteur du texte du montant ; la case de commande elle-meme fait environ 32 px. Les textures T_Res_* ne sont pas encore importees (assets) : aujourd'hui le joueur voit toujours le carre ; la taille ne se juge a l'oeil qu'avec les textures.

Question : quelle taille pour l'icone de la ligne de cout ?

- A (defaut, code actuel) : 14 px, alignee sur la hauteur du texte du montant. Rien a changer.
- B : 12 px, plus discrete, plus proche du carre actuel (8 px) ; la ligne ne grandit pas.
- C : 18 px, icone plus lisible au detriment de la hauteur de la ligne (l'infobulle s'allonge de quelques pixels par ressource).
- Autre : a preciser (valeur en px).

Consequences visibles : seulement la taille de l'icone a cote de chaque montant (bois, or, etc.) dans l'infobulle ; aucune regle de jeu touchee.

Recommandation : A, a rejuger quand les textures T_Res_* seront importees (balayage 12 / 14 / 18 px cote a cote a ce moment-la).
Valeur par defaut codee : A, derriere la constante `CostIconSize` (HOLGridCell.cpp:30), une ligne a changer.

Statut : REPONDU A le 2026-12-24 (REPONSES-1020). Agent : FARAMIR-2047b.
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : A (Recommandé) : 14 px (`CostIconSize`), défaut codé ; aucun travail neuf ; à rejuger 12 / 14 / 18 px quand les `T_Res_*` seront importées. Décision D1126 (`Docs\GDD\Systemes\15_Interface\GrilleDeCommandes.md`). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
