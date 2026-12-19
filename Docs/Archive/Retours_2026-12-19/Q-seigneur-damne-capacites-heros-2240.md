# [À RÉPONDRE] Seigneur Damné : a-t-il les deux capacités de héros (Serrez les rangs, Étendard) ?

Agent : GALADRIEL-2240 (2026-12-18). Sujet : `Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md` (D681 : fiche « sans kit », L8a « ni capacité »).

## Contexte
- Les capacités d'UNITÉ sont liées à un type par la colonne `UnitType` de `Tools/Data/UnitAbilities.csv` : aucune ne vise le Paladin ni le Seigneur Damné (test `HOLDamnedLordAbilities_Test.as`). Elles ne le suivent donc pas.
- Les DEUX capacités de HÉROS (Serrez les rangs, Étendard) sont celles du siège (`HOLHero::GetHeroAbilityReadyStep(Slot, ...)`) ; la grille les montre quand la sélection contient une unité de catégorie d'armure Hero (`AHOLPlayerController::GetCommandHero`, `HOLPlayerController.cpp:2582`). Le Seigneur Damné porte cette catégorie (vu au test GALADRIEL-2140) : il les AURA donc en jeu, comme le Paladin.

## Options
- **A (défaut codé, rien à changer)** : le Seigneur Damné a Serrez les rangs et Étendard (capacités génériques du héros, par niveau). Conséquence : un héros des Légions qui pose un étendard, avant son vrai kit (D681 (2)).
- **B** : le Seigneur Damné n'a AUCUNE capacité jusqu'au kit (lecture stricte de D681). Conséquence : plus de cellules A / Z pour lui ; correctif en C++ (`GetCommandHero` ou `bHero` du contexte de grille, lot C++), la tâche retire donc une capacité au joueur.
- **C** : seul le Paladin les garde, le Seigneur Damné aura les siennes avec son kit ; même correctif que B, plus une ligne de donnée par faction.
- Autre : à préciser.

## Recommandation
A tant que le kit du Seigneur Damné n'existe pas : les deux capacités sont celles du héros de n'importe quelle faction, pas du Paladin ; les retirer demande du C++ pour un héros qui n'est jouable qu'en test.

## Valeur par défaut codée
A (comportement actuel : rien n'est retiré).

Reponse (utilisateur, 2026-12-19 09:33, par l'interface de choix) : « C : Paladin seul » : option C. Seul le Paladin garde Serrez les rangs et Etendard ; le Seigneur Damne aura les siennes avec son kit. Decision D1081 (Docs/GDD/Factions/LegionsNoires/SeigneurDamne.md) ; tache [ ] prio:61 du lot C++ ecrite (GetCommandHero / bHero + une ligne de donnee par faction) ; aucun code (REPONSES-0933).
