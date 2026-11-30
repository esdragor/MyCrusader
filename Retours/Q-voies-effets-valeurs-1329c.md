# [RÉPONDU 2026-11-30] Valeurs des effets de combat des voies de spécialisation (FARAMIR-1329c)

Contexte : le GDD (D133, l.1772-1779) décrit Ouvrir les rangs (Sergent du Temple), Seconde vague (Sergent à cheval), Escadron (Maréchal) et le contingent du Prêcheur, mais AUCUNE valeur chiffrée (bonus de charge, % de dégâts, taille du contingent, rayon) n'est décidée (D345 ne porte que les catégories d'armure). L'agent n'invente pas de nombre.

Options :
- A (défaut codé, recommandation) : les effets restent écrits en script avec des valeurs lues d'une table de données à 0 (effet coupé, comportement actuel inchangé) ; tu fixes les nombres ligne par ligne, le test rouge passe sur la première valeur non nulle.
- B : valeurs de départ proposées par l'agent (p. ex. +15 % de charge, +20 % vs engagés) en cvar, à équilibrer au jeu.
- C : Autre (à préciser).

Conséquence en jeu (A) : rien ne change tant que tu n'as pas tranché ; (B) : les voies Fer / Foi / Pierre changent tout de suite le combat des Templiers, valeurs provisoires.
Valeur par défaut codée : aucune règle d'effet livrée dans cette séance (0 = coupé) ; reste à faire après réponse : une règle script par effet + son test rouge.

Reponse: B (2026-11-30 ; D941) : valeurs de départ proposées en cvar, à équilibrer en jeu ; la fiche ne citait que des exemples (+15 % de charge, +20 % contre les engagés), l'agent de travail propose la liste complète.
