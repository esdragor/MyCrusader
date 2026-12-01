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
| **Prix** | **prix de résurrection obligatoire, payé à la fin du délai.** Base selon le niveau, modérée (un prix fixe reste l'alternative à comparer en test). |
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

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D540, D351, D397, D425) : Lieu de retour du héros : D540, plus récente et écrite pour le prototype, impose le forum principal s'il est debout, sinon un autre forum du joueur, sinon aucun retour ; 09 § 9.8 (D25, D397) laisse choisir un centre secondaire ou la ruine au clic, D351 (14 § 14.1) garde le retour à la ruine et D425 fait revenir le héros de l'IA au centre le plus proche du front ; à trancher : ce choix revient-il maintenant que le Centre secondaire existe (D783, D879), ou D540 devient-elle la règle finale ? Vérifié dans le code : `HOLHeroReturn.as` suit D540, mais `UHOLHeroLibrary::GetOtherForumPositions` rend toujours une liste vide, donc aucun Centre secondaire ne sert au retour.

## Tâches

## Journal

Détail daté, le plus récent en dernier.
