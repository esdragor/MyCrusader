# 13.7 Reliquaire *(D186)*

[GDD](../../../../GDD.md) > [Templiers](../Templiers.md) > Reliquaire

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

  - ***Reliquaire*** *(décision D186)* : **unité fixe du palier 3, hors commanderies**, débloquée automatiquement (D180) pour tous les Templiers. Char processionnel **unique, lent et cher**, portant une relique (une relique de l'Ordre, **pas la Vraie Croix**, *précision de l'utilisateur*).
    - **Effet :** les alliés proches gagnent **de l'armure** et **~+25 % de dégâts aux bâtiments et aux murs**. Pas de moral : il reste au Porte-gonfanon (distinction).
    - **Procession :** s'il accompagne une croisade, celle-ci marche un peu plus lentement mais son **délai est allongé** (~+20 %) : cibles lointaines ou fortifiées.
    - **Non réparable** *(nuance de l'utilisateur)* : ses PV perdus ne reviennent pas (ni frères convers, ni Frère maçon, ni soins). Détruit, il peut être reconstruit après un long délai ; **sa perte n'applique pas *Désillusion*** *(nuance de l'utilisateur)*.
    - Contre-jeu : l'abattre (lent, visible, chaque dégât compte). Rôle : surtout **finir**, chaque commanderie l'utilise à sa manière.

## Valeurs actuelles (lues dans le code)

Constat du 2026-12-23 : **le Reliquaire n'existe pas en partie.** Aucune ligne `Reliquary` ou `Reliquaire` dans `Tools/Data/UnitTypes.csv` (les unités templières listées : `TempleSergeant`, `TempleKnight`, `StandardBearer`, `CrusadePreacher`, `ArmedPilgrim`, `InfirmaryBrother`, `LayBrother`, `Monk`, `PaviseCrossbowman`) ; une recherche de `reliquar` et `relic` (casse ignorée) dans `Script/`, `Source/`, `Tools/Data/` et `Content/Localization/` ne trouve rien. Aucune règle, aucun test, aucune ligne de `Tools/Data/ValueSheet.csv`.

  - **Délai de croisade** (`Source/HeroesOfLiberty/Simulation/HOLCrusadeSubsystem.cpp:134-141`, `:99-101`, `:556-570`) : cvar `hol.Crusade.DelaySeconds`, défaut 300 s (option A de Q-crusade-delai, D963, « à répondre » dans le commentaire) ; `BeginCrusade` copie cette valeur dans `CrusadeDelaySeconds` de la croisade, et quand `CrusadeElapsedSeconds` l'atteint, la croisade échoue d'elle-même et les croisés sont dissous (`DisbandCrusaders`). **Le délai est le même pour toute croisade** : rien ne le rallonge de ~+20 % si un Reliquaire l'accompagne, ni de ~+30 % avec *Grande procession* (rangée 9).
  - **Dégâts aux bâtiments** (`Source/HeroesOfLiberty/Buildings/HOLBuildingTypes.h:93`, `HOLConstructionRules.h:271-274`) : le calcul lit la colonne `MeleeDamagePercent` du **bâtiment attaqué**, jamais un bonus de l'attaquant ni de son voisinage ; le ~+25 % aux bâtiments et aux murs n'a aucun support.
  - **Non réparable** (`Source/HeroesOfLiberty/Buildings/HOLRepairBridge.h:11-12`) : la réparation passe par `HOLRepairRules::CanRepair` (script), écrite pour les bâtiments ; les règles de cette fonction n'ont pas été relues ici : on ne sait pas si elle sait refuser une unité.
  - ***Désillusion*** : seule la mini-croisade du Sénéchal la porte en règle (voir `Senechal.md`) ; aucune règle « sa perte n'applique pas *Désillusion* » n'est codée, puisque rien n'applique *Désillusion* sur une perte d'unité.
  - **Aura d'armure, procession lente, reconstruction après long délai** : aucun code non plus.

### A valider

  - Le délai de croisade à 300 s (option A, non répondue) fixe l'échelle du « ~+20 % » : le gain en secondes dépend de cette réponse.
  - Le prix, les PV, la vitesse, le rayon des alliés proches et l'armure donnée n'ont **aucune valeur** dans le GDD (« lent et cher », « de l'armure ») : à fixer avant toute ligne de données.
  - Le « long délai » de reconstruction n'a pas de durée.
  - Le lot C++ de branchement (unité et sa ligne de données, bonus de délai dans `BeginCrusade`, bonus aux bâtiments, refus de réparation) n'est pas ouvert : aucune tâche `[ ]` pour lui.

## Avancement

## Tâches

## Journal

Détail daté, le plus récent en dernier.
