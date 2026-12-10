# [RÉPONDU] Croisade : valeurs des Pèlerins armés et répartition entre contingents (ELROND-1304)

Contexte : le script compose maintenant la croisade (`HOLCrusadeContingents::Compose`, branche `templiers-1520`) : Pèlerins armés + contingent de la voie du palier 1 ; le C++ ne la lit pas encore. Trois points relèvent de toi (D90, D330, D893).

## Question 1 : répartition de la taille de l'appel entre les contingents

- A (défaut codé) : partage égal entre la base (Pèlerins armés) et chaque commanderie dont l'unité existe ; le reste et la part d'une commanderie sans unité (paliers 2 et 3) vont aux Pèlerins armés. Total inchangé.
- B : les Pèlerins armés forment une foule plus grande (p. ex. la moitié de l'appel), le reste partagé entre les commanderies.
- C : un contingent de commanderie sans unité (paliers 2 et 3) ne compte pas dans le partage (les autres contingents grossissent).
- Autre.

Recommandation : A pour avancer (une ligne à changer, `PerContingent` dans `HOLCrusadeContingents.as`), B après un premier essai en partie (la foule devant, D330).

## Question 2 : valeurs des Pèlerins armés (type `ArmedPilgrim`, aucune ligne dans `Tools/Data/UnitTypes.csv`)

- A : copie provisoire d'un Paysan (« masse légère », D330), peu de dégâts, PV bas, hors population, ligne ajoutée à `Placeholders.txt`.
- B : copie du Sergent du Temple moins ses capacités.
- Autre : valeurs de ta part.

Recommandation : A. Défaut codé : le nom `ArmedPilgrim` seul, sans ligne de table, tant que le lot C++ n'est pas fait.

Reponse: Q1 A, Q2 A (utilisateur, 2026-12-10)
