# 15 Bloc du héros *(D541, D549)*

[GDD](../../../../GDD.md) > [Interface](../15_Interface.md) > Bloc du héros

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- **Bloc du héros, permanent**, en bas à gauche, au-dessus du bloc de sélection *(D541)* : portrait, niveau et XP, barre de vie, capacités, indicateur de récupération ou de duel. Clic sur le portrait : sélection du héros ; double-clic : caméra centrée sur lui (comme `F4`, D30).

## Décisions

**D541** (Héros — Le bloc du héros, 2026-10-28, § 15, § 9) : **En bas à gauche au-dessus de la sélection, un emblème pour portrait, un bouton pour revenir** (J8a5-Q1 : **autre réponse de l'utilisateur** ; Q2, Q4, Q5, Q6, Q8 = A, conformes aux recommandations ; Q7 = C, choix de l'utilisateur, contre la recommandation A ; précise D201). **Place** : tout en bas à gauche, au-dessus du bloc de sélection, au lieu de « près de la mini-carte » du § 15. **Portrait provisoire** : emblème (bouclier au soleil d'or) sur la couleur du joueur, assombri à la mort. **Contenu** : portrait (clic = sélection, double clic = caméra, exactement comme F4 ; rien pendant la mort), « Niveau N », PV exacts. **Mort** : portrait assombri, barre vide, « Prêt dans 0:23 » ; prêt : bouton « Ramener le héros — 76 or » dont le prix baisse à vue ; **un clic paie** ; grisé, prix en rouge et infobulle « Pas assez d'or » sans or, grisé « Aucun forum pour revenir » sans lieu. **Sans héros** : bloc caché pour un vaincu ou un joueur sans héros ; le **spectateur verra le héros du joueur suivi** quand le suivi existera (caché pour lui d'ici là). **XP et capacités** : barre d'XP vide et 3 cases grisées dès J8a.5, remplies en J8b et J8c. Textes fr / en / ja. Écartés : bloc **au-dessus de la mini-carte** (240 px, colonne de droite), **à gauche de la mini-carte**, **en haut à gauche sous les ressources** ; portrait par **rendu du buste** ou **case texte « Héros »** ; mort par **anneau sur le portrait** ou **bouton grisé seul** ; **confirmation** avant de payer, bouton **toujours cliquable** (refus après coup) ; **vrai double clic < 0,3 s**, **un clic = sélection + caméra**, caméra sur le forum du retour pendant la mort ; bloc **grisé « Aucun héros »** ; **barre d'XP seule** ou **rien**.

> Note de lecture (découpage des docs, D541) : « Barre d'XP vide et 3 cases grisées dès J8a.5 » décrit l'étape J8a : elles sont remplies depuis D545 (barre d'XP) et D549 (capacités).

**D549** (Héros — Commande et présentation des capacités, 2026-10-29, § 13.2, § 15) : **Bloc et grille (A, Z), cercle au propriétaire, éclat du cri et bannière vus de tous** (choix de l'utilisateur, conforme à la recommandation ; J8c-Q4 ; **précisé à l'essai et en route**). **Bloc du héros** : 3 cases, *Aura de l'Aube* (allumée, éteinte à la mort), *Serrez les rangs*, *Bannière de l'Aube* (grisée « niveau 4 » avant) ; recharge par un **volet sombre** descendant depuis le haut de la case, avec les secondes restantes et une infobulle (recharges au propriétaire seul, D538) ; pas de clic sur les cases du bloc. **Grille** (D30) quand le héros est parmi les unités commandées : **A** = *Serrez les rangs*, **Z** = *Bannière* (grisée sous le niveau 4 ou en recharge) ; Z arme la **visée** (clic gauche au sol plante dans les 4 cases ; clic droit, Échap, Tab ou une sélection sans le héros l'annulent). **Au sol, pour le propriétaire seul** : cercle doré de 12 m autour du héros vivant et de la bannière ; pendant la visée, portée de 16 m en blanc autour du héros et aura sous le curseur (dorée à portée, rouge au-delà). **Cri, vu de tous** : un son et un éclat blanc (anneau au pied de chaque unité touchée, héros compris, 0,6 s). **Bannière, vue de tous** : étendard blanc et or dessiné pour l'occasion (hampe sur socle de pierre, fer de lance doré, étoffe blanche à queue d'aronde bordée d'or avec un soleil d'or, ~3,7 m, léger balancement de ±5°), aperçus validés par l'utilisateur, avec un son à son apparition. Les sons du cri et de la bannière sont **provisoires** (à refaire avec tous les sons). Limite : l'étendard fait face à -X (la caméra ne tourne pas, D254) ; vu de derrière, la hampe est devant l'étoffe. Écartés : **boutons seuls** (le joueur ne sait pas qui est dans l'aura) ; **tout visible de tous** (cercle ennemi et icône par unité sous effet : écran chargé, effets à envoyer à tous).

## Avancement

## Tâches

## Journal

Détail daté, le plus récent en dernier.
