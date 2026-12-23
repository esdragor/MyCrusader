# [À RÉPONDRE] « Improved Alarm Bell » déborde de la case W (en) : où rendre la place au nom ?

Contexte : en anglais, la case W du Forum (page III) affiche « Improved Alarm Bell » + « Coming soon ». Mesuré (HALDIR-0900, test `GridCell.NameInStatusZone`) : le statut se coupe en 2 lignes (D889), le badge de touche prend 20 px, il reste 10 px au nom : la zone garde 1 ligne de 18 px ; le nom est déjà à sa borne lisible (échelle 0,60) et prend encore 2 lignes (3 à l'écran) : il chevauche la lettre W en haut et le statut en bas. Aucune correction sans toucher une règle de mise en page ou un nom.

Options :
- A. Le statut reste sur 1 ligne réduite (jamais sous 0,60) quand le nom, à sa borne, ne tient pas dans sa zone, et la zone compte ses lignes à la hauteur de ligne réduite. Joueur : « Coming soon » plus petit sur une ligne, le nom sur 2 lignes réduites, plus de chevauchement. Touche D889 (coupure du statut en 2 lignes) dans ce seul cas.
- B. Le badge de touche (20 px) prend moins de place dans les cases à statut (bande réduite). Joueur : la lettre plus petite dans ces cases ; effet sur toutes les langues.
- C. Raccourcir le nom en anglais (ex. « Better Bell ») dans `Game.po` : aucune ligne de code, mais c'est un nom tranché (GDD).
- Autre : ta proposition.

Recommandation : A (la règle de zone suit la police réellement utilisée, un seul cas touché, pas de nom changé).
Valeur par défaut codée : aucune correction (comportement actuel) ; le test `HeroesOfLiberty.UI.GridCell.NameInStatusZone` reste un rouge connu dans `Tools\Tests\known_reds.txt` (branche haldir-v6-0800) jusqu'à ta réponse.

Cases « Coming soon » qui chevauchent la lettre de touche (GLORFINDEL-0830) : même cause, même question.
Reponse (utilisateur, 2026-12-23, REPONSES-1026, réponse globale « tout comme recommandé sauf 7, je recommande de commencer le travail de faire une icone pour chaque et d'avoir le nom et les explications dans le hover de la case et le 12 qui est B ») : la recommandation A est emportée par la réponse à Q-haldir-2015d-nom-sans-statut (une icône dans chaque case, le nom et l'explication au survol), dont la portée a été confirmée par l'interface de choix : « Toutes les cases (Recommandé) ». Fiche CLOSE par D1104 : l'option A n'est pas codée ; le rouge connu `HeroesOfLiberty.UI.GridCell.NameInStatusZone` (`Tools\Tests\known_reds.txt`) reste jusqu'au retrait du nom dans la case. Décision D1103 (Docs/GDD/Systemes/15_Interface/GrilleDeCommandes.md) ; tâche GrilleDeCommandes.md prio:5 (icônes), prio:334 de OutilsEtProcessus.md mise à jour (REPONSES-1026).
