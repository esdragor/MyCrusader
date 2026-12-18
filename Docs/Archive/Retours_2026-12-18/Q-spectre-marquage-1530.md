# [À RÉPONDRE] Spectre Assassin : valeurs du marquage et de la Dématérialisation (GLORFINDEL-1530)

Contexte : D680 donne le marquage du Spectre (la cible marquée prend plus de dégâts de toutes les unités alliées au Spectre pendant quelques secondes) avec « valeur à proposer » ; D396 donne ~3 s intangible et « longue recharge ». Le code a des valeurs provisoires (`HOLSpectreRules::MarkBonusPercent` / `MarkDurationMs`, ligne `Dematerialize` de `Tools/Data/UnitAbilities.csv`).

Question 1 : bonus et durée du marquage.
- A : +25 % de dégâts pendant 5 s (défaut codé).
- B : +40 % pendant 4 s (marquage court et fort : récompense la réaction immédiate des alliés).
- C : +15 % pendant 8 s (marquage long et doux : aide surtout les tirs soutenus).
- Autre.
Recommandation : A. Valeur par défaut codée : A (deux constantes de `Script/Units/HOLSpectreRules.as`).

Question 2 : recharge de la Dématérialisation (durée 3 s).
- A : 60 s (défaut codé, colonne CooldownMs de la ligne `Dematerialize`).
- B : 45 s (plus de passages, risque de lignes d'archers inutiles).
- C : 90 s (un seul passage par escarmouche).
- Autre.
Recommandation : A (la plus longue recharge des capacités d'unité, 45 s au plus ailleurs).

Reponse (utilisateur, 2026-12-18 11:5x) : Q1 = A (+25 % pendant 5 s) ; Q2 = A (recharge 60 s) : les valeurs codées sont confirmées. Décision D1072 (Docs/GDD/Factions/LegionsNoires.md).
