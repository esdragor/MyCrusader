# [À RÉPONDRE] Spin de la vague IA (tour de foule D641) : exception du detecteur, ou test de melee ? (ELROND-0957, prio:64)

Date : 2026-12-23 10:1x. Statut : [À RÉPONDRE]. Code : aucun changement de regle (valeur par defaut = B, un test de scenario, aucun C++).

## Contexte (journal volcano_natural, graine 4242, rejeu ELROND-0957 de 10:05 : `Saved_Tests\Logs\scenario_volcano_natural.log`, rapport `Docs\Rapports\ELROND-0957-preflight-red.txt`)
`volcano_natural.txt` appelle maintenant `hol.Test.Sanity` (Watch des le debut, appel 3 s apres `wave over, home`). Resultat : 8 lignes `Sanity: FAIL` (preflight FAIL) = 7 spins + 1 arret :
#34 (3813 cm de trajet, 1744 net, 16,7 rad), #26 (968 cm, 193 net, 19,9 rad, 92 % ordonne), #36 (1093 / 88 / 34,7 rad), #20 (1744 / 453 / 40,1 rad), #28 (922 / 198 / 30,6 rad), #24 (700 degres en 3 s), #32 (602 degres en 3 s), et #30 arret a 1549 cm d'un ennemi avec une place libre.
Toutes ces unites sont des fantassins de la vague de l'IA (slot 1, 9 soldats) en (-17600..-15650, -200..540), devant la base du joueur inactif : 9 fantassins sur 1 ou 2 ennemis, quelques places de melee. La cause fermee est dans `Docs\Rapports\ELROND-0935.md` : chaque soldat qui perd sa cible marche vers le nouvel ennemi (`HOLCombatProcessor.cpp:3499-3521`, tour de foule voulu par D641, `hol.Combat.FarPlaceGap` 1,5 rad) puis revient au but de l'attack-move (`:3080-3087`) ; le detecteur (`HOLSanityRules.cpp:66-92`, `bAllOrdered` + chemin >= SpinMinPathCm) compte ce trajet de combat comme un spin. Ce n'est pas un retarget en boucle (un seul changement de cible vu pour #26).
Le #17 (spin court 680 degres en 3 s a 772 cm/s en (16719, -2164), vu aux rejeux de 08:06 et 08:15) ne se reproduit PAS dans ce rejeu : 0 ligne FAIL #17, l'unite est immobile (phase 0, vitesse 0) en (9727, 4525) entouree de 5 a 9 amis. Voir le Journal de Volcan.md.

## Question : que fait-on de ces 7 spins de foule ?
- A : exception du detecteur pour les trajets de combat (un soldat dont la marche vient du combat : approche d'un ennemi ou detour d'attack-move `bAttackMoveDetour`, n'est pas juge en spin) : le preflight de volcano_natural passe, mais un vrai tour de foule defectueux ne serait plus vu.
- B (defaut) : un test de scenario de melee (9 fantassins, 1 ennemi, chemin du dernier arrive) qui chiffre le tour de foule (chemin / net / virages) avec et sans `hol.Combat.FarPlaceGap` plus bas, avant de toucher a la regle ou au detecteur ; le preflight de volcano_natural reste FAIL (vrai constat) en attendant.
- C : rien (le tour de foule est voulu par D641, le FAIL de volcano_natural reste connu).
- Autre : a preciser.

## Consequences visibles
A : volcano_natural passe le preflight, aucun changement de jeu. B : aucun changement de jeu tant que les chiffres ne sont pas lus ; le joueur verra peut-etre moins de tours de foule apres. C : le journal garde 8 FAIL a chaque rejeu de volcano_natural.

## Recommandation
B : le #26 est un vrai trajet de combat, mais 922 a 1744 cm pour 9 soldats est long ; mesurer avant de decider l'exception ou de baisser FarPlaceGap.

## Valeur par defaut codee
B : aucune regle changee ; le seul code livre est l'appel `hol.Test.Sanity` dans `Tools\Scenarios\volcano_natural.txt` (commit 36b1a5a63, une ligne a retirer pour revenir en arriere).

## Reponse
Reponse (utilisateur, 2026-12-23, REPONSES-1059, réponse globale « tout comme recommandé ») : B. Écrire d'abord un test de scénario de mêlée (9 fantassins, 1 ennemi, chemin du dernier arrivé) qui chiffre le contournement de la mêlée (chemin, net, virages) avec et sans un `hol.Combat.FarPlaceGap` plus bas, avant de toucher à la règle ou au détecteur ; le pré-vol de volcano_natural reste FAIL (vrai constat) en attendant. Décision D1115 (`Docs\GDD\Systemes\07_UnitesCombatEtControle\MeleeEtMarcheEnBloc.md`, là où vit D641) ; tâche prio:64 (tour de foule) dans `Docs\GDD\Systemes\12_EvenementsMondiaux\Volcan.md`. Fiche archivée dans `Docs\Archive\Retours_2026-12-23\`.
