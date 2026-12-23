# [À RÉPONDRE] Le Squelette levé du Nécromancien : une vraie ligne `Skeleton` en table, avec quelles valeurs ?

Contexte : le Squelette levé d'un cadavre est aujourd'hui le Lancier de la faction (type `Spearman`, « Lancier squelette », 80 PV, attaque 8, 1 de population ; D1037, `HOLRaiseOrder::SkeletonType`, `Script\Factions\HOLRaiseOrder.as:10`). Le GDD le veut « faible, gratuit, qui compte dans la population » (`Necromancien.md`). Reste de prio:62 : l'icône et le modèle du Squelette, qui supposent une ligne `Skeleton` dans `UnitTypes.csv` (aucune ligne = aucun art propre). Rien ne se code sans tes valeurs (HALDIR-0935, relevé après GALADRIEL-2150).

Options :
- A. Ligne `Skeleton` = copie du Lancier squelette sans coût (80 PV, attaque 8, 1 de population, nom « Squelette »), à rééquilibrer plus tard dans la feuille de valeurs. Joueur : aucune différence de force, le nom devient « Squelette » ; l'icône et le modèle propres peuvent ensuite être faits. Coût : une ligne de table, la régénération de `UnitTypes.uasset` à l'éditeur, une ligne de script.
- B. Ligne `Skeleton` plus faible que le Lancier (tu donnes PV, attaque, population). Joueur : les levées pèsent moins au combat ; équilibre à rejouer.
- C. Ne rien changer : le Squelette reste le Lancier squelette tant que l'art du Squelette n'existe pas (D1037 reste en vigueur). Joueur : rien ne change.
- Autre : ta proposition.

Recommandation : A (aucun changement de jeu, débloque l'art ; l'équilibre vient après, par la feuille de valeurs).
Valeur par défaut codée : C (comportement actuel, `SkeletonType()` rend `Spearman`) ; une ligne à changer dans `HOLRaiseOrder.as` une fois la ligne de table faite.
Reponse (utilisateur, 2026-12-23, REPONSES-1026, réponse globale « tout comme recommandé sauf 7, je recommande de commencer le travail de faire une icone pour chaque et d'avoir le nom et les explications dans le hover de la case et le 12 qui est B ») : B, avec les valeurs données par l'interface de choix : « 50 PV, att. 6, pop 1 (Recommandé) ». Ligne `Skeleton` dans `UnitTypes.csv`, nom « Squelette », 50 PV, attaque 6, 1 de population, gratuite ; vitesse, cadence, bonus contre la cavalerie et faction Légions copiés de `Spearman`. Remplace D1037 pour le type du Squelette levé. PAS le défaut C : non codé. Décision D1109 (Docs/GDD/Factions/LegionsNoires/Necromancien.md) ; tâche Docs/GDD/Factions/LegionsNoires.md prio:62 (ligne de table + noms fr/en/ja + UnitTypes.uasset + `HOLRaiseOrder::SkeletonType`), puis prio:62 (icône et modèle) (REPONSES-1026).
