# [RÉPONDU 2026-12-07 : C] Soin ou Suivi : clic droit sur un allié hors de la sélection, avec un Moine dans la sélection

Contexte : un clic droit sur une unité alliée qui n'est PAS dans la sélection (HOLPlayerController.cpp, OrderAt, ~1485-1525) a deux sens possibles : le Soin (Q-chapelle-moine = A : le Moine marche vers elle et la soigne, les autres marchent à son point) et le Suivi (GDD 7.3, D818 Q1 C : toute la sélection devient son escorte). Depuis 5142178c (GLORFINDEL-1150), un clic sur une unité de la sélection reste un déplacement (rouge afd09ea4 VU 11:52, vert VU 11:55) ; l'ordre entre Soin et Suivi n'était pas tranché : le code essaie le Soin d'abord, le Suivi ensuite.

Options (la sélection contient un Moine et d'autres unités, le clic vise un allié hors sélection) :
- A (défaut codé, comportement actuel) : le Soin gagne dès qu'un Moine est dans la sélection. Le Moine soigne la cible ; les autres unités MARCHENT à son point et ne la suivent pas. Le Suivi n'est possible qu'avec une sélection sans Moine.
- B : le Suivi gagne toujours. Toute la sélection, Moine compris, escorte la cible ; plus de soin par clic droit (le Moine soigne seulement par sa capacité ou son ordre de soin dédié).
- C : mixte. Le Moine soigne (ordre de soin), les autres unités suivent la cible (escorte). C'est la lecture la plus fidèle aux deux règles, mais elle scinde la sélection en deux ordres sur un seul clic.
- Autre : à préciser.

Conséquences visibles : A garde la sélection groupée sur le point de la cible mais sans escorte quand un Moine est là ; B fait perdre le clic-soin ; C donne le résultat le plus riche mais le plus surprenant (deux comportements pour un clic).

Recommandation : C si le coût est faible (le pont de Suivi accepte déjà une liste d'identifiants : il suffirait de lui passer la sélection privée des soigneurs) ; sinon A.

Valeur par défaut codée : A (aucun changement de code tant que la réponse manque). Un réglage à ajouter si C ou B est choisi : un cvar `hol.Order.AllyClickMode` (0 = Soin d'abord, défaut ; 1 = Suivi d'abord ; 2 = mixte), une ligne à changer.
Reponse: C (2026-12-07 16:4x, citation : « Reponse: C ») : le Moine soigne, les autres unités escortent la cible ; cvar hol.Order.AllyClickMode = 2 (mixte). Reporté dans Docs\GDD\Systemes\07_UnitesCombatEtControle\ControleEtOrdres.md (D1039).
