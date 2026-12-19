[GDD](../../../GDD.md) > Événements mondiaux

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

> **Sous-documents** : [Volcan](12_EvenementsMondiaux/Volcan.md).

## 12. Événements mondiaux

### 12.1 Exemple : le volcan

**[Volcan](12_EvenementsMondiaux/Volcan.md)** : déroulé d'une éruption, coulées, gisements, refroidissement, autel et réveil volontaire, réarmement, IA, volcan endormi et option Catastrophe

### 12.2 Principes

Les événements doivent :

- être lisibles ;
- être prévisibles suffisamment tôt pour permettre de réagir (préavis de 60 à 90 s, D28) ;
- créer un contre-jeu ;
- être stratégiquement exploitables ;
- ne pas décider aléatoirement du vainqueur.

Le joueur doit pouvoir dire « J'ai perdu cette position parce que j'ai mal anticipé le volcan », et non « J'ai perdu parce que le jeu a choisi de détruire ma base ».

### 12.2 bis Déclenchement et placement *(décision D28)*

**Programmés par la carte, et déclenchables par les joueurs.**

- **Sites d'événement définis par la carte**, sur des **zones neutres et symétriques**, jamais sur une base de départ. L'équité est garantie sur les cartes de 2 à 8 joueurs.
- **Fenêtre de déclenchement** propre à chaque site (exemple : éruption entre la 14e et la 18e minute).
- **Préavis visible de tous** : 60 à 90 s de phase d'alerte (état `Warning` du World State Manager).
- **Fréquence :** 1 à 2 événements majeurs par partie (§ 4). **Au prototype *(D398)*** : aucun événement en standard ; le volcan n'entre en éruption qu'avec l'option Catastrophe.
- **Déclenchement volontaire :** certains sites peuvent être réveillés plus tôt par un joueur qui remplit un **objectif** (par exemple, contrôler un autel ancien pendant 60 s). Le préavis reste obligatoire, même dans ce cas.
- Les Enfants du Dragon pourraient avoir un accès privilégié à ces déclenchements (climat, éléments).

**Calendrier : ~~les événements mondiaux arrivent après le prototype~~** → *révisé par D205* : l'option **Catastrophe** entre dans le prototype, donc le **système d'événements mondiaux et le volcan** (§ 12.1, seul événement défini) aussi. Les autres événements (§ 12.3) restent pour après. **Option Catastrophe au prototype *(D208)* : le volcan seul, sur plus de sites** : 3 à 4 éruptions par partie, sur plusieurs sites volcaniques, fenêtres de déclenchement plus précoces ; **préavis inchangé** (60 à 90 s) : plus fréquent ne veut jamais dire moins prévisible (§ 12.2). Le prototype se concentre sur le socle RTS, le héros, le duel et les fortifications. L'architecture (World State Manager, § 16.2) est tout de même prévue dès le départ, pour accueillir les événements sans refonte.

### 12.3 Événements futurs

~~Volcan, tempête, séisme, inondation, incendie, invasion de monstres, ouverture d'une faille, apparition d'une créature, corruption magique, changement temporaire du climat.~~

**Choix et ordre après le prototype *(décision D209)* : quatre événements contrastés.** Le volcan est au prototype (D205, D208).

1. **Inondation** : lente ; coupe les routes basses et noie les champs, sans rien détruire. L'opposé du volcan.
2. **Invasion de monstres** : vagues neutres qui attaquent tout le monde près d'un site ; s'appuie sur les camps neutres (D32) ; la défense devient un enjeu commun.
3. **Ouverture d'une faille** : une **opportunité** (gisement rare ou passage nouveau à disputer) : on se bat pour quelque chose, pas contre la carte.
4. **Tempête** : sur une zone, portée des tireurs et vitesse réduites ; **aucune vision retirée**.

- **Reportés :** séisme, incendie, apparition d'une créature, changement temporaire du climat.
- **Retirée :** corruption magique (contraire à D40 : pas de zone corrompue posée par la carte en compétitif).
- Tous suivent le § 12.2 et D28 (sites neutres et symétriques, préavis de 60 à 90 s).

## Décisions

**D647** (Q-volcan-autel-relais = B, § 12 Volcan, précise D573 et D626/D637) : quand la carte porte un volcan, **le relais du milieu est déplacé à au moins 24 m du centre** (comme El Dorado), pour ne plus superposer le relais et l'autel du cratère : deux enjeux distincts, l'armée doit se partager ou choisir. **Les relais des cartes sont à régénérer, chaque carte gardant sa symétrie.**

> Note de lecture (découpage des docs, D647) : en partie précisée par D658 : « chaque carte gardant sa symétrie » ne vaut plus pour le relais du milieu (exempt de la symétrie à 180°, les deux paires de relais la gardent) ; reste le relais du milieu à au moins 24 m du centre.

**D658** (D647 appliquée, § 12 Volcan et § 8 Cartes, rapport de Haldir du 2026-11-03, code `far_middle` de `Tools/Editor/maps/common.py`, **confirmée par l'utilisateur le 2026-11-04, telle quelle**) : sur une carte à volcan, le relais du milieu est à 24 / 32 / 44 / 56 m du centre selon la taille, **hors de la zone de l'autel et hors du couloir de lave** quand la place existe ; à 2 places il est **en travers de l'axe, du côté opposé à l'autel**, à égale distance des deux bases ; **le milieu est exempt de la symétrie à 180°** (les deux paires de relais la gardent). El Dorado, la Couronne et les Gués Petite gardent leur propre règle (26 à 108 m, déjà >= 24 m). Le test `relay_middle_test.py` signale encore le relais du milieu SUR une coulée à El Dorado Petite et Normale, aux Gués Petite et à la Couronne Petite et Normale (recettes non touchées) : à décider.

**D626** (relais des cartes, R2) : **4 relais fixes + un par joueur** (un par paire de places voisines pour l'anneau ; les 4 fixes en croix autour du milieu, emplacement provisoire à confirmer à l'essai `relays_map`).

> Note de lecture (découpage des docs, D626) : en partie remplacée par D637 : 5 relais fixes au lieu de 4, étalés sur la carte et plus en croix ; l'anneau d'un relais par paire de places voisines reste.

**D637** (E-relays-carte, précise D626) : les relais fixes **ne sont plus en croix** : leurs positions sont **étalées sur toute la carte** (un au centre, une paire en coins opposés, une paire à mi-hauteur sur les côtés, symétrie de 180° ; image de l'utilisateur du 2026-11-02 15:3x), avec une part de hasard tirée une fois par carte (graine de la carte, donc stables d'une partie à l'autre), équilibrées par rapport aux places de départ ; **5 relais fixes** (le centre + 2 paires symétriques ; Q-relais-nombre = A, précise D626 qui disait 4), plus l'anneau d'un relais par paire de places voisines (7 relais à 2 joueurs, 9 à 4, 11 à 6, 13 à 8) ; **essai v4 validé (« OK », graine 1) le 2026-11-02 15:4x** : la symétrie par rapport aux spawns n'est exacte qu'à 2 joueurs (à 4, 6 et 8, une base et son opposée sont égales, pas les autres) ; la zone de 4 m proposée en premier a été **refusée à l'essai : le rayon reste 12 m**.

> Note de lecture (découpage des docs, D637) : sur une carte à volcan, D647 éloigne le relais du milieu du centre, et D658 le dispense de la symétrie.

**D1015** (Un seul volcan au milieu de chaque carte, ou des places variées, précise D208, D378, D400, D644 ; 2026-12-01, `Q-ecarts-docs-1201` question 25, option B) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **B** : un seul volcan au milieu pour le prototype, puis 1 ou 2 sites placés selon la carte ; plus de variété ensuite, mais il faudra refaire et vérifier chaque carte. Recommandation suivie : B, parce que le placement actuel convient au prototype et laisse possible la variété voulue par D378.

**D1016** (Que faire du relais du milieu placé sur une coulée de lave, précise D658 ; 2026-12-01, `Q-ecarts-docs-1201` question 26, option B) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **B** : déplacer ces relais hors des coulées à la prochaine régénération et, sur les cartes Petites, à égale distance des deux bases si la place existe ; c'est plus équitable, mais il faut adapter les recettes et vérifier les cartes. Recommandation suivie : B, parce qu'un relais disputé ne doit pas avantager un côté, et que les cartes doivent déjà être régénérées ; si la place manque, te montrer le meilleur emplacement avant de changer la carte.

## Avancement
- SAURON-1246 (2026-12-10 12:58, integfix-2050) : relais du milieu hors des coulees FAIT (5 cartes), egale distance FAIT a El Dorado Petite ; RESTE Gues Petite et Couronne Petite (question Retours/Q-relais-milieu-petites-1246.md, defaut A) ; SAURON-1453 (15:20, integfix-2050 7f91b2f69) : ElDorado et Fords Small regenerees et commitees (relay_middle_test PASS) ; Crown Small FAIL (1175 arbres hors zones de relais, budget 1200), non regeneree ; RESTE relays_map et verification visuelle
- SAURON-1541 (2026-12-10 16:0x, integfix-2050 9686df5ea rouge, 668e74647 correctif, 8e2268f32 cartes) : Crown Small refusee = budget 1200 trop haut (1175 hors zones de relais, bol + relais) : test rouge crown_small_budget_test.py VU 15:53, budget Small de Couronne a 95 % (crown.py CROWN_SMALL_KEEP), PASS ; ElDorado Small 3,1 -> 1,4 Mo = PERTE reelle (2564 sources au lieu de 17492 : regeneree sans les dispositions Moyennes) ; un 2e processus signe SAURON-1541 a commite 8e2268f32 (Crown + ElDorado Small avec dispositions Moyennes) a 16:01 pendant que je regenerais Crown (a 15:57, 2414 sources, remplace) ; relays_map lance 15:58 (scenario Steppe Petite).

## Tâches

- [ ] {prio:60 wt:libre} (recettes de cartes, sans C++, D1016 ; relu 2026-12-18 HALDIR-2005) recette faite dans main (common.py moved_middle, a9485fa24 ; rouge 98594f6f0). FAIT : ElDorado Normal et Crown Normal régénérées sur haldir-libre-1920 (a69833a99, make_maps PASS 98 s / 84 s, relay_middle_test PASS, PNG du relais du milieu et du centre ouverts : cercle sans arbre ni filon) ; Crown Small et ElDorado Small régénérées sur integfix-2050 (668e74647, 8e2268f32). Reste : 1) l'intégrateur fusionne dans main integfix-2050 (7f91b2f69, 8e2268f32 : ElDorado, Fords, Crown Small) et haldir-libre-1920 a69833a99 (ElDorado et Crown Normal) ; 2) Gués Petite et Couronne Petite : RÉPONDU A le 2026-12-10, rien à faire ; 3) VU A L ECRAN (HALDIR-1115, branche haldir-v2-1115, cb396ef96) pour ElDorado Normal et Crown Normal (celles de a69833a99, DANS main) : scenarios eldorado_lava et crown_lava (des Paysans marquent les bords des couloirs de lave, un Homme d armes sur le relais du milieu du script) : le relais du milieu du niveau est bien la ou le script le met, entre les deux couloirs voisins, hors de la lave ; les coulees elles-memes restent non dessinees (V9b, prio:61). RESTE : les Petites (ElDorado Small, Crown Small : 8e2268f32 / 668e74647 sur integfix-2050, ABSENTES de main et de Haldir) : a rejouer apres la fusion de l integrateur (memes scenarios en changeant mapSize et les coordonnees). -> Docs/GDD/Systemes/12_EvenementsMondiaux.md

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [VolcanoInProgress.md](../../../Docs/Archive/Journaux/VolcanoInProgress.md).

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E33, D208, D378, D400, D644) : QUESTION POSÉE. D644 (réponse de l'utilisateur du 2026-11-03 à Q-volcan-site-trace = A) fixe « le cratère au milieu », mais le journal décrit cette question comme portant sur la direction de la lave (« où part la lave ») ; la fiche a été supprimée, et rien ne montre qu'elle demandait le nombre de sites. D208 parle de plusieurs sites, D378 d'un placement à varier selon la carte, et D400 accepte 1 ou 2 volcans. Les 8 recettes renvoient un seul common.volcano_site, au milieu, et common.py:1638 l'appelle « PROVISIONAL LEVEL DESIGN ». Les fichiers .umap n'ont pas été ouverts. Un seul site peut suffire aux éruptions, puisqu'il se réarme (D400, D580), mais cela n'a pas été mesuré en partie.
- 2026-12-01, vérification d'un écart entre les textes et le jeu (E34, D658) : QUESTION POSÉE. Écart confirmé par un calcul en lecture seule sur les plans exportés le 2026-11-06 (worktree Haldir, Saved/MapLayouts), avec les coulées de common.volcano_site : la zone du relais du milieu coupe une coulée sur El Dorado Petite et Normale, Les Gués Petite, La Couronne Petite et Normale. Autre constat, à 2 joueurs : ce relais est sur l'axe des bases, donc plus près d'une base. Distances aux centres des deux bases : El Dorado Petite 85 m et 245 m, Les Gués Petite 139 m et 191 m, La Couronne Petite 110 m et 220 m. D658, « confirmée telle quelle » le 2026-11-04, laisse leurs règles à ces cartes, mais met « à décider » leur relais sur une coulée ; aucune réponse trouvée. relay_middle_test.py:73-76 affiche ce cas sans échouer. La lave n'est active qu'avec Catastrophe (HOLVolcanoSubsystem.cpp:198 et 339), et ce fichier ne cite pas les relais. Le même calcul trouve aussi des relais extérieurs sur une coulée (Les Cols aux 5 tailles, Les Gués Petite), hors de cette ligne. Fichiers .umap non ouverts, effet non essayé en jeu ; le placement exact reste à chercher.
- 2026-12-10 12:58, SAURON-1246 (integfix-2050, sans C++) : D1016 : rouge 98594f6f0 (relay_middle_test.py : 5 cartes FAIL, relais du milieu sur une coulee a El Dorado Petite et Normale, Gues Petite, Couronne Petite et Normale ; egale distance a 2 places a El Dorado, Gues, Couronne Petite), correctif a9485fa24 (common.py moved_middle : le relais des cartes a marais ou cuvette quitte la coulee, a 2 places passe en travers de l'axe). Reste : Gues Petite et Couronne Petite sans point egal (NO_EQUAL, Retours/Q-relais-milieu-petites-1246.md, defaut A) ; regeneration des .umap par l'editeur.
- 2026-12-10 14:16, SAURON-1345 (integfix-2050 a9485fa24, sans C++) : regeneration des .umap NON FAITE : make_maps.ps1 -Map X -Sizes Small (UN seul -Sizes par appel : une liste Small,Normal sous -File est refusee en 3 s) lance a 13:53 (Fords) et 14:00 (ElDorado, Crown), plus de 20 min sans sortir une carte Small (editeur 400-500 s de CPU, 6 editeurs en tout sur la machine) ; arrete a 14:16, Fords/Crown/ElDorado Small restaurees par git checkout, arbre propre. Reste : relancer SEUL, un editeur, une carte a la fois, (ElDorado Small+Normal, Fords Small, Crown Small+Normal), puis relay_middle_test.py (PASS vu 13:51 sur le HEAD) et le scenario relays_map. Q-relais-milieu-petites-1246 reste a defaut A.
- SAURON-1418 (2026-12-10 14:36, integfix-2050 a9485fa24, sans C++) : ElDorado Small relance SEUL a 14:23 (make_maps.ps1 -Map ElDorado -Sizes Small) ; l'editeur (HeroesOfLiberty-Sauron) ne passe jamais l'init : dernier journal 13:23:52 UTC (police Slate) puis plus de LogPython en 12 min, aucune carte ; au demarrage 'Hot reload failed due to script compile errors' (HOLCampStateDoors_Test.as 17:14 GetCampState(int) : DLL perimee face au Script) ; 3 autres editeurs (Shiva Playable) tournaient en meme temps. Arrete a 14:35, ElDorado_Small.umap restauree (git checkout), rien commite ; Fords/Crown Small non lances. RESTE : build C++ du worktree Sauron (DLL a jour), puis relancer les 3 cartes seul ; Q-relais-milieu-petites-1246 reste a defaut A.
- SAURON-1541 (2026-12-10 16:08, integfix-2050 8e2268f32, sans C++) : Crown Small refusee (1175 arbres < 1200) : budget a 95 % sur Small seulement (crown.py, rouge 9686df5ea vu, correctif 668e74647). ElDorado_Small 3,1 -> 1,4 Mo = PERTE DE CONTENU : Saved/MapLayouts/{ElDorado,Crown}_Medium.json absents du worktree Sauron, donc arbres peints non etires (2564 sources) ; layouts copies depuis Haldir, Crown + ElDorado Small regeneres (17492 / 15010 sources, 3,11 / 3,71 Mo), commit 8e2268f32 ; relays_map joue cache (carte Steppe) : ready, captures, relais pris, sans quit (timeout 300 s) ; Fords Small inchange (1,87 Mo) ; reste : verifier visuellement.
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 réécrite (prio:60).
- 2026-12-18 20:2x HALDIR-2005 (haldir-libre-1920 a69833a99, sans C++) : ElDorado Normal (8,17 Mo) et Crown Normal (11,27 Mo) régénérées par make_maps.ps1 (PASS 98 s et 84 s, un éditeur à la fois, Saved/MapLayouts présents donc pas de perte de contenu) ; relay_middle_test PASS (15 cartes x tailles) ; deux scénarios temporaires jetés (Normal, 6 places) : PNG du relais du milieu et du centre ouverts et vus, le cercle de 12 m est libre d'arbre et de filon d'or ; non fusionné dans main (intégrateur).
- 2026-12-19 10:0x HALDIR-0950 (branche haldir-art-0950, sans C++, aucune regeneration de carte : consigne de la vague 1) : recettes de cartes prio:60 relues. haldir-libre-1920 a69833a99 (ElDorado Normal, Crown Normal) est DANS main (git merge-base --is-ancestor vu 10:0x) ; integfix-2050 (7f91b2f69, 9686df5ea, 668e74647, 8e2268f32 : ElDorado, Fords, Crown Small, git cherry main = 4 commits +) n est PAS dans main : reste a l integrateur. Rien d autre a faire sans regeneration ; le scenario de lave par carte reste a ecrire seulement si l utilisateur veut la preuve a l ecran.
- 2026-12-19 11:3x HALDIR-1115 (haldir-v2-1115 cb396ef96, sans C++, aucune regeneration) : prio:60 reste 3 VU A L ECRAN sur ElDorado Normal et Crown Normal (scenarios eldorado_lava, crown_lava, preflight PASS, 7 PNG ouverts) : Homme d armes pose au point du relais du script = au centre du cercle de 12 m du niveau ; deux rangees de Paysans (bords des couloirs a 8 m) de part et d autre, cercle libre (marge 28 m ElDorado, 15 m Crown). Les Petites du niveau de Haldir ne sont PAS regenerees (integfix-2050 hors main) : essai sur ElDorado Small joue = ancien layout (aucun relais en (0, 11200)), non compte. Prochaine etape : apres la fusion de integfix-2050, rejouer en Small (mapSize Small, relais (0,11200) ElDorado et (-3889, 3889) Crown). Fichier de decision : aucun.
- 2026-12-19 11:5x HALDIR-1145 (haldir-v2-1115 cb396ef96, copie principale, docs seules, sans C++, aucune regeneration) : prio:60 reste Petites : integfix-2050 (4bfe51d09 : ElDorado Small 8e2268f32, Crown Small 668e74647, Fords) est toujours ABSENT de main (git merge-base --is-ancestor integfix-2050 main = code 1, main 07403f250) : les scenarios eldorado_lava / crown_lava en Petite NE SONT PAS rejoues ; a rejouer apres la fusion de l integrateur. Etape 6 prise a la place : voir LegionsNoires.md (lignes GALADRIEL-1304 et GALADRIEL-1351 retirees).
- 2026-12-19 12:4x HALDIR-1235 (diagnostic sans fusion, copie principale, docs seules, sans C++, aucun build, aucune regeneration) : integfix-2050 (tip 4bfe51d09, base e84707d30, 870 commits derriere main, 4 commits utiles 7f91b2f69 / 9686df5ea / 668e74647 / 8e2268f32) n a jamais ete prise par un integrateur ; fusion a blanc (git merge-tree) = 3 conflits : MI_Ground_Crown.uasset et MI_Ground_ElDorado.uasset (binaires, main les a regeneres par a69833a99) + grove_picks.json (cles distinctes : union 586) ; tests Python vus PASS sur l arbre fusionne (crown_small_budget, crown, relay_middle, ground_hues, volcano_site, sites, sites_clear, glade_budget, grove_speed ; sites_layer_per_map non termine, arrete a 8 min) ; aucun .umap Small ouvert a l editeur ni vu a l ecran : PAS prete telle quelle (garder main pour les 2 MI_Ground, union du json, regenerer les Petites apres fusion). Sortie : Docs\Rapports\HALDIR-1235-integfix.txt
