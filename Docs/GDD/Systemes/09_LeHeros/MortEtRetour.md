# 9.8 Mort et retour du héros *(D25, D397, D539, D540)*

[GDD](../../../../GDD.md) > [Le héros](../09_LeHeros.md) > Mort et retour du héros

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Héros actif :** bonus de commandement et capacités disponibles.
**Héros absent ou mort :** l'armée reste fonctionnelle, mais les bonus et capacités du héros sont indisponibles. Le joueur ne doit jamais être complètement paralysé par la mort du héros.

**À la mort, sont conservés :** niveau, XP, talents, déblocages, progression de la civilisation.

**Pendant la récupération :** pas de contrôle du héros, pas d'aura, pas de capacités de héros, certains bonus d'armée disparaissent. Puis le héros revient.

La civilisation continue de progresser : l'XP de développement, de territoire, d'exploration et d'événements reste acquise (D06). **La mort est une fenêtre de faiblesse militaire, pas un retard de civilisation.**

**Temps de retour *(décision D25)* :**

| Élément | Règle |
|---|---|
| **Durée** | **selon le niveau**. Indicatif : 30 s + 8 s × niveau, soit ≈ 40 s au niveau 1 et ≈ 110 s au niveau 10 (2 à 6 % d'une partie de 30 min). |
| **Rachat** | **aucun** : le temps de récupération ne peut pas être réduit en payant |
| **Prix** | **prix de résurrection obligatoire, payé à la fin du délai.** Base de 100 + 50 × niveau or, à régler en test ; prix fixe écarté *(D539)*. |
| **Prix dégressif** | si le joueur ne paie pas à la fin du délai, **le prix baisse progressivement jusqu'à zéro** (indicatif : sur 60 s). Le joueur peut payer à tout moment pendant cette baisse. Un joueur ruiné récupère donc toujours son héros, simplement plus tard. |
| **Ressource et paiement *(D397)*** | **de l'or**, payé par un **bouton « Ramener le héros »** dans le bloc du héros (D201), prix affiché qui baisse sous les yeux du joueur ; clic = paiement, au forum par défaut ; clic sur un centre secondaire ou sur la ruine (D351) pour un autre lieu. Payer tout de suite et cher, ou plus tard et moins cher : la décision est au joueur. Alerte mineure (D202) quand le héros est prêt à revenir |
| **Lieu de réapparition** | au choix : le centre principal ou un centre secondaire contrôlé |
| **Morts répétées** | aucune aggravation |
| **Bâtiment dédié** | non par défaut ; possible comme mécanique propre à une faction |
| **Mode de jeu** | les durées peuvent être modulées par mode (le mode Catastrophe, par exemple) |


**Principe :** plus le héros est important, plus sa mort doit créer une vraie fenêtre stratégique. La mort ne doit jamais supprimer plusieurs niveaux de progression.

**Momentum — exemple :** le joueur A tue le héros de B.

- A gagne : présence de héros, commandement, pression, possibilité d'attaque.
- B perd : aura, capacités, commandement.
- B conserve : niveau, XP, technologies, infrastructure, civilisation.

La fenêtre de vulnérabilité doit être assez longue pour être exploitable, mais assez courte pour permettre un retour.

La mort coûte du **temps** (délai selon le niveau) et des **ressources** (prix de résurrection), jamais de progression.

## Décisions

**D539** (Héros — Retour : délai et prix, 2026-10-26, § 9) : **38 s puis 150 or au niveau 1 ; 30 s + 8 s × niveau ; 100 + 50 × niveau or** (J8a-Q5 : réponse de l'utilisateur « 150 », hors des options proposées, A 100 or recommandé, B 50, C 200 ; J8b-Q5 = A et J8a4-Q3 = A, conformes aux recommandations ; valeurs indicatives, à régler en test). **Délai** : 30 s + 8 s × niveau (38 s au niveau 1, 78 s au niveau 6, D25), sans rachat. **Prix** à la fin du délai : 100 + 50 × niveau (150 au niveau 1, ~43 s d'or pour 5 Paysans, jusqu'à 400 au niveau 6), **baisse linéaire jusqu'à 0 en 60 s** ; au niveau 1, retour au plus tard 98 s après la mort. Or **entier, arrondi vers le haut à chaque pas** (150, …, 1, puis 0 à la fin des 60 s). Payé par le bouton « Ramener le héros » (D397). Retour à pleins PV (au niveau atteint) ; corps au sol 30 s (D463). Écartés : **prix fixe de 150 or** (la mort d'un niveau 6 ne coûte que du temps), **150 × niveau** (900 or au niveau 6, contraire au « modéré » de D25) ; arrondi vers le bas, paliers de 5 or.

**D540** (Héros — Retour : lieu, retour seul, alerte, 2026-10-27, § 9, § 14.4) : **Au forum principal ou au plus proche ; à prix 0 le héros revient seul ; alerte « prêt »** (J8a4-Q1 = A, Q4 = A, Q5 = A, Q7 = A, choix de l'utilisateur, conformes aux recommandations ; J8a4-Q2 : **autre réponse de l'utilisateur**). **Lieu** (précise le « forum par défaut, ruine au clic » de J8a-Q5 et D351) : le **forum principal** s'il est debout ; à terre, **un autre forum** du joueur, **le plus proche du forum principal** ; sans autre forum, **pas de retour** (au prototype aucun second forum ne se construit encore, D384 : forum principal à terre = pas de retour). **Retour seul** : à prix 0 (98 s au plus tard après la mort au niveau 1) le héros revient sans clic ; l'IA fait de même (son cerveau paiera plus tard), et un joueur absent (R7) aussi. **Alerte** mineure (D202) « Votre héros est prêt à revenir » : une ligne du fil de 8 s, ni bannière ni son, au propriétaire seul (jamais pour un spectateur), une fois par passage à l'état prêt, textes fr / en / ja. Écartés : **attendre un clic gratuit** à prix 0, **retour seul seulement si le forum est debout** ; **clic sur la ruine obligatoire**, **forum debout seulement** (la ruine compte, sans clic) ; **paiement de l'IA sans stock**, **pas de retour pour l'IA** ; **le héros d'un joueur absent attend son retour** ; alerte avec le bloc du héros seulement.

> Note de lecture (découpage des docs, D540) : « Au prototype aucun second forum ne se construit encore » est périmé : le Centre secondaire se construit (D783, D879).

**D1018** (Peut-on choisir un Centre secondaire pour le retour du héros quand le forum principal est debout, précise D540, D351, D397, D425 ; 2026-12-01, `Q-ecarts-docs-1201` question 28, option B) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **B** : oui, le joueur peut cliquer sur un de ses Centres secondaires debout, et l'IA choisit le centre le plus proche du front ; le héros rejoint plus vite le combat et les centres avancés valent plus. Sans clic, il revient au forum principal. Recommandation suivie : B, parce que la réapparition fait partie du Centre secondaire (D384) et que ce choix rend les expansions plus utiles.

## Avancement
- ELROND-0025a (2026-12-24) : retour du héros au Centre secondaire quand le forum principal est à terre FAIT sur elrond-v11-0025 (non fusionnée) ; reste D1018 (choix au clic, IA).

## Tâches

- [ ] {prio:16 wt:libre} (C++, D1018, D540, D384, D783 ; étape (1) faite par ELROND-0025a, branche elrond-v11-0025, commits 5c1f30b4a (test rouge), 528834e2a (correctif) + fix de tri, non fusionnée) D1018 : le joueur choisit au clic un Centre secondaire debout même forum principal debout (le serveur accepte déjà un index d'autre forum quand le principal est debout ; reste la commande du clic, le bouton du bloc du héros, et l'IA qui prend le centre le plus proche du front). Test rouge d abord.

## Journal

Détail daté, le plus récent en dernier.

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E31, D540, D351, D397, D425) : QUESTION POSÉE, BUG À LA LECTURE (rien joué), tâche de priorité 45. Une partie est tranchée : J8a4-Q2, réponse de l'utilisateur du 2026-10-27 (JourneyInProgress.md archivé l. 7749-7752, texte rapporté), puis D540 : forum principal s'il est debout, sinon l'autre forum du joueur le plus proche du principal, sinon pas de retour. Elle remplace la ruine de D351 et D397. D384 définit le Centre secondaire comme « un vrai forum de plus », avec la réapparition, et sa ligne est dans BuildingTypes.csv:16 (D783, D879). Le code ne suit pas : GetOtherForumPositions rend toujours une liste vide (HOLHeroLibrary.cpp:328-332) et RequestReturn refuse tout lieu autre que le forum principal (HOLHeroSubsystem.cpp:628-633) ; forum principal à terre, le héros ne revient donc pas, même avec un Centre secondaire debout. Aucune tâche ouverte trouvée dans Auto_Journey_File.md (SC3, prio 248, ne cite pas le retour ; SC5 n'existe que dans le journal archivé). Lu dans le code, non essayé en jeu. Reste une question séparée, que la tâche n'attend pas : le choix d'un Centre secondaire quand le forum principal est debout (D25, D397, plan SC5 archivé ; D425 pour l'IA).
- 2026-12-10 doutes du relevé suivi / code tranchés par l'utilisateur (« comme recommandé ») : prio:16 réécrite : le choix au clic de D1018 devient sa 2e étape.
- 2026-12-24 ELROND-0025a (C++ L22 prio:16, étape 1) : UHOLHeroSubsystem::FindOtherForums (centres secondaires finis, triés X puis Y) est la source unique de GetOtherForumPositions et de l'index de RequestReturn (HOLHeroSubsystem.cpp, HOLHeroLibrary.cpp). Tests HeroesOfLiberty.Hero.ReturnSecondaryCentre et ReturnSecondaryByItself (HOLHeroReturnTests.cpp) : rouge vu à 00:23 (13/15, les 2 neufs en échec), vert 47/47 de HeroesOfLiberty.Hero après le correctif (00:27), build PASS. Le script (ReturnPlace, HOLHeroReturnQuote) n'a pas changé. Non joué à l'écran. Reste : D1018 (choix au clic, IA).
