# [RÉPONDUE : A, valeurs actuelles, effets non branchés] Valeurs de départ des effets de combat des voies Fer / Foi / Pierre (D941 réponse B)

Reponse: A (valeurs actuelles, à ajuster en partie). Citation de l'utilisateur (interface de choix), 2026-11-30 vers 17:13, REPONSES-2-1130 : « Valeurs actuelles (Recommended) ». Enregistré en D962 (GDD.md). Les valeurs et règles script sont dans main (`HOLSpecEffects.as` 41696f1, test rouge 37bd6e7 ; sommet integ-143 32084c1) mais AUCUN effet n'est branché au combat : `voies-cpp-1455` eb56b7d NON dans main, NON COMPILÉ, rouge 206d369 non vu, `hol.Spec.Effects.Enabled` = 0, liaison script (`BindDamageRule`) et entrées Mass manquantes (SAURON-1455). Fiche NON archivée (le prochain 0a s'en charge).

Contexte : GDD D133 (grille l.1772-1779) donne les effets en mots, sans chiffres pour la plupart ; le GDD est muet sur le détail de la voie Pierre (pavois, maçon, beffroi). Chaque valeur ci-dessous est une cvar script déclarée dans `Script\Specialization\HOLSpecEffects.as` (défaut codé, une ligne à changer), une règle script pure par effet avec son test (`HOLSpecEffects_Test.as`, branche voies-effets-1400). Les pourcentages sont des entiers (convention des cvars du dépôt).

## Valeurs proposées (défaut codé)

| Voie | Effet (GDD) | cvar | Défaut |
|---|---|---|---|
| Fer | Sergent du Temple, *Ouvrir les rangs* : bonus de charge du 1er coup de la cavalerie alliée qui sort de la ligne | `hol.Spec.Iron.OpenRanksChargePercent` | +15 % |
| Fer | Sergent du Temple : léger anti-cavalerie (moindre que le Lancier) | `hol.Spec.Iron.SergeantAntiCavalryPercent` | +10 % |
| Fer | Sergent à cheval, *Seconde vague* : dégâts contre un ennemi engagé / renversé par un Chevalier du Temple | `hol.Spec.Iron.SecondWavePercent` | +20 % |
| Fer | idem : fenêtre après l'engagement | `hol.Spec.Iron.SecondWaveWindowSeconds` | 6 s |
| Fer | Maréchal, *Escadron* : bonus de charge des Chevaliers autour de lui | `hol.Spec.Iron.SquadronChargePercent` | +20 % |
| Fer | Escadron : rayon autour du Maréchal | `hol.Spec.Iron.SquadronRadius` | 1200 (cm) |
| Fer | Maréchal, contingent (D137) : taille de l'escadron de vétérans | `hol.Spec.Iron.SquadronVeterans` | 6 |
| Foi | Frère infirmier : délai hors combat avant de soigner | `hol.Spec.Faith.HealIdleSeconds` | 5 s |
| Foi | Frère infirmier : soin rapide (PV max par seconde) | `hol.Spec.Faith.HealPercentPerSecond` | 3 % |
| Foi | Prêcheur, *Sermon* : moral ajouté | `hol.Spec.Faith.SermonMoralePercent` | +20 % |
| Foi | Sermon : durée / rayon | `hol.Spec.Faith.SermonSeconds` / `SermonRadius` | 8 s / 1000 |
| Pierre | Arbalétrier à pavois : réduction des tirs de face | `hol.Spec.Stone.PaviseRangedReductionPercent` | -30 % |
| Pierre | Frère maçon : réparation (PV max de bâtiment par seconde) | `hol.Spec.Stone.MasonRepairPercentPerSecond` | 2 % |
| Pierre | Beffroi : dégâts contre murs et portes | `hol.Spec.Stone.BelfryWallDamagePercent` | +50 % |

Déjà en place hors de cette liste (non dupliqué, D836) : pèlerins du Prêcheur (`HOLCrusadeBonuses.as`, secondes par pèlerin / maximum), taille de la mini-croisade du Sénéchal 30 % (`HOLCrusadeRules::MiniCrusadePercent`).

## Options

- **A** : garder ces valeurs de départ, à régler en essai.
- **B** : valeurs plus fortes (charge +25 %, Seconde vague +30 %, Escadron +30 %, pavois -40 %) pour que la voie se voie au premier combat.
- **C** : valeurs plus faibles (+10 % partout, pavois -20 %) pour ne pas déséquilibrer les trois voies avant les tests de partie.
- **Autre** : donne tes chiffres (une ligne par cvar).

## Conséquences visibles

Fer : la charge de la cavalerie qui sort de la ligne de Sergents tape plus fort au premier coup. Foi : les blessés au repos remontent vite. Pierre : les tirs de face sur les pavois font moins mal, le Beffroi ouvre les murs plus vite.

## Recommandation

A : les valeurs de l'exemple (+15 % / +20 %) tiennent la voie lisible sans l'imposer ; le réglage fin viendra d'un balayage en partie. Aucun effet n'est encore branché au combat (le branchement par coup et par pas est du C++, signalé au rapport SAURON-1415) : changer une valeur n'a pas d'effet visible avant ce lot C++.
