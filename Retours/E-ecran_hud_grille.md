# [À ESSAYER] E-ecran_hud_grille : la grille de commandes montre maintenant une ICÔNE dans les cases qui en ont une (Paysan sur le Forum, bâtiments sur le Paysan), avec nom, grisage et infobulle

STATUT : VU À L'ÉCRAN
GESTE: réel      (sélection par clic dans le monde, puis vrai clic souris sur la case A du Forum ; le survol de l'infobulle est aussi à la souris)
SON: non entendu   (lancé avec -nosound)
branches: aucune   (main e8e0ee852 = integ-v6-1235, icônes de cases D1104 déjà dedans)

Pré-vol (2026-12-23 12:58, agent RECETTE-1300, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Arwen, main e8e0ee852) : `preflight.ps1 ecran_hud_grille -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` PASS (37 s, 6 PNG, aucun HUD qui en cache un autre, Sanity OK).
PNG OUVERTS et vus (les 2 qui montrent les icônes ; les 4 autres sont inchangés de la recette précédente, PASS au pré-vol) :
- hud_grille_forum : Forum sélectionné, grille 3 x 4 sous le panneau Forum : la case A "Paysan" a une ICÔNE (silhouette bleue sur fond sombre) au-dessus du libellé ; les cases W "Cloche d'alarme améliorée" et X "Levée de la garnison" sont sombres avec "Bientôt", SANS icône ; les autres cases vides.
- hud_grille_paysan : 5 Paysans sélectionnés : cases S "Arrêt" et V "Tenir" allumées sans icône ; les quatre palettes de bâtiments (paliers I à IV) montrent une icône par case : Maison, Camp de bûcherons, Camp de mineurs, Moulin, Caserne, Champ de tir, Palissade, Tour de guet en bois, Ferme (icône dorée propre), Sanctuaire de l'Aube, Porte de palissade ; paliers II à IV grisés. Chapelle de campagne (V, palier I) SANS icône.
À regarder : (1) l'icône des bâtiments est presque la même pour tous (socle bleu : forme d'attente) ; (2) quand le libellé tient sur 2 lignes (Camp de bûcherons, Champ de tir, Sanctuaire de l'Aube, Porte de palissade) il chevauche le bas de l'icône (lisibilité) ; (3) la case Chapelle de campagne et les cases "Bientôt" n'ont pas d'icône.
NON VÉRIFIÉ : les icônes des unités produites par les autres bâtiments (Caserne, Écurie...), les cases de héros (A Rangs et Z Bannière ont une icône, E Rempart n'en a pas : vu sur une copie de hero_cells_dawn, non listée), le rendu en anglais et en japonais.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 ecran_hud_grille -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen`
Durée : environ 2 min (6 étapes, Entrée = étape suivante). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Réponse :
