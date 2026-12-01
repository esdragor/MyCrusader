# [À RÉPONDRE] Frère convers des Templiers : valeurs et durée du bonus de croisade (REPONSES-1240, D966)

Contexte : le Frère convers (D91, créé en priorité, D966) « se défend bien » et « collecte plus vite pendant une croisade » ; le GDD ne donne que « armure et attaque correctes » et « ~ +15 à 20 %, indicatif » (§ 13.1). Référence : le Paysan a 50 PV, attaque 3, armure de mêlée 0, coûte 50 Nourriture et 20 s (`UnitTypes.csv`).

## Q1 : quelles valeurs de combat et de coût ?
- A (recommandée, défaut) : 70 PV, attaque 5, armure de mêlée 1, 60 Nourriture, 20 s, 1 place de population, récolte du Paysan. Un raid contre lui coûte un peu plus qu'un Paysan sans en faire un soldat.
- B : 90 PV, attaque 7, armure de mêlée 2, 75 Nourriture et 10 Or. Il tient face à un raid léger, mais coûte plus cher que le Paysan de l'Aube.
- Autre : à préciser.

## Q2 : de combien et pendant combien de temps collecte-t-il plus vite ?
- A (recommandée, défaut) : +15 % de collecte (bas de la fourchette du GDD, prudent à cause de l'effet boule de neige noté en D91), de l'appel de croisade jusqu'à la fin de la croisade (réussie, échouée ou délai écoulé).
- B : +20 % (haut de la fourchette), même durée.
- C : +15 % seulement pendant la marche de l'armée (pas pendant le rassemblement).
- Autre : à préciser.

Recommandation : Q1 = A, Q2 = A.
Valeur par défaut codée : AUCUNE à ce jour (rien n'est écrit) ; les lignes `[ ]` de `Auto_Journey_File.md` portent A / A, chaque valeur en une cellule de données (Q1) ou une constante (Q2), à changer en une ligne. Le bonus (Q2) attend en plus la détection de fin de croisade (ligne D963 de la file).

Réponse : Q1 = A, Q2 = A (l'utilisateur, 2026-12-01 vers 19:15, par AskUserQuestion) = D1028 ; reporté dans Docs\GDD\Factions\Templiers\FrereConvers.md.
