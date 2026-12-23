# [À RÉPONDRE] Dernier Rempart : le niveau 10 n'existe pas (le héros plafonne au niveau 6)

Contexte : la fiche (PaladinCommandant.md:31) donne Dernier Rempart au niveau 10, et le lancer C++ (CELEBORN-0805, branche celeborn-v6-0800) l'exige (HOLHeroAbility::GetUnlockLevel = 10). Mais `HOLHeroXP::MaxLevel = 6`
(HOLHeroXPRules.h:32, table 0 / 200 / 600 / 1 300 / 2 200 / 3 300) : `SetXP(GetLevelXP(10))` donne le niveau 6 (journal du test HeroAbility.Orders : « level 4 -> 6 »). Tant que rien ne change, le lancer est correct mais
JAMAIS jouable : l'ordre est refusé (« last bulwark ... refused »).

Options :
- A : porter `MaxLevel` à 10 et prolonger la table d'XP (niveaux 7 à 10 : valeurs à donner, les stats par niveau suivent `StatPercentPerLevel`). Le héros progresse plus longtemps, Dernier Rempart devient jouable à la lettre de la fiche.
- B : abaisser le niveau d'ouverture de Dernier Rempart au niveau maximal actuel (6). Jouable tout de suite ; la fiche (« niveau 10 ») est à corriger ; l'ultime tombe plus tôt dans la partie.
- C : garder 10 et 6 tels quels : Dernier Rempart reste dormant jusqu'à une décision sur la progression du héros.
- Autre : à dire.

Recommandation : A (c'est la fiche ; les valeurs de la table sont à tracer avec le suivi de progression du héros), B si le test en partie doit se faire avant.

Valeur par défaut codée : C (inchangé : ouverture 10, MaxLevel 6). Une ligne à changer : `HOLHeroAbility::GetUnlockLevel` (HOLHeroAbilityRules.cpp) pour B, `HOLHeroXP::MaxLevel` et `LevelXP` (HOLHeroXPRules) pour A.
Etat 2026-12-23 (CELEBORN-0830) : le defaut C est applique ; l'ouverture est maintenant le cvar hol.Hero.LastBulwarkUnlockLevel (defaut 10) : la reponse B = mettre 6 (une ligne, HOLHeroAbilityRules.cpp) ; HeroAbility.Orders est vert (le test ouvre le cvar a 6).
Reponse (utilisateur, 2026-12-23, REPONSES-1026, réponse globale « tout comme recommandé sauf 7, je recommande de commencer le travail de faire une icone pour chaque et d'avoir le nom et les explications dans le hover de la case et le 12 qui est B ») : A (recommandé), puis, par l'interface de choix, table « Suite +200 (Recommandé) ». `HOLHeroXP::MaxLevel` 6 -> 10 ; XP totale des niveaux 1 à 10 = 0, 200, 600, 1 300, 2 200, 3 300, 4 600, 6 100, 7 800, 9 700 ; Dernier Rempart reste au niveau 10 (`hol.Hero.LastBulwarkUnlockLevel` défaut 10) ; la Grande Moisson du Seigneur damné (niveau 10) suit la même table. PAS le défaut C : non codé. Décision D1101 (Docs/GDD/Systemes/09_LeHeros/XpEtNiveaux.md) ; tâche XpEtNiveaux.md prio:52 (C++ HOLHeroXPRules.h:32 / .cpp:10, tests XP et HeroAbility.Orders) (REPONSES-1026).
