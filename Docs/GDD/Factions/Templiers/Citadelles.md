# 13.7 Citadelles templières *(D95, D96)*

[GDD](../../../../GDD.md) > [Templiers](../Templiers.md) > Citadelles templières

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

**Citadelles templières *(D95)* :** bâtiment propre aux Templiers, **construit librement** (règles de construction de D22). C'est une **place forte** (solide, garnison) **et** elle a un **effet sur la civilisation** :
  - **Les citadelles nourrissent la croisade *(D96)* :** chaque citadelle **grossit chaque appel** (+X croisés par citadelle, plafonné ; valeurs à régler en test).
  - **Les croisades se rassemblent à la citadelle la plus proche de la cible** (à défaut, au Forum *(D955)*, D88).
  - Raser une citadelle affaiblit toutes les croisades suivantes : c'est une cible stratégique claire pour l'adversaire.
  - Plafond : le bonus des citadelles remplit l'enveloppe des contingents, le surplus devient de la vétérance (D139, D140). Pistes écartées : citadelle fondée par une croisade réussie ; citadelle-trésor.

## Valeurs actuelles (lues dans le code)

Valeurs provisoires du code au 2026-12-22 (« à régler en test » dans les fichiers) ; une valeur change à une seule ligne.

  - **Bâtiment** (`Tools/Data/BuildingTypes.csv:23`, ligne `Citadel`, nom affiché « Citadelle », faction Templiers) : empreinte 1600 x 1600, hauteur 900, 3000 PV, armure à distance 60, colonne `MeleeDamagePercent` 100, coût 100 bois + 300 pierre, 60 s de construction, case de grille 9, âge 1, catégorie Militaire, forme `BlockAndTower`, vision 4000.
  - **Place forte** (même ligne) : 10 places de garnison ; tir du bâtiment : attaque 5, un tir toutes les 1,625 s, portée 3000, colonne `BuildingFiresEmpty` = False (sens exact non relu : voir « A valider »).
  - **Bonus d'appel (D96)** (`Script/Factions/HOLCrusadeBonuses.as:25-26`, `:33-36`) : `TroopsPerCitadel = 2`, `MaxCitadelsCounted = 4`. Bonus = min(citadelles, 4) x 2, donc au plus +8 croisés par appel ; une citadelle de plus que 4 n'ajoute rien (test `HOLCrusadeBonuses_Test.as:28-34`).
  - **Ce qui compte** (`Script/Factions/HOLCrusadeCounts.as:10-20`) : une citadelle du joueur, **terminée** (`EHOLConstructionState::Finished`). Une fondation ou un chantier ne compte pas ; une citadelle rasée disparaît du compte, donc l'appel suivant perd ses 2 croisés (test `HOLCrusadeBonuses_Test.as:16-24` : 3 commanderies, base 18, 3 citadelles = 24, 2 citadelles = 22).
  - **Enveloppe et vétérance** (`Script/Factions/HOLCrusadeRules.as:22-23`, `:34-37`) : 10 croisés au plus par commanderie, base de 6 ; le bonus remplit l'écart jusqu'à l'enveloppe, le surplus devient vétérance (D140). Exemple (`HOLCrusadeBonuses_Test.as:28-32`) : 1 commanderie, base 6 + 4 citadelles x 2 = 14, coupé à 10, soit 4 vétérans.
  - **Point de rassemblement (D88, D96)** (`Source/HeroesOfLiberty/Simulation/HOLCrusadeSubsystem.cpp:271-289`, candidats `HOLCrusadeCounts.as:24-34`) : la citadelle terminée la plus proche de la cible annoncée, distance mesurée dans le plan (hauteur ignorée) ; à égalité, la première de la liste ; aucune citadelle, le centre principal. Ce choix compte **toutes** les citadelles terminées, sans le plafond de 4 du bonus.

### A valider

  - Le « centre principal » du code (`MainCentre`) est-il le Forum *(D955)* écrit plus haut ? Non lu dans cette séance : le code ne le nomme pas à ces lignes.
  - Les valeurs 2 par citadelle et 4 citadelles au plus sont indicatives (`Tools/Data/ValueSheet.csv:283-284`, statut « provisoire ») : aucune décision D ne les fixe.
  - Sens de `BuildingFiresEmpty` = False et de `MeleeDamagePercent` = 100 : colonnes lues sans leur définition.
  - Unité de l'empreinte, de la portée et de la vision : valeurs brutes du CSV, non converties en cases.

## Avancement

## Tâches

## Journal

Détail daté, le plus récent en dernier.
- CELEBORN-1245 2026-12-22 12:39 (branche celeborn-gdd-1240, docs seulement) : section « Valeurs actuelles (lues dans le code) » ajoutee (commit abfcee11e), trois points « A valider » ; releve et suite (Talents, Precheur, PelerinsArmes) dans Docs/Rapports/CELEBORN-1245.md.
