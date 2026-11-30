# [RÉPONDU 2026-11-30] Aube : valeurs des 3 sources d'Honneur encore à 0 (GALADRIEL-1329d, 2026-11-28)

Contexte : le lot C++ 1329c a branché le taux de soin du Monastère (A5b + A10) et le crédit du Défi du Chevalier (A5d) ; les valeurs de jeu restent à choisir (D345), donc les 3 cvars de `HOLHealProcessor.cpp:40-46` sont inertes. Le taux de base (D859, `HOLDawnValues.as` `HonorHealPerPoint` = 50 PV soignés pour 1 Honneur, `ValueSheet.csv` `honor.heal_per_point`) est déjà en jeu ; le Monastère (D124 : « plus d'Honneur par les soins », D336 : marque visible) et le Défi n'apportent rien tant que ces trois valeurs valent 0.

| cvar | valeur actuelle | sens |
|---|---|---|
| `hol.Honor.MonasteryOption` | -1 (aucune) | numéro de l'option du palier 2 qui est le Monastère (0 = Lices, 1 = Monastère dans le tableau de l'Aube : à relire contre `HOLSpecialization` avant de poser) |
| `hol.Honor.MonasteryHealHpPerPoint` | 0 (pas de bonus) | PV soignés pour 1 Honneur une fois le Monastère appliqué ; doit rester PLUS PETIT que 50 (le Monastère récompense, il ne punit jamais : `ValuesAreCoherent`) |
| `hol.Honor.AbsorbHpPerPoint` | 0 (source éteinte) | PV absorbés par le Défi du Chevalier pour 1 Honneur du Chevalier |

## Options

- **A (recommandée)** : `MonasteryOption` = 1, `MonasteryHealHpPerPoint` = 35 (un moine du Monastère gagne environ 43 % d'Honneur de plus par PV soigné), `AbsorbHpPerPoint` = 100 (le Défi paie la moitié du taux de soin : il absorbe une part des coups, 30 %, donc beaucoup de PV d'un coup).
- **B** : mêmes valeurs mais Monastère à 25 (le double d'Honneur par soin : le palier 2 devient un choix « soin » net) et Défi à 50 (même taux que le soin).
- **C** : ne rien allumer maintenant (les trois restent à -1 / 0 / 0), le Monastère et le Défi ne rapportent pas d'Honneur tant que le GDD n'a pas fixé une cible d'Honneur par minute de combat.
- **Autre** : une autre valeur pour l'une des trois.

## Conséquences visibles

A / B : la jauge d'Honneur monte plus vite pour une Aube qui a choisi le Monastère ; un Chevalier qui tient un Défi remplit la jauge de son camp pendant que les ennemis le frappent. C : aucun changement en jeu.

## Valeur par défaut codée

Aucune valeur n'est posée : les trois cvars restent à -1 / 0 / 0 (inertes, aucune capacité retirée au joueur). Une réponse A ou B se pose sans C++, par `[ConsoleVariables]` de `Config\DefaultEngine.ini` (une ligne par cvar), puis les valeurs vont dans `HOLDawnValues.as` + `ValueSheet.csv` (lignes `honor.monastery_heal_per_point`, `honor.absorb_per_point`) si l'utilisateur veut les voir à côté de `honor.heal_per_point`.

Provisoire : ligne ajoutée à `Placeholders.txt` tant que les valeurs ne sont pas choisies.

Reponse: A (2026-11-30 ; D942) : MonasteryOption 1, MonasteryHealHpPerPoint 35, AbsorbHpPerPoint 100.
