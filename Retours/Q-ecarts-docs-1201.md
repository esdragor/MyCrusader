# [RÉPONDU 2026-12-01] 35 questions sur des écarts entre les règles et le jeu

Elles viennent du rangement des documents du 2026-12-01 : deux règles se contredisent, ou aucune décision ne tranche. Rien n'a été essayé
en jeu : « le code » veut dire « d'après une lecture du code ». Rien n'est bloqué. **Les questions 1 et 2 (sons) sont fermées (D986) : il en reste 33.** Les bugs dont la règle est claire ont déjà leur tâche.

Pour répondre vite : « comme recommandé », puis seulement les numéros où tu choisis autre chose (par exemple « 4 B, 12 C »).
**Commence à la question 3.**

## Sons et versions publiées (FERMÉ, D986 : les sons seront refaits, plus une priorité)

### 1. [FERMÉE, D986] les versions 0.4.3 et 0.4.4 contiennent le bruit de cheval (D967)

La 0.4.4 est la version proposée aux joueurs. Le CC0 de ce son n'est annoncé que par la personne qui a numérisé les bandes. Détail : `Docs/Rapports/SONS-LICENCES-1201.md`. Retirer une version ne change pas les jeux déjà installés.

- **A.** publier vite une version sans ce son, puis retirer la 0.4.3 et la 0.4.4. Les joueurs passent à la nouvelle version.
- **B.** retirer la 0.4.3 et la 0.4.4 dès maintenant, avant la nouvelle version. Les nouveaux joueurs n'ont plus de version récente en attendant.
- **C.** ne rien retirer ; le son part avec la prochaine version normale.
- **Autre.**

**Recommandation : A, parce que le son disparaît vite sans laisser les joueurs sans version. Rien n'est retiré ni publié sans ta réponse.**

Document : `Docs/Sujets/Audio.md`

### 2. [FERMÉE, D986] Les sons du Champ de tir et de la Caserne, licence non prouvée (D967)

`s_shot6_bow_full` (auteur et licence douteux) et `s_barr6_draw_a` (le CC0 vient du déposant, pas de l'auteur) sont aussi dans la 0.4.3 et la 0.4.4.

- **A.** les retirer dans la même version que le bruit de cheval, le temps de vérifier. Ces deux bâtiments sont muets en attendant.
- **B.** les garder pendant la vérification.
- **C.** chercher tout de suite des remplaçants CC0 sûrs (Kenney, par exemple), à te faire écouter.
- **Autre.**

**Recommandation : A, puis C : c'est la lecture prudente de D967.**

Document : `Docs/Sujets/Audio.md`

## Confirmer d'anciennes réponses

### 3. Sept de tes anciennes réponses, connues par un journal seulement

Les journaux les résument, mais tes mots exacts ou le texte de l'option n'ont pas été retrouvés. Elles n'ont donc pas de numéro. (1) Zombie gratuit, 35 PV, récolte x 0,7, 20 s (2026-11-05). (2) Noms des unités des Légions : Lancier squelette, Garde noire, Archer squelette, Arbalétrier squelette, Cavalier funeste, Bélier d'os, Mangonneau d'os (2026-11-07). (3) Volcan : l'IA Difficile contre-attaque tout de suite quand une grosse armée ennemie tient l'autel (2026-11-02). (4) Les 40 m de l'IA autour de l'autel se mesurent depuis ses bâtiments (2026-11-02). (5) Bâtiment vu en mémoire : teinte gris-bleu aux 3/5 (2026-10-30). (6) Moral du duel : Triomphe +10 / +10, Démoralisé -10 / -10, Hésitation -5 (2026-11-05). (7) Gris du brouillard à la puissance 1,6, essai « works » (2026-11-01).

- **A.** les sept sont justes, elles reçoivent un numéro.
- **B.** tu cites celles qui sont fausses ; les autres reçoivent un numéro.
- **Autre.**

**Recommandation : A si tu les reconnais : ce sont des réponses notées à l'époque dans les journaux.**

Document : `Docs/Sujets/OutilsEtProcessus.md`

## Combat, touches et siège

### 4. Aura et Bannière : pour les coéquipiers aussi ? (D371, D705)

D371 partage les auras et la Bannière entre alliés. D705, plus récente, dit « au propriétaire seul », mais ne nomme que la Diplomatie. Le code ne vise que le propriétaire.

- **A.** propriétaire seul, dans tous les modes. Rien ne change en jeu.
- **B.** coéquipiers compris en partie à équipes, mais pas les alliés de Diplomatie. Deux armées alliées se renforcent côte à côte.
- **Autre.**

**Recommandation : A, parce que c'est la décision la plus récente et le jeu actuel.**

Document : `Docs/GDD/Systemes/07_UnitesCombatEtControle/Moral.md`

### 5. Charge du Cavalier léger : quelles valeurs ? (D672)

D672 donne une charge au Cavalier léger, mais pas la distance de course, le bonus du premier coup ni la recharge. Elle n'a pas été trouvée dans le code ; une tâche attend ces valeurs.

- **A.** la session propose des valeurs de départ, à régler dans un essai.
- **B.** tu donnes les valeurs.
- **C.** pas de charge au prototype (la tâche est retirée).
- **Autre.**

**Recommandation : A, parce que les valeurs se règlent mieux en jouant.**

Document : `Docs/GDD/Systemes/07_UnitesCombatEtControle.md`

### 6. Touche F : Patrouille ou Malédiction du Nécromancien ? (E23, D818, D951, D964)

La Patrouille (pas encore jouable) est prévue sur F pour toutes les unités, et la Malédiction du Nécromancien utilise déjà F. Avec un seul Nécromancien dans la sélection, F lancerait la Malédiction. Parmi les ordres et capacités d'unités lus dans la grille, W, X et C sont libres.

- **A.** la Patrouille garde F et la Malédiction passe sur X ; F ferait toujours la même chose, mais les joueurs des Légions changent une habitude.
- **B.** la Malédiction garde F ; quand un Nécromancien est sélectionné, la Patrouille ne se lance qu'à la souris, dans le panneau des ordres.
- **C.** la Malédiction garde F et la Patrouille passe sur X pour toutes les unités ; aucun conflit, mais cela change D818.
- **Autre.**

**Recommandation : A, parce qu'un ordre commun à toutes les unités doit garder la même touche, et que la Patrouille n'est pas encore branchée : seule la case de la Malédiction est à changer (GetNecroCurseCell), avec les textes et tests qui citent F.**

Document : `Docs/GDD/Systemes/07_UnitesCombatEtControle.md`

### 7. Touche Q avec un Chevalier Vertueux : Défi ou attaque-déplacement ? (E24, D340, D923)

Dès qu'un Chevalier Vertueux est dans la sélection, Q lance le Défi au lieu de l'attaque-déplacement, même pour toute une armée. Les questions sur la touche du Défi ne signalaient pas ce conflit. Parmi les ordres et capacités d'unités lus dans la grille, W, X et C sont libres.

- **A.** le Défi passe sur W et Q reste toujours l'attaque-déplacement ; le Défi change de touche.
- **B.** on garde le Défi sur Q ; avec un Chevalier dans l'armée, l'attaque-déplacement se lance seulement à la souris, dans le panneau des ordres.
- **C.** Q lance le Défi seulement si la sélection ne contient que des Chevaliers Vertueux, sinon l'attaque-déplacement ; Q ne fait donc pas toujours la même chose, et le Défi doit se lancer à la souris dans une armée mêlée.
- **Autre.**

**Recommandation : A, parce que l'attaque-déplacement est un ordre de base de l'armée et doit garder sa touche ; la case du Défi se change à un seul endroit (GetKnightChallengeCell), puis les textes et tests qui citent Q.**

Document : `Docs/GDD/Systemes/07_UnitesCombatEtControle.md`

### 8. Combien de temps le vrai Trébuchet met-il à se monter et à se démonter ? (E25, D735, D869)

Tu avais choisi 8 s puis 5 s pour le Trébuchet. Après un essai fait avec un Mangonneau, tu as demandé 1 à 2 s à chaque fois, et le code utilise maintenant 1,5 s et 1 s. Le Trébuchet n'est pas encore dans le jeu.

- **A.** 1,5 s et 1 s, comme dans le code ; le Trébuchet change vite de position et laisse peu de temps à l'adversaire pour le surprendre.
- **B.** 8 s et 5 s pour le Trébuchet, comme dans ton premier choix ; il est lent à installer et plus vulnérable, et il faut bien choisir sa place.
- **C.** une valeur entre les deux, par exemple 4 s et 3 s, à régler à l'essai du vrai Trébuchet.
- **Autre.**

**Recommandation : A pour commencer, parce que c'est la valeur déjà codée et demandée après l'essai le plus récent sur ces durées ; à revoir quand le vrai Trébuchet sera jouable.**

Document : `Docs/GDD/Systemes/07_UnitesCombatEtControle/EnginsDeSiege.md`

### 9. Dans le vrai jeu, le Mangonneau doit-il se monter avant de tirer ? (E26, D778, D869, D877)

Le Mangonneau a remplacé le Trébuchet pendant les essais du montage. Avec le réglage par défaut, il tire sans se monter, mais une décision plus récente en parle comme d'un engin montable.

- **A.** non, seul le Trébuchet se monte ; le Mangonneau reste mobile et tire sans montage, comme aujourd'hui.
- **B.** oui, le Mangonneau se monte aussi, avec 1,5 s de montage et 1 s de démontage ; il suit moins bien l'armée, et l'adversaire a un court moment pour l'attaquer.
- **Autre.**

**Recommandation : A, parce que le tableau des engins ne demande le montage que pour le Trébuchet et que cela garde une vraie différence entre les deux.**

Document : `Docs/GDD/Systemes/07_UnitesCombatEtControle/EnginsDeSiege.md`

### 10. Mêlée : ignorer un ennemi déjà entouré (E42, D465)

Depuis le correctif du 2026-11-10, la zone de contrôle d'un soldat (D465) ignore un ennemi dont toutes les places sont prises, sauf s'il est déjà sa cible. Ton « ça a l'air bon » portait sur tout l'essai, pas sur ce réglage (`hol.Combat.ZoneSkipFull`, 1 par défaut).

- **A.** garder. Les soldats cherchent une cible libre au lieu de changer sans arrêt de cible.
- **B.** retirer. Un ennemi entouré peut encore attirer un soldat, avec le risque de revoir le bug du 2026-11-06.
- **Autre.**

**Recommandation : A, parce que ce réglage corrige un bug que tu as signalé.**

Document : `Docs/GDD/Systemes/16_OrientationTechnique/ArmeeEtCombat.md`

## Construction et fortifications

### 11. La mêlée abîme-t-elle le Mur de pierre ? (E18, D692, D892)

D692 dit que seul le siège abîme la pierre. D892 a gardé l'option A de la fiche du mur, alors que son option C reprenait cette règle. Aujourd'hui la mêlée abîme le mur (10 Hommes d'armes percent un pan de 1200 PV en une douzaine de secondes, par calcul) et chaque tir fait au moins 1 dégât.

- **A.** D692 s'applique et D892 ne fixe que les chiffres : seul le siège abîme la pierre. Sans Bélier ni Mangonneau, un mur fermé arrête toute armée ; les engins deviennent indispensables.
- **B.** on garde la règle actuelle pour le Mur de pierre : la mêlée l'abîme à plein, un tir fait au moins 1 dégât. Une armée sans engin peut percer, le mur ne fait que gagner du temps ; D692 serait corrigée pour ce mur.
- **C.** la mêlée abîme le Mur de pierre, mais avec des dégâts réduits à chiffrer, et le tir ne lui fait rien. Percer sans engin reste possible, mais lent ; D692 serait corrigée pour ce mur.
- **Autre.**

**Recommandation : A, parce que D692 rend exprès le Bélier et le Mangonneau indispensables, et que la fiche de D892 demandait des chiffres.**

Document : `Docs/GDD/Systemes/06_ConstructionEtBase.md`

### 12. Les héros montent-ils sur les remparts de pierre ? (E19, D24, D694, D892)

D694 : « tous les fantassins et tireurs, pas la cavalerie ni le siège (héros compris) ». La parenthèse peut vouloir dire que les héros montent ou qu'ils sont exclus. Les remparts praticables sont prévus mais pas encore codés (priorité 251).

- **A.** les héros montent avec les fantassins et les tireurs. Un héros peut défendre depuis le mur ; si le mur tombe, il tombe avec les occupants et subit des dégâts.
- **B.** les héros restent au sol, comme la cavalerie et le siège. Ils sont plus exposés en défense et n'ont pas le bonus de hauteur.
- **C.** seuls les héros à pied montent. Un héros à cheval ou sur un dragon reste au sol ; la règle suit la monture, mais elle varie selon la faction.
- **Autre.**

**Recommandation : A, parce que le plan F12 a déjà compris D694 ainsi et que la règle est la même pour toutes les factions.**

Document : `Docs/GDD/Systemes/06_ConstructionEtBase/Fortifications.md`

### 13. Combien rend la porte qui remplace des palissades ? (E20, D915, D921, D953)

Une ligne de 4 palissades coûte 5 Bois, mais la porte (10 Bois) en rend 8, soit 3 de trop : le tout coûte 7 Bois, moins qu'une porte seule. D921 voulait un remboursement partiel ; la fiche de D953 ne comparait pas l'arrondi au prix payé.

- **A.** rendre 50 % du prix réellement payé, arrondi en bas sur le total des pièces retirées. Pour ces 4 pièces, 2 Bois : le tout coûte 13 Bois. Remplacer un mur coûte un peu et ne rapporte jamais ; remplace l'arrondi de D953.
- **B.** rendre exactement le prix payé. Pour ces 4 pièces, 5 Bois : le tout coûte 10 Bois, comme une porte seule. Aucun gain, mais c'est le remboursement total que D921 écartait ; remplace aussi l'arrondi de D953.
- **C.** garder les 2 Bois par pièce de D953. Pour ces 4 pièces, 8 Bois : le tout coûte 7 Bois. Poser des palissades avant la porte revient moins cher que la porte seule.
- **Autre.**

**Recommandation : A, parce que le remboursement reste partiel comme le veut D921 et ne dépasse jamais le prix payé ; le taux de 50 % est une proposition à régler en jeu.**

Document : `Docs/GDD/Systemes/06_ConstructionEtBase/Fortifications.md`

## Templiers

### 14. Voie Pierre : les valeurs de D962 s'ajoutent-elles aux effets de D133 ? (E12, D962, D133, D141)

D133 donne Planter le pavois, la Sape du Frère maçon (qui répare aussi) et le Beffroi qui fait passer les troupes par-dessus le mur. D962 donne pavois -30 % des tirs de face, réparation de 2 % des PV max par seconde, Beffroi +50 % contre murs et portes. La fiche de D962 disait à tort que le GDD ne décrivait pas ces effets ; aucun n'est encore en jeu.

- **A.** les deux ensemble. Le pavois planté réduit de 30 % les tirs de face, le Frère maçon sape et répare à 2 % par seconde, le Beffroi fait passer les troupes et frappe murs et portes à +50 %. Chaque unité garde son rôle propre ; la voie Pierre est la plus forte en siège.
- **B.** comme A, mais les -30 % de face sont permanents et Planter le pavois s'y ajoute (bonus à chiffrer). L'Arbalétrier à pavois résiste aussi en marche ; contre lui, tirer de dos ou venir au contact compte davantage.
- **C.** les valeurs de D962 remplacent les effets de D133. Plus simple, mais ni Sape, ni passage par-dessus le mur, ni pavois à planter ; D331 serait à revoir.
- **Autre.**

**Recommandation : A, parce que D962 se présente comme des valeurs pour les effets de D133 et que D331 a encore besoin de Planter le pavois.**

Document : `Docs/GDD/Factions/Templiers.md`

### 15. Où mettre « Sortir tous » quand le Forum aura une garnison ? (E15, D868, D876, D365, D715)

La case 7 (touche F) est à la fois « Sortir tous » (D876) et la dernière voie de spécialisation du Forum, pour toutes les factions. Le Forum n'a pas encore de garnison, mais D365, D693 et D715 en prévoient une. Sur le Forum, les cases 0 et 1 produisent, la 4 est la Croisade des Templiers ; les cases 2 et 3 sont libres.

- **A.** « Sortir tous » en case 3 (touche R) sur le Forum seulement, case 7 (F) ailleurs. Tout reste visible, mais la touche change pour ce bâtiment.
- **B.** case 3 (touche R) sur tous les bâtiments. Une seule touche, mais la case 3 est déjà une production à la Caserne et au Champ de tir : il faudrait la déplacer si ces bâtiments reçoivent une garnison.
- **C.** garder la case 7 partout. Une seule touche, mais un Forum garni cache la dernière voie : il faut vider la garnison pour la choisir.
- **Autre.**

**Recommandation : A, parce que rien n'est caché et que D876 reste valable sur les autres bâtiments ; à régler avant d'ouvrir la garnison du Forum.**

Document : `Docs/GDD/Factions/Templiers/Commanderies.md`

## Légions

### 16. Fosses de labeur : que remplace « Zombies moins chers », puisque le Zombie est gratuit ? (E03, D677, D126)

Au palier 1, les Légions choisissent entre l'Autel de sang et les Fosses de labeur. Les Fosses promettent des Zombies qui collectent plus vite et coûtent moins cher (D126), mais le Zombie est gratuit depuis ta réponse du 2026-11-05 : la moitié du choix ne ferait rien. Rien n'est encore codé pour les Fosses.

- **A.** collecte plus rapide seulement. Choix simple, mais moins fort face à l'Autel, sauf si le bonus de collecte est plus élevé.
- **B.** collecte plus rapide et Zombies formés plus vite (valeurs à proposer ; 20 s aujourd'hui). Le joueur agrandit plus vite son économie, dans l'esprit « une Légion qui gonfle lentement ».
- **C.** le Zombie redevient payant en bois et en or (D677), et les Fosses baissent ce prix. Le texte d'origine est respecté, mais le début de partie des Légions devient plus lent et ta réponse du 2026-11-05 est annulée.
- **Autre.**

**Recommandation : B, parce que les Fosses gardent deux avantages visibles et que le Zombie reste gratuit.**

Document : `Docs/GDD/Factions/LegionsNoires.md`

### 17. Autel de sang : allonge-t-il les cadavres que le Nécromancien peut relever, ou seulement les corps affichés ? (E04, D679, D952)

Un cadavre utilisable doit durer 75 s (D679), alors que le corps affiché disparaît après 30 s (D463). Aujourd'hui, l'Autel fait passer seulement le corps affiché de 30 à 45 s (D952) ; la levée des cadavres n'est pas encore branchée en jeu.

- **A.** le cadavre utilisable passe de 75 s à environ 112 s (+50 %) près de ton Autel, et le corps reste affiché tant qu'il est utilisable. Plus de Squelettes près du front, et on voit toujours ce qu'on peut relever ; les corps restent plus longtemps à l'écran (coût d'affichage à mesurer).
- **B.** le cadavre utilisable reste à 75 s partout ; l'Autel ne change que l'image (45 s au lieu de 30 s). Aucun avantage au combat, et un cadavre peut être relevé alors que son corps n'est plus visible.
- **C.** le cadavre utilisable dure 30 s, ou 45 s près de ton Autel, comme le corps affiché. Tout se voit, mais le joueur a beaucoup moins de temps pour relever ses morts ; les 75 s de D679 sont remplacées.
- **Autre.**

**Recommandation : A, parce que l'Autel aide vraiment à relever les morts (le +50 % de D933) sans abandonner les 75 s ; les « 45 s » de D952 deviendraient alors environ 112 s.**

Document : `Docs/GDD/Factions/LegionsNoires.md`

### 18. Tour des nécromanciens : comment s'articulent le choix au Forum et la recherche payante à la Nécropole ? (E05, D683, D684, D949, D957)

Au palier 2, les Légions choisissent entre la Fosse des damnés et la Tour des nécromanciens ; un choix de technologie devait être gratuit et appliqué après 45 s (D683, D684). Tu as ensuite fixé une recherche à la Nécropole : 200 nourriture, 200 or, 45 s (D949, D957). Les textes ne disent pas comment les deux vont ensemble.

- **A.** le choix gratuit au Forum (45 s) ferme la Fosse et débloque la recherche payante à la Nécropole (45 s), qui donne l'effet. Comme pour la Fosse, on choisit puis on paie ; la Tour demande 45 s de plus après le choix.
- **B.** lancer la recherche à la Nécropole est le choix : elle ferme la Fosse, sans passer par le Forum pour la Tour. Plus direct (45 s au total), mais les deux options du palier 2 ne se choisissent plus au même endroit.
- **C.** le choix gratuit au Forum donne l'effet après 45 s, sans recherche. Plus simple et gratuit, mais cela annule la recherche payante de D949 et D957.
- **Autre.**

**Recommandation : A, parce qu'elle garde tes valeurs de D949 et le même choix au Forum pour toutes les spécialisations ; D683 (4) serait à préciser, car la Tour serait une technologie payante.**

Document : `Docs/GDD/Factions/LegionsNoires/Necropole.md`

## Aube

### 19. Rempart béni : peut-on le faire maintenant, ou faut-il attendre la suite des fortifications ? (E08, D85, D686, D944)

Ce pouvoir d'Honneur du palier 1 rend un segment de mur invulnérable quelques secondes (D85). Il attendait les fortifications (D686) : la palissade, sa porte, le mur de pierre et la tour de bois existent, mais pas la porte ni les tours de pierre, ni les remparts où les soldats montent. Une pièce de mur ne fait plus que 1 m (D910) : la longueur protégée sera à fixer.

- **A.** le faire maintenant sur les murs existants ; longueur protégée, durée, coût en Honneur et recharge te seront proposés avant le code. L'Aube a un pouvoir au palier 1 pour tenir une brèche, à revoir quand les remparts arriveront.
- **B.** attendre la porte et les tours de pierre ainsi que les remparts praticables. Le pouvoir est réglé une seule fois, mais l'Aube n'en a pas au palier 1 d'ici là.
- **C.** le sortir du prototype. Moins de travail, mais pas de pouvoir au palier 1, et les talents liés à Rempart béni sont à changer.
- **Autre.**

**Recommandation : A, parce que les murs à protéger existent déjà et que l'Aube n'a toujours pas de pouvoir au palier 1.**

Document : `Docs/GDD/Factions/OrdreDeLAube.md`

### 20. Défi du Chevalier : le bouton doit-il aussi rediriger 100 % des dégâts des alliés vers le Chevalier ? (E09, D19, D687, D865, D919)

D687 prévoyait deux effets pour le bouton : provoquer les ennemis et prendre tous les dégâts des alliés proches. Ta réponse « provocation seule » (D919) comparait la provocation au ralentissement, sans parler des dégâts des alliés. En jeu, le bouton provoque, et le passif de 30 % ne change pas pendant le Défi.

- **A.** provocation seule, comme aujourd'hui (le passif reste à 30 %). Effet simple ; le Chevalier prend moins de dégâts, mais les tirs et dégâts de zone sur ses alliés ne sont redirigés qu'à 30 %.
- **B.** provocation et 100 % des dégâts des alliés à 8 m ou moins pendant 8 s, héros exclus (D687). Très protecteur, mais le Chevalier peut mourir vite sans soin ; l'effet demande du C++ et un réglage en essai.
- **C.** provocation et part redirigée plus forte que 30 %, mais inférieure à 100 % (valeur à proposer). Compromis entre les deux, avec un chiffre de plus à régler.
- **Autre.**

**Recommandation : B, parce que c'est l'effet prévu par D687 et que la question de D919 ne demandait pas de le retirer ; à confirmer en essai, car le Chevalier peut mourir vite.**

Document : `Docs/GDD/Factions/OrdreDeLAube.md`

### 21. Moine Lumineux : une unité à part pour l'Aube, ou le Moine actuel renommé ? (E10, D687, D862, D920)

D687 prévoit un Moine Lumineux propre à l'Aube, et le GDD donne le Moine commun aux Templiers. Dans les données, l'unique Moine est réservé à l'Aube, a le Sceau de lumière et s'appelle « Moine ». D920 a gardé ce filtre en réglant la Chapelle, sans demander si les Templiers devaient perdre le Moine commun.

- **A.** créer le Moine Lumineux de l'Aube (Honneur et Sceau) et donner le Moine commun, sans ces bonus, aux Templiers en plus du Frère infirmier. Les Templiers gagnent un soigneur en combat ; demande des données et l'adaptation du code qui reconnaît le Moine, et remplace le filtre du Moine de D920.
- **B.** garder le Moine actuel pour l'Aube et l'afficher « Moine Lumineux » ; les Templiers n'ont que le Frère infirmier. Peu de travail et même jeu pour l'Aube, mais D687 (type à part) et le Moine commun des Templiers (D134) sont à corriger.
- **C.** faire B maintenant, puis créer le Moine commun quand une autre faction en aura besoin. L'Aube a tout de suite le bon nom ; les Templiers attendent leur Moine.
- **Autre.**

**Recommandation : A, parce qu'elle suit D687 et D134 et rend aux Templiers le soigneur commun prévu ; D920 serait à préciser sur ce seul point.**

Document : `Docs/GDD/Factions/OrdreDeLAube/ChevalierEtMoine.md`

### 22. Lumière sacrée du joueur : depuis quoi se comptent les 12 m ? (E11, D890, D891, D897, D900)

Le serveur compte depuis la bannière plantée, sinon le centre de l'armée, sinon le héros ; l'aperçu compte toujours depuis le héros. Le cercle peut donc annoncer une marche alors que le pouvoir part tout de suite. Le refus sans message quand le héros est déjà à portée est un bug à corriger dans tous les cas (D900) ; l'IA garde ses règles (D891).

- **A.** toujours depuis le héros. L'aperçu actuel devient exact et la règle est simple, mais la bannière ne permet plus de lancer loin du héros.
- **B.** depuis la bannière si elle est plantée, sinon depuis le héros. La bannière sert de relais, mais l'aperçu doit montrer d'où part la portée.
- **C.** garder l'ordre du serveur (bannière, centre de l'armée, héros) et corriger l'aperçu. Le pouvoir peut partir loin du héros, mais la portée bouge avec l'armée et se lit moins bien.
- **Autre.**

**Recommandation : A, parce que c'est ce que montre l'aperçu et ce qu'annonçait l'essai auquel tu as répondu OK (« 12 m du héros »).**

Document : `Docs/GDD/Factions/OrdreDeLAube/HonneurEtPouvoirs.md`

## Cartes et volcan

### 23. Cartes avec moins d'arbres que « x3 » (D973)

Cols Grande est à x2, Cols Immense et Arrière-pays Normale à un facteur réduit, parce que x3 ne tenait pas dans les recettes. Aucun accord de ta part n'a été retrouvé.

- **A.** garder ces facteurs réduits. Ces cartes ont moins de bois par joueur que les autres.
- **B.** chercher une recette qui tient x3 sur ces cartes.
- **Autre.**

**Recommandation : A, jusqu'à ce que tu joues ces cartes.**

Document : `Docs/GDD/Systemes/08_Carte/CartesEtRessources.md`

### 24. Sur une future carte, un gué doit-il aussi ralentir les unités ? (E30, D33, D810, D844)

La règle générale prévoit un ralentissement sans en donner la valeur, et les réponses suivantes ne parlent que des 120 % de dégâts reçus. Seule la carte Les Gués a des gués aujourd'hui, et elle ne ralentit pas par décision.

- **A.** pas de ralentissement au gué, sur aucune carte ; il reste un passage étroit où l'on reçoit 120 % des dégâts, partout pareil.
- **B.** un ralentissement ailleurs que sur Les Gués, par exemple à 80 % de la vitesse ; traverser prend plus de temps et expose davantage, mais la règle change selon la carte.
- **Autre.**

**Recommandation : A, parce que le passage étroit et les 120 % de dégâts suffisent à rendre la traversée risquée, avec la même règle partout.**

Document : `Docs/GDD/Systemes/08_Carte/Terrain.md`

### 25. Un seul volcan au milieu de chaque carte, ou des places variées ? (E33, D208, D378, D400, D644)

Les 8 recettes de carte placent un seul volcan au milieu, avec une coulée vers chaque base. Des règles plus anciennes prévoyaient de varier sa place selon la carte et parlaient de plusieurs sites.

- **A.** un seul volcan au milieu partout ; la règle est facile à reconnaître et équitable, mais les cartes se ressemblent davantage.
- **B.** un seul volcan au milieu pour le prototype, puis 1 ou 2 sites placés selon la carte ; plus de variété ensuite, mais il faudra refaire et vérifier chaque carte.
- **C.** varier dès maintenant la place et le nombre des volcans ; plus de variété tout de suite, mais il faut redessiner les cartes, refaire leurs tests et revoir D644.
- **Autre.**

**Recommandation : B, parce que le placement actuel convient au prototype et laisse possible la variété voulue par D378.**

Document : `Docs/GDD/Systemes/12_EvenementsMondiaux.md`

### 26. Que faire du relais du milieu placé sur une coulée de lave ? (E34, D658)

Cela concerne El Dorado Petite et Normale, Les Gués Petite, La Couronne Petite et Normale. La lave n'arrive qu'avec l'option Catastrophe. Sur les trois cartes Petites, ce relais est aussi plus près d'une base, même sans lave : 85 m contre 245 m sur El Dorado.

- **A.** garder ces places ; tenir ce relais devient risqué pendant une éruption, et l'avantage de distance d'un joueur sur les cartes Petites reste.
- **B.** déplacer ces relais hors des coulées à la prochaine régénération et, sur les cartes Petites, à égale distance des deux bases si la place existe ; c'est plus équitable, mais il faut adapter les recettes et vérifier les cartes.
- **C.** garder les relais sur les coulées mais, sur les cartes Petites, les mettre à égale distance des deux bases si la place existe ; le risque de lave reste, sans cet avantage de distance.
- **Autre.**

**Recommandation : B, parce qu'un relais disputé ne doit pas avantager un côté, et que les cartes doivent déjà être régénérées ; si la place manque, te montrer le meilleur emplacement avant de changer la carte.**

Document : `Docs/GDD/Systemes/12_EvenementsMondiaux.md`

### 27. Faut-il montrer l'autel du volcan quand Catastrophe est désactivée ? (E35, D399, D665)

D'après le code, l'autel est dessiné dans tous les modes, mais il ne réveille le volcan qu'avec Catastrophe. Une règle dit « pas d'autel » en standard ; une autre, plus récente, le montre sur chaque carte à volcan sans parler du mode.

- **A.** cacher l'autel sans Catastrophe ; les joueurs ne perdent pas de temps à tenir un autel qui ne fait rien, et le volcan endormi et ses ressources restent.
- **B.** garder l'autel comme simple décor ; le lieu se reconnaît dans tous les modes, mais on peut croire à tort qu'il s'utilise.
- **Autre.**

**Recommandation : A, parce qu'un objet sans effet peut tromper les joueurs et que cela garde ton choix de D399.**

Document : `Docs/GDD/Systemes/12_EvenementsMondiaux/Volcan.md`

## Héros et modes de jeu

### 28. Peut-on choisir un Centre secondaire pour le retour du héros quand le forum principal est debout ? (E31, D540, D351, D397, D425)

D540 fait revenir le héros au forum principal s'il est debout. Les règles d'avant laissaient choisir un Centre secondaire et faisaient revenir le héros de l'IA près du front ; le Centre secondaire est depuis entré dans les données du jeu. Le retour au Centre secondaire quand le forum principal est à terre est déjà décidé et sera corrigé dans tous les cas.

- **A.** non, le héros revient toujours au forum principal s'il est debout, pour les joueurs comme pour l'IA ; c'est simple, mais il peut revenir loin du combat.
- **B.** oui, le joueur peut cliquer sur un de ses Centres secondaires debout, et l'IA choisit le centre le plus proche du front ; le héros rejoint plus vite le combat et les centres avancés valent plus. Sans clic, il revient au forum principal.
- **Autre.**

**Recommandation : B, parce que la réapparition fait partie du Centre secondaire (D384) et que ce choix rend les expansions plus utiles.**

Document : `Docs/GDD/Systemes/09_LeHeros/MortEtRetour.md`

### 29. En équipe, qui reçoit l'XP d'exploration ? (E32, D809)

Aujourd'hui, une zone découverte paie une seule fois par équipe, et chaque allié reçoit toute l'XP, quel que soit l'éclaireur : dans une équipe de 4, une tranche de 3 XP donne 3 XP à chacun.

- **A.** chaque allié reçoit toute l'XP, comme aujourd'hui ; un seul éclaireur profite à tous, et une grande équipe gagne plus d'XP au total.
- **B.** l'XP est partagée entre les alliés ; le total ne dépend plus de la taille de l'équipe, mais chaque héros progresse moins vite par zone (il faudra choisir l'arrondi).
- **C.** seul le joueur dont l'unité découvre la zone reçoit l'XP ; cela récompense l'éclaireur, mais les alliés se font concurrence et leurs héros progressent différemment.
- **Autre.**

**Recommandation : A, parce qu'éclairer reste utile à toute l'équipe sans concurrence entre alliés ; à revoir si les héros montent trop vite en équipe.**

Document : `Docs/GDD/Systemes/09_LeHeros/XpEtNiveaux.md`

### 30. Sites sacrés : l'option fait-elle partie du prototype ? (E37, D359, D697, D822)

D359 la reportait après le prototype, mais ses règles sont décidées et la case « Sites sacrés » (éteinte par défaut) est déjà dans « Nouvelle partie ». L'IA ne s'occupe pas encore des sites (D702 le demande pour Normal et Difficile).

- **A.** oui, elle entre dans le prototype ; les joueurs gardent la case, et l'IA des sites (D702) et les finitions restent à faire
- **B.** non, elle attend la fin du prototype et la case est cachée ; les joueurs ne voient plus l'option
- **C.** elle reste cochable comme option en essai, hors du prototype ; les joueurs peuvent l'essayer, mais l'IA ignore les sites jusqu'après le prototype
- **Autre.**

**Recommandation : C, parce que la case est éteinte par défaut et l'option déjà jouable entre humains : rien n'est retiré, et l'IA des sites ne retarde pas le prototype.**

Document : `Docs/GDD/Systemes/14_VictoireModesEtMomentum.md`

### 31. IA Normale : bâtir un Centre secondaire au refuge quand elle se sait perdante ? (E38, D609, D783, D879)

D609 fait fuir ses Paysans à 40 m derrière son Centre et remettait la construction d'un centre à plus tard, faute de Centre secondaire. Ce bâtiment existe maintenant (150 bois + 400 pierre, 150 s pour un Paysan), mais l'IA ne le construit jamais.

- **A.** pas maintenant, à revoir avec l'IA tirée des simulations ; les joueurs continuent de voir ses Paysans se replier, sans nouveau centre
- **B.** le coder maintenant en provisoire ; si elle a les ressources, l'IA Normale bâtit un centre au refuge et y produit, donc les joueurs doivent aussi attaquer ce centre
- **C.** abandonner ce plan ; les joueurs gardent le repli actuel, et D609 ne l'annonce plus
- **Autre.**

**Recommandation : A, parce que l'IA actuelle est provisoire jusqu'aux simulations, que le repli fonctionne déjà et que le bon moment pour dépenser 400 pierre se règle mieux avec des parties mesurées.**

Document : `Docs/GDD/Systemes/14_VictoireModesEtMomentum/CombatIA.md`

## Interface, technique et visuel

### 32. Technique : abandonner GAS pour les bâtiments, les engins de siège et les tags de palier ? (E41, D29, D34, D260, D535)

D29, D34 et D260 le prévoyaient, mais le jeu emploie la simulation, des tables et un palier calculé depuis le niveau du héros (D569). D535 a déjà retiré GAS au héros et le laisse possible pour le duel.

- **A.** oui pour les bâtiments, les engins et les tags de palier ; rien ne change pour les joueurs, les documents suivent le code, et la question du duel reste ouverte (D535)
- **B.** non, GAS reste prévu plus tard pour eux ; les joueurs n'y gagnent rien de direct, et il faudra refaire une partie du code avec un risque de bugs
- **C.** oui partout, duel compris ; rien ne change aujourd'hui pour les joueurs, et les futures règles du duel se feront aussi sans GAS
- **Autre.**

**Recommandation : A, parce que ces trois parties fonctionnent sans GAS et que D535 réserve au duel sa propre question.**

Document : `Docs/GDD/Systemes/16_OrientationTechnique.md`

### 33. Angelscript : faut-il encore réécrire D483 et D484 ? (E45, D483, D484, D835)

D835 le prévoyait après les deux pilotes, mais D836, D838, D839, D854 et D857 donnent déjà les règles du langage et des tests. Dans D484, le cache de scripts des paquets reste valable.

- **A.** non, D835 est close sur ce point ; rien ne change pour les joueurs, les décisions récentes l'emportent et le cache de D484 reste valable
- **B.** oui, une nouvelle décision réunit toutes les règles à ta relecture ; rien ne change pour les joueurs, mais il n'y a plus qu'un seul texte à lire
- **Autre.**

**Recommandation : A, parce que les règles récentes sont déjà complètes et reprises dans `CLAUDE.md` ; un texte de plus répéterait les mêmes choses.**

Document : `Docs/Sujets/MigrationAngelscript.md`

### 34. Forum : quelle variante devient le modèle final ? (E48, D746, D749, D763)

Tu avais gardé K « pour l'instant », et le jeu l'utilise encore avec les bannières. Tu as aimé K, L, M, N, O, Q, T (D746 ; drapeau à remonter sur L et Q), puis U, V, W, X, Y, Z, AA, AB (D749), où U et V sont L et Q avec le drapeau remonté.

- **A.** K devient le modèle final de cette série ; rien ne change à l'écran pour les joueurs
- **B.** une autre variante aimée, en donnant sa lettre ; les joueurs verront ce modèle pour le Forum, et le Centre secondaire changera aussi s'il garde le même modèle
- **C.** revoir `forum_review` (K à T) et `forum_review2` (U à AD) avant de choisir ; les joueurs gardent K jusque-là
- **Autre.**

**Recommandation : C, parce que le choix se fait à l'œil, que les deux essais existent déjà et que la dernière revue date du 2026-11-08.**

Document : `Docs/Sujets/VisuelEtAnimations.md`

### 35. Atelier des artistes : compléter le zip, le décor et les accessoires ? (E49, D928, D929)

D928 et D929 prévoient un zip à l'enregistrement, et D929 ajoute le décor et les accessoires sans squelette. Aujourd'hui, l'atelier crée un dossier à envoyer (ou à zipper à la main), seulement pour les bâtiments et les ressources.

- **A.** garder l'atelier actuel et corriger D928 et D929 ; rien ne change pour les joueurs, l'artiste envoie le dossier ou son zip et l'équipe ajoute elle-même décor et accessoires
- **B.** ajouter seulement le zip automatique (petite liaison C++) ; rien ne change pour les joueurs, l'artiste n'a plus qu'un fichier à envoyer, et D929 se limite aux bâtiments et ressources
- **C.** tout faire comme dans D929, après le choix des objets et de leur rangement ; les joueurs pourront voir aussi le décor et les accessoires des artistes sans éditeur, mais c'est un chantier bien plus gros
- **Autre.**

**Recommandation : A, parce que l'envoi actuel suffit, que l'outil accepte déjà le dossier et le zip, et que décor et accessoires n'ont pas encore de liste de types à remplacer.**

Document : `Docs/Sujets/VisuelEtAnimations/Artistes.md`

Reponse: « ok, pousse et comme recommandé » (2026-12-01) : l'option recommandée pour les questions 3 à 35 (D987 à D1025 ; la question 3 = les 7 premières). Questions 1 et 2 fermées par D986.
