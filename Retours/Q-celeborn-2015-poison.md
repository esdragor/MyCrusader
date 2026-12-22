# [À RÉPONDRE] Lames empoisonnées (PoisonedBlades) : que fait le poison au coup ? (CELEBORN-2015, prio:336)

Contexte : la tech PoisonedBlades (Technologies.csv L32, colonne Percent = 20, stat PoisonDamage, recherchée au Fossé damné) n'a aucun lecteur : le combat n'a pas de poison au coup (seulement les pièges, HOLTrapBoard.cpp:70). La règle script HOLLegionTechRules.as:73 PoisonTotalDamage(bPoisonedBlades, DamagePerTick, DurationMs, TickMs) existe sans appelant ; le code C++ du poison (état par victime, tic par pas, HOLCombatProcessor.cpp:3502) n'est PAS écrit, il dépend de ta réponse.

- A (recommandé) : le poison est un pourcentage du coup : chaque coup d'un Guerrier damné (la seule unité « Lames » du GDD 13.3) de la Légion qui a la tech empoisonne la victime ; dégâts totaux du poison = 20 % du coup (colonne Percent), répartis en 5 tics d'une seconde (DamagePerTick = total / 5) ; un nouveau coup relance la durée sans cumuler. En jeu : un duel contre un Guerrier damné dure ~15 % de moins, la victime blessée continue à perdre des PV 5 s après le dernier coup.
- B : le poison est un nombre fixe par tic (Percent = PV par tic, 20 = trop fort : à ramener à 2-3), 5 tics, sans lien avec le coup ; plus simple à équilibrer, ne dépend pas de l'arme.
- C : tous les coups de mêlée de toutes les unités de la Légion empoisonnent (pas seulement le Guerrier damné) : la tech devient une amélioration d'armée entière.
- Autre : à préciser.

Recommandation : A. Valeur par défaut codée (quand le lot sera écrit) : A derrière un cvar `hol.Legions.PoisonMode` (0 = poison éteint, 1 = A, 2 = B, 3 = C), défaut 1 ; tant que rien n'est écrit, la tech reste Implemented False (aucun effet, donc pas proposée au joueur).

Etat CELEBORN-2015b (2026-12-22) : le DEFAUT A est code derriere hol.Legions.PoisonMode (defaut 1 ; 0 eteint ; 2 et 3 non codes : le poison est 20 % du coup du Guerrier damne en 5 tics d'1 s, un nouveau coup relance, il ne tue pas : la sante s'arrete a 1 comme les pieges). Technologies.csv PoisonedBlades Implemented True (branche celeborn-gdd-1240).
