# 13.7 Pèlerins armés *(D330)*

[GDD](../../../../GDD.md) > [Templiers](../Templiers.md) > Pèlerins armés

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

  - ***Pèlerins armés*** *(décision D330)* : **seulement un contingent, jamais recrutables.** Une foule de pèlerins mal armés (bâtons, faux, gourdins, sans armure), présente dans **chaque** croisade : beaucoup de corps, peu de dégâts. Ils encaissent les premières volées et occupent les lanciers pendant que les contingents des commanderies frappent. Fidèle à l'histoire (les pèlerins suivaient les croisades, ils n'étaient pas des troupes de l'Ordre, D93) ; ce sont eux que le *Prêcheur* (D135), *Foule des pèlerins* et *Haltes de pèlerins* ajoutent à la colonne. Signature visuelle de la croisade face à l'Aube (pilier 5) : la foule devant, les chevaliers derrière. Fabrication : un Paysan dérivé. Hors des « 2 fixes + 3 de commanderie » (D92), puisqu'on ne les recrute pas. Écartés : **unité recrutable en plus** (doublon de l'infanterie légère du socle et du frère convers, D91) ; **socle commun aux couleurs templières** (le Prêcheur et les talents parleraient de pèlerins absents, croisade de palier 0 sans visage).

## Valeurs actuelles (lues dans le code)

Valeurs provisoires du code au 2026-12-22 ; une valeur change à une seule ligne.

  - **Unité** (`Tools/Data/UnitTypes.csv:24`, ligne `ArmedPilgrim`, nom affiché « Pèlerin armé », faction Templiers, palier minimum 0) : 50 PV, vitesse 800, coût **gratuit** (toutes les ressources à 0), 20 s de formation, 1 place de population, catégorie d'armure `Peasant`, aucune armure (mêlée, distance, siège et héros à 0), attaque de mêlée **3** toutes les 3,7 s, portée 116 ; contre les bâtiments 10 toutes les 2,1 s, portée 400 ; vision 3200. La ligne est une copie d'un Paysan sans récolte (`Placeholders.txt:262`, « mannequin ») : valeurs et visuel provisoires.
  - **Jamais recrutable** : aucun bâtiment de `Tools/Data` ne le produit (le type n'apparaît que dans `UnitTypes.csv`, `ArtVisuals.csv:8`, `placeholders_map.csv:67`, le nom `Source/HeroesOfLibertyUI/HUD/HOLGameNames.cpp:96-99` et le script de composition).
  - **Présent dans chaque croisade** (`Script/Factions/HOLCrusadeContingents.as:14-34`) : la composition d'un appel partage les troupes de l'appel (`HOLCrusadeRules::Compose`) en parts égales entre les contingents : la **foule de base** (palier 0, toujours comptée, `HOLCrusadeCounts.as:5-6`) et une part par commanderie choisie (`CountCommanderies`, jusqu'à 4 au total). Seule l'unité du palier 1 existe aujourd'hui (`HOLSpecUnlock::UnitOfTier1Lane` : Sergent du Temple, Frère infirmier, Arbalétrier à pavois) : le **reste de la division et la part d'une commanderie dont l'unité n'existe pas encore (paliers 2 et 3) vont aux pèlerins armés**, donc le total de l'appel ne change jamais. Exemple calculé : 12 troupes, palier 1 choisi = 2 parts de 6 ; 6 pèlerins armés + 6 unités du palier 1 ; sans palier 1, les 12 sont des pèlerins armés.
  - **Naissance** (`Source/HeroesOfLiberty/Simulation/HOLCrusadeSubsystem.cpp:333-389`) : au rassemblement, **hors population** (`bOutsidePopulation = true`, D96), à 300 de rayon autour du point de rassemblement, avec ordre de marche vers la cible annoncée s'il y en a une. Un type sans ligne dans la table des unités naît en pèlerin armé (journal « born as ArmedPilgrim »). Réglage `hol.Crusade.Contingents` (défaut 1) ; à 0, tout l'appel naît en Sergents du Temple (ancien comportement, `GetCrusaderTypeName`).
  - **Nom** : « Pèlerin armé » est dans `HOLGameNames.cpp:96-99` (fr) ; l'état de la traduction en/ja n'a pas été relu pour cette section.

### A valider

  - Le texte de la règle dit « bâtons, faux, gourdins, sans armure » et « beaucoup de corps, peu de dégâts » : le code donne 50 PV, 0 armure, 3 de dégâts (mêlée). Les chiffres sont des valeurs de Paysan copiées, pas un équilibrage décidé.
  - La règle écrit « Fabrication : un Paysan dérivé » : la ligne est bien une copie d'un Paysan, mais elle porte `Population = 1` alors que les pèlerins naissent hors population ; le champ est-il voulu ?
  - Le partage égal entre contingents, le sort du reste de la division et celui des paliers 2 et 3 (tout aux pèlerins) sont des défauts provisoires : la question `Q-croisade-contingents-1304` (citée par `HOLCrusadeContingents.as:4` et `Placeholders.txt:262`) n'est plus dans `Retours\`, sa réponse n'a pas été retrouvée dans cette séance.
  - Les « Foule des pèlerins » et « Haltes de pèlerins » cités par la règle : aucune recherche de leur code dans cette séance.
## Avancement

## Tâches

## Journal

Détail daté, le plus récent en dernier.
- CELEBORN-2015c 2026-12-22 (branche celeborn-gdd-1240 inchangee, docs seulement, sans C++ : chaine lue Script/Factions/HOLCrusadeContingents.as -> HOLCrusadeSubsystem.cpp BirthContingents, aucun .cpp modifie) : section « Valeurs actuelles (lues dans le code) » ajoutee (unite ArmedPilgrim, jamais recrutable, part dans la composition de l appel, naissance hors population) avec quatre points « A valider » ; rapport Docs/Rapports/CELEBORN-2015c.md.
