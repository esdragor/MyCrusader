# 13.3 Ossuaire *(D60, D65)*

[GDD](../../../../GDD.md) > [Légions Noires](../LegionsNoires.md) > Ossuaire

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

  - ***Ossuaire*** *(D60, D65)* : bâtiment économique propre aux Légions, au palier 3. Il transforme les morts des batailles en **réduction du coût de production**. Plus les combats durent, plus les Légions produisent à bas prix (identité d'attrition).
    - **Collecte globale *(D65)* :** chaque mort sur la carte, alliée ou ennemie, remplit une **jauge plafonnée**. Le cadavre **reste sur le terrain** : aucune concurrence avec *Sacrifice*, le Nécromancien et *Relève impie*.
    - **Pas de rétroactivité :** une mort survenue sans Ossuaire construit, ou quand la jauge est pleine, n'est pas comptée. Chaque Ossuaire a sa propre capacité ; en construire plusieurs augmente le plafond total.
    - **Dépense automatique :** au clic de recrutement, la réduction s'applique d'elle-même, puisée dans la jauge. Aucune action du joueur.
    - ⚠️ Vigilance : l'Ossuaire ne répond pas directement aux armures lourdes ; en fin de partie, les Légions comptent sur l'Arbalétrier du socle et le *Cracheur de bile*.

## Valeurs actuelles (lues dans le code)

Constat du 2026-12-23 : **l'Ossuaire n'existe pas en partie.** Aucune ligne `Ossuary` ou `Ossuaire` dans `Tools/Data/BuildingTypes.csv` (les bâtiments des Légions listés : `DamnedPit`, `BloodAltar`, `Necropolis`, `CursedCemetery`, lignes 21, 22, 25 et 29), `Tools/Data/Talents.csv` ni `Tools/Data/ValueSheet.csv` ; une recherche de `ossuar` (casse ignorée) dans `Script/`, `Source/`, `Tools/Data/`, `Content/Localization/` et `Content/Data/` ne trouve rien. Aucune règle, aucun test, aucun nom affiché (`Game.po`). Les briques voisines existent, aucune ne porte l'Ossuaire :

  - **Morts comptées** : le journal des morts (`FHOLUnitDeathRecord`, lu par `HOLCursedCemeteryRules.as:54` `DeathsThatRise` et par `HOLRaiseOrder.as:37-62`) donne l'ordre, le propriétaire et la place de chaque mort, alliée ou ennemie : c'est la source naturelle de la « collecte globale ». Mais il n'y a **aucune jauge de l'Ossuaire** : ni remplissage par mort, ni plafond par Ossuaire, ni « pas de rétroactivité » (une mort d'avant la construction ou jauge pleine non comptée). Les cadavres de jeu (`HOLCorpseRules.as`, plafond par propriétaire, durée limitée) restent séparés : l'Ossuaire ne doit pas en consommer (D65).
  - **Jauge générique** (`Script/Factions/HOLFactionResourceRules.as:1-6`, `Make` / `Gain` / `TrySpend`) : valeur entière entre un plancher et un plafond, le surplus au plafond est perdu, `TrySpend` refuse quand le stock manque ; plafond et départ sont des **paramètres**. Écrite pour l'Honneur de l'Aube, sans client Légions ; ni réplication ni HUD (l'emplacement de faction de `15_Interface.md` prévoit la « jauge de l'Ossuaire », rien n'est codé).
  - **Réduction de coût au recrutement** : le crochet existe, `ScriptUnitCost(Slot, UnitType, BaseCost)` (`Script/Specialization/HOLSpecializationBoardScript.as:104-108`, appelé avant chaque coût par `UHOLSpecializationSubsystem::UnitCostOf`, voir `:87`) ; il ne traite aujourd'hui que le **Guerrier damné** sous la Fosse des damnés (`HOLPitEffectRules::ScaledCost`, `HOLLegionsValues::PitWarriorCostPercentOff` = 20 %, `Script/Factions/HOLLegionsValues.as:19`) et rend `BaseCost` pour toute autre unité. Il rend **un seul montant entier** : une réduction de l'Ossuaire « puisée dans la jauge » au clic demande en plus un effet de bord à la dépense (retrait dans la jauge), que ce crochet de calcul de prix n'a pas.
  - **Économie de base D66** : les Légions paient moins que les autres factions sans l'Ossuaire (`Tools/Data/FactionOverrides.csv` : Lancier squelette 45 nourriture + 15 bois contre 60 + 20 pour le Lancier ; Garde noire 75 + 15 or contre 100 + 20 or pour le Fantassin d'armes, soit environ -25 %). Le GDD dit de régler la valeur « en tenant compte de la réduction de l'Ossuaire » : le cumul des deux réductions n'est pas fixé.
  - **Palier 3** : le bâtiment « en plus » des Légions au palier 3 n'a aucune ligne ; le *Cracheur de bile*, son pendant (`Palier3.md:19`), n'en a pas non plus (`Cracheur` et `BileSpitter` introuvables dans `Script/` et `Tools/Data/`). La condition de déblocage (quel palier du Forum, quel coût de bâtiment) n'est pas lue ici.
  - **Talent *Ossuaire profond*** (`SeigneurDamne.md:80`, Charnier, rangée 9 : capacité de la jauge +30 %) : dépend de la jauge, donc sans effet possible aujourd'hui.

### A valider

  - **Capacité d'un Ossuaire, morts par point de jauge, valeur de la réduction** : le GDD dit « jauge plafonnée », « plus les combats durent, plus les Légions produisent à bas prix », sans chiffre. À fixer avant toute ligne de données.
  - **Quelles unités sont réduites** (toutes celles des Légions ? seulement les unités de combat ? les Zombies travailleurs ?) et **sur quelles ressources** (nourriture, bois, or, ou temps de production : D60 disait « coût ou temps », D65 « coût »).
  - **Cumul** avec la réduction de la Fosse des damnés (20 % sur le Guerrier damné) et avec l'économie de base D66 : additif, multiplicatif, ou plafond global.
  - **Plusieurs Ossuaires** : la capacité s'additionne (GDD) ; la jauge est-elle commune au joueur ou séparée par bâtiment ? Que devient le stock quand un Ossuaire est détruit ?
  - **Ordre de dépense** : quand deux recrutements se suivent, la réduction est-elle prélevée à chaque clic, ou réservée au lot ? (le crochet `ScriptUnitCost` n'a qu'un montant en retour.)
  - Le lot C++ de branchement (liaison de dépense dans la jauge au recrutement, réplication, HUD de la jauge, ligne de données du bâtiment et nom affiché) n'est pas ouvert : voir la tâche de `## Tâches`.

## Avancement

## Tâches

## Journal

Détail daté, le plus récent en dernier.
