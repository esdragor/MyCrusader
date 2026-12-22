# [À RÉPONDRE] Dernier Rempart (ultime du Paladin-Commandant, D36) : zone et soin de fin

Contexte : la fiche (`Docs/GDD/Factions/OrdreDeLAube/PaladinCommandant.md:31`) dit « ~10 s, les alliés dans une large zone autour du héros ne peuvent pas descendre sous 1 PV ; à la fin ils récupèrent une partie des dégâts subis. Valeurs à régler en test. »
La règle est écrite en script (`Script/Factions/HOLLastBulwark.as`, CELEBORN-0955) pour les unités du héros, de ses coéquipiers et de ses alliés mutuels ; deux valeurs ne sont pas tranchées. Réglages : `hol.Paladin.LastBulwarkRadiusCm`, `hol.Paladin.LastBulwarkHealPercent` (une ligne à changer).

## Q1 : rayon de la « large zone »
- A : 2000 cm (20 m), défaut codé : couvre une ligne de bataille entière, un peu plus que l'Aura.
- B : 1200 cm (12 m) : seulement la ligne autour du héros ; l'ultime protège moins d'unités, plus de choix de placement.
- C : 3000 cm (30 m) : presque tout le front ; très fort en équipe.
- Autre : une valeur.
Recommandation : A, à régler en test.

## Q2 : base du soin de fin (« une partie des dégâts subis »)
- A : 50 % des dégâts réellement subis pendant l'effet (PV perdus, jamais sous 1 PV), défaut codé : une unité qui tombait à 1 PV repart à environ la moitié de ce qu'elle a perdu.
- B : 50 % des dégâts qu'elle aurait subis sans l'effet (coups évités compris) : un ultime très fort si l'ennemi frappe fort ; récompense de tenir.
- C : un pourcentage plus bas (25 %) sur la base A : l'effet protège mais soigne peu.
- Autre : une valeur ou une base.
Recommandation : A ; le pourcentage se règle par `hol.Paladin.LastBulwarkHealPercent` (défaut 50).
Reponse (utilisateur, 2026-12-22, par l'interface de choix, REPONSES-2212) : Q1 = « A : 20 m (Recommandé) » ; Q2 = « A : 50 % des dégâts réels (Recommandé) ». Rayon 2000 cm (`hol.Paladin.LastBulwarkRadiusCm` 2000) ; soin de fin = 50 % des dégâts réellement subis pendant l'effet (`hol.Paladin.LastBulwarkHealPercent` 50) : défauts codés confirmés (`Script/Factions/HOLLastBulwark.as:5` et `:7`), aucun changement de code. Décision D1090 (Docs/GDD/Factions/OrdreDeLAube/PaladinCommandant.md) ; Diplomatie prio:53 : valeurs tranchées (REPONSES-2212).
