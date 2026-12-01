# 7.3 Contrôle et ordres *(D30, D818)*

[GDD](../../../../GDD.md) > [Unités, combat et contrôle](../07_UnitesCombatEtControle.md) > Contrôle et ordres

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

Le contrôle doit être familier.

- **Sélection :** clic, sélection multiple, sélection par cadre, double-clic / filtres éventuels.
- **Raccourcis par défaut *(décision D30, standard AoE4)*** — tous reconfigurables par le joueur :

| Action | Raccourci |
|---|---|
| Sélectionner un groupe | `chiffre` |
| Centrer la caméra sur un groupe | `chiffre` deux fois |
| Créer un groupe vide, ou y ajouter la sélection | `MAJ + chiffre` *(D453 : `CTRL + chiffre` retiré)* |
| Retirer la sélection du groupe | `CTRL + MAJ + chiffre` |
| Bâtiments militaires | `F1` : tous ceux du joueur (appuis successifs : caméra sur le suivant) *(D313)* |
| Bâtiments économiques | `F2` : tous ceux du joueur (appuis successifs : caméra sur le suivant) *(D313)* |
| Bâtiments technologiques | `F3` : tous ceux du joueur (appuis successifs : caméra sur le suivant) *(D313)* |
| Sous-groupe suivant d'un groupe de bâtiments | `Tab` (« Tous », puis par type, chaque centre principal seul) *(D313)* |
| Sélectionner le héros | `F4` (deux fois : centrer la caméra) |
| Sélectionner les paysans inactifs | `.` |
| Sélectionner toute l'armée | `CTRL + A` |
| Ordres de commande et de construction | grille `A Z E R / Q S D F / W X C V` (AZERTY ; une touche = une case du panneau de commandes) ; ordres des unités **Q** attaque-déplacement, **S** arrêt, **V** maintien ; construction du Paysan en deux touches : **A Z E R** choisissent le palier, puis une touche le bâtiment (Maison `A` `A`, Caserne `A` `Q`) *(D340)* |
| Capacités du héros | ligne dédiée de la grille |
| Défier en duel | touche dédiée dans la grille du héros |
- **Ordres :** déplacement, attaque, patrouille, maintien de position, suivre, focus, capacités.

Le joueur doit pouvoir contrôler plusieurs fronts.

## Décisions

**D818** (Ordres Patrouille, Suivre et focus, § 7.3, D340, 2026-11-15, réponse à `Q-patrol-follow`) : **Q1 C** : une **seule case nouvelle**, **Patrouille sur F** ; Suivre et focus n'ont pas de case : clic droit sur un allié = Suivre, clic droit sur un ennemi = attaque = focus. **Q2 B** : Suivre un **allié** = garde du corps (reste près de lui et attaque les ennemis à portée : escorte du héros ou d'un convoi) ; Suivre un **ennemi** = l'attaquer (identique à Attaque) ; focus = toute la sélection attaque UNE cible jusqu'à sa mort. La règle pure de patrouille (aller-retour A/B, attaque-déplacement à chaque trajet, fin sur ordre manuel, `HOLPatrolRules::ArriveRadius 150`) est inchangée. Journal : `OrdersPatrolInProgress.md`.

**D885** (Suivre, unités à soi, précise D818 ; 2026-11-22 ~22:05, réponse à `Q-follow-own-units`, dans la conversation : « comme recommandé ») : **B** : seules les unités d'un **coéquipier** peuvent être suivies ; un clic droit sur le corps d'une unité à soi reste un **déplacement** (`hol.Follow.OwnUnits` 0, défaut déjà codé, e3ee5ad). Soigner, l'attaque et le clic au sol ne changent pas. B **confirmé** par l'utilisateur (2026-11-22 soir) : l'« escorte du héros » de D818 ne vaut que pour un coéquipier. Écartés : A toute unité à soi ; C touche modificatrice. Fiche : `Docs\Archive\Retours_2026-11-22\Q-follow-own-units.md`.

**D895** (Suivre, suivi mutuel A suit B et B suit A, précise D818 et D885, cohérent avec D30 / D340 ; 2026-11-23 ~12:05, réponse à `Q-suivi-mutuel`, par l'interface de choix) : **C** : **le dernier ordre donné gagne** : donner « suivre B » à A annule le suivi de B sur A (le joueur voit B s'arrêter de suivre). Derrière `hol.Follow.MutualCancels` si besoin. Journal `OrdersPatrolInProgress.md`, ligne de file de Glorfindel (REVUE-1122 mineur 12).

## Avancement

- (Glorfindel, 2026-11-22 DOCS-1122c) Suivre : 2e trajet de la cible non suivi (D818 reste près de lui), doublon de « manual order ended », waitlogs finaux de follow_* à remettre

## Tâches

- [ ] {prio:213 wt:Glorfindel} (C++ pour le Gather partagé, cadence en script ; REVUE-1122 gênant 2, NON corrigé) Suivi : un Move à CHAQUE Tick et par suiveur + un `Gather` complet et un `LoadSynchronous`/`FindRow` par suiveur et par image (HOLPlayerController.cpp fin de Tick `NativeStep` ; Script/Orders/HOLFollowBridge.as `Step` ; HOLFollowOrders.as `Step` ; Source/HeroesOfLiberty/Presentation/HOLUnitScriptLibrary.cpp:34-62 `GetEnemiesNear`, `GetAttackRange`) ; coût non mesuré (follow_crowd) ; correctif : 4 à 5 Hz, Move seulement si la cible a bougé de plus de FollowDistance, un Gather par pas
- [ ] {prio:214 wt:Glorfindel} (C++ ; REVUE-1122 genant 3 : 2e2e0d5 dans integ-53 5a920a1 = 8 appels NativeManualOrder, AUCUN test rouge ; RECETTE-1122e : la recolte arrete le suivi mais ce chemin passait deja par OrderAt, donc 2e2e0d5 NON PROUVE seul ; reste : preuve par un ordre qui ne passe pas par OrderAt (construction par bouton) ; main NON avance) Suivi : les ordres hors des cinq `Request*` accrochés ne mettent pas fin au suivi (HOLPlayerController.cpp : RequestGatherUnits :3202, RequestBuildUnits :3479, RequestPlaceBuilding :3403, RequestDropOffUnits :3497, RequestGarrisonUnits :3514, RequestAttackBuilding :4815, ToggleDeploy :3047, capacités de héros ; HOLFollowRules.as) : un ordre de construction par bouton est écrasé par le Move du suivi ; correctif : `NativeManualOrder` à un point commun de la porte du sous-système de commandes
- [ ] {prio:215 wt:Glorfindel} (C++ ; REVUE-1122 gênant 4, SUPPOSÉ, à vérifier en réseau, NON corrigé) Suivi sur un client réseau : Script/Orders/HOLFollowBridge.as `Step` pose Move/Attack dans le sous-système de commandes LOCAL, sans RPC (HOLCommandScriptLibrary.cpp:64-66, 139-146 ; les autres ordres passent par `HOLRpcScriptRoute_Haldir1117n::Route*`) ; l'exécution de la file côté client n'a pas été lue ; à confirmer par une partie à deux machines (solo et hôte en écoute fonctionnent)
- [ ] {prio:216 wt:Glorfindel} (C++ ; REVUE-1122 gênant 5, NON corrigé) Soin : clic droit sur une unité de la sélection avec un Moine dans la sélection devient un ordre de soin (HOLPlayerController.cpp:~1497-1508 : `FindAllyAt(ViewportFraction, TConstArrayView<uint32>())` n'exclut pas la sélection, `bSkipOwn` faux ; même branche prioritaire sur dépôt, garnison, Suivi) ; correctif : sélection en `Excluded` pour le soin, trancher l'ordre Soin / Suivi
- [ ] {prio:217 wt:Glorfindel} (C++ pour 6 à 9, sans C++ pour 10 à 12 ; REVUE-1122 mineurs, NON corrigés) 6 HOLFollowBridge.cpp:10-27 `FindScriptClass` relance `TObjectIterator<UClass>` à chaque appel sans classe script ; 7 Maj + clic droit : `OrderAt` ignore `bShift` pour le suivi ; 8 `PickFollowAt` avec hol.Follow.OwnUnits 0 saute l'unité à soi et prend le coéquipier derrière ; 9 HOLUnitScriptLibrary.cpp:44-60 `GetEnemiesNear` sans filtre de vision (supposé) ; 10 commentaires périmés (HOLStealthOpacityApply.as « 20 fois par seconde », HOLFollowOrders.as « NOT COMPILED », HOLTopBar.as) ; 11 CORRIGE ARWEN-1123e (4665852, rouge bca056d) ; 12 EN QUESTION Retours\Q-suivi-mutuel.md (design, non corrige) ; (ancien texte) 11 HOLGameScreenScript.as `SetBannerRect` à chaque Refresh ; 12 suivi mutuel A/B : personne n'avance
- [ ] {prio:219 wt:Glorfindel} (C++, D818 Q-patrol-follow = 1 C + 2 B) Patrouille sur la case F seule ; Suivre = clic droit sur un allie (garde du corps : attaque a portee), clic droit sur un ennemi = attaque = focus ; branchement de la ligne B5 ci-dessous ; `OrdersPatrolInProgress.md` (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
  - [ ] (C++, GLORFINDEL-1122d 2026-11-22 17:0x, cause du rouge de follow_short, ability-columns) clic droit sur un allie : HOLPlayerController::FindTargetAt (HOLPlayerController.cpp:1177-1187) appelle GatherPickCandidates avec bHostileOnly=true (:1184, filtre :1100) : UnderId vaut 0 pour un allie ou un Paysan a soi, donc les branches Soigner (:1440-1445) et Suivre (:1459-1461, NativeRightClickOnUnit :1465) exigent !AreHostile sur un id qui ne peut etre que hostile : jamais atteintes (le pont n'est jamais appele). A faire dans le lot C++ : un FindAllyAt (ou FindTargetAt avec bHostileOnly=false pour ces deux branches) ; puis rejouer follow_short (positions absolues deja en place, 4 hommes a (-14800,2500), Paysan a (-14800,4500), clic a 14 cm). Rapport Docs\Rapports\GLORFINDEL-1122d.md
    - [ ] (C++, GLORFINDEL-1122g 2026-11-22 17:2x, ability-columns cd6b099 test rouge + e3ee5ad, NON COMPILE) cvar hol.Follow.OwnUnits (defaut 0) : build du lot C++ puis quick_check -Parts tests (HeroesOfLiberty.Movement.FollowOwnUnits rouge puis vert) et rejouer follow_short (cvar 1) / follow_crowd (cvar 0) ; valeur a changer selon Retours\Q-follow-own-units.md. Rapport Docs\Rapports\GLORFINDEL-1122g.md | DOCS-1122c : cd6b099, e3ee5ad PAS dans integ-50 ; Q-follow-own-units [À RÉPONDRE] | D885 (2026-11-22) : B = défaut 0 gardé, rien à changer ; e3ee5ad DANS main 96cff65
     - [ ] (GLORFINDEL-1122h 2026-11-22 17:32, ability-columns e3ee5ad, scenarios seuls) rejeu follow_short / follow_crowd sur le build 17:25 : suivi vu, deplacement garde (cvar 0), soin par clic prouve ; reste : cas unite non blessee (spawn APRES hol.Cheat.Wound). Rapport Docs\Rapports\GLORFINDEL-1122h.md | DOCS-1122c : [x] retiré, e3ee5ad PAS dans integ-50 (ability-columns, integ-51 en cours) ; rejeu vu dans le worktree Glorfindel seulement
      - FAIT (GLORFINDEL-1128d 2026-11-28 11:08, ai-gather-spin-1127m 97cb031, scenarios seuls) : preflight PASS et rejeu de follow_short (vrai clic droit hol.Select.RightClickGround, GESTE reel) et de follow_crowd, 10 PNG vus ; json mapSize Small, x +1590 (carte generee), pan exposure corrige. Rapport Docs\Rapports\GLORFINDEL-1128d.md
      - FAIT (GLORFINDEL-1122j 2026-11-22 17:56, ability-columns, scenarios seuls) : 2e trajet suivi, ligne unique de fin, soin d une unite saine prouves ; reste : cible morte (suivi termine sans erreur), non fait. Rapport Docs\Rapports\GLORFINDEL-1122j.md
      - FAIT (GLORFINDEL-1122k 2026-11-22 18:40, ability-columns, scenarios seuls) : follow_short.look walk2 -> second_leg, follow_crowd heal_done apres guerison de #22 ; NON REJOUE ; reste : rejeu apres 18:50 (preflight follow_short, follow_crowd) puis bascule au vrai clic apres integ-52
    - FAIT NON COMPILE (GLORFINDEL-1122e 17:0x, ability-columns) : FindAllyAt + PickAllyAt, rouge 2e8af0b, vert 6494b40 ; reste : build (lot C++), quick_check -Parts tests (HeroesOfLiberty.Movement.AllyPicking), rejouer follow_short. Rapport Docs\Rapports\GLORFINDEL-1122e.md
- [ ] {prio:231 wt:Glorfindel} (B5, GLORFINDEL-1115c 2026-11-15 10:28, sans C++) Ordres Patrouille et Suivre : regle pure de patrouille VERTE (HOLPatrolRules.as, rouge 85550d5, vert 3a636ce, tests 1272/1272, net-playtest) ; Q-patrol-follow REPONDU (1 C, 2 B : D818) ; reste (C++ apres reponse) : EHOLOrderKind::Patrol, case de grille, relance de l'attaque-deplacement a chaque trajet, fin sur ordre manuel, scenario patrol a geste reel ; puis regles Suivre et focus ; `OrdersPatrolInProgress.md`. (migration finie D857 : à écrire en Angelscript, D839 ; C++ seulement si une liaison manque)
- [ ] {prio:232 wt:Glorfindel} (Suivre, morceau 2, C++) ennemi à portée d'une unité : liaison HOLUnitScript::FindEnemyInRange(World, UnitId, OutEnemyId) (portée du type, HOLCombat, ennemi vivant le plus proche) ; test script rouge d'abord, appelé par HOLFollowOrders::Step (bEnemyInRange / EnemyId)
- [ ] {prio:233 wt:Glorfindel} (Suivre, morceau 3) « pas d'ordre » : lecture pour savoir si l'unité n'a aucun ordre en cours (file vide, Activity Idle), pour que Step ne reprenne pas la main sur un ordre manuel ; OnManualOrder appelé par le chemin des ordres du joueur
- [ ] {prio:234 wt:Glorfindel} (Suivre, morceau 4, C++ HOLPlayerController) clic droit sur une unité : appeler HOLFollowOrders::Begin (allié = garde du corps, ennemi = attaque) et Step à chaque pas d'ordre ; relecture seule (L20-2), un build dans le lot C++
- [ ] {prio:235 wt:Glorfindel} C++ : appelant de HOLFollowOrders::StepUnit à chaque pas de l'ordre Suivre (aucun appelant : StepBodyguard/StepUnit sans effet en jeu) + source de bPlayerOrderActive
- [ ] {prio:236 wt:Glorfindel} (Glorfindel, 2026-11-21 soir) C++ : reecrire en C++ les tests du pont de Suivre (HOLFollowBridgeTests.cpp, modele HOLSignalGroundMarkTests.cpp : clic droit allie, NativeManualOrder, Request*) ; les tests script ont ete retires d integ-47 (ad9fc7e, BlueprintOverride non appelables) : le pont de Suivre est SANS test
- [ ] {prio:237 wt:Glorfindel} (Glorfindel, 2026-11-21 soir) chantier / ferme / source : un clic droit qui ne passe pas par le bloc Own (clic sur chantier, ferme, source) ne coupe pas le suivi ; couper le suivi sur ces chemins d ordre aussi
- [ ] {prio:238 wt:Glorfindel} (Glorfindel, 2026-11-21 soir, C++) pont de Suivre : instance NewObject<UHOLFollowBridge>(Controller) au lieu du CDO (UHOLFollowBridge::Get() renvoie le CDO : 19 727 erreurs AS 'requires WorldContext' dans quick_check build, integ-47), puis reintegrer la serie ability-columns (2136ad3, 7aa7efa, 43d5866...) avec un scenario court avant l'integration (L22-5)
  - 2026-11-22 GLORFINDEL-1122a : ligne 137 (pont de Suivre instance) ECRITE sur ability-columns, NON COMPILE : 6aee2a7 bouchon GetFor + test rouge HeroesOfLiberty.Follow.BridgeIsAnInstanceOfTheController, cf625af correctif (NewObject<UHOLFollowBridge>(Controller, classe script) dans AHOLPlayerController::FollowBridge). A compiler puis lancer ce test. | DOCS-1122c : 6aee2a7, cf625af PAS dans integ-50 (ability-columns, integ-51 en cours)

## Journal

Détail daté, le plus récent en dernier.
