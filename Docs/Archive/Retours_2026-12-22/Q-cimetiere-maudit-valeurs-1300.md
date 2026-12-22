# [À RÉPONDRE] Cimetière maudit : rayon, plafond et durée du Squelette levé

Contexte : GALADRIEL-1300 (D184) a branché le Cimetière maudit : un ennemi qui meurt dans la zone d'un Cimetière debout se lève en Squelette temporaire du propriétaire (règle script `HOLCursedCemetery::DeathsThatRise`).
Le GDD dit « ~30 s, plafonné » sans chiffre : trois valeurs sont proposées, non tranchées, toutes dans `Script/Factions/HOLCursedCemeteryRules.as` (`ZoneRadiusCm`, `LiveCap`, `LifetimeSeconds`).

## Options

- A (défaut codé) : zone de 20 m autour du Cimetière, 5 Squelettes levés vivants au plus par joueur, 30 s de vie. En jeu : une petite escouade de renfort éphémère quand le combat se tient près du Cimetière ; le corps du mort est consommé (comme la levée du Nécromancien) ; le Squelette ne prend aucune place de population.
- B : zone de 30 m, 8 Squelettes, 30 s. En jeu : le Cimetière tient une vraie ligne de défense ; plus fort que le Nécromancien seul.
- C : zone de 15 m, 3 Squelettes, 20 s. En jeu : bonus discret, un Cimetière ne se joue pas comme une usine.
- Autre.

Recommandation : A (valeurs de test du script depuis L11, plafond déjà prévu par la règle).
Valeur par défaut codée : A (trois fonctions de `HOLCursedCemeteryRules.as`, une ligne chacune). Le Squelette est le Lancier de la faction (`HOLRaiseOrder::SkeletonType`, provisoire, Placeholders.txt).
Reponse (utilisateur, 2026-12-22, par l'interface de choix, REPONSES-2212) : « A : 20 m, 5, 30 s (Recommandé) ». Zone de 20 m autour du Cimetière, 5 Squelettes levés vivants au plus par joueur, 30 s de vie (corps consommé, aucune place de population) : défaut codé confirmé (`ZoneRadiusCm` 2000, `LiveCap` 5, `LifetimeSeconds` 30, `Script/Factions/HOLCursedCemeteryRules.as`), aucun changement de code. Décision D1088 (Docs/GDD/Factions/LegionsNoires.md) ; Légions prio:62 : reste l'icône et le modèle du Squelette (REPONSES-2212).
