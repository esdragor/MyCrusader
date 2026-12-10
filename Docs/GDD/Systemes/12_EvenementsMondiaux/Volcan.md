# 12.1 Volcan *(D377 à D380, D398 à D400, D427, D573, D644)*

[GDD](../../../../GDD.md) > [Événements mondiaux](../12_EvenementsMondiaux.md) > Volcan

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

| Étape | Contenu |
|---|---|
| **Télégraphie** | grondements, fumée, fissures, température, alertes visuelles et sonores |
| **Préparation** | évacuer, déplacer les travailleurs, abandonner une position, renforcer une autre zone, attaquer pendant que l'adversaire évacue |
| **Éruption** | lave, feu, destruction, zone dangereuse, routes coupées |
| **Après** | terrain modifié, nouvelles ressources éventuelles, nouvelles routes, zone temporairement inaccessible |

**Règles du volcan au prototype** *(séance du 2026-10-23, § 22)* :

- **L'éruption : des coulées qui avancent *(décision D377)*.** Dès l'alerte (60 à 90 s, D28), les **tracés des coulées** sont dessinés au sol, du cratère vers la plaine, visibles de tous. À l'éruption, la lave **avance le long de ces tracés** à la vitesse d'un **Homme d'armes moins 30 %, ~490 cm/s** *(décision D575, réglable en test)* et **détruit tout ce qu'elle touche** : unités, bâtiments, héros (résurrection normale, § 9.8 ; jamais un héros en duel, § 10.2). Puis elle s'arrête et refroidit (l'après : D379). On peut fuir une coulée ; une armée engagée sur un tracé doit décrocher, et l'on peut y attirer l'ennemi. Technique : la lave est un obstacle qui grandit (comme un bâtiment posé petit à petit).
- **L'enjeu du site *(décision D378)*** : la règle, ce sont des **gisements riches** (or, pierre) **sur les pentes**, en partie sur les tracés : une expansion là-bas rapporte plus, mais doit être évacuée et parfois perdue à chaque éruption. Le **placement** (sur l'axe le plus court entre les bases, hauteur, passage) relève du **level design**, carte par carte *(précision de l'utilisateur)* : à varier pour que le volcan ne devienne pas **la** carte à chaque partie.
- **L'après *(décision D379)*** : la coulée arrêtée **refroidit** et reste **infranchissable ~2 à 3 min**, puis devient un **sol de basalte praticable**, trace visible jusqu'à la fin de la partie, où **apparaît un gisement neuf** (or ou pierre, **le long de la coulée, position, type et taille un peu aléatoires tirés de la graine, D649**) : la course aux nouvelles ressources suit la catastrophe. La lave **ne détruit pas les gisements** (seulement unités et bâtiments) ; ~~direction des coulées potentiellement aléatoire~~ **les directions ne sont pas tirées au hasard : un tracé droit vers chaque base, D644** *(la nuance du 2026-11-02 « directions aléatoires » est remplacée)*, toujours dessinés au sol dès l'alerte (D377). ⚠️ Vigilance : un tirage qui vise toujours le même joueur serait injuste (§ 12.2 : ne pas décider du vainqueur). **Tirage libre, équité par tracés symétriques *(décision D573)* ; tracés visibles de tous dès l'alerte, même sous le brouillard *(décision D574)*.** Durées et quantités indicatives, à régler en test.
- **Le réveil volontaire *(décision D380)*, au prototype** : tenir un **autel ancien** près du cratère **~60 s** réveille le volcan plus tôt (D28) ; l'autel se tient **comme la ruine** (D348 : une unité adverse dans la zone gèle le compte) ; alerte de 60 à 90 s **inchangée** ; **direction tirée** comme d'habitude (D379), jamais choisie. À tester plus tard si le réveil paraît trop fade : laisser celui qui réveille **choisir la direction** parmi celles du site, annoncée à tous dès l'alerte.
- **Réarmement *(décision D400)*** : chaque site **se réarme** : après l'éruption et le refroidissement, il se repose (indicatif : 6 à 8 min) puis rouvre une fenêtre de déclenchement ; son **autel se rallume** au réarmement ; un réveil volontaire **consomme** la fenêtre prévue (le cycle repart de l'éruption provoquée). Une carte à 1 ou 2 volcans tient ainsi les 3 à 4 éruptions de Catastrophe (D208).
- **L'IA et le volcan *(décision D427)*** : **opportuniste**. Elle **évacue les tracés dès l'alerte** ; s'installe **sur les pentes** quand la prochaine fenêtre d'éruption est loin et repart à l'alerte ; court au **gisement neuf** une fois la lave refroidie ; **conteste l'autel** quand l'adversaire le tient et **le tient elle-même quand ça l'arrange** (l'adversaire a une expansion ou une armée sur les pentes, ses propres positions sont loin des tracés possibles). Selon le niveau : en Difficile, elle attire l'armée ennemie sur un tracé juste avant l'éruption ; en Facile, elle évacue tard. Jamais de réveil sans raison (la direction est tirée, D379).
- **Seulement avec l'option Catastrophe *(décision D398)*** : en standard, un volcan **n'entre jamais en éruption**, même sur une carte qui en a un ; l'option Catastrophe le réveille (D208). Contrepartie *(remarque de l'utilisateur)* : **Catastrophe ne se joue que sur les cartes qui ont des sites d'événement** (volcaniques, tant que le volcan est le seul événement) ; un événement plus simple à placer partout (le séisme, par exemple, reporté par D209) élargira plus tard le choix des cartes. **Le volcan endormi *(décision D399)*** : en standard, le site **reste, sans danger** : ses **gisements riches** sont là (une zone riche à disputer), **pas d'autel** ; c'est du level design.

## Décisions

**D638** (E-volcan-autel OK, libellés du HUD de l'autel) : la ligne d'autel montre **le pourcentage sans décompte en secondes** (« Autel ancien : tenu 33 % » ; « disputé (33 %) ») ; le compte à rebours de l'éruption (« Volcan : éruption dans m:ss ») reste.

**D639** (Q-ia-autel-escouade = Autre, précise D427) : l'IA envoie à l'autel **un effectif qui dépend de la situation, pas une escouade fixe** : une grosse armée adverse sur l'autel signale un camp adverse dégarni (l'IA ne s'y jette pas, elle peut contre-attaquer ou renforcer), peu d'adversaires sur l'autel : elle en envoie plus qu'eux pour gagner ; « un minimum stratégique », réévalué sans va-et-vient ; seuils provisoires dans VolcanoInProgress.md. **D640** (Q-ia-autel-tenir = C, précise D427) : l'IA **tient l'autel libre elle-même aux trois niveaux** (un soldat libre sur 4, Facile moins, quand le tracé possible le plus proche de ses positions est à plus de 40 m et qu'aucun adversaire n'est dans la zone) ; inerte tant que les cartes n'ont pas de site de volcan (V4b).

> Note de lecture (découpage des docs, D639) : précisée le 2026-11-02 par deux réponses de l'utilisateur sans numéro D (`Docs/Archive/Journaux/VolcanoInProgress.md`) : Q-ia-autel-diversion = B, l'IA Difficile contre-attaque tout de suite devant une grosse armée adverse sur l'autel (`hol.AI.AltarStrikeBack`) ; Q-ia-autel-distance = A, les 40 m se comptent depuis les bâtiments de l'IA.

**D644** (Q-volcan-site-trace = A, § 12 Volcan, précise D573 et D607, **remplace** la réponse partielle « directions aléatoires » du 2026-11-02) : le site du volcan est le **cratère au milieu de la carte** avec **un tracé droit vers chaque base** (2 joueurs : 2 tracés ; 8 joueurs : 8), de longueur **0,5 de la distance milieu-base**. **Le tirage aléatoire des directions n'est pas voulu** (`HOL_VOLCANO_AIM` reste `bases`, `HOL_VOLCANO_REACH` 0,5) ; l'équité reste celle des tracés symétriques (D573).

**D649** (Q-volcan-gisement-neuf, § 12 Volcan, précise D379, **remplace** l'option A du milieu à 2 500 fixe) : à la fin du refroidissement, le **gisement neuf apparaît le long de la coulée à une position un peu aléatoire** (tirée de la graine), de **type or ou pierre** et de **taille aléatoire** (petit ou grand, « donne de tout »), tirés de la graine de l'éruption : rejouable et identique pour tous les clients.

**D659** (D649 appliquée, § 12 Volcan, rapport d'Arwen du 2026-11-03, **valeurs provisoires à confirmer**) : le gisement neuf du refroidissement est tiré de la graine : place entre 30 % et 70 % de la longueur de la coulée (`FreshDepositAlongMin/Max` 0,3 / 0,7), type or ou pierre à 50 % chacun, taille petite (500) ou grande (5 000) à 50 % chacune (lignes `GoldVeinSmall/Big` et `StoneVeinSmall/Big`). Le site du volcan est répliqué au client (`VolcanoViews`, V9a) ; V9b (traces au sol de l'alerte) et V9c (lave, basalte, sons) restent à faire.

> Note de lecture (découpage des docs, D659) : en partie périmée : les tailles 500 (petite) et 5 000 (grande) sont celles des lignes de SourceTypes.csv, passées à 2 000 et 4 000 le 2026-11-05 (réponse Q-Maps-Budget = B, D971) ; restent la place entre 30 % et 70 %, les tirages à 50 % et les quatre types de filon.

**D628** (Volcan V5) : couloir de lave de **16 m** (demi-largeur 800 cm).

**D629** : la lave détruit un Forum principal comme tout bâtiment (ruine, une vie perdue).

**D635** (D380) : tenir l'autel du volcan **lance l'alerte tout de suite**.

**D580** (Volcan — Fenêtres de Catastrophe : valeurs A, provisoires, 2026-10-30, § 12.2 bis) : **V-Q1 = A** (réponse de l'utilisateur : « A et on verra lors de vraies parties si c'est trop ou pas assez ») : première fenêtre entre la **6e et la 9e minute**, repos de **6 à 8 min** entre éruptions (D400), **3 à 4 éruptions** sur une partie d'environ 35 min ; préavis inchangé (D208). **Valeurs de table, à régler en vraie partie** (pas de constante dans le code). Précise D208. Journal : VolcanoInProgress.md.

**D607** (Volcan — Où vit un site : dans la recette de carte, 2026-11-01, § 12.1) : **V4-Q1 = A** (réponse de l'utilisateur, conforme à la recommandation) : la position du cratère et les **tracés de lave** d'un site de volcan sont écrits **dans la recette de la carte** (le script Python des cartes, `Tools/Editor/maps/`, comme les arbres et les ors), avec des tracés symétriques par construction : un volcan sur une carte = une ligne de recette ; l'équité entre côtés (D573) vient du dessin symétrique, vérifiée par un contrôle automatique ; on ne retouche pas à la main. Écartés : B (acteurs posés à la main dans le niveau) ; C (un fichier de données `Volcano.csv` par carte). Précise D573. Journal : `VolcanoInProgress.md`.

> Note de lecture (découpage des docs, D607) : Précisée par D644 : cratère au milieu de la carte et un tracé droit vers chaque base.

**D608** (Volcan — La graine de l'éruption vient du salon, 2026-11-01, § 12.1, § 12.2) : **V4-Q2 = C** (réponse de l'utilisateur, conforme à la recommandation) : **la graine du volcan est tirée au hasard par le salon, et peut être imposée pour les essais et les scénarios** (option cachée) ; elle est dans la config du match (champ `seed`, `HOLMatchConfig`) et publiée dans l'état du match avec l'heure de début : chaque joueur calcule la même éruption sans rien recevoir d'autre. Deux parties d'une même carte n'ont donc pas la même éruption, sauf graine imposée. Écartés : A (graine tirée par le serveur, jamais imposable) ; B (graine toujours dans la config). Précise D208 et D580. Journal : `VolcanoInProgress.md`.

**D573** (Volcan — Tirage de la direction, 2026-10-31, § 12.1, § 12.2 bis) : **Tirage libre, l'équité vient de tracés symétriques** (V-Q2 = B, choix de l'utilisateur, contre la recommandation de tirage avec mémoire) : à chaque éruption chaque tracé du site a la même chance, sans mémoire des éruptions précédentes ; un même côté peut donc être visé deux fois de suite. L'équité se règle au **level design** : les tracés d'un site sont symétriques entre les camps (autant de tracés vers chaque camp). Précise D379 (« tirage à équilibrer entre les côtés »).

> Note de lecture (découpage des docs, D573) : Précisée par D644, qui fixe les tracés possibles (un tracé droit vers chaque base, sans directions au hasard) ; à chaque éruption, le code (`HOLVolcano::DrawFlow`) tire toujours lequel de ces tracés coule, à chances égales et sans mémoire.

**D970** (Volcan, compte de l'autel, § 12.1, précise D380 ; 2026-11-02 21:2x, réglage de l'utilisateur sur l'essai `E-volcano-ai` : « si l'IA était à 48 % et que je la bats, je recommence à 0 %, pas à 48 % ») : **un camp qui bat celui qui tenait l'autel recommence le compte à 0 %, il ne reprend pas le pourcentage du vaincu.**

**D989** (Volcan, IA, précise D639 ; 2026-11-02, `Q-ia-autel-diversion` ; connue par un journal, confirmée le 2026-12-01, `Q-ecarts-docs-1201` question 3, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **L'IA Difficile contre-attaque tout de suite quand une grosse armée ennemie tient l'autel.**

**D990** (Volcan, IA, précise D639 ; 2026-11-02, `Q-ia-autel-distance` ; connue par un journal, confirmée le 2026-12-01, `Q-ecarts-docs-1201` question 3, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **Les 40 m de l'IA autour de l'autel se mesurent depuis ses bâtiments.**

**D1017** (Faut-il montrer l'autel du volcan quand Catastrophe est désactivée, précise D399, D665 ; 2026-12-01, `Q-ecarts-docs-1201` question 27, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : cacher l'autel sans Catastrophe ; les joueurs ne perdent pas de temps à tenir un autel qui ne fait rien, et le volcan endormi et ses ressources restent. Recommandation suivie : A, parce qu'un objet sans effet peut tromper les joueurs et que cela garde ton choix de D399.

## Avancement

### Volcan et option Catastrophe *(D205, D208, D377-D380, D398-D400, D427, D649, `VolcanoInProgress.md`)*

- Reste V9b (traces au sol de l'alerte), V9c (lave, basalte) ; autel provisoire dessiné (D665, `HOLVolcanoLayout.cpp:28-80`) et sites lus au chargement de la carte (V4b, 1d904d0a) : faits dans main, fichiers de carte non vérifiés ; valeurs du gisement provisoires

## Tâches

- [x] {prio:60 wt:Celeborn} (C++ (`AHOLVolcanoLayout::BeginPlay`), D1017 ; `Q-ecarts-docs-1201` question 27) cacher l'autel quand l'option Catastrophe est désactivée ; le volcan endormi et ses ressources restent. FAIT sur walls-1520 (a422b7ec test, 5f174209 correctif), after_commit PASS 2745/2745 ; reste le rouge vu a l'execution et la fusion.
- [ ] {prio:61 wt:libre} (C++ visuel ou script, Volcan V9b/V9c, D377, D574, D379 ; relevé du 2026-12-10, aucune ligne avant) dessiner au sol les tracés des coulées dès l'alerte, visibles de tous même sous le brouillard (V9b), puis la lave qui avance et le basalte refroidi (V9c). Aujourd'hui rien de la coulée n'est dessiné : la lave tue sans être vue, ce qui va contre « lisible et prévisible » (§ 12.2). Les vues répliquées existent déjà (VolcanoViews, V9a). Test rouge d abord.
- [ ] {prio:62 wt:libre} (script, IA, D427 ; relevé du 2026-12-10, aucune ligne avant) IA et volcan, parties manquantes : s'installer sur les pentes quand la prochaine fenêtre d'éruption est loin et repartir à l'alerte ; courir au gisement neuf une fois la lave refroidie ; en Difficile, attirer l'armée ennemie sur un tracé juste avant l'éruption ; en Facile, évacuer tard. L'évacuation et l'autel sont déjà faits. Test rouge d abord.

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-08 13:3x, CELEBORN-1321 (D1017, option A) : autel du volcan caché sans Catastrophe. walls-1520 : a422b7ec (test HeroesOfLiberty.Volcano.LayoutAltarHiddenWithoutCatastrophe, 4 cas : option off/on x config connue avant/après le BeginPlay de la carte) puis 5f174209 (AHOLVolcanoLayout::ShouldShowAltar/RefreshAltarMeshes, nouveau AHOLGameState::OnLaunchConfigChanged émis par InitVictory et OnRep_LaunchConfig). Le site endormi et ses gisements restent. after_commit : PASS build 200 s, tests 2745/2745. Rouge non vu à l'exécution (un seul build lancé après les deux commits). Branche non fusionnée.
- 2026-12-08 13:44, CELEBORN-1345 : ROUGE VU du correctif 5f174209 par retrait temporaire (git revert --no-commit, build PASS 153 s, quick_check -Parts tests = 2744/2745, test rouge HeroesOfLiberty.Volcano.LayoutAltarHiddenWithoutCatastrophe) ; revert défait (git revert --abort), after_commit remis en VERT 13:52 : PASS build 245 s, tests 2745/2745. Aucun commit. Sortie : Docs\Rapports\CELEBORN-1345-rouge.txt.

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E35, D399, D665) : QUESTION POSÉE. D399 (choix de l'utilisateur) dit « pas d'autel » en standard ; D665 (réponse du 2026-11-04, plus récente) le fait dessiner sur chaque carte à volcan sans parler du mode ni remplacer D399. Aucune citation de l'utilisateur sur ce cas n'a été trouvée : les textes lus rapportent sa demande de voir l'autel, sans ses mots exacts sur le mode. Dans le code, AHOLVolcanoLayout::BeginPlay dessine l'autel sans lire l'option (HOLVolcanoLayout.cpp:21-28 et 67-79), alors que HOLVolcanoSubsystem.cpp s'arrête sans bCatastrophe (l. 198, 274 et 339) : le dessin n'est pas caché en standard, mais l'autel ne réveille rien. L'autel a été vu dans maps_review (E-maps-review.md), sans mode indiqué dans la fiche ; partie standard non essayée.
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 2 ajoutées (prio:61, prio:62).
