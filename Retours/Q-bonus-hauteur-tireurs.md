[À RÉPONDRE] Bonus de hauteur des tireurs sur le rempart (F12, D23, D693, prio:249)

Contexte : un tireur sur le chemin de ronde ou en garnison dans une tour doit avoir un bonus de hauteur (D23, D693 : « + dégâts et/ou + portée », valeur à proposer). Seule la vue en a un aujourd'hui (D383). La règle est écrite en script (HOLRampartRules.as, HeightDamage / HeightRange) ; le combat Mass (HOLCombatRules GetDamage) est du C++ et doit l'appeler (lot C++).

Options :
- A : dégâts seulement (+20 %) : lisible, un tireur de mur tue plus vite ; la portée ne change pas, le mur ne « voit » pas plus loin que le sol.
- B : portée seulement (+10 %) : les tireurs de mur frappent les assiégeants avant d'être touchés, sans tuer plus vite.
- C : les deux (+20 % dégâts, +10 % portée) : le plus net pour le joueur, le mur compte vraiment ; risque de rendre le siège trop dur.
- Autre : à dire.

Recommandation : C (le texte de D693 dit « et/ou », et l'intérêt tactique du rempart vient des deux).

Valeur par défaut codée : C, deux réglages `hol.Rampart.HeightDamagePercent` (20) et `hol.Rampart.HeightRangePercent` (10) ; A = mettre la portée à 0, B = mettre les dégâts à 0. Valeurs provisoires, à régler par balayage.

Deuxième question (même chantier) : dégâts de chute d'un occupant quand son segment tombe : défaut codé 25 % des PV max (`hol.Rampart.FallDamagePercent`), peut tuer un blessé. Option A : 25 % (défaut) ; B : 50 % ; C : fixe, ne tue jamais (laisse 1 PV). Recommandation : A.
