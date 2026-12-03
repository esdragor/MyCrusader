# [À RÉPONDRE] Q-necro_curse_retour_visuel : que doit-on VOIR quand le Nécromancien lance sa Malédiction ?

Contexte : l'essai `legions_necro_curse` a été noté BUG (« rien ne se passe, même pas de ralentissement »). GLORFINDEL-2230 a MESURÉ la chaîne réelle (touche X, RPC, `CastNecroCurseNow`) : le ralentissement marche (un Lancier maudit avance à 67 % de sa vitesse dans la zone : pas de 532 cm contre 787-812 cm par seconde dehors) et le malus de dégâts marche (le Lancier maudit inflige 82 % des dégâts du témoin : 33 PV perdus contre 40 en 10 s). Mais rien ne se VOIT : aucun anneau, aucune icône sur les maudits, aucun son, et dans l'essai les 2 Lanciers sont collés au Nécromancien, donc ne marchent pas (rien à ralentir) ; Placeholders.txt le dit déjà.

Options :
- **A** : un anneau au sol (8 m, 8 s) autour du point de lancer + une icône de malédiction au-dessus de chaque ennemi maudit pendant 8 s. En jeu : on voit la zone et qui est touché ; coût : C++ (rendu), un lot.
- **B** : seulement une ligne de message à l'écran (« 3 ennemis maudits ») et un son ; pas de marqueur sur les unités. En jeu : retour immédiat mais on ne voit pas la zone ni la durée ; coût : faible (HUD).
- **C** : rien de plus ; seulement un meilleur essai (scénario qui fait marcher des ennemis dans la zone, à regarder), le jeu reste sans retour visuel. Autre : à préciser.

Recommandation : **A** (même retour visuel que le Sceau de lumière, ce qui rend l'effet lisible et le bug « rien ne se passe » impossible à reproduire côté joueur).

Valeur par défaut codée : **C** (rien n'est changé dans le jeu ; les scénarios `necro_curse_walk`, `necro_curse_hit`, `necro_curse_hit_control` et `Tools\Scenarios\necro_curse_check.ps1` mesurent l'effet réel).
Reponse: A (anneau au sol 8 m/8 s + icone sur chaque maudit ; utilisateur, 2026-12-03 ; D1036)
