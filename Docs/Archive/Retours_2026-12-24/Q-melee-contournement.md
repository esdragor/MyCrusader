# [RÉPONDU 2026-12-24] Contournement de la mêlée par le dernier arrivé : exception du détecteur, FarPlaceGap plus bas, ou rien ? (ELROND-1925, prio:64, D1115)

Date : 2026-12-23 19:3x. Statut : REPONDU le 2026-12-24 (REPONSES-1020). Code : aucun changement de règle ni de détecteur (valeur par défaut = C, mesure seule, aucun C++).

## Contexte (mesure demandée par D1115, scénarios `melee_crowd`, `melee_crowd_gap08`, `melee_crowd_gap04`, commande `Tools\Tests\melee_crowd_measure.ps1 -Name <scénario>`)
9 Hommes d'armes du joueur en attack-move contre 1 Héros ennemi immobile (sans cerveau d'IA) ; `hol.Sanity.DumpUnit -3` journalise les unités à chaque pas (0,05 s) ; le script relit le chemin, le net, les virages (même calcul que `HOLSanityRules.cpp:66-92`, segments de 40 cm) et les demi-tours (> 90 degrés) du DERNIER arrivé, du premier pas en marche au premier coup porté. Règle non touchée (`HOLCombatProcessor.cpp:3499-3521`).

## Chiffres du dernier arrivé (par réglage de `hol.Combat.FarPlaceGap`)
| FarPlaceGap (rad) | dernier arrivé | chemin (cm) | net (cm) | chemin / net | virages (degrés) | demi-tours | durée de marche |
|---|---|---|---|---|---|---|---|
| 1,5 (défaut), rejeux de 19:28 et 19:44 (identiques au cm) | #7 | 9252 | 2965 | 3,12 | 1928 | 4 | 25,2 s |
| 1,5 (défaut), rejeu de 19:38 (cadrage de caméra différent, ordre donné quelques pas plus tôt) | #5 | 5250 | 2704 | 1,94 | 1295 | 4 | 13,9 s |
| 0,8 | #5 | 7712 | 3060 | 2,52 | 1519 | 5 | 16,9 s |
| 0,4 | #5 | 7712 | 3060 | 2,52 | 1519 | 5 | 16,9 s |
| référence : les 6 premiers arrivés (tous réglages) | #3 #4 #7 #1 #8 #9 | 2491 à 3371 | 2448 à 3093 | 1,01 à 1,10 | 78 à 344 | 0 ou 1 | 3,8 à 6,7 s |

Lecture : 0,8 et 0,4 donnent EXACTEMENT les mêmes pas que l'un l'autre (aucune des deux valeurs n'est atteinte : un seul ennemi, `TryRetarget` n'a pas de remplaçant) ; un même scénario rejoué donne les mêmes chiffres (19:28 et 19:44 : 3,12 les deux ; 0,8 et 0,4 : 2,52 aux deux passes), mais le départ de l'ordre décalé de quelques pas (cadrage de caméra du 19:38) donne 1,94 : la mesure est sensible au pas de départ, donc l'écart 3,12 / 2,52 entre 1,5 et 0,8 n'est pas une preuve d'effet de FarPlaceGap. Les autres soldats arrivent presque en ligne droite : le tour de foule ne touche que les 1 à 3 derniers. Scène : le Héros (durable) a tué 3 à 4 des 9 fantassins pendant la mesure (population 9 puis 5-6).

Cause lue au journal (unité #7, défaut 1,5 rad) : cible #10 (le Héros) tenue du pas 120 au pas 556, flanc actif dès le pas 320, no-progress `np` de 6 à 9,7 s : plus aucune place libre de son côté, une seule cible dans la scène (le retarget de FarPlaceGap n'a donc aucun ennemi de rechange), l'unité longe la mêlée dans les deux sens jusqu'à ce qu'une place se libère (mort d'un fantassin). Le détecteur de spin le voit aussi : `Sanity: FAIL unit #7 spins: turned 541 degrees in 3.0 s walking 524 cm and got 126 cm away`.

## Question : que fait-on du contournement ?
- A : exception du détecteur pour les trajets de combat (approche d'un ennemi, détour d'attack-move) : plus de FAIL de pré-vol sur ce cas, mais un vrai tour de foule défectueux ne serait plus vu.
- B : baisser `hol.Combat.FarPlaceGap` (valeur à choisir sur les chiffres ci-dessus) : le dernier arrivé prend plus tôt un autre ennemi du bon côté ; sans effet quand il n'y a qu'un seul ennemi (cas de ce test).
- C (défaut) : rien : le tour de foule est voulu par D641, le test reste rouge au seuil choisi (path/net 1,25, 180 degrés, 0 demi-tour) comme constat connu, et le FAIL de volcano_natural reste.
- Autre : à préciser (par exemple attendre derrière la ligne sans longer quand il n'y a qu'un ennemi, règle D641 à lire à la lettre : « attend derrière la ligne ou la longe d'un seul côté sans revenir sur ses pas »).

## Conséquences visibles
A : aucun changement de jeu. B : moins de fantassins qui tournent autour d'un adversaire seul entouré, aucun effet visible face à un seul ennemi. C : le journal garde les FAIL ; le joueur voit encore des soldats longer la foule pendant 10 à 25 s.

## Recommandation
Aucune valeur de FarPlaceGap ne règle le cas « 1 ennemi, plus de place » (voir le tableau) : recommandation = C pour l'instant, puis une tâche de règle (hors de cette tâche) qui traite le demi-tour dans la longe, car 4 demi-tours en 25 s contredisent la lettre de D641.

## Valeur par défaut codée
C : aucune règle ni détecteur changés ; seuil du test = `-MaxPathRatio 1.25 -MaxTurnDegrees 180 -MaxReversals 0` dans `Tools\Tests\melee_crowd_measure.ps1` (une ligne à changer).
Réponse (utilisateur, 2026-12-24, REPONSES-1020) : C maintenant (aucun changement du détecteur ni de `FarPlaceGap`), PUIS une tâche de règle D641 : attendre derrière la ligne ou longer d'un seul côté sans demi-tour quand il n'y a plus de place. Décision D1127 (`Docs\GDD\Systemes\07_UnitesCombatEtControle\MeleeEtMarcheEnBloc.md`), tâche prio:63 (travail). Fiche archivée dans `Docs\Archive\Retours_2026-12-24\`.
