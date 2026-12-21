# [À RÉPONDRE] Un allié mutuel doit-il bloquer la construction près de son centre principal ? (D22 / D401)

Contexte : `HOLConstructionSubsystem.cpp:~196-205` ajoute le centre principal de TOUT autre joueur à `EnemyCentres` (`GetOwnerPlayer() != PlayerIndex`), donc un allié mutuel bloque la construction autour de son Forum comme un ennemi. D22 parle du centre principal ennemi ; D401 range le Neutre avec l'adversaire (respecté).
Relevé 7b du 2026-12-19 (RELEVE-2045-2), aucun Dnnn ne dit que l'allié ne bloque pas.

Options :
- A : l'allié bloque comme un ennemi (comportement actuel, aucun changement). Effet en jeu : on ne peut pas bâtir tout contre le Forum d'un allié ; simple, une seule règle.
- B : seul l'adversaire (Neutre compris, D401) bloque ; l'allié mutuel ne bloque pas (test `AreHostile` / `FHOLCampTable` dans la boucle `EnemyCentres`). Effet en jeu : on peut bâtir près du Forum d'un allié (murs communs, tours de soutien) ; cohérent avec les autres règles d'alliance (soin, garnison, vision).
- C : l'allié bloque seulement tant que l'alliance n'est pas mutuelle (unilatéral = adversaire).
- Autre : à préciser.

Recommandation : B (D22 vise le centre ennemi ; le commentaire du code « every other player is an enemy until the teams reach the match » annonce déjà ce raffinement).

Valeur par défaut codée : A, comportement actuel inchangé, tant que tu n'as pas répondu ; le passage à B sera une ligne derrière un réglage (cvar / colonne de données) quand la ligne prio:54 de `Diplomatie.md` sera prise.
Reponse (utilisateur, 2026-12-21, par l'interface de choix, REPONSES-0924) : « A. L'allié bloque ». Un allié mutuel bloque la construction près de son centre principal comme un ennemi : comportement actuel conservé (HOLConstructionSubsystem.cpp:~196-205, `GetOwnerPlayer() != PlayerIndex`), aucun changement de code, aucun réglage pour l'option B. Décision D1086 (Docs/GDD/Systemes/14_VictoireModesEtMomentum/Diplomatie.md) ; Diplomatie prio:54 fermée (REPONSES-0924).
