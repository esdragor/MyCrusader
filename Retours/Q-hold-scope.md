# [À RÉPONDRE] Q-hold-scope : jusqu'où l'IA qui tient la place d'un joueur déconnecté peut-elle bâtir autour de sa base ?

Posée par GLORFINDEL-1217 le 2026-12-24 (tâche L132 prio:345, `Docs/GDD/Systemes/14_VictoireModesEtMomentum/Deconnexion.md`, « Valeurs actuelles »). Ne pas confondre avec la première `Q-hold-scope` du 2026-11-05 (ce que fait l'IA qui tient : réponse C, cavalerie légère permise, D732) : celle-ci ne porte que sur le **rayon**.

## Contexte

D717 veut que l'IA qui tient le siège d'un absent joue « sans expansion » : économie de base et défense, aucun bâtiment loin de la base. Le code le fait par un rayon autour du centre de la base (`FilterBuild`, `HOLAIHold.as:55` : un bâtiment à plus de `BaseRadius` du centre est refusé) ; `BaseRadius` vaut **3000 (30 m)** (`HOLAIHold.as:23`) et le code le dit « chiffre provisoire » (`HOLAIHold.as:4`). Le GDD n'a aucun chiffre pour « sans expansion ».

## Options

- **A : 2000 (20 m), serré.** Le siège tenu ne bâtit que collé à son Centre-ville : peu de risque de se faire déborder, mais pas de maison ni de camp un peu en retrait, donc l'économie de l'absent plafonne vite.
- **B : 3000 (30 m), valeur actuelle.** Le siège tenu garde la place d'une base normale (maisons, camps de bûcherons proches) sans jamais viser une mine ou une forêt éloignée.
- **C : 5000 (50 m), large.** Le siège tenu peut prendre les ressources proches du bord de la base ; la frontière avec « expansion » (D717) devient floue et l'IA s'étale plus que ce que le joueur a laissé.
- **Autre** : un rayon en mètres de votre choix, ou « la zone déjà couverte par ses bâtiments à l'absence ».

## Recommandation

**B** : garder 3000 et ne le changer qu'après un essai en jeu (un siège tenu pendant 3 min) qui montre un manque d'économie (vers A→C) ou une dérive (vers A). C'est la valeur déjà codée, donc aucun risque de régression.

## Valeur par défaut codée

**3000** (`BaseRadius`, `HOLAIHold.as:23`), inchangée ; changer la réponse = une ligne (le champ `BaseRadius` du struct de règles `HOLAIHold`), puis le GDD (`Deconnexion.md`, « Valeurs actuelles ») prend le chiffre.
