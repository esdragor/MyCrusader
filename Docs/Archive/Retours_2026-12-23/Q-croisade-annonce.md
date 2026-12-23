# [À RÉPONDRE] Croisade : sous quelle forme l'adversaire est-il prévenu ?

Contexte : quand un Templier appelle sa croisade (hol.Crusade.Request / bouton Q puis clic sur un bâtiment ennemi, D88), l'adversaire ne voit aujourd'hui
aucun avis : la colonne de croisés apparaît puis marche. CELEBORN-2245b envoie un événement de forum « CrusadeCalled » à toutes les machines au moment où la cible
est annoncée (SetCallTarget) ; reste à décider ce que le joueur ennemi voit.

Options :
- A (défaut codé, cvar `hol.Crusade.Announce 1`) : bandeau d'alerte majeure (le même que « Votre forum est tombé », avec son), pour tous les adversaires de l'appelant,
  texte « Joueur 1 lance une croisade contre vous » (cible = vous) ou « ... contre Joueur 3 » ; ni l'appelant ni son allié n'ont d'alerte, seulement la ligne du fil.
- B : alerte majeure seulement pour le propriétaire du bâtiment visé et ses alliés ; les autres adversaires n'ont qu'une ligne dans le fil. Moins bruyant en partie à 4.
- C : ligne dans le fil seulement (pas de bandeau ni de son), pour tous les adversaires : l'avis est discret, le joueur peut le manquer.
- Autre : à préciser (ex. marqueur sur la carte à la cible, durée de l'avis).

Conséquences en jeu : A prévient tout le monde fort (la croisade devient un événement de la partie) ; B protège le suspense des autres duels ; C garde la croisade
discrète mais l'adversaire ne sait pas qu'on vient le prendre.

Recommandation : A (une croisade est un événement majeur du GDD 13.7 ; l'adversaire doit pouvoir réagir pendant la marche).

Valeur par défaut codée : A. `hol.Crusade.Announce 0` rend l'ancien comportement (aucun avis) ; B et C ne sont pas codés (une ligne à changer dans HOLForumMessages.cpp, bAlert).
Marqueur de carte à la cible : non fait (reste, lot HUD).
Reponse (utilisateur, 2026-12-23, REPONSES-1026, réponse globale « tout comme recommandé sauf 7, je recommande de commencer le travail de faire une icone pour chaque et d'avoir le nom et les explications dans le hover de la case et le 12 qui est B ») : A (recommandé). Bandeau d'alerte majeure avec son pour tous les adversaires de l'appelant (`hol.Crusade.Announce` 1, défaut codé CELEBORN-2245b, DANS main) : confirmé, aucun code. Décision D1099 (Docs/GDD/Factions/Templiers/AppelDeCroisade.md) ; reste le marqueur de carte à la cible (lot HUD) dans la tâche prio:20, mise à jour (REPONSES-1026).
